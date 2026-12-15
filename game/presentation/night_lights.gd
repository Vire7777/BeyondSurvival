extends RefCounted
## Decorative oil lamps and rounds on the bastion's real street network.
const Town = preload("res://generation/town_generator.gd")
const DUSK_START := 18.0
const NIGHT_FULL := 20.0
const DAWN_START := 5.0
const DAY_FULL := 6.5
const MAX_DARKNESS := 0.52
const LIGHTING_START := 18.6
const WALK_CELLS_PER_HOUR := 20.0
const LIGHT_HOURS := 0.09
const OFF_EARLIEST := 4.4
const OFF_LATEST := 6.8
const MIN_SPACING := 3
const MIN_LIGHTERS := 2
const LAMPS_PER_ROUND := 5
const LAMP_OFFSET := Vector2(0.40,-0.10)
const STOP_OFFSET := Vector2(0.23,-0.06)
const HOUSING := ["B02","B03","B28"]

var streets := Town.new()
var lamps: Array = []
var rounds: Array = []
var seed_value: int
var evening: int = -1
var dusk_cast: bool
var previous_rounds: bool

# The moon over four nights: clear, half, truly dark, half, then again (2026-12-15).
# A night belongs to the evening it starts: the small hours count with the day before.
const MOON_FACTORS := [0.62,1.0,1.5,1.0]
const MOON_NAMES := ["clear","half","dark","half"]

static func night_of(day: int, hour: float) -> int:
	return day-1 if fposmod(hour,24.0) < 12.0 else day

static func moon_phase(day: int, hour: float) -> int:
	return posmod(night_of(day,hour),4)

static func night_darkness(hour: float, day: int) -> float:
	return minf(0.86,darkness(hour)*float(MOON_FACTORS[moon_phase(day,hour)]))

# Falling ash changes with the hours: denser or thinner, calm or blown by the wind.
# Values drift smoothly between three-hour spells, from the bastion's own seed.
static func ash_weather(day: int, hour: float, seed_in: int, storm: bool) -> Dictionary:
	var t: float = float(day)*24.0+hour
	var spell: int = int(floor(t/3.0))
	var mix: float = smoothstep(0.0,1.0,t/3.0-float(spell))
	var a := spell_values(spell,seed_in)
	var b := spell_values(spell+1,seed_in)
	var density: float = lerpf(a.x,b.x,mix)
	var wind: float = lerpf(a.y,b.y,mix)
	if storm:
		density = 4.2
		wind = 2.6+0.5*sin(t*1.7)
	return {"density":density,"wind":wind}

static func spell_values(spell: int, seed_in: int) -> Vector2:
	var roll: int = posmod(hash([seed_in,spell,"ash"]),1000)
	var gust: int = posmod(hash([seed_in,spell,"wind"]),1000)
	# Mostly an ordinary fall; sometimes a thin one, sometimes a thick one.
	var density: float = 0.45 if roll < 220 else (1.0 if roll < 760 else 1.75)
	# Mostly calm; sometimes a breeze, sometimes a strong wind (sign: its direction).
	var wind: float = 0.15 if gust < 520 else (0.75 if gust < 850 else 1.5)
	if posmod(hash([seed_in,spell,"dir"]),2) == 1: wind = -wind
	return Vector2(density,wind)

static func darkness(hour: float) -> float:
	var h := fposmod(hour,24.0)
	if h >= NIGHT_FULL or h < DAWN_START: return MAX_DARKNESS
	if h >= DUSK_START: return MAX_DARKNESS*(h-DUSK_START)/(NIGHT_FULL-DUSK_START)
	if h < DAY_FULL: return MAX_DARKNESS*(1.0-(h-DAWN_START)/(DAY_FULL-DAWN_START))
	return 0.0

func setup(map: Dictionary, road_cells: Array, seed_in: int) -> void:
	streets.rebuild(map)
	seed_value = seed_in
	evening = -1
	rounds.clear()
	lamps.clear()
	var gate := streets.vec(map.gate)
	for cell: Vector2i in road_cells:
		if posmod(cell.x*7+cell.y*13+seed_value,3) != 0:
			continue
		if lamps.any(func(lamp): return maxi(absi(cell.x-lamp.cell.x),absi(cell.y-lamp.cell.y)) < MIN_SPACING):
			continue
		if not streets.path(gate,cell).is_empty():
			lamps.append({"cell":cell,"lit":INF})

func prepare_evening(day: int, buildings: Array, residents: Array, at_dusk: bool = false) -> void:
	if day == evening and (not at_dusk or dusk_cast):
		return
	var last_night := evening == day-1 and evening >= 0
	if last_night:
		previous_rounds = not rounds.is_empty()
	elif evening != day:
		# A fresh load has no cached route from yesterday.
		previous_rounds = buildings.any(func(b): return b.definition_id in HOUSING and not b.has("site"))
	evening = day
	dusk_cast = at_dusk
	rounds.clear()
	for lamp in lamps: lamp.lit = INF
	if lamps.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value,day])
	var homes: Array = buildings.filter(func(b): return b.definition_id in HOUSING and not b.has("site") and streets.roads.has(streets.vec(b.entry)))
	if homes.is_empty():
		return
	var cast: Array = residents.filter(func(p): return int(p.age) >= 18 and p.get("alive",true) and p.get("presence","resident") == "resident")
	var available: Array = range(lamps.size())
	available.sort_custom(func(a,b):
		var first: Vector2i = lamps[a].cell
		var second: Vector2i = lamps[b].cell
		return first.x-first.y < second.x-second.y or (first.x-first.y == second.x-second.y and a < b))
	var count := mini(available.size(),maxi(MIN_LIGHTERS,ceili(float(available.size())/LAMPS_PER_ROUND)))
	var unassigned_homes := homes.duplicate()
	for index in count:
		var first := ceili(float(available.size()*index)/count)
		var last := ceili(float(available.size()*(index+1))/count)
		var district := available.slice(first,last)
		var center: Vector2i = lamps[district[district.size()/2]].cell
		# Choose a nearby home, with a different roll each night.
		var ranked := unassigned_homes.duplicate()
		ranked.sort_custom(func(a,b):
			return streets.vec(a.entry).distance_squared_to(center) < streets.vec(b.entry).distance_squared_to(center))
		var home: Dictionary = ranked[rng.randi_range(0,mini(2,ranked.size()-1))]
		unassigned_homes.erase(home)
		if unassigned_homes.is_empty(): unassigned_homes = homes.duplicate()
		var actor: Dictionary = {"age":30,"home_id":home.id}
		var variant := rng.randi_range(0,5)
		if not cast.is_empty():
			var person: Dictionary = cast.pop_at(rng.randi_range(0,cast.size()-1))
			actor = {"age":person.age,"home_id":person.get("home_id",""),"work_id":person.get("work_id",""),"newcomer":person.get("newcomer",false)}
			variant = int(str(person.id).get_slice("_",1))
		rounds.append(build_round(home,district,actor,variant,LIGHTING_START+0.08*index))

func build_round(home: Dictionary, unlit: Array, actor: Dictionary, variant: int, start: float) -> Dictionary:
	var entry := streets.vec(home.entry)
	var door_data: Array = home.get("door",[float(home.pos[0])-0.45,float(home.pos[1])+0.35])
	var door := Vector2(door_data[0],door_data[1])
	var steps: Array = []
	var here := entry
	var clock := start
	var from := door
	while not unlit.is_empty():
		var best: int = unlit[0]
		var shortest: int = 0x7fffffff
		var route: Array = []
		for i: int in unlit:
			var cell: Vector2i = lamps[i].cell
			var candidate := streets.path(here,cell)
			if (here == cell or not candidate.is_empty()) and candidate.size() < shortest:
				best = i
				shortest = candidate.size()
				route = candidate
		if shortest == 0x7fffffff:
			break
		var target: Vector2i = lamps[best].cell
		var stop := Vector2(target)+STOP_OFFSET
		var points := street_walk(from,here,route,stop)
		var arrive := clock+path_length(points)/WALK_CELLS_PER_HOUR
		clock = arrive+LIGHT_HOURS
		steps.append({"path":points,"arrive":arrive,"lit":clock,"lamp":best})
		lamps[best].lit = clock
		unlit.erase(best)
		here = target
		from = stop
	var home_path := street_walk(from,here,streets.path(here,entry),door)
	return {"home":home.id,"door":door,"actor":actor,"variant":variant,"start":start,"steps":steps,"return_path":home_path,
		"end":clock+path_length(home_path)/WALK_CELLS_PER_HOUR}

func street_walk(from: Vector2, entry: Vector2i, road: Array, stop: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array([from,Vector2(entry)])
	for cell: Array in road:
		points.append(Vector2(cell[0],cell[1]))
	points.append(stop)
	return points

static func path_length(points: PackedVector2Array) -> float:
	var distance := 0.0
	for i in range(1,points.size()):
		distance += points[i-1].distance_to(points[i])
	return distance

func off_hour(index: int, day: int) -> float:
	var h := posmod(hash([seed_value,index,day]),1000)
	return lerpf(OFF_EARLIEST,OFF_LATEST,float(h)/999.0)

func brightness(index: int, hour: float, day: int) -> float:
	var h := fposmod(hour,24.0)
	if h < 12.0:
		if day == 0 or not previous_rounds:
			return 0.0
		return smoothstep(0.0,0.12,off_hour(index,day-1)-h)
	var waiting := h-float(lamps[index].lit)
	return smoothstep(0.0,0.035,waiting) if waiting > 0.0 else 0.0

func is_lit(index: int, hour: float, day: int) -> bool:
	return brightness(index,hour,day) > 0.0

static func motion(points: PackedVector2Array, distance: float) -> Dictionary:
	for i in range(1,points.size()):
		var delta := points[i]-points[i-1]
		var length := delta.length()
		if distance < length:
			return {"cell":points[i-1]+delta*(distance/length),"direction":delta}
		distance -= length
	return {"cell":points[-1],"direction":points[-1]-points[-2]}

func lighters_at(hour: float) -> Array:
	var result: Array = []
	for tour in rounds:
		if hour < float(tour.start) or hour >= float(tour.end):
			continue
		var time: float = tour.start
		var pose: Dictionary = {}
		for step in tour.steps:
			if hour < float(step.lit):
				var walk_time := minf(hour,float(step.arrive))-time
				pose = motion(step.path,walk_time*WALK_CELLS_PER_HOUR)
				if hour >= float(step.arrive):
					pose["lamp"] = int(step.lamp)
					pose["lighting"] = (hour-float(step.arrive))/LIGHT_HOURS
					pose.direction = LAMP_OFFSET-STOP_OFFSET
				break
			time = step.lit
		if pose.is_empty():
			pose = motion(tour.return_path,(hour-time)*WALK_CELLS_PER_HOUR)
		pose["actor"] = tour.actor
		pose["variant"] = tour.variant
		pose["elapsed"] = hour-float(tour.start)
		result.append(pose)
	return result
