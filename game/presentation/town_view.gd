extends Control
const TouchPinch = preload("res://presentation/touch_pinch.gd")
var pinch := TouchPinch.new()
## Lightweight custom 2D painter. No runtime 3D assets, physics or per-agent nodes.
const Locale = preload("res://presentation/localization.gd")
signal resident_selected(id: String)
signal building_selected(id: String)
const HW: float = 32.0
const HH: float = 16.0
const WALK_PORTION: float = 0.75
# On screen, every resident walks at the same pace (decision 2026-12-14): the
# simulation still settles a trip within its hour, but the figure keeps walking into
# the next hour when the trip is long. Far behind, a resident hurries to catch up.
const WALK_SPEED: float = 8.0 # cells per game hour (a trip used to take 16 to 32 an hour)
const MAX_LAG: float = 12.0 # cells left to walk before the resident hurries
const GROUND = Color("797b70")
const ROAD = Color("aaa38b")
const OUTLINE = Color("454a42")
var world: Dictionary = {}
var definitions: Dictionary = {}
var people: Array = []
var paths: Dictionary = {}
var walks: Dictionary = {} # resident id -> {"route":Array[Vector2],"pos":float}
var walk_tick: int = -1
var progress: float = 1.0
var zoom_factor: float = 1.0
var pan: Vector2 = Vector2.ZERO
var draw_origin: Vector2 = Vector2.ZERO
var draw_scale: float = 1.0
var selected_id: String = ""
var selected_building: String = ""
var language: String = "en"
var dragging: bool = false
var drag_distance: float = 0.0
var hit_people: Array = []
var hit_buildings: Array = []

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)

func set_data(state: Dictionary, building_definitions: Dictionary, movement: Dictionary, reset: bool = false) -> void:
	world = state.map
	people = state.residents
	definitions = building_definitions
	paths = movement.duplicate(true)
	if reset:
		walks.clear()
		walk_tick = -1
		zoom_factor = 1.0
		pan = Vector2.ZERO
		selected_id = ""
		selected_building = ""
	queue_redraw()

func set_progress(value: float) -> void:
	var next_value: float = clampf(value,0.0,1.0)
	if absf(next_value-progress) > 0.003 or next_value == 1.0 and progress != 1.0:
		progress = next_value
		queue_redraw()

func zoom_by(factor: float) -> void:
	zoom_factor = clampf(zoom_factor*factor,0.7,3.8)
	queue_redraw()

func fit_map() -> void:
	zoom_factor = 1.0
	pan = Vector2.ZERO
	queue_redraw()

func iso(x: float, y: float) -> Vector2:
	return Vector2((x-y)*HW,(x+y)*HH)

func cell_pos(cell: Array) -> Vector2:
	return iso(float(cell[0]),float(cell[1]))

static func resident_art_offset(index: int) -> Vector2:
	return Vector2(posmod(index*13,7)-3,posmod(index*7,5)-2)

static func resident_art_age_scale(age: int) -> float:
	return 0.69 if age < 12 else (0.86 if age < 18 else 1.0)

func diamond(center: Vector2, width: float = HW, height: float = HH) -> PackedVector2Array:
	return PackedVector2Array([center+Vector2(0,-height),center+Vector2(width,0),center+Vector2(0,height),center+Vector2(-width,0)])

func poly(points: PackedVector2Array, fill: Color, stroke: Color = OUTLINE) -> void:
	draw_colored_polygon(points,fill)
	var border: PackedVector2Array = points.duplicate()
	border.append(points[0])
	draw_polyline(border,stroke,1.1,true)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("222a27"))
	if world.is_empty() or size.x < 5 or size.y < 5:
		return
	var n: int = int(world["size"])
	var base: float = minf(maxf(0.10,(size.x-30.0)/(n*HW*2.0)),maxf(0.10,(size.y-48.0)/(n*HH*2.0+38.0)))
	draw_scale = base*zoom_factor
	draw_origin = Vector2(size.x*0.5,size.y*0.5-(n-1)*HH*draw_scale+12.0)+pan
	draw_set_transform(draw_origin,0,Vector2(draw_scale,draw_scale))
	# Base map and ash-covered vacant plots.
	for y in range(n):
		for x in range(n):
			var pos: Vector2 = iso(x,y)
			var kind: String = str(world.tiles[y][x])
			if kind == "outside":
				continue
			var color: Color = GROUND.lightened(float((x*13+y*7)%7-3)*0.024)
			if kind == "road" or kind == "gate":
				color = ROAD.lightened(float((x+y*3)%5-2)*0.025)
			elif kind == "wall":
				color = Color("5d6258")
			elif kind == "building":
				color = Color("696d61")
			draw_colored_polygon(diamond(pos),color)
			var edge: PackedVector2Array = diamond(pos)
			edge.append(edge[0])
			draw_polyline(edge,Color(0.20,0.23,0.20,0.28),0.7,true)
			if kind == "ground" and (x*5+y*11)%4 == 0:
				draw_line(pos+Vector2(-6,2),pos+Vector2(2,-2),Color("5d6258"),2,true)
				draw_line(pos+Vector2(4,4),pos+Vector2(10,1),Color("96968a"),1.2,true)
	for parcel in world.parcels:
		if str(parcel.building_id).is_empty():
			var p: Vector2 = cell_pos(parcel.pos)+iso(0.5,0.5)
			var plot: PackedVector2Array = diamond(p,HW*2.0-3.0,HH*2.0-2.0)
			plot.append(plot[0])
			draw_polyline(plot,Color(0.83,0.77,0.60,0.38),1.3,true)
	# Depth sorting combines wall cells, building footprints and actual residents.
	var items: Array = []
	for y in range(n):
		for x in range(n):
			if world.tiles[y][x] == "wall":
				items.append({"kind":"wall","depth":float(x+y)+0.4,"pos":iso(x,y),"variant":(x+y)%3})
	for b in world.buildings:
		var pos: Vector2 = cell_pos(b.pos)+iso(0.5,0.5)
		items.append({"kind":"building","depth":float(b.pos[0])+float(b.pos[1])+2.0,"pos":pos,"data":b})
	for p in people:
		if not resident_visible(p):
			continue
		var xy: Vector2 = moving_cell(p)
		var base_pos: Vector2 = iso(xy.x,xy.y)
		var idx: int = int(str(p.id).get_slice("_",1))
		# Tiny stable visual offsets only; the true road position is unchanged.
		var offset: Vector2 = Vector2(float((idx*7)%13-6),float((idx*11)%7-3))
		items.append({"kind":"person","depth":xy.x+xy.y+0.12,"pos":base_pos+offset,"data":p})
	items.sort_custom(_depth_less)
	hit_people.clear()
	hit_buildings.clear()
	for item in items:
		match item.kind:
			"wall": draw_wall(item.pos,int(item.variant))
			"building": draw_building(item.pos,item.data)
			"person": draw_person(item.pos,item.data)
	var gate_pos: Vector2 = cell_pos(world.gate)
	draw_line(gate_pos+Vector2(-HW*0.8,0),gate_pos+Vector2(HW*0.8,0),Color("d4b786"),3.0,true)
	# Local labels at useful zoom; no simulation-side change.
	if zoom_factor >= 1.2:
		for b in world.buildings:
			var def: Dictionary = definitions.get(b.definition_id,{})
			var label_text: String = Locale.localized(def,language,str(b.definition_id))
			var center: Vector2 = cell_pos(b.pos)+iso(0.5,0.5)-Vector2(0,building_height(b.definition_id)+34)
			var font: Font = ThemeDB.fallback_font
			var tw: float = font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
			draw_rect(Rect2(center-Vector2(tw/2+5,16),Vector2(tw+10,20)),Color(0.12,0.16,0.14,0.86))
			draw_string(font,center-Vector2(tw/2,1),label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("ece1c7"))
	draw_set_transform(Vector2.ZERO)

func _depth_less(a: Dictionary,b: Dictionary) -> bool:
	var ad: float = float(a.get("depth",0.0))
	var bd: float = float(b.get("depth",0.0))
	if ad != bd:
		return ad < bd
	var ap: Vector2 = a.get("pos",Vector2.ZERO)
	var bp: Vector2 = b.get("pos",Vector2.ZERO)
	if ap.y != bp.y:
		return ap.y < bp.y
	if ap.x != bp.x:
		return ap.x < bp.x
	var ao: int = int(a.get("stable_order",-1))
	var bo: int = int(b.get("stable_order",-1))
	if ao != bo:
		return ao < bo
	return str(a.get("kind","")) < str(b.get("kind",""))

func resident_visible(p: Dictionary) -> bool:
	if not p.alive or p.get("presence","resident") != "resident":
		return false
	return str(p.get("inside_id","")) == "" or walking(str(p.id))

# The trips of a new hour join the walks still under way.
func add_walks(state: Dictionary, movement: Dictionary) -> void:
	var tick: int = int(state.get("tick",0))
	if tick == walk_tick:
		return
	walk_tick = tick
	for id in movement:
		var route: Array = movement[id]
		if route.size() < 2:
			continue
		var points: Array = []
		for cell in route:
			points.append(Vector2(float(cell[0]),float(cell[1])))
		if walking(str(id)):
			var w: Dictionary = walks[id]
			if (w.route.back() as Vector2).is_equal_approx(points[0]):
				points.pop_front()
			w.route.append_array(points)
		else:
			walks[id] = {"route":points,"pos":0.0}

func walking(id: String) -> bool:
	if not walks.has(id):
		return false
	var w: Dictionary = walks[id]
	return float(w.pos) < float(w.route.size()-1)

# Moves every walker on by these game hours.
func walk(hours: float) -> void:
	if hours <= 0.0 or walks.is_empty():
		return
	for id in walks.keys():
		var w: Dictionary = walks[id]
		var last: float = float(w.route.size()-1)
		var before: float = float(w.pos)
		var left: float = last-before
		if left <= 0.0:
			walks.erase(id)
			continue
		var pace: float = WALK_SPEED*(1.0+maxf(0.0,left-MAX_LAG)/MAX_LAG)
		w.pos = minf(last,before+pace*hours)
		w.dist = float(w.get("dist",0.0))+float(w.pos)-before
		walked(str(id),w.route,before,float(w.pos))
		if float(w.pos) >= last:
			walks.erase(id)
			continue
		# Forget the cells already passed.
		var passed: int = int(floor(float(w.pos)))-1
		if passed > 0:
			w.route = w.route.slice(passed)
			w.pos = float(w.pos)-passed
	queue_redraw()

# Hook for what a walk leaves behind (footprints in the art view).
func walked(_id: String, _route: Array, _from: float, _to: float) -> void:
	pass

func walk_point(w: Dictionary) -> Vector2:
	var route: Array = w.route
	var t: float = clampf(float(w.pos),0.0,float(route.size()-1))
	var i: int = mini(int(floor(t)),route.size()-1)
	var j: int = mini(i+1,route.size()-1)
	return (route[i] as Vector2).lerp(route[j],t-float(i))

func moving_cell(p: Dictionary) -> Vector2:
	if not walking(str(p.id)):
		return Vector2(float(p.pos[0]),float(p.pos[1]))
	return walk_point(walks[str(p.id)])

func draw_wall(center: Vector2, variant: int) -> void:
	var top: Vector2 = center-Vector2(0,22.0)
	var a: Vector2 = center+Vector2(-HW,0)
	var b: Vector2 = center+Vector2(0,HH)
	var c: Vector2 = center+Vector2(HW,0)
	var lift := Vector2(0,-22.0)
	poly(PackedVector2Array([a,b,b+lift,a+lift]),Color("6e7166"))
	poly(PackedVector2Array([b,c,c+lift,b+lift]),Color("555c53"))
	poly(diamond(top),Color("a2a192").lightened(float(variant-1)*0.045))
	draw_line(a+Vector2(0,-7),b+Vector2(0,-7),Color("50564e"),1.4,true)
	draw_line(b+Vector2(0,-7),c+Vector2(0,-7),Color("454b44"),1.4,true)

func building_height(id: String) -> float:
	match id:
		"B01": return 54.0
		"B02": return 46.0
		"B03": return 38.0
		"B04": return 32.0
		"B06": return 24.0
		"B08": return 30.0
		"B09": return 36.0
		"B10": return 32.0
	return 30.0

func draw_building(center: Vector2, b: Dictionary) -> void:
	var def: Dictionary = definitions.get(b.definition_id,{})
	var tone: Color = Color(str(def.get("color","#888b79")))
	var h: float = building_height(b.definition_id)
	var width: float = HW*1.72
	var height: float = HH*1.72
	var lift := Vector2(0,-h)
	var a := center+Vector2(-width,0)
	var c := center+Vector2(width,0)
	var front := center+Vector2(0,height)
	var back := center+Vector2(0,-height)
	var roof: PackedVector2Array = PackedVector2Array([back+lift,c+lift,front+lift,a+lift])
	draw_colored_polygon(diamond(center,HW*2.0,HH*2.0),Color("565c53"))
	if selected_building == b.id:
		var selection: PackedVector2Array = diamond(center,HW*2.0+2.0,HH*2.0+2.0)
		selection.append(selection[0])
		draw_polyline(selection,Color("f1d08b"),3,true)
	poly(PackedVector2Array([a,front,front+lift,a+lift]),tone.lightened(0.12))
	poly(PackedVector2Array([front,c,c+lift,front+lift]),tone.darkened(0.30))
	poly(roof,tone.darkened(0.12))
	# Distinct roofs and facade details give each service its own silhouette.
	if b.definition_id in ["B02","B03","B10","B01"]:
		var ridge_a: Vector2 = (back+a)*0.5+lift-Vector2(0,15)
		var ridge_b: Vector2 = (c+front)*0.5+lift-Vector2(0,15)
		poly(PackedVector2Array([back+lift,c+lift,ridge_b,ridge_a]),tone.darkened(0.23))
		poly(PackedVector2Array([a+lift,front+lift,ridge_b,ridge_a]),tone.lightened(0.04))
		for i in range(1,4):
			var wpos: Vector2 = a.lerp(front,float(i)/4.0)-Vector2(0,h*0.52)
			poly(PackedVector2Array([wpos+Vector2(-4,-9),wpos+Vector2(4,-5),wpos+Vector2(4,5),wpos+Vector2(-4,1)]),Color("444b43"),tone.darkened(0.18))
	elif b.definition_id == "B06":
		var tank: Vector2 = center+lift
		draw_rect(Rect2(tank-Vector2(18,9),Vector2(36,15)),Color("3a555c"))
		draw_ellipse_iso(tank-Vector2(0,9),18,8,Color("91aaa8"))
		draw_ellipse_iso(tank+Vector2(0,6),18,6,Color("526e73"))
		draw_line(tank+Vector2(-23,0),tank+Vector2(-30,12),Color("b8b2a1"),3,true)
	elif b.definition_id == "B09":
		for i in [-1,0,1]:
			var hatch: Vector2 = center+lift+Vector2(i*17,0)
			poly(diamond(hatch,10,5),Color("a5aa7d"))
	elif b.definition_id == "B04":
		var flag: Vector2 = center+lift-Vector2(0,4)
		draw_line(flag,flag-Vector2(0,30),Color("393f3a"),3,true)
		poly(PackedVector2Array([flag-Vector2(0,30),flag+Vector2(19,-26),flag+Vector2(0,-18)]),Color("9b7955"))
	else:
		for i in range(1,4):
			var line_a: Vector2 = (a+lift).lerp(back+lift,float(i)/4.0)
			var line_b: Vector2 = (front+lift).lerp(c+lift,float(i)/4.0)
			draw_line(line_a,line_b,tone.darkened(0.3),2,true)
	# Door on the visible face.
	var door: Vector2 = a.lerp(front,0.65)
	poly(PackedVector2Array([door+Vector2(-7,-17),door+Vector2(7,-10),door+Vector2(7,3),door+Vector2(-7,-4)]),Color("3d443d"))
	if b.definition_id == "B01":
		draw_line(center+lift-Vector2(0,15),center+lift-Vector2(0,41),Color("474a3f"),2.5,true)
		draw_line(center+lift-Vector2(0,41),center+lift+Vector2(17,-35),Color("b99a66"),6,true)
	hit_buildings.append({"id":b.id,"center":center-Vector2(0,h*0.48),"extent":Vector2(width+5,height+h*0.6+10)})

func draw_ellipse_iso(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle: float = TAU*float(i)/24.0
		points.append(center+Vector2(cos(angle)*rx,sin(angle)*ry))
	poly(points,color)

const RESIDENT_VISUAL_SCALE: float = 0.45

func draw_person(pos: Vector2, p: Dictionary) -> void:
	var chosen: bool = selected_id == p.id
	var body: Color = Color("8e765d")
	match str(p.occupation_id):
		"guard": body = Color("566e6e")
		"insectKeeper": body = Color("788960")
		"cook","server": body = Color("b08b5b")
		"porter": body = Color("638d9a")
		"official","clerk": body = Color("a49780")
	var small: float = RESIDENT_VISUAL_SCALE * (0.72 if int(p.age) < 12 else (0.86 if int(p.age) < 18 else 1.0))
	var moving: bool = walking(str(p.id))
	var swing: float = sin(float(walks[str(p.id)].pos)*TAU)*2.3*RESIDENT_VISUAL_SCALE if moving else 0.0
	if chosen:
		draw_arc(pos,9.0*small,0,TAU,24,Color("f4ce81"),1.2,true)
	draw_ellipse_iso(pos,4.0*small,2.0*small,Color(0.19,0.22,0.19,0.45))
	draw_line(pos-Vector2(1.7,-0.5)*RESIDENT_VISUAL_SCALE,pos-Vector2(swing,5.0*small),Color("393f38"),2.2*small,true)
	draw_line(pos+Vector2(1.7,0.5)*RESIDENT_VISUAL_SCALE,pos+Vector2(swing,-5.0*small),Color("393f38"),2.2*small,true)
	draw_line(pos-Vector2(0,5.0*small),pos-Vector2(0,11.0*small),body,5.4*small,true)
	draw_circle(pos-Vector2(0,14.0*small),2.7*small,Color("bca58b"))
	if chosen:
		draw_line(pos-Vector2(0,17)*small,pos-Vector2(0,24)*small,Color("f4ce81"),2,true)
	hit_people.append({"id":p.id,"pos":pos-Vector2(0,7.0*small)})

func _gui_input(event: InputEvent) -> void:
	# Pinch with two fingers to zoom; a pinch never counts as a tap or a drag.
	var pinch_factor: float = pinch.feed(event)
	if pinch_factor != 1.0:
		zoom_by(pinch_factor)
	if pinch.active() or pinch_factor != 1.0:
		dragging = false
		accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and pinch.used:
		dragging = false
		pinch.used = false
		accept_event()
		return
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_by(1.14)
			accept_event()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_by(1.0/1.14)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				dragging = true
				drag_distance = 0.0
			else:
				if dragging and drag_distance < 7.0:
					select_at(event.position)
				dragging = false
			accept_event()
	elif event is InputEventMouseMotion and dragging:
		drag_distance += event.relative.length()
		pan += event.relative
		queue_redraw()
		accept_event()

func select_at(point: Vector2) -> void:
	if draw_scale <= 0.0:
		return
	var logical: Vector2 = (point-draw_origin)/draw_scale
	var radius: float = maxf(8.0*RESIDENT_VISUAL_SCALE,8.0/draw_scale)
	var best: float = radius
	var id: String = ""
	for hit in hit_people:
		var distance: float = logical.distance_to(hit.pos)
		if distance < best:
			best = distance
			id = hit.id
	if not id.is_empty():
		selected_id = id
		selected_building = ""
		resident_selected.emit(id)
		queue_redraw()
		return
	for i in range(hit_buildings.size()-1,-1,-1):
		var hit: Dictionary = hit_buildings[i]
		var d: Vector2 = (logical-hit.center).abs()
		if d.x <= hit.extent.x and d.y <= hit.extent.y:
			selected_building = hit.id
			selected_id = ""
			building_selected.emit(hit.id)
			queue_redraw()
			return
