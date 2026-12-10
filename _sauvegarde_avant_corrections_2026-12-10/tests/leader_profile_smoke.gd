extends SceneTree
const Profiles = preload("res://simulation/leader_profiles.gd")
const Simulation = preload("res://simulation/simulation.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL "+message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	check(Profiles.data().backgrounds.size()==28,"28 backgrounds")
	check(Profiles.data().traits.size()==22,"22 traits")
	check(not Profiles.valid(["robust","sickly"],"gatherer"),"conflict")
	check(not Profiles.valid(["inventive","lucky","charismatic"],"gatherer"),"budget")
	check(not Profiles.valid(["drinker","gambler","reckless"],"gatherer"),"flaw cap")
	check(not Profiles.valid([],"fungalFanatic"),"secret locked")
	check(not Profiles.valid(["robust","robust"],"gatherer"),"duplicate")
	var sim = Simulation.new()
	var base = Simulation.new()
	base.new_game(2026,{"background":"gatherer"})
	check(sim.new_game(2026,{"background":"underclass","leader_traits":["charismatic","diplomatic","robust","drinker"]}),"valid refunded budget")
	var p: Dictionary = sim.agents.person(sim.state.leader_id)
	var q: Dictionary = base.agents.person(base.state.leader_id)
	check(p.leader_traits.size()==4 and p.background=="underclass","leader metadata")
	check(int(p.health)==mini(100,int(q.health)+10),"health")
	check(float(sim.state.economy.relations.mafia)==55.0,"relations")
	check(is_equal_approx(float(p.economic_traits.alcohol),minf(1.0,float(q.economic_traits.alcohol)+0.5)),"preference")
	for i in range(sim.state.residents.size()):
		var r: Dictionary = sim.state.residents[i]
		var b: Dictionary = base.state.residents[i]
		check(int(r.support)==mini(100,int(b.support)+(10 if r["class"]=="popular" else 5)),"support "+str(i))
	var restored = Simulation.new()
	check(restored.restore(sim.snapshot()),"restore")
	check(restored.agents.person(restored.state.leader_id).leader_traits==p.leader_traits,"restore traits")
	var main = load("res://presentation/main.tscn").instantiate()
	root.size = Vector2i(1280,800)
	root.add_child(main)
	await process_frame
	main.begin_sandbox()
	main.advance_setup()
	await process_frame
	main.toggle_leader_trait(true,"robust")
	check("robust" in main.leader_traits,"UI select")
	check(main.trait_buttons.sickly.disabled,"UI conflict")
	main.remember_leader()
	main.show_setup()
	main.advance_setup()
	check(main.trait_buttons.robust.button_pressed,"UI retains choice")
	main.begin_pilot()
	main.advance_setup()
	check(main.setup_background.disabled,"scenario lock")
	main.randomize_leader_profile()
	check(main.leader_catalog.backgrounds[main.setup_background.selected].id=="gatherer","random respects lock")
	print("LEADER PROFILE: ",failures," failures")
	quit(1 if failures else 0)
