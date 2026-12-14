extends MultiMeshInstance2D
## Deposits alternating prints along each simulated outdoor walk. The clock
## measures exposure to falling ash, so a storm buries existing and new marks.

const Town = preload("res://presentation/town_view.gd")
const MAX_MARKS := 12288
const LIFE_HOURS := 12.0
const STORM_RATE := 16.0
const CELL_SIZE := 1.3

var ash_age := 0.0
var last_cleanup := 0.0
var distance_phase := 0.0
var walkers: Array[Dictionary] = []
var slots: Dictionary = {}
var cells: Array[Vector2i] = []
var births := PackedFloat64Array()
var strengths := PackedFloat32Array()
var next_slot := 0

func _ready() -> void:
	show_behind_parent = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = MAX_MARKS
	multimesh.visible_instance_count = 0
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://presentation/ash_footprints.gdshader")
	material = surface
	cells.resize(MAX_MARKS)
	births.resize(MAX_MARKS)
	strengths.resize(MAX_MARKS)

func clear_all() -> void:
	ash_age = 0.0
	last_cleanup = 0.0
	next_slot = 0
	slots.clear()
	strengths.fill(0.0)
	multimesh.visible_instance_count = 0
	begin_walks([],{},0)

func begin_walks(residents: Array, paths: Dictionary, tick: int) -> void:
	walkers.clear()
	distance_phase = 0.0
	for resident in residents:
		var route: Array = paths.get(resident.id,[])
		if route.size() < 2 or not resident.alive or resident.get("presence","resident") != "resident":
			continue
		var index := int(str(resident.id).get_slice("_",1))
		var offset := Town.resident_art_offset(index)
		var points := PackedVector2Array()
		for cell in route:
			var x := float(cell[0])
			var y := float(cell[1])
			points.append(Vector2((x-y)*Town.HW,(x+y)*Town.HH)+offset)
		var size := Town.resident_art_age_scale(int(resident.age))
		var stride := (4.4+posmod(index,7)*0.20)*size
		walkers.append({"points":points,"remaining":stride*(0.15+posmod(index+tick,7)*0.10),"stride":stride,"size":size,"side":1 if posmod(index+tick,2) == 0 else -1})

func advance(hours: float, progress: float, storm: bool) -> void:
	if hours <= 0.0:
		return
	var start_age := ash_age
	var ash_rate := STORM_RATE if storm else 1.0
	ash_age += hours*ash_rate
	(material as ShaderMaterial).set_shader_parameter("ash_age",fposmod(ash_age,256.0))
	if ash_age-last_cleanup >= 0.75:
		prune()
		last_cleanup = ash_age
	var phase := minf(progress/Town.WALK_PORTION,1.0)
	if phase <= distance_phase:
		return
	var walk_end_age := maxf(start_age,ash_age-maxf(0.0,progress-Town.WALK_PORTION)*ash_rate)
	for walker in walkers:
		record_walk(walker,phase,start_age,walk_end_age)
	distance_phase = phase

func record_walk(walker: Dictionary, phase: float, start_age: float, walk_end_age: float) -> void:
	var points: PackedVector2Array = walker.points
	var segments := points.size()-1
	var from := distance_phase*segments
	var to := phase*segments
	for i in range(floori(from),mini(ceili(to),segments)):
		var a := points[i]
		var delta := points[i+1]-a
		var length := delta.length()
		if length < 0.01:
			continue
		var direction := delta/length
		var begin := maxf(from-i,0.0)*length
		var end := minf(to-i,1.0)*length
		var step := begin+float(walker.remaining)
		while step <= end:
			var side: float = walker.side
			var size: float = walker.size
			var point := a+direction*step+direction.orthogonal()*side*0.84*size
			var age_fraction := (i+step/length-from)/(to-from)
			deposit(point,direction.rotated(side*0.12),size,lerpf(start_age,walk_end_age,age_fraction))
			walker.side = -walker.side
			step += float(walker.stride)
		walker.remaining = step-end

func deposit(point: Vector2, direction: Vector2, size: float, birth: float) -> void:
	if ash_age-birth >= LIFE_HOURS:
		return
	var cell := Vector2i((point/CELL_SIZE).round())
	var slot := int(slots.get(cell,-1))
	var strength := 0.39
	if slot >= 0:
		strength = minf(0.69,strength+strengths[slot]*fade_at(absf(birth-births[slot]))*0.57)
		birth = maxf(birth,births[slot])
	else:
		slot = next_slot
		if strengths[slot] > 0.0:
			slots.erase(cells[slot])
		cells[slot] = cell
		slots[cell] = slot
		next_slot = (next_slot+1)%MAX_MARKS
		multimesh.visible_instance_count = maxi(multimesh.visible_instance_count,slot+1)
	births[slot] = birth
	strengths[slot] = strength
	var stamp_time := floori(fposmod(birth,256.0)*256.0)
	var pose := Transform2D(direction.orthogonal()*size*1.52,-direction*size*2.70,point)
	multimesh.set_instance_transform_2d(slot,pose)
	multimesh.set_instance_custom_data(slot,Color(float(stamp_time>>8)/255.0,float(stamp_time&255)/255.0,strength,1.0))

func prune() -> void:
	for slot in range(multimesh.visible_instance_count):
		if strengths[slot] > 0.0 and ash_age-births[slot] >= LIFE_HOURS:
			slots.erase(cells[slot])
			strengths[slot] = 0.0
			multimesh.set_instance_custom_data(slot,Color(0,0,0,0))

func fade_at(age: float) -> float:
	return pow(clampf(1.0-age/LIFE_HOURS,0.0,1.0),1.65)
