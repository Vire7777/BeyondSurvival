extends Control
## Shared minimap: vertical local plan or region. Recenter active camera on click.
const Perimeter = preload("res://presentation/perimeter.gd")
const StrategicPlan = preload("res://presentation/strategic_plan.gd")
const WorldMap = preload("res://presentation/world_map.gd")
var town_view
var strategic_view
var region_view
var town: Dictionary = {}
var visual_cells: Dictionary = {}
var regional: bool = false
var view_mode: int = 2
var language: String = "en"
var redraw_elapsed: float = 0.0
var map_origin: Vector2 = Vector2.ZERO
var map_scale: float = 1.0

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)

func set_town(value: Dictionary) -> void:
	town = value
	visual_cells = Perimeter.cells(town)
	queue_redraw()

func set_mode(value: int) -> void:
	view_mode = clampi(value,0,2)
	regional = view_mode == 0
	queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	redraw_elapsed += delta
	if redraw_elapsed >= 0.15:
		redraw_elapsed = 0.0
		queue_redraw()

func local_point(p: Vector2) -> Vector2:
	return map_origin+p*map_scale

func from_iso(p: Vector2) -> Vector2:
	return Vector2(p.x/64.0+p.y/32.0,-p.x/64.0+p.y/32.0)

func to_iso(p: Vector2) -> Vector2:
	return Vector2((p.x-p.y)*32.0,(p.x+p.y)*16.0)

func draw_viewport(poly: PackedVector2Array) -> void:
	# Clip the camera footprint to the miniature panel instead of drawing over HUD.
	var border := PackedVector2Array([Vector2(2,2),Vector2(size.x-2,2),size-Vector2(2,2),Vector2(2,size.y-2)])
	for part in Geometry2D.intersect_polygons(poly,border):
		if part.size() < 3:
			continue
		draw_colored_polygon(part,Color(0.92,0.77,0.54,0.11))
		var outline: PackedVector2Array = part.duplicate()
		outline.append(part[0])
		draw_polyline(outline,Color("d5b784"),1.0,true)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("211a16"))
	if town.is_empty() or size.x < 10.0 or size.y < 10.0:
		return
	if regional:
		draw_region()
		return
	var n: int = int(town["size"])
	map_scale = minf((size.x-16.0)/float(n),(size.y-12.0)/float(n))
	map_origin = size*0.5-Vector2.ONE*float(n-1)*map_scale*0.5
	for y in range(n):
		for x in range(n):
			var kind: String = str(town.tiles[y][x])
			if kind == "outside":
				if not visual_cells.has(Vector2i(x,y)):
					continue
				kind = "ground"
			var col: Color = Color("605d54")
			match kind:
				"road": col = Color("aa9d86")
				"wall": col = Color("a18c72")
				"gate": col = Color("e4b46c")
			var center: Vector2 = local_point(Vector2(x,y))
			draw_rect(Rect2(center-Vector2.ONE*map_scale*0.5,Vector2.ONE*(map_scale+0.12)),col)
	var visible_buildings: Array = strategic_view.all_buildings() if is_instance_valid(strategic_view) else town.buildings
	for b in visible_buildings:
		var pos := Vector2(float(b.pos[0]),float(b.pos[1]))
		var col := Color(str(StrategicPlan.PALETTE.get(str(b.definition_id),"#a6a199")))
		draw_rect(Rect2(local_point(pos-Vector2.ONE*0.40),Vector2.ONE*map_scale*1.8),col)
	if is_instance_valid(strategic_view):
		for parcel in town.parcels:
			if strategic_view.parcel_free(parcel):
				var p := Vector2(float(parcel.pos[0]),float(parcel.pos[1]))
				draw_rect(Rect2(local_point(p-Vector2.ONE*0.34),Vector2.ONE*map_scale*1.68),Color("9b907c"),false,0.7)
		for id in strategic_view.defenses:
			var defense: Dictionary = strategic_view.defenses[id]
			if defense.type == "tower":
				draw_rect(Rect2(local_point(from_iso(defense.pos))-Vector2.ONE*map_scale*0.37,Vector2.ONE*map_scale*0.74),Color("d3b480"))
	# Footprint of the actual camera; the isometric rectangle projects to a diamond.
	var poly := PackedVector2Array()
	if view_mode == 1 and is_instance_valid(strategic_view) and strategic_view.unit > 0.001:
		for corner in [Vector2.ZERO,Vector2(strategic_view.size.x,0),strategic_view.size,Vector2(0,strategic_view.size.y)]:
			poly.append(local_point(strategic_view.from_screen(corner)))
	elif view_mode == 2 and is_instance_valid(town_view) and town_view.draw_scale > 0.001:
		for corner in [Vector2.ZERO,Vector2(town_view.size.x,0),town_view.size,Vector2(0,town_view.size.y)]:
			poly.append(local_point(from_iso((corner-town_view.draw_origin)/town_view.draw_scale)))
	if poly.size() == 4:
		draw_viewport(poly)

func draw_region() -> void:
	if not is_instance_valid(region_view) or region_view.cells.is_empty():
		return
	var extent: float = float(WorldMap.RADIUS)*WorldMap.HEX_RADIUS*1.8+WorldMap.SPRITE_WIDTH*0.5
	map_scale = minf((size.x-12.0)/(2.0*extent),(size.y-10.0)/(float(WorldMap.RADIUS)*WorldMap.HEX_RADIUS*3.0+WorldMap.SPRITE_WIDTH))
	map_origin = size*0.5
	for coord in region_view.ordered:
		var p: Vector2 = local_point(region_view.world_point(coord))
		var id: String = region_view.visible_terrain(coord)
		draw_colored_polygon(region_view.hexagon(p,WorldMap.HEX_RADIUS*map_scale*0.97),Color(str(WorldMap.COLORS[id])))
	draw_circle(map_origin,maxf(2.6,WorldMap.HEX_RADIUS*map_scale*0.42),Color("f1d09a"))
	if region_view.draw_scale > 0.001:
		var r := Rect2(local_point(-region_view.draw_origin/region_view.draw_scale),region_view.size/region_view.draw_scale*map_scale)
		draw_viewport(PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]))

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if town.is_empty() or map_scale <= 0.001:
		return
	var logical: Vector2 = (event.position-map_origin)/map_scale
	if regional and is_instance_valid(region_view):
		var coord: Vector2i = region_view.coord_at(logical)
		region_view.center_on_coord(coord)
	elif view_mode == 1 and is_instance_valid(strategic_view):
		strategic_view.center_on(logical)
	elif view_mode == 2 and is_instance_valid(town_view) and town_view.draw_scale > 0.001:
		var current_center: Vector2 = (town_view.size*0.5-town_view.draw_origin)/town_view.draw_scale
		town_view.pan += (current_center-to_iso(logical))*town_view.draw_scale
		town_view.queue_redraw()
	queue_redraw()
	accept_event()
