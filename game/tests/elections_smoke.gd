extends "res://tests/test_base.gd"
# Elections and advisors' demands (decision 2026-12-15): the most popular advisor
# stands, every adult votes, the campaign, the three answers on election day, the end
# of the reign on an honest defeat, no vote in a dictatorship; demand letters, kept,
# broken, refused and paid.
const Simulation = preload("res://simulation/simulation.gd")
const Events = preload("res://simulation/events.gd")
const Elections = preload("res://simulation/elections.gd")
const Demands = preload("res://simulation/advisor_demands.gd")
const Society = preload("res://simulation/society.gd")

func setup(seed: int = 5150):
	var sim = Simulation.new()
	sim.new_game(seed,{"mode":"sandbox","population":50,"difficulty":"normal"})
	sim.command_event_choice("walk")
	for h in range(24*2): sim.step()
	Events.ensure(sim).next_day = 9999
	Demands.ensure(sim.state).next_day = 9999
	return sim

# Opens the next election event and returns its id ("" if none).
func open_next(sim) -> String:
	Events.ensure(sim).pending = {}
	var id: String = Elections.next_event(sim)
	if id == "": return ""
	Events.open(sim,id,sim.day(),Events.rng_for(sim,id))
	return str(Events.pending(sim).get("id",""))

# Skips the campaign letter and opens the vote itself.
func open_vote(sim) -> String:
	var id: String = open_next(sim)
	while id == "election_called": id = open_next(sim)
	return id

func set_support(sim, value: int) -> void:
	for p in Elections.voters(sim): p.support = value

func unresolved(text: String) -> bool:
	return text.contains("{") or text.contains("}")

func campaign_to_vote(sim) -> int:
	var el: Dictionary = Elections.ensure(sim.state)
	var declare_day: int = int(el.next_vote)-Elections.CAMPAIGN_DAYS
	Elections.daily(sim,declare_day)
	return declare_day

func run_test() -> void:
	var sim = setup()
	var el: Dictionary = Elections.ensure(sim.state)
	check(int(el.next_vote) == Elections.YEAR,"the first vote comes after a year of %d days" % Elections.YEAR)
	Elections.daily(sim,5)
	check(el.campaign.is_empty(),"no campaign long before the vote")

	# The rival is the advisor most likely to be popular, among those who would stand.
	for a in Elections.advisors(sim): a.trust = 50
	var best: float = -1.0
	for a in Elections.advisors(sim): best = maxf(best,Elections.popularity(sim,a))
	campaign_to_vote(sim)
	var rival: Dictionary = Elections.advisor(sim,str(el.rival))
	check(not el.campaign.is_empty() and not rival.is_empty(),"ten days before the vote, a rival declares")
	check(absf(Elections.popularity(sim,rival)-best) < 0.0001,"the rival is the most popular advisor (%.2f)" % best)
	check(open_next(sim) == "election_called","a letter announces the campaign")
	var desc: Dictionary = Events.describe(sim,"fr")
	check(not unresolved(desc.body) and desc.body.contains(str(rival.name)),"the letter names the rival, every blank filled")
	check(not bool(desc.council),"the advisors do not answer for the leader")
	Events.resolve(sim,"campaign")

	# A loyal Council puts up no rival: a plain vote of confidence.
	var loyal = setup(5151)
	for a in Elections.advisors(loyal): a.trust = 90
	campaign_to_vote(loyal)
	check(bool(Elections.ensure(loyal.state).confidence) and str(Elections.ensure(loyal.state).rival) == "","with a loyal Council, it is a vote of confidence")
	check(open_next(loyal) == "election_called" and not unresolved(Events.describe(loyal,"en").body),"the confidence letter reads well")

	# The poll: an estimate within its margin, narrowed by informants.
	var wide: int = Elections.margin(sim.state)
	sim.state["intel"] = {"budgets":{},"knowledge":{"council":100.0}}
	check(Elections.margin(sim.state) < wide,"informants narrow the poll's margin (%d → %d)" % [wide,Elections.margin(sim.state)])
	var truth: int = int(Elections.projection(sim).leader)
	var poll: Dictionary = Elections.poll(sim,sim.day())
	check(absi(int(poll.estimate)-truth) <= int(poll.margin),"the poll stays within its margin (%d vs %d)" % [int(poll.estimate),truth])

	# Every adult votes on their own: support matters.
	set_support(sim,90)
	var high: int = int(Elections.projection(sim).leader)
	set_support(sim,20)
	var low: int = int(Elections.projection(sim).leader)
	check(high > 80 and low < 20,"loved, the leader wins; hated, loses (%d %% vs %d %%)" % [high,low])
	set_support(sim,55)

	# Campaign actions, each once.
	var food: int = sim.ledger.amount(Elections.FOOD)
	var before: int = int(Elections.voters(sim)[0].support)
	check(not sim.command_campaign("feast").is_empty(),"a public feast")
	check(sim.ledger.amount(Elections.FOOD) < food and int(Elections.voters(sim)[0].support) > before,"the feast costs food and wins hearts")
	check(sim.command_campaign("feast").is_empty() and Elections.blocked(sim,"feast") == "done","each action only once")
	var money: int = sim.economy.balance("public")
	check(not sim.command_campaign("tokens").is_empty() and sim.economy.balance("public") < money,"tokens for the poorest come from the treasury")
	check(not sim.command_campaign("speech").is_empty(),"a speech")
	var tax: int = sim.economy.tax_percent()
	check(not sim.command_campaign("promise_tax").is_empty(),"a promise of a lower tax")
	check(not sim.command_campaign("promise_rations").is_empty(),"a promise of full rations")
	var power: int = Society.axis(sim.state,"power")
	if not Elections.blocked(sim,"intimidate") in ["no_guard"]:
		sim.command_campaign("intimidate")
		check(Society.axis(sim.state,"power") > power,"intimidation pushes towards dictatorship")

	# Election day: an honest win; the promises start running.
	Elections.daily(sim,int(el.next_vote))
	set_support(sim,85)
	check(open_next(sim) == "election_day","on the day, the vote waits for the leader")
	check(not unresolved(Events.describe(sim,"fr").body),"the election-day letter reads well")
	var next: int = int(el.next_vote)
	Events.resolve(sim,"hold")
	check(str(sim.state.status) == "active" and str(el.results.back().outcome) == "won","an honest vote, won")
	check(int(el.next_vote) == next+Elections.YEAR and el.campaign.is_empty(),"the next vote is a year later")
	check(el.promises.size() == 2 and el.promises.all(func(p): return p.has("deadline")),"the campaign promises now run")
	var tax_promise: Dictionary = el.promises.filter(func(p): return str(p.kind) == "promise_tax")[0]
	sim.command_tax(int(tax_promise.target))
	Elections.follow_promises(sim,sim.day())
	check(not el.promises.has(tax_promise),"the tax promise is kept (%d %% → %d %%)" % [tax,int(tax_promise.target)])
	sim.command_ration(2)
	Elections.follow_promises(sim,sim.day())
	check(el.promises.is_empty() and sim.state.history.any(func(f): return str(f.kind) == "promise_broken"),"lean rations break the rations promise")

	# Rigging keeps the leader in place, whatever the vote; cancelling angers.
	var rig = setup(5152)
	campaign_to_vote(rig)
	Elections.daily(rig,int(Elections.ensure(rig.state).next_vote))
	set_support(rig,10)
	open_vote(rig)
	Events.resolve(rig,"rig")
	check(str(rig.state.status) == "active" and str(Elections.ensure(rig.state).results.back().outcome).begins_with("rigged"),"a rigged vote keeps the leader")
	var cancel = setup(5153)
	campaign_to_vote(cancel)
	Elections.daily(cancel,int(Elections.ensure(cancel.state).next_vote))
	var anger: int = int(Simulation.Revolution.ensure(cancel.state).anger)
	open_vote(cancel)
	Events.resolve(cancel,"cancel")
	check(str(cancel.state.status) == "active" and int(Simulation.Revolution.ensure(cancel.state).anger) > anger,"a cancelled vote angers the bastion")

	# An honest defeat ends the reign.
	var lose = setup(5154)
	campaign_to_vote(lose)
	Elections.daily(lose,int(Elections.ensure(lose.state).next_vote))
	set_support(lose,10)
	open_vote(lose)
	Events.resolve(lose,"hold")
	check(str(lose.state.status) == "defeat" and str(lose.state.defeat_reason) == "election_lost","an honest defeat ends the reign")
	check(Events.texts().endings.has("election_lost"),"the defeat has its own end screen")

	# A dictatorship holds no election.
	var tyrant = setup(5155)
	var soc: Dictionary = Society.ensure(tyrant.state)
	soc.axes.power = 100
	Society.update(tyrant,tyrant.day())
	if Society.has(tyrant.state,"dictatorship"):
		var vote: int = int(Elections.ensure(tyrant.state).next_vote)
		campaign_to_vote(tyrant)
		check(Elections.ensure(tyrant.state).campaign.is_empty() and int(Elections.ensure(tyrant.state).next_vote) == vote+Elections.YEAR,"a dictatorship skips the vote")
	else:
		check(false,"the dictatorship identity can be reached for the test")

	# --- Advisors' demands ---------------------------------------------------------------
	var dm_sim = setup(5160)
	var dm: Dictionary = Demands.ensure(dm_sim.state)
	dm.next_day = dm_sim.day()
	Demands.daily(dm_sim,dm_sim.day())
	check(not dm.waiting.is_empty() and not dm.queue.is_empty(),"an advisor writes with a request")
	var letters: int = 0
	for kind in ["guards","tax_down","tax_up","rations","food","pay_mafia","pay_faith"]:
		var a: Dictionary = Elections.advisors(dm_sim)[0]
		dm.waiting = {"advisor":str(a.id),"kind":kind,"target":1 if kind == "pay_faith" else 4}
		Events.ensure(dm_sim).pending = {}
		Events.open(dm_sim,"demand_"+kind,dm_sim.day(),Events.rng_for(dm_sim,kind))
		if Events.pending(dm_sim).is_empty(): continue
		var body: String = Events.describe(dm_sim,"fr").body
		if not unresolved(body) and body.contains(str(a.name)): letters += 1
	check(letters == 7,"all seven letters read well, signed by the advisor (%d/7)" % letters)
	Events.ensure(dm_sim).pending = {}
	dm.waiting = {}

	# Kept: trust rises. Missed: it falls. Refused: it falls a little.
	var adv: Dictionary = Elections.advisors(dm_sim)[1]
	adv.trust = 50
	dm.waiting = {"advisor":str(adv.id),"kind":"tax_down","target":dm_sim.economy.tax_percent()-5}
	Events.open(dm_sim,"demand_tax_down",dm_sim.day(),Events.rng_for(dm_sim,"t"))
	Events.resolve(dm_sim,"accept")
	check(dm.open.size() == 1,"an accepted request becomes a commitment")
	dm_sim.command_tax(int(dm.open[0].target))
	Demands.follow(dm_sim,dm_sim.day())
	check(dm.open.is_empty() and int(adv.trust) == 50+Demands.KEPT,"keeping the word raises the advisor's trust")
	adv.trust = 50
	dm.waiting = {"advisor":str(adv.id),"kind":"food","target":99}
	Events.open(dm_sim,"demand_food",dm_sim.day(),Events.rng_for(dm_sim,"f"))
	Events.resolve(dm_sim,"accept")
	Demands.follow(dm_sim,dm_sim.day()+20)
	check(dm.open.is_empty() and int(adv.trust) == 50+Demands.BROKEN,"a missed deadline lowers it")
	adv.trust = 50
	dm.waiting = {"advisor":str(adv.id),"kind":"tax_up","target":30}
	Events.open(dm_sim,"demand_tax_up",dm_sim.day(),Events.rng_for(dm_sim,"u"))
	Events.resolve(dm_sim,"refuse")
	check(int(adv.trust) == 50+Demands.REFUSED,"a refusal lowers it a little")
	adv.trust = 50
	var treasury: int = dm_sim.economy.balance("public")
	dm.waiting = {"advisor":str(adv.id),"kind":"pay_faith","target":1}
	Events.open(dm_sim,"demand_pay_faith",dm_sim.day(),Events.rng_for(dm_sim,"p"))
	Events.resolve(dm_sim,"accept")
	check(dm_sim.economy.balance("public") == treasury-Demands.PAY.pay_faith and int(adv.trust) == 50+Demands.PAID,"a gift is paid at once from the treasury")

	# Trust weighs on the vote: loyal advisors bring their followers.
	var w = setup(5170)
	set_support(w,50)
	for a in Elections.advisors(w): a.trust = 10
	var cold: int = int(Elections.projection(w).leader)
	for a in Elections.advisors(w): a.trust = 70
	var warm: int = int(Elections.projection(w).leader)
	check(warm > cold,"trusted advisors bring votes (%d %% → %d %%)" % [cold,warm])

	# A long run stays sound: votes and letters come by themselves.
	var long = Simulation.new()
	long.new_game(5180,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var answered: Dictionary = {}
	for h in range(24*45):
		var p: Dictionary = Events.pending(long)
		if not p.is_empty():
			var id: String = str(p.id)
			answered[id] = true
			var choices: Array = Events.options(long)
			Events.resolve(long,"hold" if id == "election_day" else str(choices[0].id))
		# This run checks the calendar, not the revolution: the scripted answers must
		# not bring an uprising before the vote.
		if int(long.state.tick) % 24 == 0: set_support(long,65)
		if not long.step() and str(long.state.status) != "active": break
	check(answered.has("election_called") and answered.has("election_day"),"in a played game, the election comes by itself")
	check(answered.keys().any(func(k): return str(k).begins_with("demand_")),"and so do the advisors' letters")
	check(long.errors().is_empty(),"the state stays valid: %s" % str(long.errors()))
	finish()
