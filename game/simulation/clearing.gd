extends RefCounted
# Clearing waste ground (decision 2026-12-12). Inside the walls, ground that is not yet
# built up forms waste zones. Clearing one takes person-days of work (unemployed
# builders paid by the Council, plus workers the player lends) and yields wood, stone
# or metal from the felled trees, broken rocks and scrap. Once cleared, the zone adds
# 3 to 5 building plots. The player cannot pick the zone, its size or its yield: the
# zones are drawn at random (seeded) and taken in a fixed order.
# Once no waste ground is left inside, the next zone is a strip of burned forest
# beyond the walls (expansion.gd): first cleared, then enclosed by a new wall.

const Expansion = preload("res://simulation/expansion.gd")

const CLEARING_ID := "clearing"
const MIN_PLOTS := 3
const MAX_PLOTS := 5
# Yield per plot, in whole units, of the zone's main material; the two others give less.
const MAIN_YIELD := [8, 14]
const SIDE_YIELD := [1, 4]
const MATERIALS := ["R01", "R03", "R02"] # wood, stone, metal

# Waste zones are drawn once per map from free ground next to a connected street.
static func ensure(sim) -> void:
	var map: Dictionary = sim.state.map
	if map.has("wilds"): return
	var used: Dictionary = {}
	for parcel in map.parcels:
		for y in range(int(parcel.pos[1]),int(parcel.pos[1])+2):
			for x in range(int(parcel.pos[0]),int(parcel.pos[0])+2):
				used[Vector2i(x,y)] = true
	var spots: Array = []
	var size: int = int(map.size)
	for y in range(1,size-1):
		for x in range(1,size-1):
			var cells: Array = [Vector2i(x,y),Vector2i(x+1,y),Vector2i(x,y+1),Vector2i(x+1,y+1)]
			var free: bool = true
			for c in cells:
				if c.x >= size or c.y >= size or used.has(c) or str(map.tiles[c.y][c.x]) != "ground": free = false; break
			if not free: continue
			var entry := Vector2i(x-1,y)
			if not sim.town.roads.has(entry) or sim.town.path(entry,sim.town.vec(map.gate)).is_empty(): continue
			for c in cells: used[c] = true
			spots.append([x,y])
	var rng := RandomNumberGenerator.new()
	rng.seed = int(str(sim.state.seed).hash())*31+977
	for i in range(spots.size()-1,0,-1):
		var j: int = rng.randi_range(0,i)
		var tmp = spots[i]
		spots[i] = spots[j]
		spots[j] = tmp
	var wilds: Array = []
	while not spots.is_empty():
		var count: int = rng.randi_range(MIN_PLOTS,MAX_PLOTS)
		if spots.size() - count < MIN_PLOTS and spots.size() <= MAX_PLOTS: count = spots.size()
		count = mini(count,spots.size())
		var plots: Array = []
		for k in range(count): plots.append(spots.pop_back())
		var main: String = MATERIALS[rng.randi_range(0,MATERIALS.size()-1)]
		var yields: Dictionary = {}
		for m in MATERIALS:
			var span: Array = MAIN_YIELD if m == main else SIDE_YIELD
			yields[m] = rng.randi_range(int(span[0]),int(span[1]))*count*1000
		wilds.append({"id":"wild_%d" % (wilds.size()+1),"plots":plots,"work":12+6*count+rng.randi_range(0,12),"yields":yields,"status":"wild"})
	map.wilds = wilds

static func next_zone(sim) -> Dictionary:
	ensure(sim)
	for zone in sim.state.map.wilds:
		if zone.status == "wild": return zone
	return outer_zone(sim)

# The strip beyond the walls being worked, or the next one planned from the map.
static func outer_zone(sim) -> Dictionary:
	var map: Dictionary = sim.state.map
	var zone: Dictionary = map.get("outer",{})
	if not zone.is_empty() and zone.status != "cleared": return zone
	if map.get("outer_none_at",-1) == int(map.get("expansions",0)): return {}
	zone = Expansion.plan(sim)
	if zone.is_empty():
		map.outer_none_at = int(map.get("expansions",0))
		return {}
	map.outer = zone
	return zone

static func inner_left(sim) -> int:
	ensure(sim)
	var k: int = 0
	for zone in sim.state.map.wilds:
		if zone.status != "cleared": k += 1
	return k

static func current(sim) -> Dictionary:
	return sim.state.get("clearing",{})

static func remaining(sim) -> int:
	return inner_left(sim)+(0 if outer_zone(sim).is_empty() else 1)

# Opens the next waste zone to clearing; returns its id, or "" when impossible.
static func start(sim) -> String:
	if not current(sim).is_empty(): return ""
	var zone: Dictionary = next_zone(sim)
	if zone.is_empty(): return ""
	if str(zone.get("kind","")) == "outer" and zone.status == "cleared_outer":
		if not Expansion.pay_wall(sim,zone): return ""
		zone.status = "walling"
		sim.state.clearing = {"zone":zone.id,"work":int(zone.wall_work),"done":0,"crew":0,"phase":"wall"}
		return str(zone.id)
	if zone.status != "wild": return ""
	zone.status = "clearing"
	sim.state.clearing = {"zone":zone.id,"work":int(zone.work),"done":0,"crew":0,"phase":"clear"}
	return str(zone.id)

static func zone_by_id(sim, id: String) -> Dictionary:
	for zone in sim.state.map.get("wilds",[]):
		if zone.id == id: return zone
	var outer: Dictionary = sim.state.map.get("outer",{})
	if not outer.is_empty() and outer.id == id: return outer
	return {}

# Called by Construction.daily once the day's crew has worked.
static func finish(sim, day: int) -> void:
	var works: Dictionary = current(sim)
	if works.is_empty() or int(works.done) < int(works.work): return
	var zone: Dictionary = zone_by_id(sim,str(works.zone))
	if str(zone.get("kind","")) == "outer":
		sim.state.erase("clearing")
		for p in sim.state.residents:
			if p.alive and str(p.get("site_id","")) == CLEARING_ID: p.site_id = ""
		if str(works.get("phase","")) == "wall":
			var opened: Array = Expansion.enclose(sim,zone)
			sim.log_fact("outer_enclosed",{"zone":zone.id,"plots":opened,"day":day})
		else:
			var got: Dictionary = Expansion.cleared(sim,zone)
			sim.log_fact("outer_cleared",{"zone":zone.id,"yields":got,"day":day})
		return
	var gathered: Dictionary = {}
	for key in zone.get("yields",{}):
		var amount: int = mini(int(zone.yields[key]),sim.ledger.room(key))
		if amount > 0 and sim.ledger.apply({key:amount},"clearing","public"): gathered[key] = amount
	var taken: Dictionary = {}
	for parcel in sim.state.map.parcels: taken[str(parcel.id)] = true
	var added: Array = []
	var n: int = sim.state.map.parcels.size()
	for pos in zone.get("plots",[]):
		n += 1
		while taken.has("parcel_%02d" % n): n += 1
		var pid: String = "parcel_%02d" % n
		taken[pid] = true
		sim.state.map.parcels.append({"id":pid,"pos":pos.duplicate(),"building_id":"","sector_id":str(zone.id)})
		added.append(pid)
	zone.status = "cleared"
	sim.state.erase("clearing")
	for p in sim.state.residents:
		if p.alive and str(p.get("site_id","")) == CLEARING_ID: p.site_id = ""
	sim.log_fact("clearing_done",{"zone":zone.id,"plots":added,"yields":gathered,"day":day})

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	var works: Dictionary = state.get("clearing",{})
	if works.is_empty(): return issues
	if int(works.get("work",0)) <= 0 or int(works.get("done",-1)) < 0:
		issues.append("Invalid clearing works")
	var found: bool = false
	for zone in state.get("map",{}).get("wilds",[]):
		if zone.id == works.get("zone","") and zone.status == "clearing": found = true
	var outer: Dictionary = state.get("map",{}).get("outer",{})
	if not outer.is_empty() and outer.id == works.get("zone","") and outer.status in ["clearing","walling"]: found = true
	if not found: issues.append("Clearing works without their zone")
	return issues
