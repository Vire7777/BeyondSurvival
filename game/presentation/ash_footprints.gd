extends MultiMeshInstance2D
## Deposits alternating prints along each outdoor walk, as the figure walks on screen. The clock
## measures exposure to falling ash, so a storm buries existing and new marks.

const Town = preload("res://presentation/town_view.gd")
const MAX_MARKS := 12288
const LIFE_HOURS := 12.0
const STORM_RATE := 16.0
const CELL_SIZE := 1.3

var ash_age := 0.0
var last_cleanup := 0.0
var strides: Dictionary = {}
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
	strides.clear()

# Each resident's stride state, kept from one stretch of walk to the next.
func stride_of(resident: Dictionary) -> Dictionary:
	var id := str(resident.id)
	if not strides.has(id):
		var index := int(id.get_slice("_",1))
		var size := Town.resident_art_age_scale(int(resident.age))
		var stride := (4.4+posmod(index,7)*0.20)*size
		strides[id] = {"remaining":stride*(0.15+posmod(index,7)*0.10),"stride":stride,"size":size,"side":1 if posmod(index,2) == 0 else -1,"offset":Town.resident_art_offset(index)}
	return strides[id]

# Prints along the part of a route walked on screen, from cell index from to to.
func trace(resident: Dictionary, route: Array, from: float, to: float) -> void:
	if to <= from or route.size() < 2 or not resident.alive or resident.get("presence","resident") != "resident":
		return
	var walker := stride_of(resident)
	var offset: Vector2 = walker.offset
	var segments := route.size()-1
	for i in range(floori(from),mini(ceili(to),segments)):
		var ca: Vector2 = route[i]
		var cb: Vector2 = route[i+1]
		var a := Vector2((ca.x-ca.y)*Town.HW,(ca.x+ca.y)*Town.HH)+offset
		var delta := Vector2((cb.x-cb.y)*Town.HW,(cb.x+cb.y)*Town.HH)+offset-a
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
			deposit(point,direction.rotated(side*0.12),size,ash_age)
			walker.side = -walker.side
			step += float(walker.stride)
		walker.remaining = step-end

func advance(hours: float, _progress: float, storm: bool) -> void:
	if hours <= 0.0:
		return
	var ash_rate := STORM_RATE if storm else 1.0
	ash_age += hours*ash_rate
	(material as ShaderMaterial).set_shader_parameter("ash_age",fposmod(ash_age,256.0))
	if ash_age-last_cleanup >= 0.75:
		prune()
		last_cleanup = ash_age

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
