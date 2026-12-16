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
		# Charismatic and lower-district past add support; drinking rumours take 3 back.
		check(int(r.support)==maxi(0,mini(100,int(b.support)+(10 if r["class"]=="popular" else 5))-3),"support "+str(i))
	var restored = Simulation.new()
	check(restored.restore(sim.snapshot()),"restore")
	check(restored.state.player.leader_traits==p.leader_traits,"restore traits")
	# A new game opens on the welcome letter: three choices, no council vote.
	var Ev = Simulation.Events
	check(str(Ev.pending(sim).get("id",""))=="welcome","welcome opens a new game")
	var welcome: Dictionary = Ev.describe(sim,"fr")
	check(welcome.options.size()==3 and not bool(welcome.council),"welcome choices without council")
	check(not "{" in str(welcome.body) and str(welcome.body).begins_with("Cher dirigeant") and not "—" in str(welcome.body),"welcome spoken directly, unsigned")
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
	main.begin_scenario("S03")
	main.advance_setup()
	check(not main.setup_background.disabled,"a scenario leaves the leader free")
	main.randomize_leader_profile()
	check(main.setup_draft.seed == "3103","random keeps the scenario's locks")
	# Every trait and every past that can be chosen now has a real effect (2026-12-16).
	for row in Profiles.data().traits: check(bool(row.active),"trait has an effect: "+str(row.id))
	for row in Profiles.data().backgrounds:
		if bool(row.available): check(bool(row.active),"past has an effect: "+str(row.id))
	var LE = load("res://simulation/leader_effects.gd")
	var st := {"player":{"background":"cook","leader_traits":["inventive","empathetic","resolute","lucky","reckless"]}}
	check(is_equal_approx(LE.work(st,"B10"),1.05) and is_equal_approx(LE.work(st,"B12"),1.0),"cook works the kitchen")
	check(is_equal_approx(LE.research(st),1.10),"inventive science")
	check(LE.anger(st,8) == 6 and LE.anger(st,-4) == -4,"empathetic anger")
	check(LE.refusal(st,8) == 4,"resolute refusal")
	check(is_equal_approx(LE.expedition_risk(st,"harvest"),0.9*1.15),"lucky and reckless risk")
	var wary = Simulation.new()
	wary.new_game(2026,{"background":"drifter","leader_traits":["wary","opportunistic"]})
	var plain = Simulation.new()
	plain.new_game(2026,{"background":"gatherer"})
	check(int(wary.state.council.advisors[0].trust) == int(plain.state.council.advisors[0].trust)-5,"wary: advisors start warier")
	check(float(wary.state.economy.relations.mafia) == float(plain.state.economy.relations.mafia)+5.0,"opportunist: closer to the mafia")
	var newcomer: Dictionary = {"support":50}
	wary.agents.mark_newcomer(newcomer)
	check(int(newcomer.support) == 55,"drifter: newcomers trust the leader")
	var gambler = Simulation.new()
	gambler.new_game(2026,{"background":"gatherer","leader_traits":["gambler"]})
	var paid: int = 0
	for d in range(7,7*40,7):
		var before: int = gambler.economy.balance("public")
		LE.weekly(gambler,d)
		if gambler.economy.balance("public") < before: paid += 1
	check(paid > 0 and paid < 39,"gambler: debts some weeks (%d / 39)" % paid)
	print("LEADER PROFILE: ",failures," failures")
	quit(1 if failures else 0)
