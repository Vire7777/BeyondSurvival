extends RefCounted
# The Patient Root (user design 2026-12-14). A hidden cult that wants the mycelium to
# take everything back. It is there from the first day, gathers money
# from its members' daily donations, and spends it to buy new members: each recruit is
# paid and becomes a fanatic. It believes slowly but deeply: few members, never leaving.
# Once it has the money and the people for the action it has in mind, it plans a strike
# a few days ahead: a workplace closed, damaged or destroyed, residents killed, an
# advisor murdered, stores burnt. Every action costs it dearly and may cost it members.
# The Council's informants (budget on "root") can forecast the next strike, more
# reliably the better they know the cult, and foil it: at most 75 % of the time, with
# the best knowledge. With full knowledge the leader may order the guards to arrest the
# cult: a fight, deaths on both sides, part of its treasure seized. The Root never dies
# out: a few members and a little money always remain, and it starts again.
# events.gd delegates its three letters (strike, foiled strike, raid); texts live in
# content/events.json.

const Beliefs = preload("res://simulation/beliefs.gd")
const Army = preload("res://simulation/army.gd")
const Intel = preload("res://simulation/intel.gd")
const Agents = preload("res://simulation/agents.gd")

const IDS := ["root_strike","root_foiled","root_raid"]
const DONATION := 100 # each member gives 1 jeton a day
const RECRUIT_COST := 2500 # paid to the recruit
const SEED_MEMBERS := 2
const MIN_MEMBERS := 2 # a raid never takes the last ones
const MIN_PURSE := 500 # nor the last coins
const REVIVE_MIN := 5 # days before a cult left with fewer than 2 members finds new ones
const REVIVE_MAX := 10
const FOIL_MAX := 0.75 # best chance to foil a strike, with full knowledge
const ARREST_KNOWLEDGE := 100
const FANATIC := 2.0 # a fanatic fights harder than an insurgent
const FANATIC_GUARD := 3.0 # a guard who serves the Root fights on its side, harder still
const RAID_COOLDOWN := 20
const AFTER_RAID_KNOWLEDGE := 50.0 # the cult moves its hiding places
# What each action costs (hundredths), how many members it needs, the chance each of
# them dies during it, how often the cult has it in mind.
const OPS := {
	"close":{"cost":2000,"crew":2,"loss":0.05,"weight":3},
	"damage":{"cost":4000,"crew":3,"loss":0.08,"weight":3},
	"stores":{"cost":5000,"crew":3,"loss":0.08,"weight":3},
	"kill":{"cost":8000,"crew":4,"loss":0.15,"weight":2},
	"advisor":{"cost":12000,"crew":5,"loss":0.2,"weight":1},
	"destroy":{"cost":15000,"crew":6,"loss":0.25,"weight":1},
}
const KINDS := ["close","damage","stores","kill","advisor","destroy"]
# Never a target: the Council house, the gate, the walls, homes.
const SPARED := ["B01","B02","B03","B04","B05"]
const STOCKS := ["R05.raw","R06.potable","R11","R10","R04","R02"]
# Where a killing happens: places where people gather.
const CROWDS := ["B10","B19","B29","B31","B42","B17","B23"]
# What a prisoner may own, and the stock it returns to.
const GOODS := {"tool":"R11","clothing":"R09","furniture":"R20","relic":"R21"}

static func ids() -> Array:
	return IDS

static func cooldown(_id: String) -> int:
	return 0

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("root"):
		state.root = {"awake":false,"goal":"","plan":{},"next_plan":0,"queue":[],"raid_ready":0,"strikes":0,"foiled":0,"raids":0}
	return state.root

static func rng_for(sim, salt: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(sim.state.seed)*7919+salt.hash()
	return rng

static func members(sim) -> Array:
	var list: Array = sim.state.residents.filter(func(p): return p.alive and p.presence != "departed" and bool(p.get("root_member",false)))
	list.sort_custom(func(a,b): return str(a.id) < str(b.id))
	return list

static func at_hand(sim) -> Array:
	return members(sim).filter(func(p): return p.presence == "resident")

static func adults(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 18)

static func purse(sim) -> int:
	return sim.economy.balance("root")

static func join(p: Dictionary) -> void:
	p.root_member = true
	Beliefs.value(p,4)
	p.beliefs[4] = 1.0

static func renounce(p: Dictionary) -> void:
	p.root_member = false
	Beliefs.value(p,4)
	p.beliefs[4] = 0.0

# The people the cult tries to win: the unhappy and the fervent first; never the leader.
static func pick_recruit(sim, rng: RandomNumberGenerator) -> Dictionary:
	var pool: Array = adults(sim).filter(func(p): return not bool(p.get("root_member",false)))
	if pool.is_empty(): return {}
	var total: float = 0.0
	var weights: Array = []
	for p in pool:
		var w: float = (1.0-float(p.support)/100.0+0.1)*(0.5+float(p.economic_traits.get("fervor",0.3)))
		if p.occupation_id == "guard": w *= 0.4
		weights.append(w)
		total += w
	var roll: float = rng.randf()*total
	for i in range(pool.size()):
		roll -= float(weights[i])
		if roll <= 0.0: return pool[i]
	return pool.back()

# Once a day, after the accounts are closed.
static func daily(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	if not sim.economy.active("root"): return
	var rng := rng_for(sim,"root%d" % day)
	if not bool(r.awake):
		r.awake = true
		for i in range(SEED_MEMBERS):
			var p: Dictionary = pick_recruit(sim,rng)
			if not p.is_empty(): join(p)
	revive(sim,day,rng)
	var list: Array = members(sim)
	# Donations: the members are fervent, they give every day what they can.
	for p in list:
		if p.presence == "resident": sim.economy.transfer(str(p.id),"root",DONATION,"root_donations")
	if str(r.goal) == "": r.goal = pick_goal(rng)
	var op: Dictionary = OPS[str(r.goal)]
	# Recruitment: paid, slow, faster when the planned action lacks hands.
	if r.plan.is_empty() and purse(sim) >= RECRUIT_COST:
		var chance: float = 0.15 if list.size() < int(op.crew) else 0.05
		if rng.randf() < chance:
			var recruit: Dictionary = pick_recruit(sim,rng)
			if not recruit.is_empty() and sim.economy.transfer("root",str(recruit.id),RECRUIT_COST,"root_recruitment") > 0:
				join(recruit)
				list = members(sim)
	if not r.plan.is_empty(): retarget(sim,rng)
	if r.plan.is_empty():
		if day >= int(r.next_plan) and purse(sim) >= int(op.cost) and at_hand(sim).size() >= int(op.crew):
			plan(sim,day,rng)
	elif day >= int(r.plan.day):
		strike(sim,day,rng)

# Fewer than 2 faithful left (deaths, departures): a while later the Root finds two
# again, for nothing; the fungus always has believers somewhere (decision 2026-12-14).
static func revive(sim, day: int, rng: RandomNumberGenerator) -> void:
	var r: Dictionary = ensure(sim.state)
	var n: int = members(sim).size()
	if n >= MIN_MEMBERS:
		r.erase("revive_day")
		return
	if not r.has("revive_day"):
		r.revive_day = day+rng.randi_range(REVIVE_MIN,REVIVE_MAX)
		return
	if day < int(r.revive_day): return
	for i in range(MIN_MEMBERS-n):
		var p: Dictionary = pick_recruit(sim,rng)
		if not p.is_empty(): join(p)
	r.erase("revive_day")
	sim.log_fact("root_revived",{"members":members(sim).size()})

static func pick_goal(rng: RandomNumberGenerator) -> String:
	var total: int = 0
	for k in KINDS: total += int(OPS[k].weight)
	var roll: int = rng.randi_range(1,total)
	for k in KINDS:
		roll -= int(OPS[k].weight)
		if roll <= 0: return k
	return "close"

static func building_targets(sim, kind: String) -> Array:
	var list: Array = sim.state.map.buildings.filter(func(b): return not str(b.definition_id) in SPARED and not b.has("site") and not bool(b.get("perimeter_tower",false)))
	if kind == "kill": list = list.filter(func(b): return str(b.definition_id) in CROWDS)
	list.sort_custom(func(a,b): return str(a.id) < str(b.id))
	return list

static func stock_targets(sim) -> Array:
	return STOCKS.filter(func(k): return sim.ledger.amount(k) >= 5000)

# Chooses a target for an action; empty when none exists.
static func target_for(sim, kind: String, rng: RandomNumberGenerator) -> Dictionary:
	match kind:
		"stores":
			var stocks: Array = stock_targets(sim)
			return {} if stocks.is_empty() else {"stock":str(stocks[rng.randi_range(0,stocks.size()-1)])}
		"advisor":
			var list: Array = sim.state.get("council",{}).get("advisors",[])
			if list.is_empty(): return {}
			var a: Dictionary = list[rng.randi_range(0,list.size()-1)]
			return {"advisor":str(a.id),"advisor_name":str(a.name)}
		_:
			var list: Array = building_targets(sim,kind)
			if list.is_empty() and kind == "kill": list = building_targets(sim,"close")
			if list.is_empty(): return {}
			var b: Dictionary = list[rng.randi_range(0,list.size()-1)]
			return {"target":str(b.id),"place":str(b.definition_id)}

static func plan(sim, day: int, rng: RandomNumberGenerator) -> void:
	var r: Dictionary = ensure(sim.state)
	var kind: String = str(r.goal)
	var target: Dictionary = target_for(sim,kind,rng)
	if target.is_empty():
		r.goal = ""
		return
	# What the informants would report if they got it wrong: another action, elsewhere,
	# another day. The roll decides once for all how reliable the forecast is.
	var other: Array = KINDS.filter(func(k): return k != kind)
	var decoy_kind: String = str(other[rng.randi_range(0,other.size()-1)])
	var decoy: Dictionary = target_for(sim,decoy_kind,rng)
	decoy.kind = decoy_kind
	r.plan = {"kind":kind,"day":day+rng.randi_range(3,6),"target":target,"roll":snappedf(rng.randf(),0.001),"decoy":decoy,"decoy_shift":rng.randi_range(-3,3)}

# A target that no longer exists (the building destroyed or moved, the stock used up,
# the advisor gone): the cult chooses something else, of the same kind if it can,
# otherwise another action it can afford. The day stays.
static func valid(sim, kind: String, target: Dictionary) -> bool:
	match kind:
		"stores": return sim.ledger.amount(str(target.get("stock",""))) >= 1000
		"advisor": return sim.state.get("council",{}).get("advisors",[]).any(func(a): return str(a.id) == str(target.get("advisor","")))
	return not sim.agents.building_by_id(str(target.get("target",""))).is_empty()

static func retarget(sim, rng: RandomNumberGenerator) -> void:
	var r: Dictionary = ensure(sim.state)
	var p: Dictionary = r.plan
	if valid(sim,str(p.kind),p.target): return
	var kinds: Array = [str(p.kind)]
	for k in KINDS:
		if k != str(p.kind) and int(OPS[k].cost) <= int(OPS[str(p.kind)].cost) and int(OPS[k].crew) <= int(OPS[str(p.kind)].crew): kinds.append(k)
	for k in kinds:
		var t: Dictionary = target_for(sim,k,rng)
		if t.is_empty(): continue
		p.kind = k
		p.target = t
		r.goal = k
		sim.log_fact("root_retarget",{"kind":k})
		return
	r.plan = {}
	r.goal = ""

static func foil_chance(state: Dictionary) -> float:
	return FOIL_MAX*float(Intel.knowledge(state,"root"))/100.0

# Pays an action's cost to residents (materials, bribes, informers' silence): the money
# stays in the bastion.
static func spend(sim, amount: int, rng: RandomNumberGenerator, reason: String) -> void:
	var pool: Array = adults(sim)
	if pool.is_empty(): return
	var left: int = mini(amount,purse(sim))
	while left > 0:
		var chunk: int = mini(left,1000)
		var p: Dictionary = pool[rng.randi_range(0,pool.size()-1)]
		var moved: int = sim.economy.transfer("root",str(p.id),chunk,reason)
		if moved <= 0: return
		left -= moved

static func crew(sim, kind: String, rng: RandomNumberGenerator) -> Array:
	var list: Array = at_hand(sim)
	var out: Array = []
	while out.size() < int(OPS[kind].crew) and not list.is_empty():
		out.append(list.pop_at(rng.randi_range(0,list.size()-1)))
	return out

static func strike(sim, day: int, rng: RandomNumberGenerator) -> void:
	var r: Dictionary = ensure(sim.state)
	var p: Dictionary = r.plan
	var kind: String = str(p.kind)
	var op: Dictionary = OPS[kind]
	r.plan = {}
	r.goal = ""
	r.next_plan = day+rng.randi_range(10,15)
	var team: Array = crew(sim,kind,rng)
	if team.size() < int(op.crew): return
	var data: Dictionary = {"variant":kind,"kind":kind}
	if rng.randf() < foil_chance(sim.state):
		# The informants knew: the guards wait for them. Half the money is lost and some
		# of the team is caught.
		spend(sim,int(op.cost)/2,rng,"root_operation")
		var caught: Array = []
		var n: int = rng.randi_range(1,maxi(1,int(team.size()/2)))
		for i in range(n):
			if members(sim).size() <= MIN_MEMBERS or team.is_empty(): break
			var m: Dictionary = team.pop_at(rng.randi_range(0,team.size()-1))
			renounce(m)
			caught.append(str(m.id))
		data.caught = caught.size()
		data.captured = caught
		data.merge(target_names(sim,p.target))
		r.foiled = int(r.foiled)+1
		sim.log_fact("root_foiled",{"kind":kind,"caught":caught.size()})
		queue(sim,"root_foiled",data)
		return
	spend(sim,int(op.cost),rng,"root_operation")
	var target: Dictionary = p.target
	data.merge(target_names(sim,target))
	match kind:
		"close","damage","destroy":
			var b: Dictionary = sim.agents.building_by_id(str(target.get("target","")))
			if b.is_empty():
				var again: Dictionary = target_for(sim,kind,rng)
				if again.is_empty(): return
				b = sim.agents.building_by_id(str(again.target))
				data.merge(again,true)
			if kind == "close":
				var days: int = rng.randi_range(3,6)
				b.closed_until = day+days
				data.days = days
			elif kind == "damage":
				var lost: int = rng.randi_range(25,50)
				b.condition = maxf(0.0,float(b.get("condition",100.0))-lost)
				data.lost = lost
			else:
				sim.demolish(str(b.id))
		"stores":
			var key: String = str(target.get("stock",""))
			if sim.ledger.amount(key) < 1000:
				var again: Dictionary = target_for(sim,kind,rng)
				if again.is_empty(): return
				key = str(again.stock)
			var share: int = rng.randi_range(25,50)
			var gone: int = int(sim.ledger.amount(key)*share/100)
			if gone > 0: sim.ledger.apply({key:-gone},"root_attack","public")
			data.stock = key
			data.share = share
		"kill":
			var pool: Array = adults(sim).filter(func(x): return not bool(x.get("root_member",false)))
			var n: int = mini(rng.randi_range(1,3),pool.size())
			var names: Array = []
			for i in range(n):
				var v: Dictionary = pool.pop_at(rng.randi_range(0,pool.size()-1))
				names.append(str(v.name))
				kill(sim,v,"root_attack")
			data.victims = n
			data.victim_names = ", ".join(names)
		"advisor":
			var id: String = str(target.get("advisor",""))
			var list: Array = sim.state.get("council",{}).get("advisors",[])
			if not list.any(func(a): return str(a.id) == id):
				if list.is_empty(): return
				var a: Dictionary = list[rng.randi_range(0,list.size()-1)]
				id = str(a.id)
				data.advisor_name = str(a.name)
			load("res://simulation/events.gd").replace_advisor(sim,id,day)
	# Some of the team die during the action.
	var dead: int = 0
	for m in team:
		if rng.randf() < float(op.loss) and members(sim).size() > MIN_MEMBERS:
			kill(sim,m,"root_operation")
			dead += 1
	data.fanatics_dead = dead
	r.strikes = int(r.strikes)+1
	sim.log_fact("root_strike",{"kind":kind})
	queue(sim,"root_strike",data)

static func target_names(_sim, target: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in ["place","stock","advisor_name","target"]:
		if target.has(k): out[k] = target[k]
	return out

static func kill(sim, p: Dictionary, cause: String) -> void:
	if p.is_empty() or not p.alive: return
	sim.agents.die(p,cause,sim.economy)
	sim.log_fact("death",{"id":p.id,"name":p.name,"cause":cause})
	sim.agents.reconcile()

static func queue(sim, id: String, data: Dictionary) -> void:
	ensure(sim.state).queue.append({"id":id,"data":data})

static func next_queued(sim) -> String:
	var q: Array = ensure(sim.state).queue
	return "" if q.is_empty() else str(q[0].id)

# How the informants word an action ("close the forge"); empty target: kind only.
static func action_text(sim, kind: String, target: Dictionary, lang: String) -> String:
	var fr: bool = lang == "fr"
	var place: String = ""
	if target.has("place"):
		var b: Dictionary = sim.catalog.data.buildings.get(str(target.place),{})
		place = str(b.get(lang,b.get("en","")))
	var stock: String = ""
	if target.has("stock"):
		var t: Dictionary = load("res://simulation/events.gd").texts().get("stocks",{}).get(str(target.stock),{})
		stock = str(t.get(lang,t.get("en","")))
	match kind:
		"close": return ("faire fermer %s" % place if place != "" else "faire fermer un atelier") if fr else ("shut down %s" % place if place != "" else "shut down a workplace")
		"damage": return ("saboter %s" % place if place != "" else "saboter un atelier") if fr else ("sabotage %s" % place if place != "" else "sabotage a workplace")
		"destroy": return ("détruire %s" % place if place != "" else "détruire un bâtiment") if fr else ("destroy %s" % place if place != "" else "destroy a building")
		"stores": return ("détruire nos réserves de %s" % stock if stock != "" else "détruire une partie de nos réserves") if fr else ("destroy our stores of %s" % stock if stock != "" else "destroy part of our stores")
		"kill": return ("tuer des habitants à %s" % place if place != "" else "tuer des habitants") if fr else ("kill residents at %s" % place if place != "" else "kill residents")
		"advisor": return ("assassiner le conseiller %s" % str(target.advisor_name) if target.has("advisor_name") else "assassiner un conseiller") if fr else ("murder advisor %s" % str(target.advisor_name) if target.has("advisor_name") else "murder an advisor")
	return kind

# --- Arrest ----------------------------------------------------------------------------

static func can_arrest(sim) -> bool:
	var r: Dictionary = ensure(sim.state)
	return bool(r.awake) and Intel.knowledge(sim.state,"root") >= ARREST_KNOWLEDGE and sim.day() >= int(r.raid_ready) and members(sim).size() > MIN_MEMBERS and not Army.soldiers(sim).is_empty()

# What a member is worth in a raid: a guard in the Root fights against the other guards.
static func fighter(p: Dictionary) -> float:
	return FANATIC_GUARD if p.occupation_id == "guard" and p.work_id != "" else FANATIC

# The guards raid the cult's hiding places. Returns the report.
static func arrest(sim, day: int) -> Dictionary:
	if not can_arrest(sim): return {}
	var r: Dictionary = ensure(sim.state)
	var rng := rng_for(sim,"raid%d" % day)
	var guards: Array = Army.soldiers(sim).filter(func(g): return not bool(g.get("root_member",false)))
	var fanatics: Array = at_hand(sim)
	var kit: Dictionary = Army.equipment(sim)
	var defence: float = 0.0
	for g in guards: defence += 3.0*Army.soldier_force(sim,g,kit.get(g.id,{}))
	var attack: float = 0.0
	for f in fanatics: attack += fighter(f)
	defence *= rng.randf_range(0.8,1.2)
	attack *= rng.randf_range(0.8,1.2)
	var won: bool = defence >= attack
	# Deaths on both sides.
	var guards_dead: int = 0
	var risk: float = clampf(0.15*attack/maxf(1.0,defence),0.02,0.5)*(1.0 if won else 2.0)
	for g in guards:
		if rng.randf() < risk:
			kill(sim,g,"root_raid")
			guards_dead += 1
	var dead: int = 0
	var toll: int = int(ceil(float(fanatics.size())*(rng.randf_range(0.1,0.3) if won else rng.randf_range(0.0,0.1))))
	for i in range(toll):
		if members(sim).size() <= MIN_MEMBERS or fanatics.is_empty(): break
		kill(sim,fanatics.pop_at(rng.randi_range(0,fanatics.size()-1)),"root_raid")
		dead += 1
	# The rest are caught, but a few always slip away.
	var captured: Array = []
	var share: float = 1.0 if won else rng.randf_range(0.0,0.25)
	var takeable: int = maxi(0,int(round(fanatics.size()*share)))
	for i in range(takeable):
		if members(sim).size() <= MIN_MEMBERS or fanatics.is_empty(): break
		var m: Dictionary = fanatics.pop_at(rng.randi_range(0,fanatics.size()-1))
		renounce(m)
		captured.append(str(m.id))
	var seized: int = 0
	if won:
		var wanted: int = int(purse(sim)*rng.randf_range(0.4,0.7))
		wanted = mini(wanted,maxi(0,purse(sim)-MIN_PURSE))
		if wanted > 0: seized = sim.economy.transfer("root","public",wanted,"root_seized")
	Intel.ensure(sim.state).knowledge["root"] = minf(float(Intel.ensure(sim.state).knowledge.get("root",0.0)),AFTER_RAID_KNOWLEDGE)
	r.raid_ready = day+RAID_COOLDOWN
	r.plan = {}
	r.goal = ""
	r.next_plan = maxi(int(r.next_plan),day+15)
	r.raids = int(r.raids)+1
	var report: Dictionary = {"variant":"won" if won else "lost","won":won,"guards_dead":guards_dead,"fanatics_dead":dead,"caught":captured.size(),"captured":captured,"seized":int(seized/100)}
	sim.log_fact("root_raid",{"won":won,"guards_dead":guards_dead,"fanatics_dead":dead,"caught":captured.size(),"seized":int(seized/100)})
	queue(sim,"root_raid",report)
	return report

# --- Letters ---------------------------------------------------------------------------

static func weight(_sim, _id: String, _day: int) -> float:
	return 0.0 # opened from the queue only

static func prepare(sim, id: String, _rng: RandomNumberGenerator) -> Dictionary:
	var q: Array = ensure(sim.state).queue
	if q.is_empty() or str(q[0].id) != id: return {"cancel":true}
	return q.pop_front().data

static func opt(id: String, tags: Dictionary) -> Dictionary:
	return {"id":id,"tags":tags}

static func options(_sim, id: String, d: Dictionary) -> Array:
	match id:
		"root_strike": return [opt("investigate",{"order":2,"safety":2,"money":-1}),opt("blame",{"order":2,"faith":-3,"freedom":-1}),opt("silence",{"order":1,"safety":-2,"money":1})]
		"root_foiled": return [opt("interrogate",{"order":2,"safety":2}),opt("execute",{"order":3,"freedom":-3,"morale":-1}),opt("release",{"freedom":2,"safety":-1})]
		"root_raid":
			if int(d.get("caught",0)) <= 0: return [opt("regroup",{"order":1})]
			return [opt("execute",{"order":3,"freedom":-3,"morale":-1}),opt("exile",{"order":2,"safety":1}),opt("release",{"freedom":2,"safety":-1})]
	return []

static func note(sim, key: String, values: Dictionary) -> void:
	var ev: Dictionary = sim.state.events
	ev.outcome = {"event":str(ev.pending.get("id","")),"key":key,"values":values}
	sim.log_fact("event_outcome",{"event":ev.outcome.event,"outcome":key})

static func shift(people: Array, amount: int) -> void:
	for p in people:
		if p.alive: p.support = clampi(int(p.support)+amount,0,100)

static func raise_knowledge(sim, amount: float) -> void:
	var k: Dictionary = Intel.ensure(sim.state).knowledge
	k["root"] = minf(100.0,float(k.get("root",0.0))+amount)

static func prisoners(sim, d: Dictionary) -> Array:
	var out: Array = []
	for id in d.get("captured",[]):
		var p: Dictionary = sim.agents.person(str(id))
		if not p.is_empty() and p.alive and p.presence != "departed": out.append(p)
	return out

# What the Council takes from a prisoner: a share of the money and of the goods
# (tools, clothes, furniture, relics) they own. Returns {"money":jetons,"goods":items}.
static func seize(sim, p: Dictionary, percent: int) -> Dictionary:
	var money: int = int(sim.economy.balance(str(p.id))*percent/100)
	var taken: int = sim.economy.transfer(str(p.id),"public",money,"root_seized") if money > 0 else 0
	var goods: int = 0
	var owned: Dictionary = p.get("aspiration",{}).get("possessions",{})
	for item in owned.keys():
		if not GOODS.has(item): continue
		var n: int = int(int(owned[item])*percent/100)
		if n <= 0: continue
		owned[item] = int(owned[item])-n
		sim.ledger.apply({str(GOODS[item]):n*1000},"root_seized","public")
		goods += n
	return {"money":taken,"goods":goods}

static func seize_all(sim, held: Array, percent: int) -> Dictionary:
	var total: Dictionary = {"money":0,"goods":0}
	for p in held:
		var s: Dictionary = seize(sim,p,percent)
		total.money += int(s.money)
		total.goods += int(s.goods)
	return {"seized_money":int(total.money/100),"seized_goods":int(total.goods)}

static func apply(sim, id: String, option: String, d: Dictionary, day: int) -> void:
	var events = load("res://simulation/events.gd")
	match id:
		"root_strike":
			if option == "investigate":
				sim.economy.transfer("public","external",500,"investigation")
				raise_knowledge(sim,15.0)
				shift(adults(sim),1)
				note(sim,"investigated",{})
			elif option == "blame":
				var f: int = events.dominant_faith(sim)
				sim.economy.ensure_organizations()
				sim.state.economy.relations["faith%d" % f] = maxf(0.0,float(sim.state.economy.relations["faith%d" % f])-20.0)
				shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) == f),-5)
				shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) != f),1)
				note(sim,"blamed",{})
			else:
				# Hushed up: nobody looks for them, they strike again sooner.
				var r: Dictionary = ensure(sim.state)
				r.next_plan = mini(int(r.next_plan),day+5)
				note(sim,"hushed",{})
		"root_foiled","root_raid":
			var held: Array = prisoners(sim,d)
			match option:
				"interrogate":
					raise_knowledge(sim,20.0)
					for p in held: shift([p],-5)
					note(sim,"interrogated",{"count":held.size()})
				"execute":
					# Their goods first, all of them.
					var taken: Dictionary = seize_all(sim,held,100)
					for p in held: kill(sim,p,"execution")
					shift(adults(sim),-1)
					taken.count = held.size()
					note(sim,"executed",taken)
				"exile":
					var taken: Dictionary = seize_all(sim,held,75)
					var gone: int = 0
					for p in held:
						gone += sim.agents.emigrate(p,sim.economy).size()
					sim.agents.reconcile()
					taken.count = gone
					note(sim,"exiled",taken)
				"release":
					# Half their goods, to teach them; they no longer belong to the Root.
					var taken: Dictionary = seize_all(sim,held,50)
					for p in held: shift([p],5)
					taken.count = held.size()
					note(sim,"released",taken)
				_:
					note(sim,"regrouped",{})

# --- Checks ----------------------------------------------------------------------------

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	if not state.has("root"): return issues
	var r: Dictionary = state.root
	if str(r.goal) != "" and not OPS.has(str(r.goal)): issues.append("Invalid root goal")
	if not r.plan.is_empty() and not OPS.has(str(r.plan.get("kind",""))): issues.append("Invalid root plan")
	for p in state.residents:
		if bool(p.get("root_member",false)) and p.alive and int(p.age) < 18: issues.append("Root member under age "+str(p.id))
	return issues
