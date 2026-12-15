extends RefCounted
# Night and street lamps (decision 2026-12-15).
#
# There is no electricity: at dusk two lamplighters leave the gate and light the
# lamps one by one along the streets; each lamp burns until its fuel runs out, at a
# slightly different moment towards morning. Window lights stay in the building art.
# Pure presentation: nothing here changes the simulation.

const DUSK_START := 18.0      # the light starts to fall
const NIGHT_FULL := 20.0      # full darkness
const DAWN_START := 5.0
const DAY_FULL := 6.5
const MAX_DARKNESS := 0.52
const LIGHTING_START := 18.6  # the lamplighters set off
const WALK_CELLS_PER_HOUR := 14.0
const LIGHT_HOURS := 0.05     # climbing the ladder, lighting the wick
const OFF_EARLIEST := 4.4
const OFF_LATEST := 6.8
const MIN_SPACING := 3
const LIGHTERS := 2

var lamps: Array = []     # {cell: Vector2i, lit: float (evening hour), lighter: int}
var rounds: Array = []    # per lighter: [{cell, arrive, lit}] in visiting order
var seed_value: int = 0

# How dark the town is at this hour (0 by day, MAX_DARKNESS at night).
static func darkness(hour: float) -> float:
	var h: float = fposmod(hour,24.0)
	if h >= NIGHT_FULL or h < DAWN_START: return MAX_DARKNESS
	if h >= DUSK_START: return MAX_DARKNESS*(h-DUSK_START)/(NIGHT_FULL-DUSK_START)
	if h < DAY_FULL: return MAX_DARKNESS*(1.0-(h-DAWN_START)/(DAY_FULL-DAWN_START))
	return 0.0

# Lamps along the streets, spaced out, and the rounds of the lamplighters from the gate.
func setup(road_cells: Array, gate: Vector2i, seed_in: int) -> void:
	seed_value = seed_in
	lamps.clear()
	rounds.clear()
	var cells: Array = road_cells.duplicate()
	cells.sort_custom(func(a,b): return (a.x+a.y) < (b.x+b.y) or ((a.x+a.y) == (b.x+b.y) and a.x < b.x))
	var chosen: Array = []
	for c in cells:
		if c == gate or posmod(c.x*7+c.y*13+seed_value,3) != 0: continue
		var free := true
		for o in chosen:
			if maxi(absi(o.x-c.x),absi(o.y-c.y)) < MIN_SPACING:
				free = false
				break
		if free: chosen.append(c)
	if chosen.is_empty(): return
	# Split the town in two by angle around the gate, then visit each half nearest first.
	var centre := Vector2.ZERO
	for c in chosen: centre += Vector2(c)
	centre /= float(chosen.size())
	var sides: Array = [[],[]]
	for c in chosen:
		var v: Vector2 = Vector2(c)-centre
		sides[0 if v.x-v.y < 0.0 else 1].append(c)
	for k in range(LIGHTERS):
		var left: Array = sides[k].duplicate()
		var here: Vector2i = gate
		var clock: float = LIGHTING_START
		var round_list: Array = []
		while not left.is_empty():
			var best: int = 0
			for i in left.size():
				if dist(here,left[i]) < dist(here,left[best]): best = i
			var next: Vector2i = left[best]
			left.remove_at(best)
			clock += float(dist(here,next))/WALK_CELLS_PER_HOUR
			var arrive: float = clock
			clock += LIGHT_HOURS
			round_list.append({"cell":next,"arrive":arrive,"lit":clock,"from":here})
			lamps.append({"cell":next,"lit":clock,"lighter":k})
			here = next
		rounds.append(round_list)

static func dist(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x-b.x)+absi(a.y-b.y)

# When the lamp runs out of fuel in the morning after `day`'s evening.
func off_hour(index: int, day: int) -> float:
	var h: int = absi(hash([seed_value,index,day]))
	return OFF_EARLIEST+(OFF_LATEST-OFF_EARLIEST)*float(h%1000)/999.0

func is_lit(index: int, hour: float, day: int) -> bool:
	var h: float = fposmod(hour,24.0)
	var lamp: Dictionary = lamps[index]
	if h >= float(lamp.lit): return true
	if h < 12.0: return h < off_hour(index,day-1)
	return false

# Where each lamplighter is at this hour, in cells (float), while the round lasts.
func lighters_at(hour: float) -> Array:
	var out: Array = []
	var h: float = fposmod(hour,24.0)
	for k in rounds.size():
		var r: Array = rounds[k]
		if r.is_empty() or h < LIGHTING_START or h > float(r.back().lit)+0.15: continue
		var pos: Vector2 = Vector2(r[0].from)
		var lighting := false
		for step in r:
			var from: Vector2 = Vector2(step.from)
			var to: Vector2 = Vector2(step.cell)
			var start: float = float(step.arrive)-float(dist(step.from,step.cell))/WALK_CELLS_PER_HOUR
			if h < start: break
			if h < float(step.arrive):
				pos = from.lerp(to,(h-start)/maxf(0.001,float(step.arrive)-start))
				break
			pos = to
			lighting = h < float(step.lit)
		out.append({"cell":pos,"lighting":lighting})
	return out
