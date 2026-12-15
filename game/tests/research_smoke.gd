extends "res://tests/test_base.gd"
# Research (2026-12-14): a tree by domain, researchers, locked buildings, plans found
# on expeditions and the discovery letter.
const Research = preload("res://simulation/research.gd")

func run_test() -> void:
	call_deferred("run")

func free_plot(sim, def: String) -> String:
	for parcel in sim.state.map.parcels:
		if parcel.building_id == "" and sim.can_construct_at(def,str(parcel.id)): return str(parcel.id)
	return ""

func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	await process_frame
	var sim = preload("res://simulation/simulation.gd").new()
	sim.new_game(4242,{"mode":"sandbox","population":50,"difficulty":"normal"})
	main.enter_game(sim)
	await process_frame
	var s: Dictionary = sim.state
	check(Research.techs().size() >= 20,"the tree holds the technologies")
	check(sim.player_may_build("B02") and sim.player_may_build("B06") and sim.player_may_build("B41") and sim.player_may_build("B16"),"housing, water, the Passeur relay and the repair workshop are open from the start")
	check(not sim.player_may_build("B12") and not sim.player_may_build("B35"),"the forge and the laboratory wait for research")
	check(sim.player_may_build("B23") == false,"faith buildings still come only through events")
	var plot: String = free_plot(sim,"B12")
	check(plot != "" and sim.command_build("B12",plot) == "","building a locked forge is refused")
	check(not Research.allows(s,"B08",3) and Research.allows(s,"B08",2),"level 3 of a starting building waits for research, level 2 does not")
	check(not sim.command_research("T14"),"a technology whose prerequisite is unknown cannot be chosen")
	check(sim.command_research("T10"),"the leader chooses the forge's metallurgy")
	# A day of work: the Council house alone gives its clerks' points.
	for h in range(24):
		sim.step()
	check(float(s.research.points_yesterday) > 1.0,"the Council house studies a little every day")
	check(s.research.sources.keys().any(func(k): return sim.agents.building_by_id(str(k)).definition_id == "B01"),"its clerks earn the points while they work")
	check(Research.progress(s,"T10") > 1.0,"the points go to the technology in progress")
	check(Research.days_left(s,"T10") > 0,"the days left are estimated")
	s.research.progress.T10 = 59.0
	for h in range(24):
		if not sim.Events.pending(sim).is_empty(): sim.Events.resolve(sim,str(sim.Events.options(sim)[0].id),true)
		sim.step()
	check(Research.known(s,"T10") and str(s.research.current) == "","the technology is discovered when its cost is reached")
	check(sim.player_may_build("B12"),"the forge can now be built")
	check(s.history.any(func(f): return f.kind == "research_done"),"the discovery is written in the journal")
	var announced: bool = str(s.events.get("notice",{}).get("event","")) == "research" or s.research.get("to_announce",[]).has("T10")
	check(announced,"a letter announces the discovery")
	check(main.discovery_text("T10").contains("Forge"),"the letter says what can now be built")
	# Plans from a dig: kept when no research runs, then spent on the next one.
	var rng := RandomNumberGenerator.new()
	var found: int = 0
	for seed_value in range(200):
		rng.seed = seed_value
		found = Research.expedition_find(sim,"dig",rng)
		if found > 0: break
	check(found == 25 and float(s.research.get("banked",0.0)) == 25.0,"plans found with no research under way are kept")
	sim.command_research("T14")
	check(Research.progress(s,"T14") >= 25.0 and float(s.research.banked) == 0.0,"kept plans go to the next research")
	check(Research.expedition_find(sim,"harvest",rng) == 0,"a harvest brings no plans")
	# The research page lists the whole tree.
	main.management.update_research()
	check(main.management.tables.research.get_root().get_child_count() == Research.techs().size(),"the research page lists every technology")
	# A bigger start knows the technologies of the buildings it already has.
	var big = preload("res://simulation/simulation.gd").new()
	big.new_game(77,{"mode":"sandbox","population":100,"difficulty":"normal"})
	var standing: Array = big.state.map.buildings.map(func(b): return str(b.definition_id))
	var ok := true
	for def in standing:
		if not Research.allows(big.state,def): ok = false
	check(ok,"every building standing at the start can be built again")
	var dbg = preload("res://simulation/simulation.gd").new()
	dbg.new_game(5,{"mode":"debug","population":60,"difficulty":"normal","bastion_name":"DEBUG","leader_name":"Debug","age":35,"gender":"male","background":"gatherer"})
	check(Research.allows(dbg.state,"B35") and Research.allows(dbg.state,"B08",3),"DEBUG opens everything")
	finish()
