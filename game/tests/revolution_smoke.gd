extends "res://tests/test_base.gd"
## Revolution (decisions 2026-12-13): anger steps, strikes, plots, the fight
## between the loyal guard and the insurgents, and the end of the run.
const Simulation = preload("res://simulation/simulation.gd")
const Revolution = preload("res://simulation/revolution.gd")
const Events = preload("res://simulation/events.gd")
const Society = preload("res://simulation/society.gd")

func fresh(seed: int):
	var sim = Simulation.new()
	sim.new_game(seed,{"mode":"sandbox","population":50,"difficulty":"normal"})
	Events.ensure(sim)
	sim.command_event_choice("walk") # the first morning's welcome letter is read
	# The starting gate guards are sent home: each check sets its own soldiers.
	for p in sim.state.residents:
		if p.occupation_id == "guard":
			p.occupation_id = "unemployed"
			p.work_id = ""
	return sim

func adults(sim) -> Array:
	return Revolution.adults(sim)

func set_support(people: Array, value: int) -> void:
	for p in people: p.support = value

func make_guards(sim, people: Array, support: int) -> void:
	var post: String = str(sim.state.map.buildings[0].id)
	for p in people:
		p.occupation_id = "guard"
		p.work_id = post
		p.support = support

func run_test() -> void:
	# --- Calm at start ---------------------------------------------------------------
	var sim = fresh(712)
	var r: Dictionary = Revolution.ensure(sim.state)
	check(int(r.anger) == 0 and int(r.stage) == 0,"calm at start")
	for day in range(1,6): Revolution.daily(sim,day)
	check(int(r.stage) == 0,"a content bastion stays calm")
	check(Revolution.lines(sim.state,"fr")[0].contains("Calme"),"social climate shown")

	# --- Anger climbs the steps ---------------------------------------------------------
	set_support(adults(sim),10)
	var seen: Array = []
	for day in range(6,40):
		set_support(adults(sim),10)
		Revolution.daily(sim,day)
		var st: String = Revolution.stage_name(sim.state)
		if not st in seen: seen.append(st)
		if st == "insurrection": break
	check("murmurs" in seen and "strikes" in seen and "riots" in seen,"anger goes through murmurs, strikes and riots")
	check(Revolution.stage_name(sim.state) == "insurrection","widespread discontent ends in insurrection")
	check(r.queue == ["insurrection"],"only the most serious step waits: "+str(r.queue))
	check(not Revolution.strikers(sim).is_empty(),"discontented workers strike")
	var striker: Dictionary = Revolution.strikers(sim)[0]
	var worked: bool = false
	for hour in range(24):
		if str(sim.agents.plan(striker,hour,10).activity) == "work": worked = true
	check(not worked,"a striker does not work")
	# The forced step opens before any drawn event and cannot be left to the council.
	Events.daily(sim,40)
	check(str(Events.pending(sim).get("id","")) == "insurrection","the uprising opens as an event")
	check(not Events.council_allowed(sim),"the leader alone faces the uprising")
	var desc: Dictionary = Events.describe(sim,"fr")
	check(not str(desc.body).contains("{"),"uprising text complete")

	# --- Without loyal soldiers, the uprising wins ----------------------------------------
	make_guards(sim,adults(sim).slice(0,3),10)
	check(Events.resolve(sim,"resist"),"resist chosen")
	check(str(sim.state.status) == "defeat","disloyal guard: the leader is overthrown")
	check(str(sim.state.defeat_reason) == "revolution_people","the people took power")
	check(not r.fights.is_empty() and str(r.fights.back().outcome) == "overthrown","the fight is reported")

	# --- Loyal soldiers hold, at a price ---------------------------------------------------
	sim = fresh(713)
	r = Revolution.ensure(sim.state)
	var people: Array = adults(sim)
	set_support(people,70)
	make_guards(sim,people.slice(0,6),80)
	var rebels: Array = people.slice(6,14)
	set_support(rebels,5)
	var power_before: int = Society.axis(sim.state,"power")
	var report: Dictionary = Revolution.fight(sim,20,rebels,"people")
	check(str(report.outcome) == "held","six loyal soldiers and the loyal people hold against eight rebels")
	check(str(sim.state.status) == "active","the leader stays")
	check(int(report.dead) >= 1,"the uprising costs lives")
	check(Society.axis(sim.state,"power") > power_before,"a crushed uprising pushes toward dictatorship")

	# --- A militia of loyal residents is far weaker than soldiers --------------------------
	sim = fresh(714)
	people = adults(sim)
	set_support(people,50)
	var loyal_civilians: Array = people.slice(0,8)
	set_support(loyal_civilians,90)
	var turned: Array = people.slice(8,12)
	make_guards(sim,turned,10)
	report = Revolution.fight(sim,20,[],"guard")
	check(str(report.outcome) == "overthrown","four soldiers who turned beat eight loyal residents")
	check(str(sim.state.defeat_reason) == "revolution_guard","the guard took power")

	# --- Plots ---------------------------------------------------------------------------
	sim = fresh(715)
	r = Revolution.ensure(sim.state)
	people = adults(sim)
	set_support(people,55)
	make_guards(sim,people.slice(0,4),20)
	make_guards(sim,people.slice(4,5),90) # one loyal guard hears of it
	for day in range(1,Revolution.PLOT_DAYS+1):
		Revolution.daily(sim,day)
	check(not r.plot.is_empty() and str(r.plot.faction) == "guard","a disloyal guard plots a coup")
	check(bool(r.plot.get("known",false)) and "coup_plot" in r.queue,"a loyal guard reveals the plot")
	Events.daily(sim,Revolution.PLOT_DAYS+1)
	check(str(Events.pending(sim).get("id","")) == "coup_plot","the plot opens as an event")
	desc = Events.describe(sim,"fr")
	check(str(desc.body).contains("la garde"),"the plotting faction is named")
	check(Events.resolve(sim,"arrest"),"arrest chosen")
	check(r.plot.is_empty(),"arresting the ringleaders ends the plot")

	# A plot nobody hears of strikes on its own.
	sim = fresh(716)
	r = Revolution.ensure(sim.state)
	people = adults(sim)
	set_support(people,55)
	make_guards(sim,people.slice(0,4),20)
	for day in range(1,Revolution.PLOT_DAYS+1):
		Revolution.daily(sim,day)
	check(not r.plot.is_empty() and not bool(r.plot.known),"without loyal guards the plot stays secret")
	for day in range(Revolution.PLOT_DAYS+1,Revolution.PLOT_DAYS+12):
		set_support(people.slice(0,4),20)
		Revolution.daily(sim,day)
	check(not r.fights.is_empty(),"the secret coup is launched")

	# --- Answers to the steps ----------------------------------------------------------------
	sim = fresh(717)
	r = Revolution.ensure(sim.state)
	people = adults(sim)
	set_support(people,20)
	r.anger = 50
	r.stage = 2
	Revolution.update_strike(sim,10)
	var count: int = Revolution.strikers(sim).size()
	check(count > 0,"strikers at the strikes step")
	Events.open(sim,"unrest_strikes",10,RandomNumberGenerator.new())
	var money_before: int = sim.economy.balance("public")
	check(Events.resolve(sim,"concede"),"concede chosen")
	check(Revolution.strikers(sim).is_empty(),"conceding ends the strike")
	check(sim.economy.balance("public") < money_before,"the strikers are paid")
	check(Events.outcome_text(sim,"fr").contains(str(count)),"the settlement is reported")

	sim = fresh(718)
	r = Revolution.ensure(sim.state)
	Events.open(sim,"insurrection",10,RandomNumberGenerator.new())
	check(Events.resolve(sim,"abdicate"),"abdicate chosen")
	check(str(sim.state.defeat_reason) == "abdication","abdication ends the run")

	sim = fresh(719)
	r = Revolution.ensure(sim.state)
	r.anger = 90
	r.stage = 4
	Events.open(sim,"insurrection",10,RandomNumberGenerator.new())
	var tax: int = int(sim.state.economy.get("tax_percent",20))
	check(Events.resolve(sim,"concede"),"concede to the uprising")
	check(str(sim.state.status) == "active" and int(sim.state.economy.tax_percent) == maxi(5,tax-10),"conceding lowers the tax and keeps the leader")
	check(int(r.stage) == 2,"the uprising falls back to strikes")

	# --- Texts and state checks -------------------------------------------------------------
	var all: Dictionary = Events.texts()
	for id in Revolution.ids():
		check(all.events.has(id),"texts for "+id)
		for option in Revolution.options(sim,id):
			check(all.events[id].options.has(option.id),"label for %s/%s" % [id,option.id])
	check(sim.errors().is_empty(),"no state errors: "+str(sim.errors()))
	finish()
