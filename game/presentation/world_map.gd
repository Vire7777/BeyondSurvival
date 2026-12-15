extends Control
const TouchPinch = preload("res://presentation/touch_pinch.gd")
var pinch := TouchPinch.new()
## Regional map: deterministic biomes and selection routed to the expedition sidebar.
const Locale = preload("res://presentation/localization.gd")
signal bastion_requested
signal contract_requested(coord: Vector2i)
const REGION_SPEC = preload("res://simulation/region_resources.gd")
const ART: String = "res://art/haven/terrain/"
const RADIUS: int = 8
const REVEAL_RADIUS: int = 1 # Home and its six adjacent hexes only.
# Keep camera framing independent of regional knowledge.
const CAMERA_REFERENCE_RADIUS: int = 6
const HEX_RADIUS: float = 42.0
const SPRITE_WIDTH: float = 102.0
const TERRAIN_IDS: Array[String] = ["plains","hill","forest","dense_forest","marsh","mountain","burned_plains","burned_forest","bastion","water","unknown","old_world_ruins","ruined_building","abandoned_industrial_site","abandoned_mine","lake","volcanic_fissures","partner_bastion","burner_bastion"]
const EN: Dictionary = {"plains":"Plains","hill":"Hills","forest":"Forest","dense_forest":"Dense forest","marsh":"Marsh","mountain":"Mountains","burned_plains":"Burned plains","burned_forest":"Burned forest","bastion":"Your bastion","water":"Water","unknown":"Unexplored","old_world_ruins":"Old World Ruins","ruined_building":"Ruined Building","abandoned_industrial_site":"Abandoned Industrial Site","abandoned_mine":"Abandoned Mine","lake":"Lake","volcanic_fissures":"Volcanic Fissures","partner_bastion":"Partner bastion","burner_bastion":"Burners' bastion"}
const FR: Dictionary = {"plains":"Plaine","hill":"Collines","forest":"Forêt","dense_forest":"Forêt dense","marsh":"Marais","mountain":"Montagnes","burned_plains":"Plaine brûlée","burned_forest":"Forêt brûlée","bastion":"Ton bastion","water":"Eau","unknown":"Inexploré","old_world_ruins":"Ruines de l’ancien monde","ruined_building":"Bâtiment en ruine","abandoned_industrial_site":"Site industriel abandonné","abandoned_mine":"Mine abandonnée","lake":"Lac","volcanic_fissures":"Fissures volcaniques","partner_bastion":"Bastion partenaire","burner_bastion":"Bastion des Brûleurs"}
const COLORS: Dictionary = {"plains":"#8b8170","hill":"#746d63","forest":"#51564e","dense_forest":"#3b463e","marsh":"#5b635b","mountain":"#a19e96","burned_plains":"#69594a","burned_forest":"#4f4540","bastion":"#c4a06b","water":"#3c525b","unknown":"#343333","old_world_ruins":"#82776b","ruined_building":"#746b60","abandoned_industrial_site":"#77706a","abandoned_mine":"#655d54","lake":"#465e65","volcanic_fissures":"#805348","partner_bastion":"#b08f62","burner_bastion":"#8a4a36"}
# Special terrain replaces only compatible natural biomes, outside the burned ring.
const SPECIAL_CHANCE: float = 0.12
const SPECIAL_BY_BIOME: Dictionary = {
	"plains": ["old_world_ruins", "abandoned_industrial_site", "lake"],
	"forest": ["old_world_ruins", "ruined_building"],
	"dense_forest": ["old_world_ruins", "ruined_building"],
	"marsh": ["ruined_building", "lake"],
	"hill": ["abandoned_industrial_site", "abandoned_mine", "volcanic_fissures"],
	"mountain": ["volcanic_fissures"]
}
const ZOOM_MIN: float = 1.8
const ZOOM_MAX: float = 4.4
var town: Dictionary = {}
var region: Dictionary = {}
var report_day: int = 1
var specs: Dictionary = REGION_SPEC.catalog()
var language: String = "en"
var seed_value: int = -1
var cells: Dictionary = {}
var ordered: Array[Vector2i] = []
var textures: Dictionary = {}
var zoom_factor: float = 1.0
var pan: Vector2 = Vector2.ZERO
var draw_origin: Vector2 = Vector2.ZERO
var draw_scale: float = 1.0
var selected: Vector2i = Vector2i.ZERO
var dragging: bool = false
var drag_distance: float = 0.0
var art_attempted: bool = false
var debug_reveal_all: bool = false

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	resized.connect(queue_redraw)

func tr2(en: String,fr: String) -> String:
	return Locale.text(language,en,fr)

static func terrain_name(id: String, locale: String) -> String:
	return Locale.text(locale,str(EN.get(id,id)),str(FR.get(id,id)))

func prepare_art() -> void:
	if art_attempted:
		return
	art_attempted = true
	# Load the normal terrain set and six compatible special tiles.
	for id in TERRAIN_IDS:
		# Foreign bastions reuse the bastion tile.
		var path: String = ART+("bastion" if id in REGION_SPEC.SETTLEMENTS else id)+".png"
		if ResourceLoader.exists(path):
			var texture: Texture2D = load(path) as Texture2D
			if texture != null:
				textures[id] = texture
	queue_redraw()

func hex_distance(coord: Vector2i) -> int:
	return maxi(absi(coord.x),maxi(absi(coord.y),absi(coord.x+coord.y)))

func make_noise(value: int,freq: float) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = int(posmod(value,2147483647))
	noise.frequency = freq
	return noise

func natural_terrain(coord: Vector2i,elevation_noise: FastNoiseLite,moisture_noise: FastNoiseLite,detail: FastNoiseLite) -> String:
	# Adapted from Haven v0.0.160 world.gd:_generate_natural_terrain.
	# Same relative frequencies, noise mixture and thresholds; seeded per game.
	var x: float = float(coord.x)+float(coord.y)*0.5
	var y: float = float(coord.y)*0.8660254
	var elevation: float = elevation_noise.get_noise_2d(x,y)*0.86+detail.get_noise_2d(x+311.0,y-227.0)*0.14
	var moisture: float = moisture_noise.get_noise_2d(x+100.0,y-100.0)*0.88+detail.get_noise_2d(x-419.0,y+173.0)*0.12
	if elevation < -0.40:
		return "water"
	if elevation < -0.11 and moisture > 0.02:
		return "marsh"
	if elevation > 0.42:
		return "mountain"
	if elevation > 0.20:
		return "hill"
	if moisture > 0.30:
		return "dense_forest"
	if moisture > -0.05:
		return "forest"
	return "plains"

func set_town(value: Dictionary,new_seed: int,reset: bool = false) -> void:
	town = value
	if cells.is_empty() or seed_value != new_seed:
		seed_value = new_seed
		debug_reveal_all = false
		generate_region()
	if reset:
		selected = Vector2i.ZERO
		fit_map()
	queue_redraw()

func special_terrain(terrain: String, rng: RandomNumberGenerator) -> String:
	if not SPECIAL_BY_BIOME.has(terrain):
		return terrain
	if rng.randf() >= SPECIAL_CHANCE:
		return terrain
	var options: Array = SPECIAL_BY_BIOME[terrain]
	return str(options[rng.randi_range(0, options.size()-1)])

func generate_region() -> void:
	cells = REGION_SPEC.new().generate_region(seed_value)
	ordered.clear()
	for coord in cells: ordered.append(coord)

func set_region(value: Dictionary, day: int) -> void:
	region = value
	report_day = day
	queue_redraw()

func visible_terrain(coord: Vector2i) -> String:
	# All presentation layers (including minimap and selected tile info)
	# must use known terrain, never the underlying generated biome.
	if not debug_reveal_all and int(region.get(REGION_SPEC.key(coord),{}).get("visited",-1)) < 0 and hex_distance(coord) > REVEAL_RADIUS:
		return "unknown"
	# The simulation's terrain wins: a fallen bastion's ruin, burned land growing back.
	return str(region.get(REGION_SPEC.key(coord),{}).get("terrain",cells.get(coord,"unknown")))

func toggle_debug_reveal() -> void:
	debug_reveal_all = not debug_reveal_all
	queue_redraw()

func world_point(coord: Vector2i) -> Vector2:
	# Pointy-top axial projection and center spacing taken from Haven.
	return Vector2(HEX_RADIUS*sqrt(3.0)*(float(coord.x)+float(coord.y)*0.5),HEX_RADIUS*1.5*float(coord.y))

func coord_at(point: Vector2) -> Vector2i:
	var r: float = point.y*2.0/(3.0*HEX_RADIUS)
	var q: float = point.x/(sqrt(3.0)*HEX_RADIUS)-r*0.5
	var s: float = -q-r
	var iq: int = roundi(q)
	var ir: int = roundi(r)
	var is_: int = roundi(s)
	var dq: float = absf(float(iq)-q)
	var dr: float = absf(float(ir)-r)
	var ds: float = absf(float(is_)-s)
	if dq > dr and dq > ds:
		iq = -ir-is_
	elif dr > ds:
		ir = -iq-is_
	return Vector2i(iq,ir)

func fit_map() -> void:
	zoom_factor = ZOOM_MIN
	pan = Vector2.ZERO
	queue_redraw()

func zoom_by(factor: float) -> void:
	zoom_factor = clampf(zoom_factor*factor,ZOOM_MIN,ZOOM_MAX)
	queue_redraw()

func center_on_coord(coord: Vector2i) -> void:
	if not cells.has(coord):
		return
	pan = -world_point(coord)*draw_scale
	queue_redraw()

func hexagon(p: Vector2,r: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(6):
		var a: float = PI/6.0+TAU*float(i)/6.0
		points.append(p+Vector2(cos(a),sin(a))*r)
	return points

# Calibrated normalized top-face vertices from the original Haven images.
# Sprite includes a stone base below the playable surface, so its geometric
# centre is not the centre of the printed hex face. Hill is a shorter image.
func sprite_rect(coord: Vector2i,texture: Texture2D) -> Rect2:
	var h: float = SPRITE_WIDTH*float(texture.get_height())/float(texture.get_width())
	return Rect2(world_point(coord)-Vector2(SPRITE_WIDTH*0.5,h*0.5+1.0),Vector2(SPRITE_WIDTH,h))

func surface_outline(coord: Vector2i) -> PackedVector2Array:
	var id: String = visible_terrain(coord)
	var texture: Texture2D = textures.get(id)
	if texture == null:
		return hexagon(world_point(coord),HEX_RADIUS*0.97)
	var rect: Rect2 = sprite_rect(coord,texture)
	var uv := PackedVector2Array([Vector2(0.5,0.053),Vector2(0.868,0.271),Vector2(0.868,0.657),Vector2(0.5,0.871),Vector2(0.132,0.657),Vector2(0.132,0.271)])
	if id == "hill":
		uv = PackedVector2Array([Vector2(0.5,0.024),Vector2(0.866,0.259),Vector2(0.866,0.694),Vector2(0.5,0.918),Vector2(0.134,0.694),Vector2(0.134,0.259)])
	var result := PackedVector2Array()
	for v in uv:
		result.append(rect.position+v*rect.size)
	return result

func surface_coord_at(point: Vector2) -> Vector2i:
	# Pick the visible face in reverse paint order; logical axial lookup remains
	# the fallback for the tiny gaps and is unchanged for the minimap.
	for i in range(ordered.size()-1,-1,-1):
		var coord: Vector2i = ordered[i]
		if world_point(coord).distance_squared_to(point) > SPRITE_WIDTH*SPRITE_WIDTH:
			continue
		if Geometry2D.is_point_in_polygon(point,surface_outline(coord)):
			return coord
	return coord_at(point)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("1c1612"))
	if cells.is_empty() or size.x < 80.0 or size.y < 80.0:
		return
	# Camera now starts closer to the bastion. The creator can still pan across the hex region.
	var base: float = minf(maxf(0.18,(size.x-116.0)/(sqrt(3.0)*HEX_RADIUS*float(CAMERA_REFERENCE_RADIUS*2+1)+30.0)),maxf(0.18,(size.y-174.0)/(HEX_RADIUS*1.5*float(CAMERA_REFERENCE_RADIUS*2)+SPRITE_WIDTH)))
	draw_scale = base*zoom_factor
	var limit: float = float(RADIUS)*HEX_RADIUS*1.8*draw_scale
	pan.x = clampf(pan.x,-limit,limit)
	pan.y = clampf(pan.y,-limit,limit)
	draw_origin = size*0.5+pan-Vector2(0,8)
	var view_rect := Rect2(-draw_origin/draw_scale,size/draw_scale).grow(SPRITE_WIDTH)
	draw_set_transform(draw_origin,0,Vector2.ONE*draw_scale)
	for coord in ordered:
		var p: Vector2 = world_point(coord)
		if not view_rect.has_point(p):
			continue
		var id: String = visible_terrain(coord)
		var texture: Texture2D = textures.get(id)
		if texture != null:
			# Same width / hex-radius ratio, image aspect and vertical offset as Haven.
			draw_texture_rect(texture,sprite_rect(coord,texture),false)
		else:
			var poly: PackedVector2Array = hexagon(p,HEX_RADIUS*0.97)
			draw_colored_polygon(poly,Color(str(COLORS[id])))
			poly.append(poly[0])
			draw_polyline(poly,Color("4d4941"),1.0,true)
		if id != "unknown" and REGION_SPEC.exhausted(region.get(REGION_SPEC.key(coord),{}),report_day):
			draw_string(ThemeDB.fallback_font,p+Vector2(-5,5),"×",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("d5b784"))
		if coord == selected:
			# Draw with the tile, before subsequent foreground tiles. No floating
			# outline over neighboring terrain, and no mismatched inset hexagon.
			var selected_poly: PackedVector2Array = surface_outline(coord)
			selected_poly.append(selected_poly[0])
			draw_polyline(selected_poly,Color("efd19a"),1.7,true)
	draw_set_transform(Vector2.ZERO)
	var font: Font = ThemeDB.fallback_font
	var home: Vector2 = draw_origin
	var label_text: String = str(town.get("name","Bastion"))
	var tw: float = font.get_string_size(label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	var center: Vector2 = home+Vector2(0,-SPRITE_WIDTH*draw_scale*0.49)
	draw_rect(Rect2(center-Vector2(tw*0.5+8,18),Vector2(tw+16,23)),Color("181411ee"))
	draw_string(font,center-Vector2(tw*0.5,2),label_text,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("eed4a6"))
	# Names of the foreign bastions whose hex is known.
	for foreign in REGION_SPEC.new().foreign_bastions(seed_value):
		if visible_terrain(foreign.coord) == "unknown": continue
		var name: String = foreign_name(foreign)
		var w: float = font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		var at: Vector2 = draw_origin+world_point(foreign.coord)*draw_scale+Vector2(0,-SPRITE_WIDTH*draw_scale*0.49)
		draw_rect(Rect2(at-Vector2(w*0.5+6,16),Vector2(w+12,20)),Color("181411dd"))
		draw_string(font,at-Vector2(w*0.5,2),name,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("d9c29a") if foreign.kind == "partner_bastion" else Color("e08a6a"))

func foreign_name(foreign: Dictionary) -> String:
	if foreign.kind == "burner_bastion": return tr2("Burners' bastion","Bastion des Brûleurs")
	return str(preload("res://simulation/external_market.gd").PARTNERS[int(foreign.index)])

func select_at(p: Vector2) -> void:
	var coord: Vector2i = surface_coord_at((p-draw_origin)/maxf(draw_scale,0.001))
	if not cells.has(coord):
		return
	selected = coord
	queue_redraw()
	contract_requested.emit(coord)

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
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			var coord: Vector2i = surface_coord_at((event.position-draw_origin)/maxf(draw_scale,0.001))
			if cells.has(coord):
				selected = coord
				queue_redraw()
				contract_requested.emit(coord)
			accept_event()
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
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
