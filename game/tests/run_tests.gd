extends "res://tests/test_base.gd"
const Simulation = preload("res://simulation/simulation.gd")

func run_test() -> void:
	call_deferred("run")

func check(condition: bool, name: String) -> void:
	if condition:
		passed += 1
		print("PASS ",name)
	else:
		failed += 1
		printerr("FAIL ",name)

func canonical(data: Dictionary) -> String:
	# JSON round trip normalizes ints/floats to the same representation.
	return JSON.stringify(JSON.parse_string(JSON.stringify(data,"",true,true)),"",true,true)

func average(sim, key: String) -> float:
	var sum: float = 0.0
	var count: int = 0
	for p in sim.state.residents:
		if p.alive:
			sum += float(p[key])
			count += 1
	return sum/maxi(1,count)

func run() -> void:
	print("SOUPIR Beyond Survival v0.0.21b | Godot ",Engine.get_version_info().string)
	var sim = Simulation.new()
	if not sim.new_game(20261207):
		printerr("Cannot initialize: ",sim.last_error)
		quit(1)
		return
	check(sim.catalog.data.occupations.size()==39,"39 occupation identifiers")
	check(sim.catalog.data.skills.size()==32,"32 inherited skill identifiers")
	check(sim.catalog.data.buildings.size()==45,"45 building types")
	check(sim.state.residents.size()==60,"60 persistent residents")
	check(sim.state.households.size()==20,"20 households")
	var counts = [0,0,0]
	for p in sim.state.residents:
		counts[0 if int(p.age)<12 else (1 if int(p.age)<18 else 2)] += 1
	check(counts==[10,7,43],"10 children, 7 adolescents, 43 adults")
	check(sim.errors().is_empty(),"initial invariants")
	var tower_sim = Simulation.new()
	tower_sim.new_game(20261207)
	var tiles_before: Array = tower_sim.state.map.tiles.duplicate(true)
	tower_sim.register_towers({"tower_test":{"type":"tower","pos":Vector2(0,160)}})
	check(not tower_sim.agents.building_by_id("tower_test").is_empty(),"tower registered as building")
	check(tower_sim.errors().is_empty(),"tower topology valid")
	for i in range(12):
		tower_sim.step()
	check(tower_sim.demolish("tower_test"),"tower demolition")
	check(tower_sim.state.map.tiles == tiles_before,"tower demolition preserves terrain")
	check(tower_sim.errors().is_empty(),"tower demolition clears references")
	check(tower_sim.construct("B22","tower_test",3) == "tower_test","rebuild tower on vacant slot")
	check(tower_sim.agents.total_jobs(tower_sim.agents.building_by_id("tower_test")) == 12,"level three tower capacity (catalogue 5/8/12 guards)")
	check(tower_sim.construct("B22","tower_test",1) == "","reject occupied tower slot")
	check(tower_sim.state.map.tiles == tiles_before,"tower rebuild preserves terrain")
	check(tower_sim.agents.resident_capacity({"definition_id":"B02","level":3}) == 60,"level three housing capacity (38/40/60)")
	var unique_sim = Simulation.new()
	unique_sim.new_game(20261207)
	check(unique_sim.unique_building_exists("B01"),"initial council counts toward unique limit")
	for definition_id in ["B23","B24","B25","B26","B27"]:
		var first: String = ""
		var plot: String = ""
		for parcel in unique_sim.state.map.parcels:
			if unique_sim.can_construct_at(definition_id,str(parcel.id),1):
				plot = str(parcel.id)
				first = unique_sim.construct(definition_id,plot,1)
				break
		check(first != "","construct unique institution "+definition_id)
		if first.is_empty():
			continue
		var before: String = canonical(unique_sim.snapshot())
		var blocked: bool = true
		for parcel in unique_sim.state.map.parcels:
			blocked = blocked and not unique_sim.can_construct_at(definition_id,str(parcel.id),3)
			blocked = blocked and unique_sim.construct(definition_id,str(parcel.id),3) == ""
		check(blocked and canonical(unique_sim.snapshot()) == before,"duplicate rejected atomically "+definition_id)
		check(unique_sim.demolish(first),"demolish unique institution "+definition_id)
		check(not unique_sim.unique_building_exists(definition_id),"unique limit released "+definition_id)
		var rebuilt: String = unique_sim.construct(definition_id,plot,3)
		check(rebuilt != "","rebuild unique institution at level three "+definition_id)
		if not rebuilt.is_empty():
			unique_sim.demolish(rebuilt)
	var routine = Simulation.new()
	routine.new_game(20261207)
	var all_home: bool = true
	for p in routine.state.residents:
		all_home = all_home and p.inside_id == p.home_id
	check(all_home,"residents start inside their own homes")
	var saw_walk: bool = false
	var saw_meal: bool = false
	var saw_work: bool = false
	var saw_rest: bool = false
	var valid_interiors: bool = true
	for i in range(48):
		routine.step()
		valid_interiors = valid_interiors and routine.errors().is_empty()
		for p in routine.state.residents:
			if not p.alive:
				continue
			saw_walk = saw_walk or routine.visual_paths.get(p.id,[]).size() > 1
			saw_meal = saw_meal or (p.activity == "meal" and p.inside_id == routine.agents.building_for("B10").id)
			saw_work = saw_work or (p.activity == "work" and p.inside_id == p.work_id)
			saw_rest = saw_rest or (p.activity == "rest" and p.inside_id == p.home_id)
	check(saw_walk and saw_meal and saw_work and saw_rest,"daily routine includes travel, meals, work and home rest")
	check(valid_interiors,"interior occupancy invariants over 48 hours")
	var dynamic = Simulation.new()
	dynamic.new_game(20261207)
	var market: String = ""
	for parcel in dynamic.state.map.parcels:
		if parcel.building_id == "":
			market = dynamic.construct("B19",parcel.id)
			if market != "":
				break
	check(market != "","construct accessible market")
	var visited: bool = false
	for i in range(48):
		dynamic.step()
		for p in dynamic.state.residents:
			visited = visited or (market != "" and p.inside_id == market)
	check(visited,"new market receives real residents")
	check(dynamic.demolish(market),"demolish occupied or assigned building")
	check(dynamic.errors().is_empty(),"demolition clears stale references")
	var homes: Array = []
	for b in dynamic.state.map.buildings:
		if b.definition_id in ["B02","B03"]:
			homes.append(b.id)
	for id in homes:
		dynamic.demolish(id)
	dynamic.step()
	check(dynamic.errors().is_empty(),"homeless residents remain valid")
	var good_seeds: int = 0
	var organic_seeds: int = 0
	for seed_value in range(100):
		var probe = Simulation.new()
		if probe.new_game(seed_value) and probe.errors().is_empty():
			good_seeds += 1
			if str(probe.state.map.get("layout", "")).begins_with("organic_"):
				organic_seeds += 1
	check(good_seeds==100,"100 seeded layouts and populations valid")
	check(organic_seeds==100,"100 seeds use organic layouts without fallback")
	var same = Simulation.new()
	same.new_game(20261207)
	check(canonical(sim.snapshot())==canonical(same.snapshot()),"same seed reproduces initial state")
	var other = Simulation.new()
	other.new_game(20261208)
	check(canonical(sim.state.map)!=canonical(other.state.map),"different seed varies layout")
	var previous: String = canonical(sim.snapshot())
	check(not sim.ledger.apply({Simulation.FOOD:-999999},"invalid"),"reject negative stock")
	check(canonical(sim.snapshot())==previous,"rejected stock operation is atomic")
	check(not sim.command_ration(7),"reject invalid ration")
	check(canonical(sim.snapshot())==previous,"rejected command has no effects")
	var normal = Simulation.new()
	var limited = Simulation.new()
	normal.new_game(711)
	limited.new_game(711)
	limited.command_ration(2)
	check(int(limited.state.tick)==6,"ration law changes without advancing time")
	var valid_hours: int = 0
	for i in range(72):
		normal.step()
		limited.step()
		if normal.errors().is_empty() and limited.errors().is_empty():
			valid_hours += 1
	check(valid_hours==72,"invariants preserved over 72 hours in two runs")
	check(average(normal,"satiety")>average(limited,"satiety"),"reduced rations cause actual hunger")
	check(average(normal,"support")>average(limited,"support"),"reduced rations cause political consequences")
	check(int(normal.state.last_daily_flows[Simulation.FOOD]["out"])>int(limited.state.last_daily_flows[Simulation.FOOD]["out"]),"reduced rations consume less food")
	check(int(normal.state.transaction_seq)>0,"real physical transactions")
	check(normal.overview().alive==60,"normal ration short-run viability")
	var round_trip = JSON.parse_string(JSON.stringify(normal.snapshot(),"",true,true))
	var restored = Simulation.new()
	check(restored.restore(round_trip),"restore JSON snapshot")
	if not restored.state.is_empty():
		check(canonical(normal.snapshot())==canonical(restored.snapshot()),"restored snapshot matches")
		for i in range(36):
			normal.step()
			restored.step()
		check(canonical(normal.snapshot())==canonical(restored.snapshot()),"restore and uninterrupted simulation agree")
	var invalid: Dictionary = normal.snapshot()
	invalid.stocks[Simulation.FOOD] = -1
	var corrupt = Simulation.new()
	check(not corrupt.restore(invalid),"reject corrupt stock save")
	# Force a terminal condition in an isolated test fixture (not a player command).
	var terminal = Simulation.new()
	terminal.new_game(6)
	# The leader is the player: a separate profile, not a resident, so it cannot die.
	check(terminal.state.player is Dictionary and not str(terminal.state.player.name).is_empty() and not terminal.state.has("leader_id"),"leader is a separate player profile")
	for i in range(48): terminal.step()
	check(terminal.state.status=="active","the run continues whatever happens to residents")
	# Older saves stored the leader as a resident (possibly dead): migrate them.
	var old_save: Dictionary = terminal.snapshot()
	var body: Dictionary = old_save.residents[0]
	body.alive = false
	body.leader_traits = ["robust"]
	old_save.leader_id = body.id
	old_save.erase("player")
	old_save.status = "defeat"
	old_save.deaths = int(old_save.deaths)+1
	var migrated = Simulation.new()
	check(migrated.restore(JSON.parse_string(JSON.stringify(old_save))),"old leader save migrates: "+migrated.last_error)
	check(migrated.state.residents.size()==old_save.residents.size()-1 and migrated.state.player.name==body.name and migrated.state.player.leader_traits==["robust"],"old leader becomes the player profile")
	check(migrated.state.status=="active" and not migrated.state.money.has(str(body.id)),"run lost to the old leader death reopens")
	terminal.lose_power("revolution")
	check(terminal.state.status=="defeat" and str(terminal.state.defeat_reason)=="revolution","losing power ends the run")
	var end_tick: int = int(terminal.state.tick)
	check(not terminal.step() and int(terminal.state.tick)==end_tick,"terminal state freezes clock")
	check(terminal.errors().is_empty(),"death remains in persistent register")
	print("RESULT: ",passed," PASS / ",failed," FAIL")
	quit(0 if failed==0 else 1)
