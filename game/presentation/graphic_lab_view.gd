extends "res://presentation/town_view.gd"
## Graphic Lab 0.0.4: only presentation, the same real residents and stock model.
## Ground is continuous; logic and parcel boundaries are hidden in the art view.
const Perimeter = preload("res://presentation/perimeter.gd")
const AshEnvironment = preload("res://presentation/ash_environment.gd")
const TruckRoute = preload("res://presentation/bastion_truck_route.gd")
const BastionScenery = preload("res://presentation/bastion_scenery.gd")
const Footprints = preload("res://presentation/ash_footprints.gd")
const ResidentOutfits = preload("res://presentation/resident_outfits.gd")
const Events = preload("res://simulation/events.gd")
const NightLights = preload("res://presentation/night_lights.gd")
const STREET_LAMP: Texture2D = preload("res://art/environment/street_lamp.png")
const LAMP_REGION := Rect2(420,52,396,1180)
const LAMP_SCALE := 0.027
const LAMP_ORIGIN := Vector2(109,1113)*LAMP_SCALE
const LAMP_FLAME := Vector2(5,-21)
# Each anchor marks the centre of the ground footprint within the sprite crop.
const SCENERY_ART := {
	"salvage": {"texture":preload("res://art/environment/scenery/salvage.png"),"source":Vector2(1536,1024),
		"region":Rect2(242,208,1070,668),"anchor":Vector2(0.52,0.73),"width":23.0,"shadow":Vector2(24,11)},
	"generator": {"texture":preload("res://art/environment/scenery/generator.png"),"source":Vector2(1536,1024),
		"region":Rect2(312,123,878,792),"anchor":Vector2(0.51,0.75),"width":18.0,"shadow":Vector2(18,9)},
	"wreck": {"texture":preload("res://art/environment/scenery/wreck.png"),"source":Vector2(1774,887),
		"region":Rect2(312,22,1138,850),"anchor":Vector2(0.51,0.82),"width":37.0,"shadow":Vector2(36,15)},
	"shelter": {"texture":preload("res://art/environment/scenery/shelter.png"),"source":Vector2(1536,1024),
		"region":Rect2(212,148,1105,768),"anchor":Vector2(0.51,0.77),"width":33.0,"shadow":Vector2(34,17)},
}
const LAB_ZOOM: float = 0.96
const INNER_ZOOM_MIN: float = 0.96
const INNER_ZOOM_MAX: float = 5.7
const ART: String = "res://art/environment/"
const CHARACTER_ART: String = "res://art/characters/"
const FALLBACK_BUILDINGS: String = "res://art/buildings/fallback/"
const FALLBACK_DEFENSES: String = "res://art/defenses/fallback/"
const SITE_TEXTURES: Array[Texture2D] = [
	preload("res://art/buildings/site_1.png"),
	preload("res://art/buildings/site_2.png"),
	preload("res://art/buildings/site_3.png")
]
const UPGRADE_SCAFFOLD: Texture2D = preload("res://art/buildings/site_upgrade.png")
const SITE_DISPLAY_WIDTH := 116.0
const SITE_GROUND_WIDTH := 275.0
const SITE_ANCHOR_X := 249.5
const SITE_ANCHOR_FROM_BOTTOM := 9.0 + SITE_GROUND_WIDTH * 0.25
const BUILDING_WIDTHS: Dictionary = {"B01":155.0,"B02":145.0,"B03":138.0,"B04":151.0,"B06":132.0,"B08":146.0,"B09":149.0,"B10":149.0}
const ART_IDS: Array = ["B01","B02","B03","B04","B06","B08","B09","B10"]
const EDGE_DIRS: Array = [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]
var lab_enabled: bool = true
var ash_enabled: bool = true
var ash_storm := false
var labels_enabled: bool = false
var building_art: Dictionary = {}
var building_masks: Dictionary = {}
var site_masks: Array[Image] = []
var upgrade_mask: Image
var wall_art: Array = []
var scenery := BastionScenery.new()
var person_art: Array = []
var resident_outfits := ResidentOutfits.new()
var terrain_art: Texture2D
var ash_surface: Sprite2D
var truck_route: TruckRoute
var footprints: MultiMeshInstance2D
var shadow_art: Texture2D
var gate_post_art: Texture2D
var art_ready: bool = false
var geometry_key: int = 0
var geometry_valid: bool = false
var road_edges: Array = []
var road_points: Array = []
var static_items: Array = []
var tower_items: Array = []
var tower_definitions: Dictionary = {}
var hit_stack: Array = []
var ash_clock: float = 0.0
var ash_elapsed: float = 0.0
# Distance the falling ash has travelled (screen pixels), integrated so a change of
# wind never makes the flakes jump.
var ash_flow := Vector2.ZERO
var ash_weather: Dictionary = {"density":1.0,"wind":0.15}
# Game speed (0 paused, 1, 4 or 16): the ash falls and blows at the pace of the game.
var time_scale: float = 1.0
var last_paint_ms: float = 0.0
var drawn_residents: int = 0
var ash_world = AshEnvironment.new()
var drawn_environment: int = 0
var evolution_art
var visual_levels: Dictionary = {}
var preview_buildings: Array = []
var demolished: Dictionary = {}
var faded_buildings: Dictionary = {}
var selected_bounds: Rect2 = Rect2()
var gate_open: bool = false
var fog_enabled: bool = true
# Night, lamps, event markers and residents' status icons (decision 2026-12-15).
var night := NightLights.new()
var lamp_glow := GradientTexture2D.new()
var clock_base: int = 12
var clock_hour: float = 12.0
var clock_day: int = 0
var event_marks: Dictionary = {} # building id -> "event" | "closed"
var status_icons_enabled: bool = true
var icon_requests: Array = []


func _ready() -> void:
	super._ready()
	var glow := Gradient.new()
	glow.offsets = PackedFloat32Array([0.0,0.26,0.60,1.0])
	glow.colors = PackedColorArray([Color(1,1,1,1),Color(1,1,1,0.7),Color(1,1,1,0.19),Color(1,1,1,0)])
	lamp_glow.gradient = glow
	lamp_glow.fill = GradientTexture2D.FILL_RADIAL
	lamp_glow.fill_from = Vector2(0.5,0.5)
	lamp_glow.fill_to = Vector2(1.0,0.5)
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	terrain_art = load(ART+"ash_ground.jpg") as Texture2D
	ash_surface = Sprite2D.new()
	ash_surface.centered = false
	ash_surface.show_behind_parent = true
	var ground_material := ShaderMaterial.new()
	ground_material.shader = preload("res://presentation/b20_ground.gdshader")
	ground_material.set_shader_parameter("ash",TruckRoute.ASH)
	ash_surface.material = ground_material
	ash_surface.hide()
	add_child(ash_surface)
	truck_route = TruckRoute.new()
	truck_route.hide()
	add_child(truck_route)
	footprints = Footprints.new()
	footprints.hide()
	add_child(footprints)
	shadow_art = load(ART+"shadow.png") as Texture2D
	for texture in SITE_TEXTURES:
		site_masks.append(ash_world.readable_image(texture))
	upgrade_mask = ash_world.readable_image(UPGRADE_SCAFFOLD)
	gate_post_art = load(FALLBACK_DEFENSES+"gate_post.png") as Texture2D
	for id in ART_IDS:
		var tex: Texture2D = load(FALLBACK_BUILDINGS+str(id).to_lower()+".png") as Texture2D
		if tex == null:
			continue
		building_art[id] = tex
		var mask: Image = tex.get_image()
		if mask != null and mask.is_compressed():
			if mask.decompress() != OK:
				mask = null
		if mask != null and not mask.is_empty():
			building_masks[id] = mask
	for side in ["a","b"]:
		var variants: Array = []
		for i in range(4):
			variants.append(load(FALLBACK_DEFENSES+"wall_%s%d.png" % [side,i]) as Texture2D)
		wall_art.append(variants)
	for i in range(6):
		var orientations: Array = []
		for side in range(4):
			var frames: Array = []
			for frame in range(5):
				frames.append(load(CHARACTER_ART+"person_%d_%d_%d.png" % [i,side,frame]) as Texture2D)
			orientations.append(frames)
		person_art.append(orientations)
	art_ready = terrain_art != null and shadow_art != null and gate_post_art != null and building_art.size() == ART_IDS.size()
	if art_ready and not ash_world.load_assets():
		push_warning("Ash perimeter assets incomplete; using previous Graphic Lab art.")
	if not art_ready:
		lab_enabled = false
		push_warning("Graphic Lab assets incomplete; using classic view.")

func set_data(state: Dictionary, building_definitions: Dictionary, movement: Dictionary, reset: bool = false) -> void:
	# Occupancy is mutable; the landscape depends only on immutable topology.
	var terrain: Array = []
	for row in state.map.tiles:
		var cells: Array = []
		for cell in row:
			cells.append("ground" if cell == "building" else cell)
		terrain.append(cells)
	var plots: Array = []
	for parcel in state.map.parcels:
		plots.append([parcel.id,parcel.pos])
	var key: int = hash([state.seed,state.map.size,state.map.gate,terrain,plots])
	var changed: bool = reset or not geometry_valid or key != geometry_key
	super.set_data(state,building_definitions,movement,reset)
	resident_outfits.set_buildings(world.get("buildings", []))
	ash_storm = Events.ash_storm_active(state)
	clock_base = int(state.get("tick",12))%24
	clock_day = int(state.get("tick",0))/24
	clock_hour = float(clock_base)
	event_marks = marks_for(state)
	if reset:
		footprints.clear_all()
		# A loaded game does not replay arrivals already made.
		arrivals_seen.clear()
		arrival_walkers.clear()
		camped.clear()
		for p in state.residents:
			if bool(p.get("newcomer",false)): arrivals_seen[str(p.id)] = true
		begin_walking_hour(state,movement)
	if changed:
		geometry_key = key
		geometry_valid = true
		cache_geometry()
	else:
		refresh_building_items()
	night.prepare_evening(clock_day,world.buildings,people,clock_base >= NightLights.DUSK_START)
	if ash_world.available:
		var yard_art: Dictionary = evolution_art.entries.get("B20",{}) if evolution_art != null else {}
		truck_route.sync(state,geometry_key,yard_art,reset)
	if scenery.sync(state,geometry_key,truck_route,changed):
		refresh_scenery_items()
	if changed:
		tower_definitions = ash_world.defenses.duplicate(true)
		tower_items = static_items.filter(func(item): return str(item.get("defense_id", "")).begins_with("tower_"))
	if world.get("towers_registered",false):
		var active: Dictionary = {}
		for b in world.buildings:
			if b.get("perimeter_tower",false):
				active[b.id] = b
				if tower_definitions.has(b.id):
					ash_world.defenses[b.id] = tower_definitions[b.id]
				visual_levels[b.id] = int(b.level)
		for id in ash_world.defenses.keys():
			if ash_world.defenses[id].type == "tower" and not active.has(id):
				ash_world.defenses.erase(id)
		static_items = static_items.filter(func(item): return not str(item.get("defense_id", "")).begins_with("tower_"))
		for item in tower_items:
			var tower: Dictionary = active.get(item.get("defense_id", ""),{})
			if tower.has("site"):
				static_items.append({"kind":"building_art","pos":item.pos,"depth":item.depth,"data":tower})
			elif not tower.is_empty():
				static_items.append(item)
		order_static()
		ash_world.tower_count = active.size()
	if reset:
		fit_map()

func begin_walking_hour(state: Dictionary, movement: Dictionary) -> void:
	add_arrivals(state)
	add_walks(state,movement)
	add_camp_walks(state)

# --- Families without a home sleep in their tent (2026-12-15) ------------------------------
# The simulation gives no bed to a resident without a home: at bedtime he stays where
# he is. On screen he walks back to his family's tent, sleeps inside, and walks out of
# it in the morning. Presentation only: the tents exist only in the scenery.
var camped: Dictionary = {} # resident id -> tent cell (Vector2i)

func add_camp_walks(state: Dictionary) -> void:
	for p in state.get("residents",[]):
		var id := str(p.id)
		if not p.alive or p.get("presence","resident") != "resident":
			camped.erase(id)
			continue
		var tent = null
		if str(p.home_id) == "":
			tent = scenery.household_tents.get(str(p.household_id))
		var asleep: bool = tent != null and str(p.get("activity","")) == "rest" and str(p.get("inside_id","")) == ""
		if asleep:
			if camped.get(id) == tent:
				continue
			var from: Vector2 = Vector2(camped[id]) if camped.has(id) else (walks[id].route.back() as Vector2 if walking(id) else Vector2(float(p.pos[0]),float(p.pos[1])))
			var points := camp_route(from,tent)
			if walking(id):
				points.pop_front()
				walks[id].route.append_array(points)
			elif points.size() >= 2:
				walks[id] = {"route":points,"pos":0.0}
			camped[id] = tent
		elif camped.has(id):
			# Awake (or housed at last): leave the tent before the trips of this hour.
			var tent_cell: Vector2i = camped[id]
			camped.erase(id)
			var start: Vector2 = (walks[id].route[0] as Vector2) if walking(id) else Vector2(float(p.pos[0]),float(p.pos[1]))
			var back := camp_route(start,tent_cell)
			back.reverse()
			if walking(id):
				back.pop_back()
				back.append_array(walks[id].route)
				walks[id] = {"route":back,"pos":0.0,"dist":float(walks[id].get("dist",0.0))}
			elif back.size() >= 2:
				walks[id] = {"route":back,"pos":0.0}

# From a point to the tent along the streets, then onto the tent's ground.
func camp_route(from: Vector2, tent: Vector2i) -> Array:
	var streets = night.streets
	var a := nearest_road(Vector2i(roundi(from.x),roundi(from.y)))
	var b := nearest_road(tent)
	var points: Array = [from]
	if a != Vector2i(-1,-1) and b != Vector2i(-1,-1):
		if not Vector2(a).is_equal_approx(from):
			points.append(Vector2(a))
		for cell in streets.path(a,b):
			points.append(Vector2(float(cell[0]),float(cell[1])))
	points.append(Vector2(tent))
	return points

func nearest_road(cell: Vector2i) -> Vector2i:
	var roads: Dictionary = night.streets.roads
	if roads.has(cell):
		return cell
	var best := Vector2i(-1,-1)
	var best_d := 1 << 30
	for radius in range(1,6):
		for dy in range(-radius,radius+1):
			for dx in range(-radius,radius+1):
				var c := cell+Vector2i(dx,dy)
				var d: int = dx*dx+dy*dy
				if roads.has(c) and d < best_d:
					best = c
					best_d = d
		if best != Vector2i(-1,-1):
			return best
	return best

func resident_visible(p: Dictionary) -> bool:
	if camped.has(str(p.id)) and not walking(str(p.id)):
		return false
	return super.resident_visible(p)

# --- Newcomers come up the outer path (2026-12-15) ------------------------------------------
# A newcomer is placed by the simulation at the gate. On screen he first walks the last
# stretch of the outer path (the one the expedition trucks take), the gate opens as he
# passes, then he goes on with his first trips inside. A family walks in single file.
var arrivals_seen: Dictionary = {}
var arrival_walkers: Dictionary = {}
var arrival_gate := Vector2.ZERO
const ARRIVAL_LENGTH := 12.0 # cells of outer path walked before the gate

func add_arrivals(state: Dictionary) -> void:
	var tick: int = int(state.get("tick",0))
	var gate_cell: Array = state.map.gate
	arrival_gate = Vector2(float(gate_cell[0]),float(gate_cell[1]))
	var normal: Vector2i = truck_route.exit_normal(state.map,Vector2i(arrival_gate))
	var index := 0
	for p in state.residents:
		if not bool(p.get("newcomer",false)) or arrivals_seen.has(str(p.id)): continue
		arrivals_seen[str(p.id)] = true
		if normal == Vector2i.ZERO or not p.alive or str(p.get("presence","resident")) != "resident": continue
		if int(p.get("arrived_tick",-100)) < tick-3: continue
		walks[str(p.id)] = {"route":approach_route(Vector2(normal),index),"pos":0.0}
		arrival_walkers[str(p.id)] = true
		index += 1

# The outer path, cell by cell, from far out to the gate; the n-th walker starts a little
# further out and a little to the side, so that a family does not walk as one body.
func approach_route(normal: Vector2, index: int) -> Array:
	var side := Vector2(-normal.y,normal.x)
	var lane: float = (float(index%3)-1.0)*0.18
	var bends: Array = [arrival_gate+normal*(ARRIVAL_LENGTH+index*0.9)-side*0.20,arrival_gate+normal*9.0-side*0.34,arrival_gate+normal*5.0+side*0.31,arrival_gate+normal*2.0,arrival_gate]
	var out: Array = []
	for i in range(bends.size()-1):
		var a: Vector2 = bends[i]+side*lane*(1.0 if i < bends.size()-2 else 0.0)
		var b: Vector2 = bends[i+1]+side*lane*(1.0 if i+1 < bends.size()-2 else 0.0)
		var steps: int = maxi(1,ceili(a.distance_to(b)))
		for k in range(steps): out.append(a.lerp(b,float(k)/steps))
	out.append(arrival_gate)
	return out

# The gate stands open while a newcomer walks through it.
func arrivals_at_gate() -> bool:
	for id in arrival_walkers.keys():
		if not walking(id):
			arrival_walkers.erase(id)
			continue
		if walk_point(walks[id]).distance_to(arrival_gate) < 1.6: return true
	return false

# Footprints follow the figure as it actually walks on screen.
func walked(id: String, route: Array, from: float, to: float) -> void:
	if not ash_world.available:
		return
	for p in people:
		if str(p.id) == id:
			footprints.trace(p,route,from,to)
			return

func advance_clock(hours: float, phase: float, storm: bool) -> void:
	walk(hours)
	var previous := clock_hour
	clock_hour = float(clock_base)+clampf(phase,0.0,1.0)
	if clock_hour != previous and (clock_hour >= NightLights.DUSK_START or previous <= NightLights.OFF_LATEST):
		queue_redraw()
	if hours <= 0.0 or not ash_world.available:
		return
	footprints.advance(hours,phase,storm)
	if truck_route.advance(hours):
		queue_redraw()

func zoom_by(factor: float) -> void:
	# Used by mouse wheel and HUD buttons. Wider minimum to expose more forest, the outer path and the gate area.
	zoom_factor = clampf(zoom_factor*factor,INNER_ZOOM_MIN,INNER_ZOOM_MAX)
	queue_redraw()

func fit_map() -> void:
	zoom_factor = INNER_ZOOM_MIN
	pan = Vector2.ZERO
	queue_redraw()

func set_lab_enabled(value: bool) -> void:
	lab_enabled = value and art_ready
	zoom_factor = clampf(zoom_factor,INNER_ZOOM_MIN,INNER_ZOOM_MAX)
	queue_redraw()

func set_ash_enabled(value: bool) -> void:
	ash_enabled = value
	queue_redraw()

func set_labels_enabled(value: bool) -> void:
	labels_enabled = value
	queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree() or world.is_empty():
		return
	if has_focus():
		var direction := Vector2.ZERO
		if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_Q):
			direction.x += 1.0
		if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
			direction.x -= 1.0
		if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z):
			direction.y += 1.0
		if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
			direction.y -= 1.0
		if direction != Vector2.ZERO:
			pan += direction.normalized()*320.0*delta
			queue_redraw()
	if lab_enabled and ash_enabled:
		ash_clock = fmod(ash_clock+delta*time_scale*(4.0 if ash_storm else 1.0),120.0)
		ash_weather = NightLights.ash_weather(clock_day,clock_hour,geometry_key,ash_storm)
		var wind: float = float(ash_weather.wind)
		ash_flow += Vector2(wind*34.0+3.0,8.0+absf(wind)*2.5)*delta*time_scale*(2.6 if ash_storm else 1.0)
		ash_flow = Vector2(fposmod(ash_flow.x,100000.0),fposmod(ash_flow.y,100000.0))
		ash_elapsed += delta
		# Faster game, smoother redraws so the flakes do not jump.
		if ash_elapsed >= (0.09 if time_scale <= 1.0 else 0.033):
			ash_elapsed = 0.0
			queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		grab_focus()
	super._gui_input(event)

func tile_at(x: int,y: int) -> String:
	var n: int = int(world.get("size",0))
	if x < 0 or y < 0 or x >= n or y >= n:
		return "outside"
	return str(world.tiles[y][x])

func build_visual_cells() -> Dictionary:
	return Perimeter.cells(world)

func visual_level(id: String) -> int:
	for b in world.get("buildings",[]):
		if b.id == id:
			return clampi(int(b.level),1,3)
	return clampi(int(visual_levels.get(id,1)),1,3)

func art_type(b: Dictionary) -> String:
	if evolution_art != null:
		return evolution_art.type_for_building(b)
	return str(b.definition_id)

func site_stage(site: Dictionary) -> int:
	var total := maxi(1,int(site.get("work",0)))
	return clampi(floori(3.0*float(site.get("done",0))/total),0,SITE_TEXTURES.size()-1)

func current_building_texture(b: Dictionary) -> Texture2D:
	if b.has("site"):
		return SITE_TEXTURES[site_stage(b.site)]
	var level: int = visual_level(str(b.id))
	var original: Texture2D = building_art.get(str(b.definition_id))
	if evolution_art != null:
		var tex: Texture2D = evolution_art.texture_for(art_type(b),level)
		if tex != null:
			return tex
	return original

func width_for(b: Dictionary) -> float:
	if b.has("site"):
		return SITE_DISPLAY_WIDTH
	var width: float = float(BUILDING_WIDTHS.get(str(b.definition_id),147.0))
	if evolution_art != null and evolution_art.entries.has(art_type(b)):
		width = float(evolution_art.entries[art_type(b)].width)
	# All three levels share the same 2 x 2 cell footprint and projected width.
	return minf(width,HW*4.0-12.0)

# Calibrated art can specify its actual ground center in original PNG pixels.
# Existing families retain their previous anchor until they are explicitly rebuilt.
func tier_art_data(b: Dictionary) -> Dictionary:
	if b.has("site"):
		var texture := SITE_TEXTURES[site_stage(b.site)]
		return {"ground_anchor_px":[SITE_ANCHOR_X,texture.get_height()-SITE_ANCHOR_FROM_BOTTOM],
			"ground_width_px":SITE_GROUND_WIDTH}
	if evolution_art == null:
		return {}
	var levels: Array = evolution_art.entries.get(art_type(b),{}).get("levels",[])
	if levels.is_empty():
		return {}
	return levels[clampi(visual_level(str(b.id)),1,levels.size())-1]

func building_rect(center: Vector2,b: Dictionary) -> Rect2:
	var tex: Texture2D = current_building_texture(b)
	var width: float = width_for(b)
	var height: float = width*float(tex.get_height())/float(tex.get_width()) if tex != null else width
	var anchor: Array = tier_art_data(b).get("ground_anchor_px",[])
	if tex != null and anchor.size() == 2:
		var ratio: float = width/float(tex.get_width())
		return Rect2(center-Vector2(float(anchor[0]),float(anchor[1]))*ratio,Vector2(width,height))
	return Rect2(center+Vector2(-width*0.5,26.0-height),Vector2(width,height))

func upgrade_rect(center: Vector2,b: Dictionary) -> Rect2:
	var texture := current_building_texture(b)
	var ground_px := float(tier_art_data(b).get("ground_width_px",SITE_GROUND_WIDTH))
	var ground_width := width_for(b)*ground_px/texture.get_width() if texture != null else SITE_DISPLAY_WIDTH*SITE_GROUND_WIDTH/UPGRADE_SCAFFOLD.get_width()
	var scale := ground_width/SITE_GROUND_WIDTH
	var anchor := Vector2(SITE_ANCHOR_X,UPGRADE_SCAFFOLD.get_height()-SITE_ANCHOR_FROM_BOTTOM)
	return Rect2(center-anchor*scale,UPGRADE_SCAFFOLD.get_size()*scale)

func building_bounds(center: Vector2,b: Dictionary) -> Rect2:
	var rect := building_rect(center,b)
	return rect.merge(upgrade_rect(center,b)) if b.has("upgrade") else rect

func calculate_occlusion(items: Array) -> void:
	faded_buildings.clear()
	selected_bounds = Rect2()
	if selected_building.is_empty():
		return
	var found: bool = false
	for item in items:
		if item.kind == "building_art" and str(item.data.id) == selected_building:
			selected_bounds = building_bounds(item.pos,item.data)
			found = true
			continue
		if item.kind == "environment" and str(item.get("defense_id","")) == selected_building:
			selected_bounds = item.rect
			found = true
			continue
		if not found:
			continue
		if item.kind == "building_art" and building_bounds(item.pos,item.data).intersects(selected_bounds):
			faded_buildings[str(item.data.id)] = true
		elif item.kind == "environment" and not str(item.get("defense_id","" )).is_empty() and item.rect.intersects(selected_bounds):
			faded_buildings[str(item.defense_id)] = true

func set_preview_buildings(value: Array) -> void:
	preview_buildings = value.duplicate(true)
	var keep: Array = []
	for item in static_items:
		if item.kind != "building_art" or not bool(item.data.get("preview",false)):
			keep.append(item)
	static_items = keep
	append_previews()
	order_static()
	queue_redraw()

func append_previews() -> void:
	for b in preview_buildings:
		var center: Vector2 = cell_pos(b.pos)+iso(0.5,0.5)
		static_items.append({"kind":"building_art","pos":center,"depth":float(b.pos[0])+float(b.pos[1])+2.0,"data":b})

func order_static() -> void:
	for i in range(static_items.size()):
		static_items[i]["stable_order"] = i
	static_items.sort_custom(_depth_less)

func refresh_building_items() -> void:
	var keep: Array = []
	for item in static_items:
		if item.kind != "building_art":
			keep.append(item)
	static_items = keep
	for b in world.buildings:
		if b.get("perimeter_tower",false):
			continue
		var center: Vector2 = cell_pos(b.pos)+iso(0.5,0.5)
		static_items.append({"kind":"building_art","pos":center,"depth":float(b.pos[0])+float(b.pos[1])+2.0,"data":b})
	append_previews()
	order_static()

func refresh_scenery_items() -> void:
	static_items = static_items.filter(func(item): return item.kind != "scenery")
	for object in scenery.items:
		var cell: Vector2i = object.cell
		static_items.append({"kind":"scenery","asset":object.asset,"cell":cell,
			"pos":iso(cell.x,cell.y),"depth":float(cell.x+cell.y)+0.25})
	order_static()

func rough_point(x: int,y: int) -> Vector2:
	# The tiny deterministic road-center offset is visual only, smaller than the road width.
	return iso(x,y)+Vector2(float(posmod(x*31+y*11,9)-4),float(posmod(x*7+y*13,5)-2))

func cache_geometry() -> void:
	road_edges.clear()
	road_points.clear()
	static_items.clear()
	if world.is_empty():
		return
	var n: int = int(world["size"])
	var road_cells: Array = []
	var visual_cells: Dictionary = build_visual_cells()
	for y in range(n):
		for x in range(n):
			var kind: String = tile_at(x,y)
			var visual_kind: String = kind if kind != "outside" else ("wall" if visual_cells.has(Vector2i(x,y)) else "outside")
			if kind == "road": road_cells.append(Vector2i(x,y))
			if kind in ["road","gate"]:
				var rp: Vector2 = rough_point(x,y)
				road_points.append(rp)
				for d in [Vector2i(1,0),Vector2i(0,1)]:
					if tile_at(x+d.x,y+d.y) in ["road","gate"]:
						road_edges.append([rp,rough_point(x+d.x,y+d.y)])
			var visual: bool = visual_cells.has(Vector2i(x,y))
			if visual:
				# True perimeter edge, but lightly smoothed to avoid U-shaped recesses on long side walls.
				for d in EDGE_DIRS:
					if visual_cells.has(Vector2i(x+d.x,y+d.y)):
						continue
					var mx: float = float(x)+float(d.x)*0.5
					var my: float = float(y)+float(d.y)*0.5
					var position: Vector2 = iso(mx,my)
					var side: int = 0 if d.x == 0 else 1
					if kind == "gate":
						# Leave an actual opening at the exterior edge of the gate cell.
						var half: Vector2 = Vector2(HW*0.52,HH*0.52) if side == 0 else Vector2(-HW*0.52,HH*0.52)
						static_items.append({"kind":"gate_post","pos":position-half,"depth":mx+my-0.46})
						static_items.append({"kind":"gate_post","pos":position+half,"depth":mx+my+0.46})
					elif visual_kind != "outside":
						static_items.append({"kind":"wall_art","pos":position,"depth":mx+my+float(x)*0.0001,"side":side,"variant":posmod(x*17+y*23+d.x*3+d.y,4)})
	night.setup(world,road_cells,geometry_key)
	for li in night.lamps.size():
		var c := Vector2(night.lamps[li].cell)+NightLights.LAMP_OFFSET
		static_items.append({"kind":"lamp","pos":iso(c.x,c.y),"depth":c.x+c.y,"index":li})
	for b in world.buildings:
		if b.get("perimeter_tower",false):
			continue
		var center: Vector2 = cell_pos(b.pos)+iso(0.5,0.5)
		static_items.append({"kind":"building_art","pos":center,"depth":float(b.pos[0])+float(b.pos[1])+2.0,"data":b})
	if ash_world.available:
		var environment_items: Array = ash_world.rebuild(world,geometry_key)
		ash_surface.texture = ash_world.ground_texture
		if ash_world.ground_texture != null and not environment_items.is_empty():
			var enhanced: Array = []
			for item in static_items:
				if item.kind not in ["wall_art","gate_post"]:
					enhanced.append(item)
			enhanced.append_array(environment_items)
			static_items = enhanced
	append_previews()
	order_static()

func _draw() -> void:
	if not lab_enabled or not art_ready:
		ash_surface.hide()
		truck_route.hide()
		footprints.hide()
		var original_world: Dictionary = world
		if not demolished.is_empty():
			world = world.duplicate()
			var visible_buildings: Array = []
			for b in original_world.get("buildings",[]):
				if not demolished.has(str(b.id)):
					visible_buildings.append(b)
			world["buildings"] = visible_buildings
		super._draw()
		world = original_world
		return
	var started: int = Time.get_ticks_usec()
	if world.is_empty() or size.x < 5.0 or size.y < 5.0:
		ash_surface.hide()
		truck_route.hide()
		footprints.hide()
		draw_rect(Rect2(Vector2.ZERO,size),Color("292827"))
		return
	var n: int = int(world["size"])
	var base: float = minf(maxf(0.1,(size.x-28.0)/(n*HW*2.0)),maxf(0.1,(size.y-44.0)/(n*HH*2.0+106.0)))
	draw_scale = base*zoom_factor
	var enhanced: bool = ash_world.available and ash_world.ground_texture != null
	ash_surface.visible = enhanced
	truck_route.visible = enhanced
	footprints.visible = enhanced
	if enhanced:
		# Never expose a void past the edge of the prepared environment.
		draw_scale = maxf(draw_scale,maxf(size.x/AshEnvironment.GROUND_SIZE.x,size.y/AshEnvironment.GROUND_SIZE.y))
	var origin_base := Vector2(size.x*0.5,size.y*0.5-(n-1)*HH*draw_scale+32.0*draw_scale)
	draw_origin = origin_base+pan
	if enhanced:
		var low: Vector2 = size-(AshEnvironment.GROUND_POS+AshEnvironment.GROUND_SIZE)*draw_scale
		var high: Vector2 = -AshEnvironment.GROUND_POS*draw_scale
		draw_origin.x = clampf(draw_origin.x,minf(low.x,high.x),maxf(low.x,high.x))
		draw_origin.y = clampf(draw_origin.y,minf(low.y,high.y),maxf(low.y,high.y))
		pan = draw_origin-origin_base
		ash_surface.position = draw_origin+AshEnvironment.GROUND_POS*draw_scale
		ash_surface.scale = Vector2.ONE*draw_scale
		truck_route.position = draw_origin
		truck_route.scale = Vector2.ONE*draw_scale
		footprints.position = draw_origin
		footprints.scale = Vector2.ONE*draw_scale
	else:
		draw_rect(Rect2(Vector2.ZERO,size),Color("292827"))
	draw_set_transform(draw_origin,0,Vector2(draw_scale,draw_scale))
	var view_rect := Rect2(-draw_origin/draw_scale,size/draw_scale)
	if not enhanced:
		# v0.0.2 art fallback in case the new art pack is incomplete.
		draw_texture_rect(terrain_art,Rect2(Vector2(-1024,-290),Vector2(2048,1408)),false)
		for edge in road_edges:
			draw_line(edge[0],edge[1],Color(0.15,0.13,0.11,0.16),34.0,true)
		for point in road_points:
			draw_circle(point,16.0,Color(0.15,0.13,0.11,0.11))
		for edge in road_edges:
			draw_line(edge[0],edge[1],Color(0.42,0.39,0.34,0.15),19.0,true)
	# Cached geometry + actual residents are drawn in depth order. No simulated duplicate city.
	var items: Array = []
	# Off-screen scenery never reaches the per-frame depth sort or hit stack.
	for cached in static_items:
		if cached.kind == "building_art" and demolished.has(str(cached.data.id)):
			continue
		var item: Dictionary = cached
		if item.kind == "environment":
			var defense_id: String = str(item.get("defense_id",""))
			if not defense_id.is_empty():
				item = ash_world.resolved_item(item,visual_level(defense_id),gate_open or truck_route.gate_in_use() or arrivals_at_gate())
			var bounds: Rect2 = item.rect
			if view_rect.intersects(bounds):
				items.append(item)
		elif view_rect.grow(280.0).has_point(item.pos):
			items.append(item)
	for item in items:
		if item.kind != "lamp":
			continue
		var strength := night.brightness(int(item.index),clock_hour,clock_day)
		if strength > 0.0:
			# Paint the pool on the ground, so walls, props and people occlude it.
			var pool: Vector2 = item.pos+Vector2(LAMP_FLAME.x,0)
			draw_texture_rect(lamp_glow,Rect2(pool-Vector2(42,22),Vector2(84,44)),false,Color(1,0.72,0.42,0.58*strength))
	var moving_items: Array = []
	for p in people:
		if not resident_visible(p):
			continue
		var idx: int = int(str(p.id).get_slice("_",1))
		var xy: Vector2 = moving_cell(p)
		var offset := resident_art_offset(idx)
		moving_items.append({"kind":"person_art","depth":xy.x+xy.y+0.16+offset.y/HH,"pos":iso(xy.x,xy.y)+offset,"data":p,"index":idx,"stable_order":idx})
	for lighter in night.lighters_at(clock_hour):
		var cell: Vector2 = lighter.cell
		var pos := iso(cell.x,cell.y)
		if view_rect.grow(40).has_point(pos):
			moving_items.append({"kind":"lamplighter","depth":cell.x+cell.y+0.16,"pos":pos,"data":lighter})
	if enhanced and truck_route.travelling:
		moving_items.append(truck_route.moving_item())
	moving_items.sort_custom(_depth_less)
	# Merge the independently sorted residents into the cached static order.
	# No moving resident can reorder a pair of overlapping wall modules.
	var merged: Array = []
	var cursor: int = 0
	for item in items:
		while cursor < moving_items.size() and _depth_less(moving_items[cursor],item):
			merged.append(moving_items[cursor])
			cursor += 1
		merged.append(item)
	while cursor < moving_items.size():
		merged.append(moving_items[cursor])
		cursor += 1
	items = merged
	calculate_occlusion(items)
	hit_stack.clear()
	hit_people.clear()
	hit_buildings.clear()
	icon_requests.clear()
	drawn_residents = 0
	drawn_environment = 0
	for item in items:
		var position: Vector2 = item.pos
		match item.kind:
			"environment":
				var asset: String = str(item.asset)
				var tex: Texture2D = ash_world.textures.get(asset)
				if tex != null:
					var rect: Rect2 = item.rect
					var faded: bool = faded_buildings.has(str(item.get("defense_id","")))
					draw_texture_rect(tex,rect,false,Color(1,1,1,0.22) if faded else Color.WHITE)
					drawn_environment += 1
					if ash_world.masks.has(asset):
						var defense_id: String = str(item.get("defense_id",""))
						hit_stack.append({"kind":"occluder","asset":asset,"rect":rect,"defense_id":defense_id,"faded":faded})
						if not defense_id.is_empty() and selected_building == defense_id:
							# Selected structure marker, no persistent outlines or visible grid.
							var marker: Vector2 = Vector2(rect.get_center().x,rect.position.y-8.0)
							draw_colored_polygon(PackedVector2Array([marker+Vector2(-5,-6),marker+Vector2(5,-6),marker]),Color("e7c889"))
			"wall_art":
				var tex: Texture2D = wall_art[int(item.side)][int(item.variant)]
				if tex != null:
					draw_texture_rect(tex,Rect2(position-Vector2(24,52),Vector2(48,62)),false)
			"gate_post":
				draw_texture_rect(gate_post_art,Rect2(position-Vector2(7,44),Vector2(14,48)),false)
			"scenery": paint_scenery(position,str(item.asset))
			"building_art": paint_building(position,item.data)
			"lamp": paint_lamp(position,int(item.index))
			"lamplighter": paint_lamplighter(position,item.data)
			"person_art": paint_resident(position,item.data,int(item.index))
			"truck":
				var width: float = truck_route.sprite_width()
				draw_texture_rect(shadow_art,Rect2(position-Vector2(width*0.52,width*0.23),Vector2(width*1.04,width*0.52)),false,Color(1,1,1,0.60))
				truck_route.paint(self,position,item.direction)
	paint_night(view_rect,items)
	if labels_enabled:
		for item in static_items:
			var defense_id: String = str(item.get("defense_id",""))
			if not defense_id.is_empty():
				var entry: Dictionary = ash_world.defenses.get(defense_id,{})
				if str(entry.get("type","")) in ["gate","tower"] and view_rect.intersects(item.rect):
					var label_text: String = ash_world.defense_name(defense_id,language,visual_level(defense_id))
					var rect: Rect2 = item.rect
					var center: Vector2 = Vector2(rect.get_center().x,rect.position.y-8.0)
					var font: Font = ThemeDB.fallback_font
					var tw: float = font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
					draw_rect(Rect2(center-Vector2(tw/2.0+5.0,16.0),Vector2(tw+10.0,20.0)),Color(0.09,0.085,0.075,0.84))
					draw_string(font,center-Vector2(tw/2.0,1.0),label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e3d3b8"))
				continue
			if item.kind != "building_art" or demolished.has(str(item.data.id)) or faded_buildings.has(str(item.data.id)):
				continue
			var def: Dictionary = definitions.get(item.data.definition_id,{})
			var label_text: String = evolution_art.name_for(art_type(item.data),visual_level(str(item.data.id)),language) if evolution_art != null else Locale.localized(def,language,str(item.data.definition_id))
			var tex: Texture2D = current_building_texture(item.data)
			if tex == null:
				continue
			var center: Vector2 = Vector2(item.pos.x,building_bounds(item.pos,item.data).position.y-8.0)
			var font: Font = ThemeDB.fallback_font
			var tw: float = font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
			draw_rect(Rect2(center-Vector2(tw/2.0+5.0,16.0),Vector2(tw+10.0,20.0)),Color(0.09,0.085,0.075,0.84))
			draw_string(font,center-Vector2(tw/2.0,1.0),label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e3d3b8"))
	if enhanced and fog_enabled and ash_world.fog_texture != null:
		draw_texture_rect(ash_world.fog_texture,Rect2(AshEnvironment.GROUND_POS,AshEnvironment.GROUND_SIZE),false)
	draw_set_transform(Vector2.ZERO)
	if ash_enabled:
		# A deliberately inexpensive atmosphere pass, independent from the simulation clock.
		paint_ash_fall()
	last_paint_ms = float(Time.get_ticks_usec()-started)/1000.0

# Falling ash: its density and wind change with the hours; an ash storm fills the air,
# blurs the town under a grey veil and drives thick gusts across the screen.
# A fixed pseudo-random value in [0,1) for each flake, so the flakes never line up.
static func ash_noise(i: int, salt: float) -> float:
	var v: float = sin(float(i)*12.9898+salt*78.233)*43758.5453
	return v-floor(v)

func paint_ash_fall() -> void:
	var w: float = maxf(size.x,1.0)
	var h: float = maxf(size.y,1.0)
	var density: float = float(ash_weather.density)
	if ash_storm:
		var pulse: float = 0.5+0.5*sin(ash_clock*0.9)
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.46,0.43,0.39,0.30+0.08*pulse))
		# Thick clouds of ash rolling with the wind hide whole parts of the town.
		for i in range(22):
			var speed: float = 0.5+ash_noise(i,1.0)*0.6
			var cx: float = fposmod(ash_noise(i,2.0)*(w+500.0)+ash_flow.x*speed*0.9,w+500.0)-250.0
			var cy: float = fposmod(ash_noise(i,3.0)*(h+360.0)+ash_flow.y*speed*0.4,h+360.0)-180.0
			var r: float = 90.0+ash_noise(i,4.0)*140.0
			var tone := Color(0.50+ash_noise(i,5.0)*0.12,0.47+ash_noise(i,5.0)*0.11,0.43+ash_noise(i,5.0)*0.1)
			for ring in range(4):
				tone.a = 0.085+0.045*ash_noise(i,6.0)
				draw_circle(Vector2(cx+ring*r*0.18,cy-ring*r*0.07),r*(1.0-0.22*ring),tone)
	var count: int = int(110.0*density)
	var size_scale: float = 1.9 if ash_storm else 1.0
	var alpha_scale: float = 1.8 if ash_storm else 1.0
	# Round flakes only; the wind shows in how they drift, not in their shape.
	for i in range(count):
		var speed: float = 0.6+ash_noise(i,7.0)*0.8
		var px: float = fposmod(ash_noise(i,8.0)*w+ash_flow.x*speed,w)
		var py: float = fposmod(ash_noise(i,9.0)*h+ash_flow.y*speed,h)
		var radius: float = (0.8+ash_noise(i,10.0)*1.0)*size_scale
		draw_circle(Vector2(px,py),radius,Color(0.82,0.80,0.76,minf(0.7,(0.18+ash_noise(i,11.0)*0.16)*alpha_scale)))

func paint_building(center: Vector2,b: Dictionary) -> void:
	var id: String = str(b.definition_id)
	var tex: Texture2D = current_building_texture(b)
	if tex == null:
		draw_building(center,b)
		return
	var width: float = width_for(b)
	var rect: Rect2 = building_rect(center,b)
	var faded: bool = faded_buildings.has(str(b.id))
	var ground_px: float = float(tier_art_data(b).get("ground_width_px",0.0))
	var shadow_width: float = ground_px*width/float(tex.get_width()) if ground_px > 0.0 else width
	var shadow_height: float = shadow_width*0.5 if ground_px > 0.0 else 54.0
	draw_texture_rect(shadow_art,Rect2(center-Vector2(shadow_width,shadow_height)*0.5,Vector2(shadow_width,shadow_height)),false,Color(1,1,1,0.18) if faded else Color.WHITE)
	if selected_building == b.id:
		var selection: PackedVector2Array = diamond(center,HW*2.0,HH*2.0)
		selection.append(selection[0])
		draw_polyline(selection,Color("d4b578") if selected_building == b.id else Color(0.83,0.68,0.42,0.42),2.0,true)
	var shade: Color = Color.WHITE
	if id == "B02" and not b.has("site") and posmod(int(b.pos[0])+int(b.pos[1]),2) == 1:
		shade = Color(0.90,0.94,0.97)
	if faded:
		shade.a = 0.20
	draw_texture_rect(tex,rect,false,shade)
	var hit := {"kind":"building","id":str(b.id),"definition_id":id,"art_type":art_type(b),
		"level":visual_level(str(b.id)),"preview":bool(b.get("preview",false)),"rect":rect,"faded":faded}
	if b.has("site"):
		hit["mask"] = site_masks[site_stage(b.site)]
	hit_stack.append(hit)
	if b.has("upgrade"):
		var scaffold := upgrade_rect(center,b)
		draw_texture_rect(UPGRADE_SCAFFOLD,scaffold,false,Color(1,1,1,shade.a))
		var scaffold_hit := hit.duplicate()
		scaffold_hit["rect"] = scaffold
		scaffold_hit["mask"] = upgrade_mask
		hit_stack.append(scaffold_hit)

func paint_resident(pos: Vector2,p: Dictionary,idx: int) -> void:
	var moving: bool = walking(str(p.id))
	var frame: int = 0
	var side: int = posmod(idx,4)
	if moving:
		var w: Dictionary = walks[str(p.id)]
		var route: Array = w.route
		var t: float = float(w.pos)
		var i: int = mini(int(floor(t)),route.size()-1)
		var j: int = mini(i+1,route.size()-1)
		var a: Vector2 = cell_pos([route[i].x,route[i].y])
		var b: Vector2 = cell_pos([route[j].x,route[j].y])
		var delta: Vector2 = b-a
		if not delta.is_zero_approx():
			side = sprite_side(delta)
		frame = 1+posmod(int(float(w.get("dist",t))*8.0),4)
	var tex := resident_frame(p,idx,side,frame)
	var scale: float = RESIDENT_VISUAL_SCALE*resident_art_age_scale(int(p.age))
	if tex == null:
		draw_person(pos,p)
		return
	var dims := Vector2(15.0,27.0)*scale
	var rect := Rect2(pos-Vector2(dims.x/2.0,dims.y*0.91),dims)
	if p.id == selected_id:
		draw_arc(pos,9.0*scale,0.0,TAU,24,Color("e7c889"),1.0,true)
	draw_texture_rect(tex,rect,false)
	drawn_residents += 1
	hit_stack.append({"kind":"resident","id":str(p.id),"rect":rect})
	if status_icons_enabled:
		var worry: String = status_of(p)
		if worry != "": icon_requests.append([Vector2(pos.x,rect.position.y-5.0),worry])

# --- Night, lamps, event markers, status icons (2026-12-15) ---------------------------

static func sprite_side(direction: Vector2) -> int:
	return int(direction.x < 0.0)+2*int(direction.y < 0.0)

func resident_frame(actor: Dictionary, variant: int, side: int, frame: int) -> Texture2D:
	var tex := resident_outfits.frame_for(actor,side,frame)
	return tex if tex != null else person_art[posmod(variant,6)][side][frame]

func paint_lamp(pos: Vector2, index: int) -> void:
	draw_texture_rect(shadow_art,Rect2(pos-Vector2(6,3),Vector2(12,6)),false,Color(1,1,1,0.56))
	draw_texture_rect_region(STREET_LAMP,Rect2(pos-LAMP_ORIGIN,LAMP_REGION.size*LAMP_SCALE),LAMP_REGION)
	var strength := night.brightness(index,clock_hour,clock_day)
	if strength <= 0.0:
		return
	var flame := pos+LAMP_FLAME
	draw_texture_rect(lamp_glow,Rect2(flame-Vector2(11,11),Vector2(22,22)),false,Color(1,0.64,0.24,0.49*strength))
	draw_texture_rect(lamp_glow,Rect2(flame-Vector2(3.2,3.8),Vector2(6.4,7.6)),false,Color(1,0.86,0.52,strength))
	draw_circle(flame,0.67,Color(1,0.94,0.70,0.95*strength),true,-1.0,true)

func paint_scenery(pos: Vector2, asset: String) -> void:
	var art: Dictionary = SCENERY_ART[asset]
	var texture: Texture2D = art.texture
	var source: Rect2 = art.region
	var ratio: Vector2 = texture.get_size()/art.source
	var dims := Vector2(art.width,art.width*source.size.y/source.size.x)
	var shadow: Vector2 = art.shadow
	draw_texture_rect(shadow_art,Rect2(pos-shadow*0.5,shadow),false,Color(1,1,1,0.75))
	draw_texture_rect_region(texture,Rect2(pos-dims*art.anchor,dims),Rect2(source.position*ratio,source.size*ratio))

func paint_lamplighter(pos: Vector2, lighter: Dictionary) -> void:
	var heading: Vector2 = lighter.direction
	var screen_heading := iso(heading.x,heading.y)
	var lighting := lighter.has("lamp")
	var frame := 0 if lighting else 1+posmod(int(float(lighter.elapsed)*NightLights.WALK_CELLS_PER_HOUR*8.0),4)
	var tex := resident_frame(lighter.actor,int(lighter.variant),sprite_side(screen_heading),frame)
	if tex == null:
		return
	var dims := Vector2(15,27)*RESIDENT_VISUAL_SCALE
	draw_texture_rect(tex,Rect2(pos-Vector2(dims.x*0.5,dims.y*0.91),dims),false)
	var hand := pos+Vector2(2,-6)
	var tip := hand+Vector2(4,-4)
	if lighting:
		var cell := Vector2(night.lamps[int(lighter.lamp)].cell)+NightLights.LAMP_OFFSET
		var wick := iso(cell.x,cell.y)+LAMP_FLAME
		var reach := smoothstep(0.0,0.72,float(lighter.lighting))
		tip = tip.lerp(wick,reach)
	draw_line(hand,tip,Color("5e4937"),0.85,true)
	draw_texture_rect(lamp_glow,Rect2(tip-Vector2(3,3),Vector2(6,6)),false,Color(1,0.70,0.31,0.94))

# The buildings an event is about right now, and the ones it closed.
func marks_for(state: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var day: int = int(state.get("tick",0))/24
	for b in state.get("map",{}).get("buildings",[]):
		if not b.has("site") and int(b.get("closed_until",0)) > day and int(b.get("closed_until",0)) < 100000:
			out[str(b.id)] = "closed"
	var pending: Dictionary = state.get("events",{}).get("pending",{})
	if not pending.is_empty():
		var data: Dictionary = pending.get("data",{})
		var target: String = str(data.get("target",""))
		if target == "" and data.has("place"):
			for b in state.map.buildings:
				if str(b.definition_id) == str(data.place) and not b.has("site"):
					target = str(b.id)
					break
		if target != "": out[target] = "event"
	return out

# What shows above a resident: the most pressing trouble, or nothing.
static func status_of(p: Dictionary) -> String:
	if not p.get("alive",true) or str(p.get("presence","resident")) != "resident": return ""
	if int(p.get("hydration",100)) < 25: return "thirst"
	if int(p.get("satiety",100)) < 25: return "hunger"
	if int(p.get("health",100)) < 45: return "sick"
	if str(p.get("home_id","x")) == "" and int(p.get("age",0)) >= 18: return "homeless"
	if int(p.get("support",50)) < 20: return "angry"
	return ""

const ICONS := {"thirst":["~",Color("5b8fc4")],"hunger":["o",Color("c98a3b")],"sick":["+",Color("b94a48")],"homeless":["^",Color("8a7f72")],"angry":["!",Color("c0392b")]}

func paint_night(view_rect: Rect2, items: Array) -> void:
	var dark: float = NightLights.night_darkness(clock_hour,clock_day)
	if dark > 0.0:
		draw_rect(view_rect.grow(40.0),Color(0.035,0.045,0.11,dark))
		# The lamps shine through the night: the darker it is, the more they stand out.
		var shine: float = dark/NightLights.MAX_DARKNESS
		for item in items:
			if str(item.kind) != "lamp": continue
			var strength := night.brightness(int(item.index),clock_hour,clock_day)
			if strength <= 0.0: continue
			var flame: Vector2 = item.pos+LAMP_FLAME
			var pool: Vector2 = item.pos+Vector2(LAMP_FLAME.x,0)
			draw_texture_rect(lamp_glow,Rect2(pool-Vector2(40,20),Vector2(80,40)),false,Color(1,0.70,0.40,0.30*strength*shine))
			draw_texture_rect(lamp_glow,Rect2(flame-Vector2(12,12),Vector2(24,24)),false,Color(1,0.66,0.28,0.45*strength*shine))
			draw_circle(flame,1.1,Color(1,0.92,0.66,minf(1.0,0.8*strength*shine)),true,-1.0,true)
	# Event markers stay readable by night: a pulsing sign above the building concerned.
	var pulse: float = 0.6+0.4*sin(float(Time.get_ticks_msec())/260.0)
	for item in items:
		if str(item.kind) != "building_art": continue
		var mark: String = str(event_marks.get(str(item.data.id),""))
		if mark == "": continue
		var top: Vector2 = Vector2(item.pos.x,building_bounds(item.pos,item.data).position.y-16.0)
		var colour: Color = Color(0.93,0.55,0.18,0.55+0.4*pulse) if mark == "event" else Color(0.55,0.52,0.48,0.9)
		draw_colored_polygon(PackedVector2Array([top+Vector2(0,-11),top+Vector2(10,0),top+Vector2(0,11),top+Vector2(-10,0)]),colour)
		var font: Font = ThemeDB.fallback_font
		var glyph: String = "!" if mark == "event" else "×"
		draw_string(font,top+Vector2(-3.5 if mark == "event" else -4.5,5.5),glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("1d1a17"))
	if status_icons_enabled:
		var font: Font = ThemeDB.fallback_font
		for req in icon_requests:
			var icon: Array = ICONS.get(str(req[1]),["?",Color.WHITE])
			var at: Vector2 = req[0]
			draw_circle(at,5.2,Color(0.09,0.085,0.075,0.82))
			draw_circle(at,4.4,icon[1])
			draw_string(font,at+Vector2(-2.6,3.4),str(icon[0]),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("f4ead8"))

func select_at(point: Vector2) -> void:
	if not lab_enabled or not art_ready:
		super.select_at(point)
		return
	if draw_scale <= 0.0:
		return
	var logical: Vector2 = (point-draw_origin)/draw_scale
	# Frontmost visible sprite wins. Transparent roof corners are not clickable.
	for i in range(hit_stack.size()-1,-1,-1):
		var hit: Dictionary = hit_stack[i]
		var rect: Rect2 = hit.rect
		if bool(hit.get("faded",false)) and selected_bounds.has_point(logical):
			continue
		if hit.kind == "occluder":
			if not rect.has_point(logical):
				continue
			var env_mask: Image = ash_world.masks.get(hit.asset)
			if env_mask != null:
				var uv: Vector2 = (logical-rect.position)/rect.size
				var x: int = clampi(int(uv.x*float(env_mask.get_width())),0,env_mask.get_width()-1)
				var y: int = clampi(int(uv.y*float(env_mask.get_height())),0,env_mask.get_height()-1)
				if env_mask.get_pixel(x,y).a < 0.65:
					continue
			var defense_id: String = str(hit.get("defense_id",""))
			if not defense_id.is_empty():
				selected_building = defense_id
				selected_id = ""
				building_selected.emit(selected_building)
				queue_redraw()
			return
		if hit.kind == "resident":
			if not rect.grow(maxf(2.0*RESIDENT_VISUAL_SCALE,3.0/draw_scale)).has_point(logical):
				continue
			selected_id = hit.id
			selected_building = ""
			resident_selected.emit(selected_id)
			queue_redraw()
			return
		if not rect.has_point(logical):
			continue
		var mask: Image = hit.get("mask")
		if not hit.has("mask"):
			mask = building_masks.get(hit.definition_id)
			if evolution_art != null:
				mask = evolution_art.mask_for(str(hit.art_type),int(hit.level))
		if mask != null:
			var uv: Vector2 = (logical-rect.position)/rect.size
			var x: int = clampi(int(uv.x*float(mask.get_width())),0,mask.get_width()-1)
			var y: int = clampi(int(uv.y*float(mask.get_height())),0,mask.get_height()-1)
			if mask.get_pixel(x,y).a < 0.25:
				continue
		selected_building = hit.id
		selected_id = ""
		building_selected.emit(selected_building)
		queue_redraw()
		return
