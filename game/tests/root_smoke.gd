extends "res://tests/test_base.gd"
# The Patient Root (decision 2026-12-14): donations and paid recruits, strikes of every
# kind with their cost and losses, forecasts and foiling (75 % at most), the raid by
# the guards, and a cult that never dies out.
const Simulation = preload("res://simulation/simulation.gd")
const Events = preload("res://simulation/events.gd")
const Root = preload("res://simulation/events_root.gd")
const Intel = preload("res://simulation/intel.gd")

func run_test() -> void:
	# There from the start, even without any religion; members give every day.
	var sim = setup(false)
	check(bool(Root.ensure(sim.state).awake) and Root.members(sim).size() >= Root.SEED_MEMBERS,"the Root is there from the start, without any religion")
	sim = setup(true)
	Root.daily(sim,sim.day())
	check(bool(Root.ensure(sim.state).awake) and Root.members(sim).size() >= Root.SEED_MEMBERS,"the Root has at least %d members" % Root.SEED_MEMBERS)
	var before: int = sim.economy.balance("root")
	Root.ensure(sim.state).next_plan = 9999
	Root.daily(sim,sim.day()+1)
	check(sim.economy.balance("root") > before,"members donate every day (%d → %d)" % [before,sim.economy.balance("root")])
	# Paid recruitment: a recruit is paid and becomes a fanatic.
	sim.economy.transfer("public","root",50000,"fixture")
	var start: int = Root.members(sim).size()
	for d in range(40): Root.daily(sim,sim.day()+2+d)
	var grown: int = Root.members(sim).size()
	check(grown > start,"the Root recruits with its money (%d → %d)" % [start,grown])
	check(Root.members(sim).all(func(p): return Beliefs(p) >= 1.0),"its members are fanatics")
	check(sim.state.residents.all(func(p): return not bool(p.get("root_member",false)) or int(p.age) >= 18),"only adults are recruited")
	# Every kind of strike, each with a complete letter and every choice.
	for kind in Root.KINDS:
		for round in range(3):
			sim = armed(kind)
			var r: Dictionary = Root.ensure(sim.state)
			var purse: int = sim.economy.balance("root")
			var alive_before: int = alive(sim)
			Root.plan(sim,sim.day(),Root.rng_for(sim,kind+str(round)))
			check(not r.plan.is_empty() and str(r.plan.kind) == kind,"the Root plans: "+kind)
			if r.plan.is_empty(): continue
			Intel.ensure(sim.state).knowledge["root"] = 0.0
			r.plan.day = sim.day()
			Root.daily(sim,sim.day())
			check(r.plan.is_empty() and int(r.strikes) == 1,"the Root strikes: "+kind)
			check(sim.economy.balance("root") <= purse-int(Root.OPS[kind].cost)+Root.DONATION*Root.members(sim).size()+Root.DONATION*6,"a strike costs the Root its price: "+kind)
			if kind == "kill": check(alive(sim) < alive_before,"a killing strike kills residents")
			Events.ensure(sim).pending = {}
			Events.daily(sim,sim.day())
			check(str(Events.pending(sim).get("id","")) == "root_strike","the strike is reported: "+kind)
			var opts: Array = Events.options(sim)
			if round >= opts.size(): continue
			var text: Dictionary = Events.describe(sim,"fr")
			var en: Dictionary = Events.describe(sim,"en")
			check(text.title != "" and text.body.find("{") < 0 and en.body.find("{") < 0,"strike letter is complete: %s · %s" % [kind,text.body])
			check(sim.command_event_choice(str(opts[round].id)),"strike choice applies: %s/%s" % [kind,opts[round].id])
			var out: String = Events.outcome_text(sim,"fr")
			check(out != "" and out.find("{") < 0,"strike outcome is complete: %s/%s" % [kind,opts[round].id])
			check(sim.errors().is_empty(),"invariants after a strike: %s · %s" % [kind,"; ".join(sim.errors())])
	# Destroy removes the building; advisor replaces the advisor; stores lose stock.
	sim = armed("destroy")
	var r2: Dictionary = Root.ensure(sim.state)
	Root.plan(sim,sim.day(),Root.rng_for(sim,"destroy-check"))
	var target: String = str(r2.plan.target.target)
	r2.plan.day = sim.day()
	Root.daily(sim,sim.day())
	check(sim.agents.building_by_id(target).is_empty(),"a destroyed building is gone")
	sim = armed("advisor")
	var r3: Dictionary = Root.ensure(sim.state)
	Root.plan(sim,sim.day(),Root.rng_for(sim,"advisor-check"))
	var victim: String = str(r3.plan.target.advisor_name)
	r3.plan.day = sim.day()
	Root.daily(sim,sim.day())
	check(not sim.state.council.advisors.any(func(a): return str(a.name) == victim),"a murdered advisor is replaced")
	# A known target destroyed by the Council: the cult chooses another.
	sim = armed("damage")
	var rt: Dictionary = Root.ensure(sim.state)
	Root.plan(sim,sim.day(),Root.rng_for(sim,"retarget"))
	var first: String = str(rt.plan.target.target)
	sim.demolish(first)
	Root.daily(sim,sim.day())
	check(not rt.plan.is_empty() and str(rt.plan.target.get("target","")) != first and Root.valid(sim,str(rt.plan.kind),rt.plan.target),"a destroyed target is replaced by another")
	rt.plan.day = sim.day()
	Root.daily(sim,sim.day()+1)
	check(int(rt.strikes) == 1,"the Root strikes its new target")
	# Prisoners' goods: all when executed, three quarters when exiled, half when released.
	for fate in [["execute",100],["exile",75],["release",50]]:
		sim = armed("close")
		var pr: Array = Root.at_hand(sim).slice(0,2)
		var cash: int = 0
		for p in pr:
			sim.economy.transfer("public",str(p.id),4000,"fixture")
			p.aspiration.possessions["tool"] = 4
			cash += sim.economy.balance(str(p.id))
		var tools: int = sim.ledger.amount("R11")
		var pub: int = sim.economy.balance("public")
		var ids: Array = pr.map(func(p): return str(p.id))
		for p in pr: Root.renounce(p)
		Root.queue(sim,"root_raid",{"variant":"won","won":true,"guards_dead":0,"fanatics_dead":0,"caught":ids.size(),"captured":ids,"seized":0})
		Events.ensure(sim).pending = {}
		Events.daily(sim,sim.day())
		check(sim.command_event_choice(str(fate[0])),"prisoners' fate applies: "+str(fate[0]))
		var got: int = sim.economy.balance("public")-pub
		check(abs(got-int(cash*int(fate[1])/100)) <= 200,"%s: the Council takes %d %% of their money (%d of %d)" % [fate[0],fate[1],got,cash])
		check(sim.ledger.amount("R11")-tools == 2*int(4*int(fate[1])/100)*1000,"%s: the Council takes %d %% of their tools" % [fate[0],fate[1]])
		var out: String = Events.outcome_text(sim,"fr")
		check(out.find("{") < 0 and out.find("jetons") >= 0,"%s outcome names what was seized: %s" % [fate[0],out])
		if fate[0] == "release": check(pr.all(func(p): return p.alive and not bool(p.get("root_member",false))),"released prisoners are no longer in the Root")
	# Forecast: wrong with poor knowledge (when the roll says so), right with full knowledge.
	sim = armed("damage")
	var r4: Dictionary = Root.ensure(sim.state)
	Root.plan(sim,sim.day(),Root.rng_for(sim,"forecast"))
	r4.plan.roll = 0.9
	Intel.ensure(sim.state).knowledge["root"] = 75.0
	var place: String = str(sim.catalog.data.buildings[str(r4.plan.target.place)].fr)
	var low: String = "\n".join(Intel.report(sim,"root","fr"))
	check(low.find("Prochaine action") >= 0 and low.find(Root.action_text(sim,"damage",{},"fr")) < 0,"poor knowledge gives a wrong forecast: "+low)
	Intel.ensure(sim.state).knowledge["root"] = 100.0
	var high: String = "\n".join(Intel.report(sim,"root","fr"))
	check(high.find(Root.action_text(sim,"damage",r4.plan.target,"fr")) >= 0 and high.find("le jour %d" % (int(r4.plan.day)+1)) >= 0,"full knowledge gives the right target and day: "+high)
	check(high.find("Membres identifiés") >= 0,"full knowledge names the members")
	check(is_equal_approx(Root.foil_chance(sim.state),0.75),"the best chance to foil is 75 %")
	# Foiling: over many tries with full knowledge, about three in four are foiled.
	var foiled: int = 0
	for i in range(40):
		sim = armed("close",900+i)
		var r5: Dictionary = Root.ensure(sim.state)
		Intel.ensure(sim.state).knowledge["root"] = 100.0
		Root.plan(sim,sim.day(),Root.rng_for(sim,"foil%d" % i))
		if r5.plan.is_empty(): continue
		r5.plan.day = sim.day()
		Root.daily(sim,sim.day())
		foiled += int(r5.foiled)
	check(foiled >= 22 and foiled <= 38,"about 75 %% of strikes are foiled with full knowledge (%d / 40)" % foiled)
	# The foiled letter and its choices.
	for round in range(3):
		sim = armed("damage",950+round)
		var r6: Dictionary = Root.ensure(sim.state)
		Intel.ensure(sim.state).knowledge["root"] = 100.0
		var tries: int = 0
		while int(r6.foiled) == 0 and tries < 20:
			Root.plan(sim,sim.day(),Root.rng_for(sim,"foiled%d%d" % [round,tries]))
			r6.plan.day = sim.day()
			Root.daily(sim,sim.day())
			tries += 1
			r6.queue = r6.queue.filter(func(q): return str(q.id) == "root_foiled")
			sim.economy.transfer("public","root",20000,"fixture")
		Events.ensure(sim).pending = {}
		Events.daily(sim,sim.day())
		check(str(Events.pending(sim).get("id","")) == "root_foiled","a foiled strike is reported")
		if Events.pending(sim).is_empty(): continue
		var text: Dictionary = Events.describe(sim,"fr")
		check(text.body.find("{") < 0 and Events.describe(sim,"en").body.find("{") < 0,"foiled letter is complete: "+text.body)
		var opt: String = str(Events.options(sim)[round].id)
		check(sim.command_event_choice(opt),"foiled choice applies: "+opt)
		check(Events.outcome_text(sim,"fr").find("{") < 0,"foiled outcome is complete: "+opt)
	# The raid: only with full knowledge; the Root never dies out.
	sim = armed("close")
	for i in range(10):
		var p: Dictionary = Root.pick_recruit(sim,Root.rng_for(sim,"more%d" % i))
		if not p.is_empty(): Root.join(p)
	Intel.ensure(sim.state).knowledge["root"] = 60.0
	check(not Root.can_arrest(sim) and not sim.command_root_arrest(),"no raid without full knowledge")
	Intel.ensure(sim.state).knowledge["root"] = 100.0
	check(Root.can_arrest(sim),"a raid is possible with full knowledge")
	var purse_before: int = sim.economy.balance("root")
	var public_before: int = sim.economy.balance("public")
	Events.ensure(sim).pending = {}
	check(sim.command_root_arrest(),"the guards raid the Root")
	var raid: Dictionary = Events.pending(sim)
	check(str(raid.get("id","")) == "root_raid","the raid is reported at once")
	check(Root.members(sim).size() >= Root.MIN_MEMBERS and sim.economy.balance("root") >= mini(purse_before,Root.MIN_PURSE),"the Root never dies out (%d members, %d)" % [Root.members(sim).size(),sim.economy.balance("root")])
	if bool(raid.data.get("won",false)): check(sim.economy.balance("public") > public_before and int(raid.data.caught) > 0,"a won raid seizes treasure and takes prisoners")
	check(Intel.knowledge(sim.state,"root") <= int(Root.AFTER_RAID_KNOWLEDGE) and not Root.can_arrest(sim),"after a raid the cult hides again")
	var text: Dictionary = Events.describe(sim,"fr")
	check(text.body.find("{") < 0 and Events.describe(sim,"en").body.find("{") < 0,"raid letter is complete: "+text.body)
	var rid: String = str(Events.options(sim)[1 if Events.options(sim).size() > 1 else 0].id)
	check(sim.command_event_choice(rid),"raid choice applies: "+rid)
	check(Events.outcome_text(sim,"fr").find("{") < 0,"raid outcome is complete")
	check(sim.errors().is_empty(),"invariants after a raid: "+"; ".join(sim.errors()))
	# A guard in the Root fights for it, worth 3 instead of 2.
	var gm: Dictionary = Root.Army.soldiers(armed("close")).front()
	check(is_equal_approx(Root.fighter(gm),3.0),"a guard of the Root counts 3 in a raid")
	var plain: Dictionary = sim.state.residents.filter(func(p): return p.alive and p.occupation_id != "guard").front()
	check(is_equal_approx(Root.fighter(plain),2.0),"another member counts 2")
	# A lost raid and its single choice.
	sim = armed("close")
	for p in sim.state.residents:
		if p.alive and p.occupation_id == "guard" and not bool(p.get("root_member",false)) and p != Root.Army.soldiers(sim).front(): p.work_id = ""
	for i in range(30):
		var p2: Dictionary = Root.pick_recruit(sim,Root.rng_for(sim,"horde%d" % i))
		if not p2.is_empty(): Root.join(p2)
	Intel.ensure(sim.state).knowledge["root"] = 100.0
	Events.ensure(sim).pending = {}
	sim.command_root_arrest()
	var lost: Dictionary = Events.pending(sim)
	check(not bool(lost.get("data",{}).get("won",true)),"a few guards against many fanatics lose the raid")
	check(Events.describe(sim,"fr").body.find("{") < 0,"lost raid letter is complete")
	check(sim.command_event_choice(str(Events.options(sim)[0].id)),"lost raid choice applies")
	check(Root.members(sim).size() >= Root.MIN_MEMBERS,"the Root survives a lost raid")
	# Deaths and departures leave fewer than 2 faithful: two come back 5 to 10 days later.
	sim = setup(false)
	for p in Root.members(sim): sim.agents.die(p,"test",sim.economy)
	check(Root.members(sim).is_empty(),"the Root has lost all its members")
	var back: int = -1
	for d in range(1,12):
		Root.daily(sim,sim.day()+d)
		if back < 0 and Root.members(sim).size() >= Root.MIN_MEMBERS: back = d
	check(back >= Root.REVIVE_MIN and back <= Root.REVIVE_MAX+1,"two faithful come back after a while (day %d)" % back)
	check(Root.members(sim).size() == Root.MIN_MEMBERS,"exactly two come back, for free")
	# A long game: the Root lives on its own and the invariants hold.
	sim = setup(true)
	sim.economy.transfer("public","root",20000,"fixture")
	for h in range(24*40):
		sim.step()
		if not Events.pending(sim).is_empty(): sim.command_event_choice(str(Events.options(sim)[0].id))
	check(sim.errors().is_empty(),"invariants after 40 days with the Root: "+"; ".join(sim.errors()))
	check(int(Root.ensure(sim.state).strikes)+int(Root.ensure(sim.state).foiled) > 0,"the Root acts during a long game (members %d)" % Root.members(sim).size())
	check("\n".join(Intel.report(sim,"root","fr")).find("{") < 0,"the report is complete")
	finish()

func Beliefs(p: Dictionary) -> float:
	return float(p.beliefs[4])

func alive(sim) -> int:
	return sim.state.residents.filter(func(p): return p.alive).size()

func setup(religion: bool, seed: int = 4402):
	var sim = Simulation.new()
	sim.new_game(seed,{"mode":"sandbox","population":50,"difficulty":"normal"})
	sim.command_event_choice("walk")
	for h in range(24*2): sim.step()
	Events.ensure(sim).next_day = 9999
	if religion:
		for parcel in sim.state.map.parcels:
			if str(parcel.building_id) == "" and sim.construct("B24",str(parcel.id),1,true) != "": break
	return sim

# A cult ready for the action: money, enough members, the goal set.
func armed(kind: String, seed: int = 4402):
	var sim = setup(true,seed)
	Root.daily(sim,sim.day())
	var r: Dictionary = Root.ensure(sim.state)
	sim.economy.transfer("public","root",int(Root.OPS[kind].cost)+5000,"fixture")
	var i: int = 0
	while Root.at_hand(sim).size() < int(Root.OPS[kind].crew)+3 and i < 40:
		var p: Dictionary = Root.pick_recruit(sim,Root.rng_for(sim,"arm%d" % i))
		if not p.is_empty(): Root.join(p)
		i += 1
	r.goal = kind
	r.next_plan = 9999
	return sim
