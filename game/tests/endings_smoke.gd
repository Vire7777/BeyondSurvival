extends "res://tests/test_base.gd"
# The end screen: every way to lose power has its own story, and the reign is summed up.
const Simulation = preload("res://simulation/simulation.gd")

func run_test() -> void:
	var endings: Dictionary = Simulation.Events.texts().get("endings",{})
	for reason in ["revolution_people","revolution_lower","revolution_guard","revolution_mafia","revolution_faith0","revolution_faith1","revolution_faith2","revolution_faith3","burners","abdication","default"]:
		var e: Dictionary = endings.get(reason,{})
		for lang in ["fr","en"]:
			check(str(e.get("title",{}).get(lang,"")) != "" and str(e.get("text",{}).get(lang,"")).length() > 60,"ending %s has its %s title and story" % [reason,lang])
		check(not "—" in str(e.get("text",{}).get("fr","")),"ending %s has no dash" % reason)
	var sim = Simulation.new()
	sim.new_game(733,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var start: int = int(sim.overview().alive)
	sim.command_event_choice("walk")
	for i in range(24*4): sim.step()
	sim.log_fact("birth",{"id":"x","name":"x"})
	sim.log_fact("insurrection",{"outcome":"held"})
	sim.log_fact("burner_assault",{"outcome":"held"})
	sim.lose_power("revolution_mafia")
	var s: Dictionary = sim.reign_summary()
	check(str(s.reason) == "revolution_mafia","the summary keeps why the reign ended")
	check(int(s.start_population) == start and int(s.peak) >= start,"start and peak population are counted")
	check(int(s.days) >= 4 and int(s.births) >= 1 and int(s.revolts_held) == 1 and int(s.assaults_held) == 1,"days, births and victories are counted")
	check(s.regimes is Array,"the summary lists what the bastion became")
	var again = Simulation.new()
	check(again.restore(JSON.parse_string(JSON.stringify(sim.state))) and int(again.state.reign.births) >= 1,"the reign survives a save")
	finish()
