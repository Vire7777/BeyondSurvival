extends Control
const TouchPinch = preload("res://presentation/touch_pinch.gd")
var pinch := TouchPinch.new()
const Locale = preload("res://presentation/localization.gd")
const Perimeter = preload("res://presentation/perimeter.gd")
## Single true overhead strategic map of the authoritative local grid.
## Coordinates are cell centers, exactly the same x/y as the isometric view.
signal building_selected(id: String)
signal parcel_selected(id: String)
const DIRS: Array[Vector2i] = [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]
const PALETTE: Dictionary = {"B01": "#927963", "B23": "#927963", "B24": "#927963", "B25": "#927963", "B26": "#927963", "B27": "#927963", "B40": "#927963", "B02": "#85786a", "B03": "#85786a", "B28": "#85786a", "B04": "#8b6150", "B05": "#8b6150", "B21": "#8b6150", "B22": "#8b6150", "B45": "#85786a", "B44": "#8b6150", "B06": "#567a86", "B07": "#567a86", "B08": "#827562", "B11": "#827562", "B19": "#827562", "B20": "#827562", "B36": "#827562", "B37": "#827562", "B38": "#827562", "B41": "#827562", "B09": "#797d66", "B14": "#797d66", "B39": "#797d66", "B10": "#986c50", "B29": "#986c50", "B30": "#986c50", "B31": "#986c50", "B43": "#986c50", "B12": "#796f60", "B13": "#796f60", "B15": "#796f60", "B16": "#796f60", "B35": "#796f60", "B17": "#915b55", "B18": "#915b55", "B32": "#a38c64", "B33": "#a38c64", "B34": "#a38c64", "B42": "#a38c64"}
const SHORT_EN: Dictionary = {"B01": "Council", "B02": "Housing", "B03": "Housing +", "B04": "Gate", "B05": "Wall", "B06": "Water", "B07": "Filter", "B08": "Storage", "B09": "Insects", "B10": "Canteen", "B11": "Dryer", "B12": "Forge", "B13": "Woodshop", "B14": "Mycelium", "B15": "Workshop", "B16": "Repairs", "B17": "Clinic", "B18": "Pharmacy", "B19": "Market", "B20": "Expeditions", "B21": "Barracks", "B22": "Lookout", "B23": "Assembly", "B24": "Circle", "B25": "Memorial", "B26": "Listening", "B27": "Flame", "B28": "House", "B29": "Canteen +", "B30": "Casino", "B31": "Bar", "B32": "Art", "B33": "School", "B34": "Library", "B35": "Lab", "B36": "Trade", "B37": "Credit", "B38": "Co-op", "B39": "Roots", "B40": "Justice", "B41": "Relay", "B42": "Square", "B43": "Services", "B44": "Gallows", "B45": "Godfather"}
const SHORT_FR: Dictionary = {"B01": "Conseil", "B02": "Logis", "B03": "Logis +", "B04": "Porte", "B05": "Rempart", "B06": "Eau", "B07": "Filtre", "B08": "Réserve", "B09": "Insectes", "B10": "Cantine", "B11": "Séchoir", "B12": "Forge", "B13": "Bois", "B14": "Mycélium", "B15": "Atelier", "B16": "Réparation", "B17": "Soins", "B18": "Pharmacie", "B19": "Marché", "B20": "Expéditions", "B21": "Caserne", "B22": "Guet", "B23": "Assemblée", "B24": "Cercle", "B25": "Mémoire", "B26": "Écoute", "B27": "Flamme", "B28": "Maison", "B29": "Cantine +", "B30": "Casino", "B31": "Bar", "B32": "Art", "B33": "École", "B34": "Archives", "B35": "Labo", "B36": "Comptoir", "B37": "Crédit", "B38": "Coop.", "B39": "Racines", "B40": "Justice", "B41": "Relais", "B42": "Place", "B43": "Services", "B44": "Potence", "B45": "Parrain"}
const INK = Color("292a26")
const PAPER = Color("777267")
const ROAD = Color("b5a68e")
const WALL = Color("51483d")
const ACCENT = Color("f3cf92")
const ZOOM_MIN: float = 0.86
const ZOOM_MAX: float = 1.85
var town: Dictionary = {}
var visual_cells: Dictionary = {}
var visual_levels: Dictionary = {}
var preview_buildings: Array = []
var demolished: Dictionary = {}
var symbol_textures: Dictionary = {}
var evolution_art
var definitions: Dictionary = {}
var defenses: Dictionary = {}
var language: String = "en"
var selected_building: String = ""
var selected_parcel: String = ""
var zoom_factor: float = 1.0
var pan: Vector2 = Vector2.ZERO
var map_origin: Vector2 = Vector2.ZERO
var unit: float = 1.0
var dragging: bool = false
var drag_distance: float = 0.0
var ground_texture: Texture2D
var gate_open: bool = false
var legend_rect: Rect2 = Rect2()

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ground_texture = load("res://art/environment/ash_ground.jpg") as Texture2D
	for i in range(1,46):
		var id: String = "B%02d" % i
		symbol_textures[id] = load("res://art/cartography/symbols/"+("b%02d.svg" % i)) as Texture2D
	resized.connect(queue_redraw)

func tr2(en: String,fr: String) -> String:
	return Locale.text(language,en,fr)

func set_town(value: Dictionary, building_definitions: Dictionary, defense_entries: Dictionary, reset: bool = false) -> void:
	town = value
	visual_cells = Perimeter.cells(town)
	definitions = building_definitions
	defenses = defense_entries
	if reset:
		fit_map()
		selected_building = ""
		selected_parcel = ""
	queue_redraw()

func set_selection(id: String) -> void:
	selected_building = id
	selected_parcel = ""
	queue_redraw()

func fit_map() -> void:
	zoom_factor = 1.0
	pan = Vector2.ZERO
	queue_redraw()

func zoom_by(factor: float) -> void:
	zoom_factor = clampf(zoom_factor*factor,ZOOM_MIN,ZOOM_MAX)
	queue_redraw()

func cell_at(x: int,y: int) -> String:
	var n: int = int(town.get("size",0))
	if x < 0 or y < 0 or x >= n or y >= n:
		return "outside"
	var kind: String = str(town.tiles[y][x])
	return "ground" if kind == "outside" and visual_cells.has(Vector2i(x,y)) else kind

func all_buildings() -> Array:
	var result: Array = []
	for b in town.get("buildings",[]):
		if not demolished.has(str(b.id)) and not b.get("perimeter_tower",false):
			result.append(b)
	result.append_array(preview_buildings)
	return result

func parcel_free(parcel: Dictionary) -> bool:
	return (str(parcel.building_id).is_empty() or demolished.has(str(parcel.building_id))) and not preview_on_parcel(str(parcel.id))

func preview_on_parcel(id: String) -> bool:
	for b in preview_buildings:
		if str(b.parcel_id) == id:
			return true
	return false

func visual_level(id: String) -> int:
	for b in town.get("buildings",[]):
		if b.id == id:
			return clampi(int(b.level),1,3)
	return clampi(int(visual_levels.get(id,1)),1,3)

func type_for(b: Dictionary) -> String:
	return evolution_art.type_for_building(b) if evolution_art != null else str(b.definition_id)

func short_label(b: Dictionary) -> String:
	var id: String = type_for(b)
	return Locale.text(language,str(SHORT_EN.get(id,id)),str(SHORT_FR.get(id,id)))

func point_at(value: Array) -> Vector2:
	return Vector2(float(value[0]),float(value[1]))

func from_iso(p: Vector2) -> Vector2:
	return Vector2(p.x/64.0+p.y/32.0,-p.x/64.0+p.y/32.0)

func to_screen(p: Vector2) -> Vector2:
	return map_origin+p*unit

func from_screen(p: Vector2) -> Vector2:
	return (p-map_origin)/maxf(unit,0.001)

func center_on(p: Vector2) -> void:
	pan += size*0.5-to_screen(p)
	queue_redraw()

func update_transform() -> void:
	var n: int = int(town["size"])
	var base: float = minf(maxf(6.0,(size.x-310.0)/float(n)),maxf(6.0,(size.y-174.0)/float(n)))
	if size.x < 900.0:
		base = minf(maxf(6.0,(size.x-38.0)/float(n)),maxf(6.0,(size.y-174.0)/float(n)))
	unit = base*zoom_factor
	var center: Vector2 = size*0.5+Vector2(30 if size.x >= 1000.0 else 0,-7)
	var limit: float = float(n)*unit*0.67
	pan.x = clampf(pan.x,-limit,limit)
	pan.y = clampf(pan.y,-limit,limit)
	map_origin = center-Vector2.ONE*float(n-1)*unit*0.5+pan

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("211a16"))
	if town.is_empty() or size.x < 80.0 or size.y < 80.0:
		return
	update_transform()
	if ground_texture != null:
		draw_texture_rect(ground_texture,Rect2(Vector2.ZERO,size),false,Color(0.46,0.43,0.39,1.0))
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.12,0.13,0.12,0.42))
	var n: int = int(town["size"])
	# Only the true cell data determine the plan. No decorative grids on the map.
	draw_set_transform(map_origin,0,Vector2.ONE*unit)
	for y in range(n):
		var start: int = -1
		for x in range(n+1):
			if cell_at(x,y) != "outside":
				if start == -1:
					start = x
			elif start >= 0:
				draw_rect(Rect2(Vector2(float(start)-0.5,float(y)-0.5),Vector2(float(x-start),1.01)),PAPER)
				start = -1
	# Sparse cartographic marks, not tile borders. Outside: charcoal tree marks.
	for y in range(-2,n+2):
		for x in range(-2,n+2):
			var kind: String = cell_at(x,y)
			var roll: int = posmod(x*31+y*73,19)
			var p := Vector2(float(x),float(y))+Vector2(float(posmod(x*7+y*3,9)-4),float(posmod(x*5+y*11,9)-4))*0.075
			if kind == "outside" and roll < 10:
				draw_line(p+Vector2(-0.15,0.15),p+Vector2(0,-0.23),Color("636259"),0.045,true)
				draw_line(p+Vector2(0,-0.23),p+Vector2(0.15,0.15),Color("636259"),0.045,true)
			elif kind == "ground" and roll < 5:
				draw_line(p,p+Vector2(0.14,0.05),Color(0.24,0.23,0.20,0.25),0.035,true)
	# Roads follow the actual navigation graph; round joins give a drawn, continuous network.
	for y in range(n):
		for x in range(n):
			if cell_at(x,y) not in ["road","gate"]:
				continue
			var p := Vector2(x,y)
			draw_circle(p,0.39,Color("5d5549"))
			for d in [Vector2i(1,0),Vector2i(0,1)]:
				if cell_at(x+d.x,y+d.y) in ["road","gate"]:
					draw_line(p,p+Vector2(d),Color("5d5549"),0.78,true)
	for y in range(n):
		for x in range(n):
			if cell_at(x,y) not in ["road","gate"]:
				continue
			var p := Vector2(x,y)
			draw_circle(p,0.32,ROAD)
			for d in [Vector2i(1,0),Vector2i(0,1)]:
				if cell_at(x+d.x,y+d.y) in ["road","gate"]:
					draw_line(p,p+Vector2(d),ROAD,0.64,true)
	var gate: Vector2 = point_at(town.gate)
	for d in DIRS:
		if cell_at(int(gate.x)+d.x,int(gate.y)+d.y) == "outside":
			draw_line(gate,gate+Vector2(d)*2.1,ROAD,0.64,true)
	# Free building plots are the real parcels; no new build command yet.
	for parcel in town.parcels:
		if not parcel_free(parcel):
			continue
		var rect := Rect2(point_at(parcel.pos)-Vector2(0.37,0.37),Vector2(1.74,1.74))
		draw_rect(rect,Color(0.30,0.28,0.24,0.24))
		draw_dashed_rect(rect,ACCENT if selected_parcel == str(parcel.id) else Color("c4b798"))
		var c: Vector2 = rect.get_center()
		draw_line(c-Vector2(0.15,0),c+Vector2(0.15,0),Color("bfb19a"),0.06,true)
		draw_line(c-Vector2(0,0.15),c+Vector2(0,0.15),Color("bfb19a"),0.06,true)
	for building in all_buildings():
		draw_roof(building)
	# The wall is the true outside boundary, with the actual gate left open.
	for y in range(n):
		for x in range(n):
			if cell_at(x,y) == "outside":
				continue
			for d in DIRS:
				if cell_at(x+d.x,y+d.y) != "outside":
					continue
				var mid: Vector2 = Vector2(x,y)+Vector2(d)*0.5
				var half := Vector2(float(-d.y),float(d.x))*0.5
				if Vector2(x,y) == gate:
					draw_rect(Rect2(mid-half-Vector2.ONE*0.13,Vector2.ONE*0.26),ACCENT)
					draw_rect(Rect2(mid+half-Vector2.ONE*0.13,Vector2.ONE*0.26),ACCENT)
					continue
				draw_line(mid-half,mid+half,INK,0.31,true)
				draw_line(mid-half,mid+half,Color("bba687"),0.17,true)
				draw_line(mid-half,mid+half,WALL,0.065,true)
	# Defense IDs come from the same cache as the artistic scene.
	for id in defenses:
		var entry: Dictionary = defenses[id]
		var p: Vector2 = from_iso(entry.pos)
		if entry.type == "tower":
			var rect := Rect2(p-Vector2.ONE*0.39,Vector2.ONE*0.78)
			draw_rect(rect,Color("312c26"))
			draw_rect(rect.grow(-0.09),Color("9a8364"))
			draw_rect(rect.grow(-0.09),ACCENT if selected_building == str(id) else INK,false,0.065)
			draw_line(rect.position+Vector2(0.13,0.13),rect.end-Vector2(0.13,0.13),INK,0.055,true)
			draw_line(Vector2(rect.end.x-0.13,rect.position.y+0.13),Vector2(rect.position.x+0.13,rect.end.y-0.13),INK,0.055,true)
		elif selected_building == str(id):
			for edge in entry.edges:
				var e: Array = edge_points(edge)
				draw_line(e[0],e[1],ACCENT,0.13,true)
	draw_set_transform(Vector2.ZERO)
	# Labels remain screen-sized. This is a true vertical map, not rotated sprites.
	var font: Font = ThemeDB.fallback_font
	draw_building_symbols(font)
	var gate_label: String = tr2("OPEN","OUVERTE") if gate_open else tr2("GATE","PORTE")
	var gp: Vector2 = to_screen(gate)
	draw_string(font,gp+Vector2(-27,unit*0.85),gate_label,HORIZONTAL_ALIGNMENT_CENTER,54,12,ACCENT)
	draw_legend(font)

func edge_points(edge: Array) -> Array:
	var p := Vector2(float(edge[2]),float(edge[1])*0.5) if int(edge[0]) == 0 else Vector2(float(edge[1])*0.5,float(edge[2]))
	var v := Vector2(0.5,0) if int(edge[0]) == 0 else Vector2(0,0.5)
	return [p-v,p+v]

func draw_dashed_rect(rect: Rect2,col: Color) -> void:
	var a: Array[Vector2] = [rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
	for side in range(4):
		for k in range(5):
			var start: Vector2 = a[side].lerp(a[(side+1)%4],float(k)/5.0)
			var end: Vector2 = a[side].lerp(a[(side+1)%4],(float(k)+0.62)/5.0)
			draw_line(start,end,col,0.065,true)

func draw_roof(b: Dictionary) -> void:
	var id: String = type_for(b)
	var col := Color(str(PALETTE.get(id,"#9d9688")))
	var rect := Rect2(point_at(b.pos)-Vector2(0.39,0.39),Vector2(1.78,1.78))
	var selected: bool = str(b.id) == selected_building
	draw_rect(Rect2(rect.position+Vector2(0.07,0.10),rect.size),Color(0.09,0.08,0.07,0.45))
	draw_rect(rect,Color("292722"))
	draw_rect(rect.grow(-0.09),col.darkened(0.43))
	draw_rect(rect.grow(-0.09),col.lightened(0.13),false,0.045)
	draw_line(rect.position+Vector2(0.12,0.12),Vector2(rect.end.x-0.12,rect.position.y+0.12),col.lightened(0.24),0.045,true)
	draw_rect(rect,ACCENT if selected else INK,false,0.095 if selected else 0.07)

func draw_legend(font: Font) -> void:
	legend_rect = Rect2()
	draw_string(font,Vector2(22,108),tr2("BASTION PLAN","PLAN DU BASTION"),HORIZONTAL_ALIGNMENT_LEFT,-1,22,ACCENT)
	draw_string(font,Vector2(22,128),tr2("Strategic view · true overhead","Vue stratégique · vue verticale"),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("d2c7b5"))
	if size.x >= 1000.0:
		var ids: Array[String] = []
		for b in all_buildings():
			var type_id: String = type_for(b)
			if not ids.has(type_id):
				ids.append(type_id)
		for type_id in ["B04","B22","B05"]:
			if not ids.has(type_id):
				ids.append(type_id)
		ids.sort()
		var row_height: float = clampf((size.y-260.0)/float(ids.size()+1),21.0,33.0)
		var box := Rect2(16,151,248.0,row_height*float(ids.size()+1)+16.0)
		legend_rect = box
		draw_rect(box,Color("181411ee"))
		draw_rect(box,Color("85694d"),false,1.0)
		var y: float = box.position.y+8.0+row_height*0.5
		for type_id in ids:
			var diam: float = minf(26.0,row_height-3.0)
			symbol_badge(type_id,Vector2(35,y),diam)
			var name: String = evolution_art.name_for(type_id,1,language) if evolution_art != null else type_id
			if type_id == "B28":
				name = tr2("House","Maison")
			var fs: int = 13
			if font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x > 198.0:
				name = Locale.text(language,str(SHORT_EN.get(type_id,type_id)),str(SHORT_FR.get(type_id,type_id)))
			draw_string(font,Vector2(54,y+4.0),name,HORIZONTAL_ALIGNMENT_LEFT,198,fs,Color("eee3d1"))
			y += row_height
		draw_rect(Rect2(27,y-7,15,15),Color("b8aa91"),false,1.0)
		draw_string(font,Vector2(54,y+5),tr2("Vacant parcel","Emplacement libre"),HORIZONTAL_ALIGNMENT_LEFT,198,13,Color("eee3d1"))
	var npos := Vector2(size.x-54.0,100.0)
	draw_string(font,npos+Vector2(-10,0),"N",HORIZONTAL_ALIGNMENT_CENTER,20,16,ACCENT)
	draw_colored_polygon(PackedVector2Array([npos+Vector2(0,7),npos+Vector2(-7,29),npos+Vector2(0,24),npos+Vector2(7,29)]),ACCENT)
	if not selected_parcel.is_empty():
		draw_string(font,Vector2(24,size.y-84),tr2("Vacant plot · construction not yet available","Emplacement libre · construction à venir"),HORIZONTAL_ALIGNMENT_LEFT,-1,14,ACCENT)

func symbol_badge(id: String,c: Vector2,diam: float) -> void:
	var icon: Texture2D = symbol_textures.get(id)
	if icon == null:
		return
	# Full-size symbols, not tiny stamps. Dark plates provide consistent contrast.
	var rect := Rect2(c-Vector2.ONE*diam*0.5,Vector2.ONE*diam)
	draw_rect(rect,Color("2a2723"))
	draw_rect(rect,Color("a58f6e"),false,1.0)
	draw_texture_rect(icon,rect.grow(-diam*0.09),false)

func draw_building_symbols(font: Font) -> void:
	for b in all_buildings():
		var c: Vector2 = to_screen(point_at(b.pos)+Vector2(0.5,0.5))
		var id: String = type_for(b)
		var diam: float = clampf(unit*1.12,16.0,58.0)
		var icon: Texture2D = symbol_textures.get(id)
		if icon != null:
			var rect := Rect2(c+Vector2(-diam*0.5,-unit*0.20-diam*0.5),Vector2.ONE*diam)
			draw_texture_rect(icon,rect,false)
		var label_text: String = short_label(b)
		var fs: int = clampi(int(unit*0.42),9,15)
		var available_width: float = unit*1.60
		while fs > 8 and font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x > available_width:
			fs -= 1
		if font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x > available_width:
			label_text = label_text.left(5)+"…"
		var tw: float = font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		if unit >= 15.0:
			draw_string(font,c+Vector2(-tw*0.5,unit*0.67),label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("f1e4cd"))
		var level: int = visual_level(str(b.id))
		if level > 1:
			var mark: String = str(level)
			var lp: Vector2 = c+Vector2(unit*0.63,-unit*0.66)
			draw_circle(lp,6.0,Color("b99a61"))
			draw_string(font,lp+Vector2(-3,4),mark,HORIZONTAL_ALIGNMENT_LEFT,-1,11,INK)
	for id in defenses:
		var entry: Dictionary = defenses[id]
		if entry.type not in ["gate","tower"]:
			continue
		var c: Vector2 = to_screen(from_iso(entry.pos))
		var diam: float = clampf(unit*0.95,15.0,36.0)
		symbol_badge("B04" if entry.type == "gate" else "B22",c,diam)
		if str(id) == selected_building:
			draw_rect(Rect2(c-Vector2.ONE*(diam*0.5+2.0),Vector2.ONE*(diam+4.0)),ACCENT,false,2.0)

func select_at(p: Vector2) -> void:
	if town.is_empty() or legend_rect.has_point(p):
		return
	var logical: Vector2 = from_screen(p)
	# Large defense symbols are selectable across their entire visible plate.
	for id in defenses:
		var entry: Dictionary = defenses[id]
		if entry.type in ["tower","gate"]:
			var center: Vector2 = to_screen(from_iso(entry.pos))
			var diam: float = clampf(unit*0.95,15.0,36.0)
			if Rect2(center-Vector2.ONE*diam*0.5,Vector2.ONE*diam).has_point(p):
				building_selected.emit(str(id))
				return
	for b in all_buildings():
		if Rect2(point_at(b.pos)-Vector2.ONE*0.5,Vector2(2,2)).has_point(logical):
			building_selected.emit(str(b.id))
			return
	for id in defenses:
		var entry: Dictionary = defenses[id]
		if entry.type != "wall":
			continue
		for edge in entry.edges:
			var e: Array = edge_points(edge)
			if logical.distance_to(Geometry2D.get_closest_point_to_segment(logical,e[0],e[1])) <= 0.20:
				building_selected.emit(str(id))
				return
	for parcel in town.parcels:
		if parcel_free(parcel) and Rect2(point_at(parcel.pos)-Vector2.ONE*0.5,Vector2(2,2)).has_point(logical):
			selected_parcel = str(parcel.id)
			selected_building = ""
			parcel_selected.emit(selected_parcel)
			queue_redraw()
			return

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
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_by(1.14 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.14)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				grab_focus()
				dragging = true
				drag_distance = 0.0
			else:
				if dragging and drag_distance < 7.0:
					select_at(event.position)
				dragging = false
			accept_event()
	elif event is InputEventMouseMotion and dragging:
		pan += event.relative
		drag_distance += event.relative.length()
		queue_redraw()
		accept_event()
