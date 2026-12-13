extends "res://tests/test_base.gd"

const Simulation = preload("res://simulation/simulation.gd")
const Setup = preload("res://simulation/bastion_setup.gd")
var failures := 0

func run_test() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ",message)

func check_layout(sim, population: int, expected_homes: Array) -> void:
	var prefix := "%s, pop %d: " % [sim.state.seed,population]
	var counts := {}
	var levels := []
	var vital := {}
	for building in sim.state.map.buildings:
		var id: String = building.definition_id
		counts[id] = counts.get(id,0)+1
		if id == "B02":
			levels.append(building.level)
		elif id in Setup.VITAL_IDS:
			vital[id] = building.level
		else:
			check(building.level == 1,prefix+id+" starts at level 1")
		if id not in ["B01","B02","B03","B04","B20"]:
			check(id in Setup.VITAL_IDS,prefix+id+" is mandatory vital infrastructure")
	for id in ["B01","B03","B20"]:
		check(counts.get(id,0) == 1,prefix+"exactly one "+id)
	check(levels == expected_homes,prefix+"workers' housing levels")
	for i in range(Setup.VITAL_IDS.size()):
		var id: String = Setup.VITAL_IDS[i]
		check(counts.get(id,0) == 1 and vital.get(id,0) == Setup.VITAL_LEVELS[population][i],prefix+"vital building "+id)
	check(sim.ledger.storage_capacity() == 1000000,prefix+"base storage (1000 units, v0.0.49q)")
	check(sim.ledger.storage_used() < sim.ledger.storage_capacity(),prefix+"initial stocks fit")
	check(sim.state.residents.size() == population,prefix+"resident count")
	var occupancy := {}
	for resident in sim.state.residents:
		check(not resident.home_id.is_empty() and resident.home_id == resident.inside_id,prefix+"resident starts housed")
		occupancy[resident.home_id] = occupancy.get(resident.home_id,0)+1
		var home: Dictionary = sim.agents.building_by_id(resident.home_id)
		check(home.get("definition_id","") == ("B03" if resident["class"] == "upper" else "B02"),prefix+"housing matches household")
		if not resident.work_id.is_empty():
			var work: Dictionary = sim.agents.building_by_id(resident.work_id)
			check(not work.is_empty() and int(resident.age) >= 18,prefix+"valid employment")
	for id in occupancy:
		check(int(occupancy[id]) <= sim.agents.resident_capacity(sim.agents.building_by_id(id)),prefix+"housing capacity")
	check(sim.errors().is_empty(),prefix+str(sim.errors()))

func run() -> void:
	var expected := {50:[1],75:[1,1,1],100:[2,1,1]} # v0.0.50: one B02 level I at 50
	for population in expected:
		for seed_value in range(24):
			var sim = Simulation.new()
			check(sim.new_game(seed_value,{"mode":"sandbox","population":population,"difficulty":"normal"}),"new game")
			check_layout(sim,population,expected[population])

	for population in expected:
		var previous_food := 0
		var previous_cash := 0
		var previous_map := {}
		for difficulty in ["hard","normal","easy"]:
			var sim = Simulation.new()
			check(sim.new_game(2026,{"mode":"sandbox","population":population,"difficulty":difficulty}),"new difficulty")
			check(int(sim.state.stocks[Simulation.FOOD]) > previous_food,"difficulty changes food")
			check(int(sim.state.money.public) > previous_cash,"difficulty changes treasury")
			if not previous_map.is_empty():
				check(sim.state.map == previous_map,"difficulty independent of map")
			previous_food = int(sim.state.stocks[Simulation.FOOD])
			previous_cash = int(sim.state.money.public)
			previous_map = sim.state.map.duplicate(true)
			check(sim.state.game_setup.difficulty == difficulty,"difficulty persisted")
			sim.register_towers({"tower_test":{"type":"tower","pos":Vector2(0,160)}})
			check(sim.state.map.buildings.size() == expected[population].size()+8,"tower slot adds no starting building")
			check(sim.can_construct_at("B22","tower_test"),"tower slot remains buildable")
			for hour in range(24*7):
				sim.step()
			# Immigration (v0.0.49e) changes the head count: survival means no death and an active game.
			check(sim.day() >= 8 and sim.state.status == "active" and int(sim.state.deaths) == 0,"seven-day start survives: %d / %s" % [population,difficulty])
			check(int(sim.state.last_daily_meals) > 0,"meals delivered from public stores")
			check(sim.errors().is_empty(),"running invariants "+str(sim.errors()))
			var restored = Simulation.new()
			var snapshot: Dictionary = JSON.parse_string(JSON.stringify(sim.snapshot()))
			check(restored.restore(snapshot),"save round-trip: "+restored.last_error)
			check(restored.state.game_setup == snapshot.game_setup,"setup survives restore")
	var sim = Simulation.new()
	check(not sim.new_game(1,{"mode":"sandbox","population":120}),"reject unsupported population")
	check(not sim.new_game(1,{"mode":"sandbox","difficulty":"unknown"}),"reject unsupported difficulty")
	print("BASTION SETUP: ",failures," failures")
	quit(1 if failures else 0)
