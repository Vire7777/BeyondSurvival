extends RefCounted
# Expansion beyond the walls (decision 2026-12-13): once the waste ground inside the
# walls is used up, the bastion grows outward, one strip of burned forest at a time.
#   1. Clearing: workers fell the burned trees against the wall (person-days, like any
#      clearing), which yields mostly wood, some stone and metal.
#   2. The new wall: the Council pays stone, wood and metal and the workers raise a new
#      section of wall around the cleared strip. The old wall there comes down and
#      becomes a street of the inner district; the strip opens 3 to 5 plots.
# The player does not choose the strip: the game takes the next one (seeded). Since
# v0.0.106 a new town sits in a 29 x 29 map with a ring of 4 cells of burned forest;
# the gate side stays as it is. Older 21 x 21 maps have almost no room to grow.

const DEPTH := 6
const MIN_PLOTS := 3
const MAX_PLOTS := 5
const SECTORS := 6
const GATE_CLEARANCE := 4
# Per plot: wood (main), stone and metal recovered from the strip.
const YIELDS := {"R01":[10,16],"R03":[2,5],"R02":[1,3]}
# The new wall, per wall cell: materials (units) and person-days.
const WALL_COST := {"R03":2,"R01":1,"R02":1}
const WALL_WORK := 2
const DIRS4 := [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]

static func tile(tiles: Array, n: int, p: Vector2i) -> String:
	if p.x < 0 or p.y < 0 or p.x >= n or p.y >= n: return "outside"
	return str(tiles[p.y][p.x])

static func near_outside(tiles: Array, n: int, p: Vector2i) -> bool:
	for dy in [-1,0,1]:
		for dx in [-1,0,1]:
			if dx == 0 and dy == 0: continue
			if tile(tiles,n,p+Vector2i(dx,dy)) == "outside": return true
	return false

static func copy_tiles(map: Dictionary) -> Array:
	var out: Array = []
	for row in map.tiles: out.append(row.duplicate())
	return out

static func connected_roads(tiles: Array, n: int, gate: Vector2i) -> Dictionary:
	var seen: Dictionary = {gate:true}
	var queue: Array = [gate]
	var i: int = 0
	while i < queue.size():
		var c: Vector2i = queue[i]
		i += 1
		for d in DIRS4:
			var q: Vector2i = c+d
			if seen.has(q) or not tile(tiles,n,q) in ["road","gate"]: continue
			seen[q] = true
			queue.append(q)
	return seen

# Plans the next strip from the current map, or {} when none can open 3 plots.
static func plan(sim) -> Dictionary:
	var map: Dictionary = sim.state.map
	var n: int = int(map.size)
	var gate := Vector2i(int(map.gate[0]),int(map.gate[1]))
	var center := Vector2(float(n-1)/2.0,float(n-1)/2.0)
	var by_sector: Dictionary = {}
	for y in range(n):
		for x in range(n):
			var p := Vector2i(x,y)
			if tile(map.tiles,n,p) != "outside": continue
			if maxi(absi(p.x-gate.x),absi(p.y-gate.y)) <= GATE_CLEARANCE: continue
			var touches: bool = false
			for d in DIRS4:
				if tile(map.tiles,n,p+d) == "wall": touches = true
			if not touches: continue
			var angle: float = fposmod(atan2(float(y)-center.y,float(x)-center.x),TAU)
			var s: int = int(angle/TAU*SECTORS) % SECTORS
			if not by_sector.has(s): by_sector[s] = []
			by_sector[s].append(p)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(str(sim.state.seed).hash())*17+int(map.get("expansions",0))*101+5
	var order: Array = by_sector.keys()
	order.sort()
	for i in range(order.size()-1,0,-1):
		var j: int = rng.randi_range(0,i)
		var t = order[i]
		order[i] = order[j]
		order[j] = t
	for s in order:
		var zone: Dictionary = plan_sector(sim,by_sector[s],int(s),rng)
		if not zone.is_empty(): return zone
	return {}

static func plan_sector(sim, frontier: Array, sector: int, rng: RandomNumberGenerator) -> Dictionary:
	var map: Dictionary = sim.state.map
	var n: int = int(map.size)
	var gate := Vector2i(int(map.gate[0]),int(map.gate[1]))
	var center := Vector2(float(n-1)/2.0,float(n-1)/2.0)
	# The strip: outside cells of this sector within DEPTH of the wall.
	var strip: Dictionary = {}
	var queue: Array = []
	for p in frontier:
		strip[p] = 1
		queue.append(p)
	var i: int = 0
	while i < queue.size():
		var c: Vector2i = queue[i]
		i += 1
		if int(strip[c]) >= DEPTH: continue
		for d in DIRS4:
			var q: Vector2i = c+d
			if strip.has(q) or q.x < 0 or q.y < 0 or q.x >= n or q.y >= n or tile(map.tiles,n,q) != "outside": continue
			if maxi(absi(q.x-gate.x),absi(q.y-gate.y)) <= GATE_CLEARANCE: continue
			var angle: float = fposmod(atan2(float(q.y)-center.y,float(q.x)-center.x),TAU)
			if int(angle/TAU*SECTORS) % SECTORS != sector: continue
			strip[q] = int(strip[c])+1
			queue.append(q)
	# Dry run of the new wall on a copy of the map.
	var tiles: Array = copy_tiles(map)
	for p in strip: tiles[p.y][p.x] = "ground"
	var new_wall: Array = []
	for p in strip:
		if p.x == 0 or p.y == 0 or p.x == n-1 or p.y == n-1 or near_outside(tiles,n,p):
			tiles[p.y][p.x] = "wall"
			new_wall.append([p.x,p.y])
	var old_wall: Array = []
	for y in range(n):
		for x in range(n):
			var p := Vector2i(x,y)
			if tile(map.tiles,n,p) == "wall" and not near_outside(tiles,n,p) and p.x > 0 and p.y > 0 and p.x < n-1 and p.y < n-1:
				tiles[y][x] = "road"
				old_wall.append([x,y])
	# Plots: 2 x 2 blocks of new ground, each with a street on its left joined to the gate.
	var used: Dictionary = {}
	for parcel in map.parcels:
		for dy in range(2):
			for dx in range(2): used[Vector2i(int(parcel.pos[0])+dx,int(parcel.pos[1])+dy)] = true
	var plots: Array = []
	var streets: Array = []
	var wanted: int = rng.randi_range(MIN_PLOTS,MAX_PLOTS)
	for attempt in range(4):
		var roads: Dictionary = connected_roads(tiles,n,gate)
		for y in range(n-1):
			for x in range(1,n-1):
				if plots.size() >= wanted: break
				var cells: Array = [Vector2i(x,y),Vector2i(x+1,y),Vector2i(x,y+1),Vector2i(x+1,y+1)]
				var fits: bool = true
				var fresh: bool = false
				for c in cells:
					if tile(tiles,n,c) != "ground" or used.has(c): fits = false; break
					if strip.has(c): fresh = true
				if not fits or not fresh: continue
				var entry := Vector2i(x-1,y)
				if not roads.has(entry):
					var way: Array = street_to(tiles,n,entry,roads,used,cells)
					if way.is_empty(): continue
					for c in way:
						tiles[c.y][c.x] = "road"
						roads[c] = true
						streets.append([c.x,c.y])
						used[c] = true
				for c in cells: used[c] = true
				plots.append([x,y])
		if plots.size() >= wanted: break
	if plots.size() < MIN_PLOTS: return {}
	var cells: Array = []
	for p in strip: cells.append([p.x,p.y])
	var yields: Dictionary = {}
	for key in YIELDS:
		yields[key] = rng.randi_range(int(YIELDS[key][0]),int(YIELDS[key][1]))*plots.size()*1000
	var wall_cost: Dictionary = {}
	for key in WALL_COST: wall_cost[key] = int(WALL_COST[key])*new_wall.size()*1000
	var number: int = int(map.get("expansions",0))+1
	return {"id":"outer_%d" % number,"kind":"outer","sector":sector,"cells":cells,"new_wall":new_wall,"old_wall":old_wall,"streets":streets,"plots":plots,
		"work":10+6*plots.size()+rng.randi_range(0,10),"yields":yields,"wall_cost":wall_cost,"wall_work":WALL_WORK*new_wall.size(),"status":"wild"}

# A short street (at most 4 cells of free ground) from a plot's entry to the streets
# joined to the gate; [] when there is none.
static func street_to(tiles: Array, n: int, entry: Vector2i, roads: Dictionary, used: Dictionary, plot: Array) -> Array:
	if tile(tiles,n,entry) != "ground" or used.has(entry) or plot.has(entry): return []
	var back: Dictionary = {entry:entry}
	var depth: Dictionary = {entry:1}
	var queue: Array = [entry]
	var i: int = 0
	while i < queue.size():
		var c: Vector2i = queue[i]
		i += 1
		for d in DIRS4:
			if roads.has(c+d):
				var way: Array = []
				var k: Vector2i = c
				while true:
					way.append(k)
					if back[k] == k: break
					k = back[k]
				return way
		if int(depth[c]) >= 4: continue
		for d in DIRS4:
			var q: Vector2i = c+d
			if back.has(q) or tile(tiles,n,q) != "ground" or used.has(q) or plot.has(q): continue
			back[q] = c
			depth[q] = int(depth[c])+1
			queue.append(q)
	return []

# The strip is cleared: its resources are gathered, the forest is gone, the wall remains
# to be built.
static func cleared(sim, zone: Dictionary) -> Dictionary:
	var gathered: Dictionary = {}
	for key in zone.yields:
		var amount: int = mini(int(zone.yields[key]),sim.ledger.room(key))
		if amount > 0 and sim.ledger.apply({key:amount},"clearing","public"): gathered[key] = amount
	zone.status = "cleared_outer"
	return gathered

static func can_wall(sim, zone: Dictionary) -> bool:
	for key in zone.wall_cost:
		if sim.ledger.amount(key) < int(zone.wall_cost[key]): return false
	return true

static func pay_wall(sim, zone: Dictionary) -> bool:
	if not can_wall(sim,zone): return false
	var cost: Dictionary = {}
	for key in zone.wall_cost: cost[key] = -int(zone.wall_cost[key])
	return sim.ledger.apply(cost,"construction","public")

# The new wall stands: the map grows and the plots open.
static func enclose(sim, zone: Dictionary) -> Array:
	var map: Dictionary = sim.state.map
	for c in zone.cells: map.tiles[int(c[1])][int(c[0])] = "ground"
	for c in zone.new_wall: map.tiles[int(c[1])][int(c[0])] = "wall"
	for c in zone.old_wall: map.tiles[int(c[1])][int(c[0])] = "road"
	for c in zone.streets: map.tiles[int(c[1])][int(c[0])] = "road"
	sim.town.rebuild(map)
	var taken: Dictionary = {}
	for parcel in map.parcels: taken[str(parcel.id)] = true
	var added: Array = []
	var k: int = map.parcels.size()
	for pos in zone.plots:
		k += 1
		while taken.has("parcel_%02d" % k): k += 1
		var pid: String = "parcel_%02d" % k
		taken[pid] = true
		map.parcels.append({"id":pid,"pos":pos.duplicate(),"building_id":"","sector_id":str(zone.id)})
		added.append(pid)
	map.expansions = int(map.get("expansions",0))+1
	zone.status = "cleared"
	return added
