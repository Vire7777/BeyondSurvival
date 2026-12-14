extends "res://tests/test_base.gd"
# Espionage budgets and knowledge (decision 2026-12-14), and advisor plots.
const Simulation = preload("res://simulation/simulation.gd")
const Intel = preload("res://simulation/intel.gd")
const Revolution = preload("res://simulation/revolution.gd")
const Market = preload("res://simulation/external_market.gd")

var today: int = 0
# One day of espionage only (the town itself does not need to run).
func day(sim) -> void:
	today += 1
	Intel.daily(sim,today)

func run_test() -> void:
	var sim = Simulation.new()
	sim.new_game(741,{"mode":"sandbox","population":50,"difficulty":"normal"})
	sim.command_event_choice("walk")
	var targets: Array = Intel.targets(sim.state)
	for t in ["council","dissidents","mafia","faith0","faith3","root","burners","partner0"]:
		check(t in targets,"a target: "+t)
	check(Intel.report(sim,"mafia","fr").size() == 1,"no budget: nothing reliable")
	check(not sim.command_intel_budget("nowhere",5),"an unknown target is refused")
	check(sim.command_intel_budget("council",10) and Intel.budget(sim.state,"council") == 10,"the council gets the maximum budget")
	check(sim.command_intel_budget("mafia",99) and Intel.budget(sim.state,"mafia") == Intel.MAX_BUDGET,"budgets are capped")
	sim.command_intel_budget("mafia",3)
	var people_money: int = 0
	for p in sim.state.residents: people_money += sim.economy.balance(str(p.id))
	var public_before: int = sim.economy.balance("public")
	day(sim)
	var people_after: int = 0
	for p in sim.state.residents: people_after += sim.economy.balance(str(p.id))
	check(public_before-sim.economy.balance("public") == 1300 and people_after-people_money == 1300,"13 j leave the treasury and reach residents: the money stays in the bastion")
	check(Intel.knowledge(sim.state,"council") > 0 and Intel.knowledge(sim.state,"council") <= 100,"knowledge rises")
	check(sim.errors().is_empty(),"no invariant broken: "+str(sim.errors()))
	for i in range(14): day(sim)
	check(Intel.knowledge(sim.state,"council") == 100,"the maximum budget reaches full knowledge in about two weeks")
	check(Intel.knowledge(sim.state,"mafia") == 30,"a 3 j budget stops at 30 %")
	check(Intel.report(sim,"council","fr").size() >= 1+sim.state.council.advisors.size(),"a full council report names every advisor")
	check(Intel.report(sim,"mafia","fr").size() == 1 and "Influence" in Intel.report(sim,"mafia","fr")[0],"30 % on the mafia: only a vague influence")
	var k: int = Intel.knowledge(sim.state,"council")
	sim.command_intel_budget("council",0)
	day(sim)
	check(Intel.knowledge(sim.state,"council") == k-2,"a cut budget lets knowledge fade slowly")
	# Partners: knowledge makes caravans safer.
	sim.command_intel_budget("partner0",10)
	var partner: Dictionary = Market.ensure(sim.state).partners[0]
	var risk_before: int = Market.risk(partner)
	for i in range(15): day(sim)
	check(Market.risk(partner) <= risk_before/2+1,"full knowledge of a partner halves the caravan risk")
	# --- Advisor plots ---------------------------------------------------------------------
	var a: Dictionary = sim.state.council.advisors[0]
	a.leaning = "military"
	a.trust = 5
	a.low_days = Revolution.PLOT_LOW_DAYS
	var tries: int = 0
	while str(a.get("plot","")) == "" and tries < 60:
		Revolution.advisor_plots(sim,1000+tries)
		a.low_days = Revolution.PLOT_LOW_DAYS
		tries += 1
	check(str(a.get("plot","")) == "guard","a hostile military advisor sides with the guard")
	check(Revolution.conspirators(sim,"guard").size() == 1,"the guard counts one advisor in its plot")
	sim.command_intel_budget("council",10)
	for i in range(15): day(sim)
	var report: String = "\n".join(Intel.report(sim,"council","fr"))
	check(str(a.name) in report and "secrètement" in report or str(sim.state.council.advisors[0].get("plot","")) == "","full council intel unmasks the plotting advisor")
	# The plot event: trial replaces the advisor.
	var r: Dictionary = Revolution.ensure(sim.state)
	if str(a.get("plot","")) != "":
		r.unmasked = str(a.id)
		var d: Dictionary = Revolution.prepare(sim,"advisor_plot")
		check(not d.has("cancel") and str(d.advisor) == str(a.name),"the plot event names the advisor")
		Revolution.apply(sim,"advisor_plot","trial",sim.day())
		check(str(sim.state.council.advisors[0].get("plot","")) == "" and str(sim.state.council.advisors[0].name) != str(a.name),"a tried advisor is replaced")
	check(sim.errors().is_empty(),"still no invariant broken")
	finish()
