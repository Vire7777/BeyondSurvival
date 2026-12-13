extends "res://tests/test_base.gd"
const Profiles = preload("res://simulation/leader_profiles.gd")
const Simulation = preload("res://simulation/simulation.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL "+message)
func run_test() -> void:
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
	# The leader is the player profile (state.player), never a resident.
	var p: Dictionary = sim.state.player
	check(p.leader_traits.size()==4 and p.background=="underclass","leader metadata")
	check(not p.has("health") and not p.has("id"),"player profile has no body")
	check(sim.state.residents.size()==base.state.residents.size(),"leader is not added to residents")
	check(float(sim.state.economy.relations.mafia)==55.0,"relations")
	for i in range(sim.state.residents.size()):
		var r: Dictionary = sim.state.residents[i]
		var b: Dictionary = base.state.residents[i]
		check(int(r.support)==mini(100,int(b.support)+(10 if r["class"]=="popular" else 5)),"support "+str(i))
	var restored = Simulation.new()
	check(restored.restore(sim.snapshot()),"restore")
	check(restored.state.player.leader_traits==p.leader_traits,"restore traits")
	# A new game opens on the eldest advisor's welcome: three choices, no council vote.
	var Ev = Simulation.Events
	check(str(Ev.pending(sim).get("id",""))=="welcome","welcome opens a new game")
	var welcome: Dictionary = Ev.describe(sim,"fr")
	var eldest: int = 0
	for a in Ev.advisors(sim): eldest = maxi(eldest,int(a.age))
	var speaker_age: int = -1
	for a in Ev.advisors(sim):
		if str(a.name)==str(Ev.pending(sim).data.speaker): speaker_age = int(a.age)
	check(speaker_age==eldest,"the eldest advisor speaks")
	check(welcome.options.size()==3 and not bool(welcome.council),"welcome choices without council")
	check(not "{" in str(welcome.body) and str(welcome.body).contains(str(Ev.pending(sim).data.speaker)),"welcome text filled")
	check(str(Ev.pending(restored).get("id",""))=="welcome","welcome survives a save")
	check(sim.command_event_choice("walk") and Ev.pending(sim).is_empty(),"welcome answered")
	check(Ev.outcome_text(sim,"fr")=="","welcome has no report")
	var debug_game = Simulation.new()
	debug_game.new_game(2026,{"mode":"debug","population":60})
	check(Ev.pending(debug_game).is_empty(),"no welcome in debug mode")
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
