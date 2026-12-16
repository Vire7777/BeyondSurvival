extends "res://tests/test_base.gd"
# Scenarios (decision 2026-12-14): scripted starts, rules, letters, objectives,
# victory with stars, failure at the deadline, and free play after a victory.
const Simulation = preload("res://simulation/simulation.gd")
const Scenario = preload("res://simulation/scenario.gd")
const Society = preload("res://simulation/society.gd")
const Burners = preload("res://simulation/burners.gd")
const Events = preload("res://simulation/events.gd")
const Life = preload("res://simulation/partner_life.gd")
const Research = preload("res://simulation/research.gd")

func start(id: String):
	var sim = Simulation.new()
	var options: Dictionary = Scenario.start_options(id)
	var seed_value: int = int(options.seed)
	options.erase("seed")
	options.leader_name = "Test"
	check(sim.new_game(seed_value,options),"starts: "+id)
	return sim

# Jumps to a day and runs the scenario's daily check only.
func at(sim, d: int) -> void:
	sim.state.tick = d*24
	Scenario.daily(sim,d)

func run_test() -> void:
	check(Scenario.all().size() == 15,"fifteen scenarios")
	for spec in Scenario.all():
		var sim = start(str(spec.id))
		check(str(Events.pending(sim).get("id","")) == "scenario_letter","%s opens on its briefing" % spec.id)
		for lang in ["fr","en"]:
			var d: Dictionary = Events.describe(sim,lang)
			check(str(d.title) != "" and str(d.body).length() > 200 and d.options.size() == 1,"%s briefing text (%s)" % [spec.id,lang])
			check(Scenario.objective_lines(sim,lang).size() >= 4 and not Scenario.objective_lines(sim,lang)[0].contains("{"),"%s objectives listed (%s)" % [spec.id,lang])
			check(Scenario.say(spec.victory.text,lang) != "" and Scenario.say(spec.failure.text,lang) != "","%s endings (%s)" % [spec.id,lang])
		check(sim.command_event_choice("read") and Events.pending(sim).is_empty(),"%s briefing closes" % spec.id)
		check(sim.errors().is_empty(),"%s consistent: %s" % [spec.id,"; ".join(sim.errors())])
	# Rules applied at the start.
	var open = start("S08")
	check(not open.player_may_build("B41") and open.player_may_build("B15"),"Open gates: no relay")
	var starving = start("S11")
	check(float(starving.supply_report().food_days) <= 3.1,"The starving: three days of food (%.1f)" % float(starving.supply_report().food_days))
	check(float(starving.agents.building_for("B09").get("condition",100)) <= 45.0,"The starving: the insect manufactory is half ruined")
	var faith = start("S06")
	var adults: Array = faith.state.residents.filter(func(p): return p.alive and int(p.age) >= 16)
	check(adults.filter(func(p): return int(p.faith) == 3).size()*4 >= adults.size(),"New faith: a quarter of the adults follow the Flame")
	check(faith.player_may_build("B23") and faith.player_may_build("B27"),"New faith: assembly and chapel allowed")
	check(Scenario.shown_axes(faith.state) == ["faith"],"New faith: only the faith axis is shown")
	check(int(Burners.ensure(start("S14").state).relation) == 25,"Final tribute: hostile Burners")
	check(Scenario.event_factor(start("S02").state,"ash_storm") == 6.0,"Days of ash: storms six times as likely")
	var sandbox = Simulation.new()
	sandbox.new_game(9,{"mode":"sandbox","population":50,"difficulty":"normal"})
	check(Scenario.event_factor(sandbox.state,"ash_storm") == 1.0 and Scenario.objective_lines(sandbox,"fr").is_empty(),"sandbox: no scenario")
	# The announced war: no visit before day 89, then a stronger assault.
	var war = start("S01")
	war.command_event_choice("read")
	for d in [20,30,45]:
		war.state.tick = d*24
		Burners.daily(war,d)
	check(Burners.ensure(war.state).demand.is_empty() and Burners.ensure(war.state).assaults.is_empty(),"The war: no visit before the assault")
	at(war,30)
	check(str(Events.pending(war).get("id","")) == "scenario_letter" and str(Events.pending(war).data.letter) == "letter0","The war: the sixty-days letter")
	war.command_event_choice("read")
	war.state.tick = 89*24
	Burners.daily(war,89)
	var assault: Dictionary = Burners.ensure(war.state).assaults.back()
	check(bool(assault.scripted) and int(assault.attack) == int(round(Burners.strength(89,1)*2.0)),"The war: the announced assault, twice as strong")
	if war.state.status == "active":
		at(war,89)
		check(war.state.status == "victory" and str(war.state.scenario.result) == "won","The war: holding the assault wins")
	else:
		check(str(war.state.defeat_reason) == "burners","The war: an overrun bastion falls")
	# The age of merchants: a treasury held 7 days wins; stars from secondaries.
	var merchants = start("S03")
	merchants.command_event_choice("read")
	merchants.economy.transfer("external","public",200000,"test")
	for d in range(1,8): at(merchants,d)
	check(merchants.state.status == "victory","Merchants: 7 days of treasury win")
	check(int(merchants.state.scenario.stars) >= 1 and int(merchants.state.scenario.stars) <= 3 and merchants.state.scenario.secondary.size() == 3,"Merchants: stars counted")
	check(not merchants.step(),"Merchants: time stops on the victory screen")
	check(merchants.command_scenario_continue() and merchants.state.status == "active","Merchants: keep playing freely")
	check(Scenario.objective_lines(merchants,"fr").is_empty() and not Scenario.active(merchants.state),"Merchants: no more objective after victory")
	at(merchants,200)
	check(merchants.state.status == "active","Merchants: no deadline any more")
	check(merchants.step(),"Merchants: time runs again")
	# A missed deadline ends the run.
	var late = start("S03")
	late.command_event_choice("read")
	at(late,75)
	check(late.state.status == "defeat" and str(late.state.defeat_reason) == "scenario_failed","Merchants: the deadline is missed")
	# Council of shadows: the mafia's coup is a victory there, a defeat elsewhere.
	var shadows = start("S05")
	check(float(shadows.state.economy.influence.mafia) >= 25.0,"Shadows: the mafia starts with influence")
	shadows.lose_power("revolution_mafia")
	check(shadows.state.status == "victory","Shadows: the mafia's coup wins")
	var other = start("S03")
	other.lose_power("revolution_mafia")
	check(other.state.status == "defeat","elsewhere the mafia's coup is a defeat")
	var shadows2 = start("S05")
	shadows2.lose_power("revolution_guard")
	check(shadows2.state.status == "defeat","Shadows: another faction's coup is a defeat")
	# All for one: the communal identity held 14 days.
	var commune = start("S04")
	commune.command_event_choice("read")
	Society.ensure(commune.state).axes.property = -80
	Society.update(commune,1)
	for d in range(1,14): at(commune,d)
	check(commune.state.status == "active","All for one: 13 days are not enough")
	at(commune,14)
	check(commune.state.status == "victory","All for one: 14 communal days win")
	check(Scenario.axis_text(commune.state,"property","fr").contains("●"),"All for one: the property gauge")
	# The great desert: the whole map explored.
	var desert = start("S13")
	desert.command_event_choice("read")
	check(Scenario.explored_share(desert.state) < 20,"Desert: the map starts mostly blank")
	for cell in desert.state.region.values(): cell.visited = 1
	at(desert,5)
	check(desert.state.status == "victory","Desert: the explored map wins")
	# The white death: too many deaths fail at once.
	var white = start("S12")
	white.command_event_choice("read")
	white.state.deaths = 11
	at(white,10)
	check(white.state.status == "defeat","White death: eleven deaths fail")
	# The final tribute: two repelled assaults.
	var tribute = start("S14")
	tribute.command_event_choice("read")
	tribute.log_fact("burner_assault",{"outcome":"repelled"})
	at(tribute,30)
	check(tribute.state.status == "active","Final tribute: one assault is not enough")
	tribute.log_fact("burner_tribute",{"taken":[],"full":true})
	tribute.log_fact("burner_assault",{"outcome":"repelled"})
	at(tribute,60)
	check(tribute.state.status == "victory" and not bool(tribute.state.scenario.secondary[0]),"Final tribute: won, but a tribute was paid")
	# Saved and restored scenarios keep their state.
	var saved = start("S01")
	var copy = Simulation.new()
	check(copy.restore(saved.snapshot()) and str(copy.state.scenario.id) == "S01","a scenario survives a save")
	# The three scenarios written last (0.0.157).
	var scholars = start("S07")
	check(not Scenario.evaluate(scholars,Scenario.current(scholars.state).main).get("done",false),"Scholars: not won at the start")
	var techs: Array = Research.techs().keys()
	var by_domain: Dictionary = {}
	for id in techs: by_domain[str(Research.techs()[id].domain)] = by_domain.get(str(Research.techs()[id].domain),[])+[id]
	var picked: Array = []
	for round in range(3):
		for dom in by_domain:
			if round < by_domain[dom].size() and picked.size() < 8: picked.append(by_domain[dom][round])
	for id in picked: scholars.log_fact("research_done",{"id":id,"day":5})
	var ev7: Dictionary = Scenario.evaluate(scholars,Scenario.current(scholars.state).main)
	check(bool(ev7.done) and int(ev7.domains) >= 3,"Scholars: eight research projects in three fields win")
	var republic = start("S09")
	republic.log_fact("election",{"outcome":"won","share":60,"rival":"X"})
	check(not Scenario.evaluate(republic,Scenario.current(republic.state).main).get("done",false),"Republic: one election is not enough")
	republic.log_fact("election",{"outcome":"won","share":55,"rival":"Y"})
	check(bool(Scenario.evaluate(republic,Scenario.current(republic.state).main).get("done",false)),"Republic: two free elections win")
	var rigged = start("S09")
	rigged.log_fact("election",{"outcome":"rigged","share":60,"rival":"X"})
	check(bool(Scenario.evaluate(rigged,Scenario.current(rigged.state).main).get("failed",false)),"Republic: a rigged vote fails it")
	var alliance = start("S15")
	check(alliance.state.external_market.partners.all(func(p): return int(p.trust) >= 30),"Great alliance: partners start at trust 30")
	check(int(Scenario.current(alliance.state).rules.burner_assault.day) == 79,"Great alliance: the horde is announced")
	var parts: Array = alliance.state.external_market.partners
	Life.ensure(alliance.state)
	parts[0].pacts.defence = true
	parts[1].pacts.defence = true
	alliance.log_fact("burner_assault",{"outcome":"repelled"})
	Burners.ensure(alliance.state).assaults.append({"day":79,"outcome":"repelled","scripted":true})
	check(bool(Scenario.evaluate(alliance,Scenario.current(alliance.state).main).get("done",false)),"Great alliance: two defence pacts at a repelled assault win")
	var alone = start("S15")
	Life.ensure(alone.state)
	alone.log_fact("burner_assault",{"outcome":"repelled"})
	Burners.ensure(alone.state).assaults.append({"day":79,"outcome":"repelled","scripted":true})
	check(bool(Scenario.evaluate(alone,Scenario.current(alone.state).main).get("failed",false)),"Great alliance: holding alone does not count")
	var oath = start("S04")
	check(int(Society.ensure(oath.state).axes.property) <= -30,"All for one: the founders' oath already leans communal")
	finish()
