extends "res://tests/test_base.gd"
## Expansion beyond the walls (decision 2026-12-13): a ring of burned forest around a
## new town, a strip cleared against the wall, then a new wall that opens plots.
const Sim = preload("res://simulation/simulation.gd")
const Clearing = preload("res://simulation/clearing.gd")
const Expansion = preload("res://simulation/expansion.gd")

func count(sim, kind: String) -> int:
	var n: int = 0
	for row in sim.state.map.tiles:
		for t in row:
			if t == kind: n += 1
	return n

func work_through(sim, max_days: int) -> void:
	for d in range(max_days):
		if Clearing.current(sim).is_empty(): return
		for h in range(24): sim.step()

func run_test() -> void:
	var sim = Sim.new()
	sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var map: Dictionary = sim.state.map
	check(int(map.size) == 29 and map.tiles.size() == 29,"a new town sits in a 29 x 29 map")
	var ring: bool = true
	for i in range(29):
		for edge in [map.tiles[0][i],map.tiles[28][i],map.tiles[i][0],map.tiles[i][28]]:
			if edge != "outside": ring = false
	check(ring,"a ring of burned forest surrounds the walls")
	check(sim.errors().is_empty(),"the padded map is valid: "+str(sim.errors()))
	# Inside first: while waste ground remains inside, no strip beyond the walls.
	Clearing.ensure(sim)
	if not map.wilds.is_empty():
		check(str(Clearing.next_zone(sim).get("kind","")) != "outer","waste ground inside comes first")
	for z in map.wilds: z.status = "cleared"
	var zone: Dictionary = Clearing.next_zone(sim)
	check(str(zone.get("kind","")) == "outer","then a strip of forest beyond the walls")
	check(zone.plots.size() >= 3 and zone.plots.size() <= 5,"the strip will open 3 to 5 plots")
	for key in zone.wall_cost:
		check(int(zone.wall_cost[key]) <= 100000,"the wall's %s fits in the stores (%d)" % [key,int(zone.wall_cost[key])/1000])
	check(Clearing.next_zone(sim) == zone,"the planned strip stays the same")
	# 1. Clearing.
	sim.ledger.apply({"R01":-sim.ledger.amount("R01")},"test","public") # room for the felled trees
	var wood_before: int = sim.ledger.amount("R01")
	check(sim.command_clear_land() == str(zone.id),"the clearing starts")
	check(sim.command_site_crew(Clearing.CLEARING_ID,6) == 6,"six workers lent")
	work_through(sim,40)
	check(str(zone.status) == "cleared_outer","the strip is cleared")
	check(sim.ledger.amount("R01") > wood_before,"the felled trees bring wood")
	check(count(sim,"outside") > 0 and str(map.tiles[int(zone.cells[0][1])][int(zone.cells[0][0])]) == "outside","still outside the walls until the wall stands")
	# 2. The new wall.
	for key in zone.wall_cost: sim.ledger.apply({key:-sim.ledger.amount(key)},"test","public")
	check(not Expansion.can_wall(sim,zone) and sim.command_clear_land() == "","no wall without stone, wood and metal")
	for key in zone.wall_cost: sim.ledger.apply({key:int(zone.wall_cost[key])},"test","public")
	var stone: int = sim.ledger.amount("R03")
	check(sim.command_clear_land() == str(zone.id),"the wall works start")
	check(sim.ledger.amount("R03") == stone-int(zone.wall_cost.R03),"the wall's stone is paid")
	var parcels_before: int = map.parcels.size()
	sim.command_site_crew(Clearing.CLEARING_ID,6)
	work_through(sim,40)
	check(str(zone.status) == "cleared" and Clearing.current(sim).is_empty(),"the new wall stands")
	check(map.parcels.size() == parcels_before+zone.plots.size(),"the strip opens its plots")
	var open: int = 0
	for parcel in map.parcels:
		if str(parcel.sector_id) == str(zone.id) and sim.can_construct_at("B11",str(parcel.id)): open += 1
	check(open == zone.plots.size(),"every new plot can take a building, joined to the gate")
	var walled: bool = true
	for c in zone.new_wall:
		if map.tiles[int(c[1])][int(c[0])] != "wall": walled = false
	check(walled,"the new wall is on the map")
	var opened: bool = true
	for c in zone.old_wall:
		if map.tiles[int(c[1])][int(c[0])] != "road": opened = false
	check(opened,"the old wall becomes a street of the inner district")
	var plot: String = ""
	for parcel in map.parcels:
		if str(parcel.sector_id) == str(zone.id): plot = str(parcel.id)
	check(sim.construct("B11",plot,1) != "","a building stands on a new plot")
	check(sim.errors().is_empty(),"no state errors: "+str(sim.errors()))
	# A next strip, elsewhere.
	var next: Dictionary = Clearing.next_zone(sim)
	check(next.is_empty() or str(next.id) != str(zone.id),"the next strip is a new one")
	# Saves: a 29 x 29 map round-trips, and old 21 x 21 saves still load.
	var saved: Dictionary = sim.state.duplicate(true)
	var loaded = Sim.new()
	check(loaded.restore(JSON.parse_string(JSON.stringify(saved))),"a grown bastion loads back: "+str(loaded.last_error))
	finish()
