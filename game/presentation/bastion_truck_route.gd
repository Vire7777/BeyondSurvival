extends Node2D
## The same curve drives the truck sprite and its two wheel tracks.

const RUTS = preload("res://presentation/truck_ruts.gdshader")
const SPRITES = preload("res://art/environment/ash/b20_truck.png")
const ASH = preload("res://art/environment/ash/b20_ash.png")
const AXES = [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]
const EXIT_PIXELS = [Vector2(282,220),Vector2(325,274),Vector2(149,312)]
const EXIT_AXES = [Vector2(0,1),Vector2(1,0),Vector2(0,1)]
const WHEEL_GAUGES = [0.194,0.224,0.244]
const ROAD_GAUGES = [0.365,0.415,0.454]
const TRUCK_WIDTHS = [37.0,41.5,47.0]
const FRONT = Rect2(69,147,753,629)
const REAR = Rect2(946,186,779,558)
const FRONT_ANCHOR = Vector2(0.52,0.78)
const REAR_ANCHOR = Vector2(0.47,0.80)
const SPEED = 10.5 # cells per simulation hour
const TRACK_HALF_WIDTH = 0.35

var route_key: int
var curve: Curve2D
var strip: MeshInstance2D
var surface: ShaderMaterial
var level := 1
var gate_distance := 0.0
var active_accounts: Dictionary = {}
var completed := 0
var passes := 0
var queued: Array[bool] = []
var travelling := false
var inbound := false
var distance := 0.0

func _ready() -> void:
	show_behind_parent = true
	strip = MeshInstance2D.new()
	surface = ShaderMaterial.new()
	surface.shader = RUTS
	surface.set_shader_parameter("ash",ASH)
	strip.material = surface
	add_child(strip)

func sync(state: Dictionary, geometry: int, art: Dictionary, reset: bool) -> void:
	var map: Dictionary = state.map
	var yard: Dictionary = {}
	var footprints: Array = []
	for building in map.buildings:
		if not bool(building.get("perimeter_tower",false)):
			footprints.append(building.pos)
		if yard.is_empty() and building.definition_id == "B20" and not building.has("site"):
			yard = building
	var age: Dictionary = state.get("expeditions",{})
	var accounts: Dictionary = {}
	for mission in age.get("active",[]):
		accounts[str(mission.account)] = true
	var arrivals: Array = age.get("completed",[])
	if reset:
		queued.clear()
		travelling = false
		passes = accounts.size()+arrivals.size()*2
	else:
		for account in accounts:
			if not active_accounts.has(account):
				queued.append(false)
		for i in range(completed,arrivals.size()):
			if not arrivals[i].get("survivors",[]).is_empty():
				queued.append(true)
	active_accounts = accounts
	completed = arrivals.size()
	var key := hash([geometry,footprints,yard.get("id",""),yard.get("level",0)])
	if not reset and route_key == key:
		return
	route_key = key
	var was_travelling := travelling and curve != null
	var previous_position := curve.sample_baked(distance) if was_travelling else Vector2.ZERO
	travelling = false
	curve = null
	strip.mesh = null
	var art_levels: Array = art.get("levels",[])
	if yard.is_empty() or art_levels.size() != 3:
		queued.clear()
		return
	level = clampi(int(yard.level),1,3)
	var anchor: Array = art_levels[level-1].get("ground_anchor_px",[])
	if anchor.size() != 2:
		return
	var canvas_width: float = minf(float(art.width),116.0)
	var pixel_offset: Vector2 = (EXIT_PIXELS[level-1]-as_vector(anchor))*canvas_width/500.0
	var plot := as_vector(yard.pos)
	var start := plot+Vector2(0.5,0.5)+unproject(pixel_offset)
	var heading: Vector2 = EXIT_AXES[level-1]
	var apron := start+heading*(plot+Vector2(1.58,1.58)-start).dot(heading)
	var gate := Vector2i(as_vector(map.gate))
	var normal := exit_normal(map,gate)
	var entry := Vector2i(as_vector(yard.entry))
	var points := approach(map,gate,normal,start,apron,heading,entry)
	if points.is_empty():
		return
	curve = rounded_curve(points)
	gate_distance = curve.get_closest_offset(Vector2(gate))
	if was_travelling:
		travelling = true
		distance = curve.get_closest_offset(previous_position)
	strip.mesh = track_mesh()
	surface.set_shader_parameter("length_cells",curve.get_baked_length())
	surface.set_shader_parameter("driveway_gauge",WHEEL_GAUGES[level-1])
	surface.set_shader_parameter("road_gauge",ROAD_GAUGES[level-1])
	update_wear()

func approach(map: Dictionary, gate: Vector2i, normal: Vector2i, start: Vector2, apron: Vector2, heading: Vector2, entry: Vector2i) -> PackedVector2Array:
	var grid := AStarGrid2D.new()
	var size := int(map.size)
	grid.region = Rect2i(0,0,size,size)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for y in range(size):
		for x in range(size):
			var cell := Vector2i(x,y)
			var kind := str(map.tiles[y][x])
			if kind in ["outside","wall","building"]:
				grid.set_point_solid(cell)
			elif kind not in ["road","gate"]:
				grid.set_point_weight_scale(cell,3.0)
	# A player-built yard can face an adjacent wall. Use its mapped access in
	# that case, so a truck can still leave without cutting through scenery.
	var first := Vector2i(apron.round())
	var threshold := gate-normal
	var preferred_gate := threshold if grid.region.has_point(threshold) and not grid.is_point_solid(threshold) else gate
	var cells := connected_path(grid,first,preferred_gate,gate)
	var points := PackedVector2Array()
	if cells.is_empty():
		cells = connected_path(grid,entry,preferred_gate,gate)
		points = PackedVector2Array([Vector2(entry).move_toward(start,0.60),Vector2(entry)])
	else:
		# Stay on the axis of the painted driveway through the first turn.
		# Snapping sideways to the center of the first grid cell makes an S bend.
		var first_turn := start+heading*(Vector2(first)-start).dot(heading)
		points = PackedVector2Array([start,first_turn])
	if cells.is_empty():
		return PackedVector2Array()
	for i in range(1,cells.size()):
		if i > 1 and i+1 < cells.size() and cells[i]-cells[i-1] == cells[i+1]-cells[i]:
			continue
		var point := Vector2(cells[i])
		if points[-1].distance_to(point) > 0.10:
			points.append(point)
	if normal != Vector2i.ZERO:
		var side := Vector2(-normal.y,normal.x)
		points.append(Vector2(gate+normal*2))
		points.append(Vector2(gate+normal*5)+side*0.31)
		points.append(Vector2(gate+normal*9)-side*0.34)
		points.append(Vector2(gate+normal*13)-side*0.20)
	return points

func connected_path(grid: AStarGrid2D, start: Vector2i, threshold: Vector2i, gate: Vector2i) -> Array[Vector2i]:
	if not grid.region.has_point(start) or grid.is_point_solid(start):
		return []
	var cells := grid.get_id_path(start,threshold)
	if threshold != gate:
		if cells.is_empty():
			return grid.get_id_path(start,gate)
		cells.append(gate)
	return cells

func rounded_curve(points: PackedVector2Array) -> Curve2D:
	var path := Curve2D.new()
	path.bake_interval = 0.035
	path.add_point(points[0])
	for i in range(1,points.size()-1):
		var here := points[i]
		var enter := here-points[i-1]
		var leave := points[i+1]-here
		var trim := minf(0.38,minf(enter.length(),leave.length())*0.40)
		var incoming := enter.normalized()*trim
		var outgoing := leave.normalized()*trim
		path.add_point(here-incoming,Vector2.ZERO,incoming*0.67)
		path.add_point(here+outgoing,-outgoing*0.67)
	path.add_point(points[-1])
	return path

func track_mesh() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	var count: int = ceili(curve.get_baked_length()/0.055)
	for step in range(count+1):
		var offset: float = minf(step*0.055,curve.get_baked_length())
		var transform := curve.sample_baked_with_rotation(offset)
		for side in [-1,1]:
			var cross: float = side*TRACK_HALF_WIDTH
			var point := project(transform.origin+transform.y*cross)
			vertices.append(Vector3(point.x,point.y,0))
			uv.append(Vector2(offset,cross))
		if step > 0:
			var base := step*2
			indices.append_array(PackedInt32Array([base-2,base-1,base,base,base-1,base+1]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func advance(hours: float) -> bool:
	if curve == null or hours <= 0.0:
		return false
	var length := curve.get_baked_length()
	if not travelling and not queued.is_empty():
		inbound = queued.pop_front()
		distance = length if inbound else 0.0
		travelling = true
	if not travelling:
		return false
	distance += (-SPEED if inbound else SPEED)*hours
	if distance <= 0.0 or distance >= length:
		travelling = false
		passes += 1
		update_wear()
	else:
		var axle := clampf(distance+(0.30 if inbound else -0.30),0.0,length)
		surface.set_shader_parameter("fresh_range",Vector2(axle,length) if inbound else Vector2(0.0,axle))
	return true

func update_wear() -> void:
	surface.set_shader_parameter("wear",minf(0.94,0.65+passes*0.048))
	surface.set_shader_parameter("fresh_range",Vector2(-1,-1))

func gate_in_use() -> bool:
	return travelling and absf(distance-gate_distance) < 1.7

func crosses_prop(position: Vector2, margin: float = 0.0) -> bool:
	if curve == null:
		return false
	var cell := unproject(position)
	var radius := 0.60+margin
	return curve.get_closest_point(cell).distance_squared_to(cell) < radius*radius

func moving_item() -> Dictionary:
	var pose := curve.sample_baked_with_rotation(distance)
	var cell := pose.origin
	var direction := project(-pose.x if inbound else pose.x)
	return {"kind":"truck","pos":project(cell),"depth":cell.x+cell.y+0.12,"stable_order":-1,"direction":direction}

func sprite_width() -> float:
	return TRUCK_WIDTHS[level-1]

func paint(canvas: CanvasItem, at: Vector2, direction: Vector2) -> void:
	var front := direction.y >= 0.0
	var source := FRONT if front else REAR
	var pivot := FRONT_ANCHOR if front else REAR_ANCHOR
	var flip := (front and direction.x > 0.0) or (not front and direction.x < 0.0)
	if flip:
		pivot.x = 1.0-pivot.x
	var width := sprite_width()
	var dims := Vector2(width,width*source.size.y/source.size.x)
	canvas.draw_texture_rect_region(SPRITES,Rect2(at-dims*pivot,Vector2(-dims.x if flip else dims.x,dims.y)),source)

func exit_normal(map: Dictionary, gate: Vector2i) -> Vector2i:
	var size := int(map.size)
	var bounds := Rect2i(0,0,size,size)
	for axis in AXES:
		var neighbor: Vector2i = gate+axis
		if not bounds.has_point(neighbor) or str(map.tiles[neighbor.y][neighbor.x]) == "outside":
			return axis
	return Vector2i.ZERO

static func as_vector(cell: Array) -> Vector2:
	return Vector2(float(cell[0]),float(cell[1]))

static func project(cell: Vector2) -> Vector2:
	return Vector2((cell.x-cell.y)*32.0,(cell.x+cell.y)*16.0)

static func unproject(position: Vector2) -> Vector2:
	return Vector2(position.y/32.0+position.x/64.0,position.y/32.0-position.x/64.0)
