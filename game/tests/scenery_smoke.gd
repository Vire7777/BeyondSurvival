extends "res://tests/test_base.gd"

const Sim = preload("res://simulation/simulation.gd")
const Scenery = preload("res://presentation/bastion_scenery.gd")

func run_test() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	var sim := Sim.new()
	sim.new_game(20261215,{"mode":"sandbox","population":50})
	main.enter_game(sim)
	main.set_view_mode(2)
	var view = main.map_view
	var state := sim.snapshot()
	var logged_homes: Dictionary = {}
	for household in state.households:
		logged_homes[household.id] = household.home_id
	check(tent_cells(view).is_empty(),"there are no permanent tents when every family is housed")
	check(view.scenery.fixtures.size() > 0,"the map still has permanent industrial scenery")
	check(clear_footprints(view,state.map),"the props keep land and routes clear")

	state.households[0].home_id = ""
	view.set_data(state,sim.catalog.data.buildings,{},false)
	var first := tent_cells(view)
	check(first.size() == 1,"one unhoused family has a tent")
	state.households[1].home_id = ""
	view.set_data(state,sim.catalog.data.buildings,{},false)
	check(tent_cells(view) == first,"two families share the same tent")
	state.households[2].home_id = ""
	view.set_data(state,sim.catalog.data.buildings,{},false)
	var extra := tent_cells(view)
	check(extra.size() == 2 and first[0] in extra,"a third family adds a second tent")
	check(clear_footprints(view,state.map),"tents keep constructible plots and traffic clear")

	# Plans are reserved even before the ground is turned into a buildable parcel.
	var old_site: Vector2i = first[0]
	state.map["wilds"] = [{"plots":[[old_site.x,old_site.y]]}]
	view.set_data(state,sim.catalog.data.buildings,{},false)
	check(not old_site in tent_cells(view) and clear_footprints(view,state.map),"a new plot reservation clears any scenery from its footprint")

	state.households[0].home_id = logged_homes[state.households[0].id]
	view.set_data(state,sim.catalog.data.buildings,{},false)
	check(tent_cells(view).size() == 1,"the second tent disappears after one family is housed")
	for resident in state.residents:
		if resident.household_id == state.households[1].id:
			resident.presence = "departed"
	state.households[2].home_id = logged_homes[state.households[2].id]
	view.set_data(state,sim.catalog.data.buildings,{},false)
	check(tent_cells(view).is_empty(),"departed families and housed families leave no tents")

	# A family without a home goes to sleep in its tent and comes out in the morning.
	var live: Dictionary = sim.state
	var sleeper: Dictionary = live.residents.filter(func(p): return p.alive and int(p.age) >= 18)[0]
	for h in live.households:
		if h.id == sleeper.household_id: h.home_id = ""
	for p in live.residents:
		if p.household_id == sleeper.household_id: p.home_id = ""
	view.set_data(sim.snapshot(),sim.catalog.data.buildings,{},false)
	var tent = view.scenery.household_tents.get(str(sleeper.household_id))
	check(tent != null,"a family without a home is given a tent")
	sleeper.activity = "rest"
	sleeper.inside_id = ""
	view.walks.erase(str(sleeper.id))
	view.camped.clear()
	view.begin_walking_hour(live,{})
	check(view.walking(str(sleeper.id)) and (view.walks[str(sleeper.id)].route.back() as Vector2) == Vector2(tent),"at bedtime the resident walks to his tent")
	for i in range(40): view.walk(1.0)
	check(not view.walking(str(sleeper.id)) and not view.resident_visible(sleeper),"asleep in the tent, he is out of sight")
	sleeper.activity = "work"
	view.begin_walking_hour(live,{})
	check(view.walking(str(sleeper.id)) and (view.walks[str(sleeper.id)].route[0] as Vector2) == Vector2(tent) and view.resident_visible(sleeper),"in the morning he comes out of his tent")

	# Scenery and tents never sit on a place where a building can go: parcels, the
	# wild plots still to clear and the strip planned beyond the walls (several maps).
	for setup in [[11,50],[222,75],[3333,100],[44444,50],[555555,75]]:
		var other := Sim.new()
		other.new_game(int(setup[0]),{"mode":"sandbox","population":int(setup[1])})
		Sim.Construction.Clearing.outer_zone(other)
		var snap: Dictionary = other.snapshot()
		for k in range(mini(6,snap.households.size())): snap.households[k].home_id = ""
		view.set_data(snap,other.catalog.data.buildings,{},true)
		var buildable := buildable_cells(snap.map)
		var bad := 0
		for item in view.static_items:
			if item.kind == "scenery" and buildable.has(item.cell): bad += 1
		check(bad == 0 and not tent_cells(view).is_empty(),"map %d: no prop or tent on a building place" % int(setup[0]))
	await process_frame
	finish()

# Every cell a building may occupy, computed from the simulation's own data.
func buildable_cells(map: Dictionary) -> Dictionary:
	var cells: Dictionary = {}
	var corners: Array = []
	for parcel in map.parcels: corners.append(parcel.pos)
	for zone in map.get("wilds",[]): corners.append_array(zone.get("plots",[]))
	corners.append_array(map.get("outer",{}).get("plots",[]))
	for pos in corners:
		for dy in range(2):
			for dx in range(2):
				cells[Vector2i(int(pos[0])+dx,int(pos[1])+dy)] = true
	return cells

func tent_cells(view) -> Array:
	return view.static_items.filter(func(item): return item.kind == "scenery" and item.asset == "shelter").map(func(item): return item.cell)

func clear_footprints(view, map: Dictionary) -> bool:
	var reserved := Scenery.reserved_cells(map)
	var used: Dictionary = {}
	for item in view.static_items:
		if item.kind != "scenery":
			continue
		var cell: Vector2i = item.cell
		if reserved.has(cell) or used.has(cell) or map.tiles[cell.y][cell.x] != "ground" or view.truck_route.crosses_prop(item.pos,0.24):
			return false
		used[cell] = true
	return true
