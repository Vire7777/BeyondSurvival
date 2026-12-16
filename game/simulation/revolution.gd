extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# Revolution (decisions 2026-12-13). The leader is the player and cannot die: the
# only way to lose the bastion from within is to be overthrown.
#
# Two roads lead there, and they can meet:
# 1. Anger. When too many residents stop supporting the leader, anger rises day
#    after day (faster with hunger, broken promises and past repression) and
#    climbs four steps: murmurs, strikes, riots, insurrection. Each step opens a
#    decision. Strikers stop working; riots damage buildings and stocks.
# 2. Plots. An organised group (the guard, the mafia, a faith, the lower
#    districts of a segregated bastion) that gathers enough partisans for several
#    days plots a coup. The leader hears of it only if some guards are still loyal.
#
# An insurrection or a coup is a fight. Only loyal soldiers defend the leader;
# disloyal soldiers join the other side. Loyal residents help, far more weakly.
# If the defence holds, the leader stays, at a cost in lives and in freedom; if it
# fails, the run ends and the defeat names who took power.
const Support = preload("res://simulation/support.gd")
const Locale = preload("res://presentation/localization.gd")

const Society = preload("res://simulation/society.gd")
const Army = preload("res://simulation/army.gd")

const STAGES := ["calm","murmurs","strikes","riots","insurrection"]
const THRESHOLDS := [0,25,45,65,85]
const HYSTERESIS := 10
const DISCONTENT := 30 # support at or below: ready to rise
const LOYAL := 60 # support at or above: defends the leader
const GUARD_LOYAL := 45 # a soldier stays loyal at or above this support
const CIVILIAN := 1.0 # strength of a loyal resident in a fight
const INSURGENT := 1.5 # an insurgent resident fights harder than a loyalist
const PLOT_DAYS := 5
const FACTIONS := ["guard","mafia","faith0","faith1","faith2","faith3","lower"]
const RAW := "R05.raw"
# Advisor plots (decision 2026-12-14): an advisor whose trust stays this low for a week
# may side with the faction closest to their leaning. They still vote sincerely.
const PLOT_TRUST := 20
const PLOT_LOW_DAYS := 7
const PLOT_CHANCE := 20 # percent a day, once the week is past
const DISCOVERY := 5 # percent a day of uncovering a conspiring advisor (more with loyal guards)
const LEANING_FACTION := {"military":"guard","mafia":"mafia","merchant":"mafia","humanist":"lower","pragmatist":"lower"}

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("revolution"):
		state.revolution = {"anger":0,"stage":0,"repression":0,"watch":{},"plot":{},"queue":[],"strike_off_until":0,"curfew_until":0,"promise_until":0,"fights":[]}
	return state.revolution

static func adults(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 18)

static func guards(sim) -> Array:
	return adults(sim).filter(func(p): return p.occupation_id == "guard" and p.work_id != "")

static func loyal_guards(sim) -> Array:
	return guards(sim).filter(func(p): return int(p.support) >= GUARD_LOYAL)

static func stage_name(state: Dictionary) -> String:
	return STAGES[int(ensure(state).stage)]

static func rng(sim, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = int((str(sim.state.seed)+"revolution"+salt).hash())
	return r

# --- Daily ---------------------------------------------------------------------

static func daily(sim, day: int) -> void:
	if str(sim.state.status) != "active": return
	var r: Dictionary = ensure(sim.state)
	var people: Array = adults(sim)
	if people.is_empty(): return
	var n: float = float(people.size())
	var discontent: float = float(people.filter(func(p): return int(p.support) <= DISCONTENT).size())/n
	var loyal: float = float(people.filter(func(p): return int(p.support) >= LOYAL).size())/n
	var hungry: float = float(people.filter(func(p): return int(p.satiety) < 30).size())/n
	var delta: int = int(round(discontent*20.0))-int(round(loyal*8.0))+int(round(hungry*10.0))+2*broken_promises(sim,day)+int(int(r.repression)/10)-1
	if discontent < 0.1: delta = mini(delta,-3)
	r.anger = clampi(int(r.anger)+LeaderEffects.anger(sim.state,delta),0,100)
	if day % 7 == 0: r.repression = maxi(0,int(r.repression)-5)
	update_stage(sim,day)
	update_strike(sim,day)
	if int(r.stage) >= 3: riot(sim,day)
	advisor_plots(sim,day)
	plots(sim,day)

# A promise broken in the last ten days angers more than any hunger.
static func broken_promises(sim, day: int) -> int:
	var count: int = 0
	var since: int = (day-10)*24
	for fact in sim.state.get("history",[]):
		if str(fact.kind) == "promise_broken" and int(fact.tick) >= since: count += 1
	return count

static func update_stage(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var stage: int = int(r.stage)
	var anger: int = int(r.anger)
	while stage < 4 and anger >= THRESHOLDS[stage+1]:
		stage += 1
		if stage >= 2 and day <= int(r.promise_until):
			# Anger came back while a promise to listen still ran: the word is broken.
			r.anger = mini(100,int(r.anger)+10)
			r.promise_until = 0
			sim.log_fact("promise_broken",{"kind":"unrest"})
		r.stage = stage
		sim.log_fact("unrest",{"stage":STAGES[stage],"anger":int(r.anger)})
		queue(r,"unrest_"+STAGES[stage] if stage < 4 else "insurrection")
	while stage > 0 and anger < THRESHOLDS[stage]-HYSTERESIS:
		stage -= 1
		r.stage = stage
		sim.log_fact("unrest",{"stage":STAGES[stage],"anger":anger})

static func queue(r: Dictionary, id: String) -> void:
	# Only the most serious waiting step matters: a later step replaces an earlier one.
	var q: Array = r.queue
	if id.begins_with("unrest_") or id == "insurrection":
		q = q.filter(func(x): return not str(x).begins_with("unrest_") and str(x) != "insurrection")
	if not id in q: q.append(id)
	r.queue = q

# The next decision the revolution forces on the leader (Events.daily opens it).
static func next_event(sim) -> String:
	var r: Dictionary = ensure(sim.state)
	if r.queue.is_empty(): return ""
	var id: String = str(r.queue[0])
	r.queue.remove_at(0)
	return id

# --- Strikes and riots ------------------------------------------------------------

static func update_strike(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var active: bool = int(r.stage) >= 2 and day > int(r.strike_off_until)
	for p in sim.state.residents:
		var striking: bool = active and p.alive and p.work_id != "" and p.occupation_id != "guard" and int(p.support) <= DISCONTENT
		if striking: p.striking = true
		elif p.has("striking"): p.erase("striking")

static func strikers(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and bool(p.get("striking",false)))

static func riot(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var g := rng(sim,"riot%d" % day)
	var chance: float = 0.5 if day > int(r.curfew_until) else 0.25
	if g.randf() >= chance: return
	var targets: Array = sim.state.map.buildings.filter(func(b): return not b.has("site") and str(b.definition_id) not in ["B05"])
	var damaged: String = ""
	if not targets.is_empty():
		var b: Dictionary = targets[g.randi_range(0,targets.size()-1)]
		b.condition = maxf(0.0,float(b.get("condition",100.0))-float(g.randi_range(10,20)))
		damaged = str(b.definition_id)
	var stolen: int = mini(sim.ledger.amount(RAW),g.randi_range(2000,8000))
	if stolen > 0: sim.ledger.apply({RAW:-stolen},"riot","public")
	var rioters: Array = adults(sim).filter(func(p): return int(p.support) <= DISCONTENT)
	for i in range(mini(rioters.size(),g.randi_range(1,3))):
		var p: Dictionary = rioters[g.randi_range(0,rioters.size()-1)]
		p.health = maxi(1,int(p.health)-g.randi_range(8,20))
	sim.log_fact("riot",{"building":damaged,"stolen":stolen})

# --- Plots --------------------------------------------------------------------------

# The partisans a faction could raise today (empty: no plot possible).
static func partisans(sim, faction: String) -> Array:
	var people: Array = adults(sim)
	var n: int = people.size()
	if n == 0: return []
	sim.economy.ensure_organizations()
	var influence: Dictionary = sim.state.economy.get("influence",{})
	match faction:
		"guard":
			var g: Array = guards(sim)
			if g.size() < 3: return []
			var total: int = 0
			for p in g: total += int(p.support)
			if total/g.size() >= 40+5*conspirators(sim,"guard").size(): return []
			return g.filter(func(p): return int(p.support) < GUARD_LOYAL)
		"mafia":
			var k: int = conspirators(sim,"mafia").size()
			if float(influence.get("mafia",0.0)) < 50.0-15.0*k: return []
			# Scenario S05: the leader is the mafia's man, so its followers rise with him, content or not.
			var with_leader: bool = str(sim.state.get("scenario",{}).get("coup_followers","")) == "mafia"
			var list: Array = people.filter(func(p): return bool(p.get("mafia_support",false)) and (with_leader or int(p.support) < 50))
			return list if list.size() >= int(ceil(n*maxf(0.05,0.2-0.05*k))) else []
		"lower":
			if not Society.has(sim.state,"segregated"): return []
			var poor: Array = people.filter(func(p): return str(p.get("class","")) != "upper")
			var angry: Array = poor.filter(func(p): return int(p.support) <= DISCONTENT+5)
			return angry if poor.size() > 0 and float(angry.size())/float(poor.size()) >= maxf(0.2,0.5-0.1*conspirators(sim,"lower").size()) else []
	if faction.begins_with("faith"):
		var f: int = int(faction.substr(5))
		var k: int = conspirators(sim,faction).size()
		if float(influence.get(faction,0.0)) < 50.0-15.0*k: return []
		var list: Array = people.filter(func(p): return int(p.get("faith",-1)) == f and int(p.support) < 45)
		return list if list.size() >= int(ceil(n*maxf(0.05,0.2-0.05*k))) else []
	return []

static func plots(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	if not r.plot.is_empty():
		if day >= int(r.plot.strike_day): coup(sim,day)
		return
	for f in FACTIONS:
		var ready: bool = not partisans(sim,f).is_empty()
		r.watch[f] = int(r.watch.get(f,0))+1 if ready else 0
		if int(r.watch[f]) >= PLOT_DAYS:
			var g := rng(sim,"plot%d" % day)
			var informed: bool = int(sim.state.get("intel",{}).get("knowledge",{}).get("dissidents",0)) >= 75
			r.plot = {"faction":f,"start":day,"strike_day":day+g.randi_range(5,10),"known":informed or not loyal_guards(sim).is_empty()}
			r.watch[f] = 0
			sim.log_fact("plot",{"faction":f,"known":r.plot.known})
			if bool(r.plot.known): queue(r,"coup_plot")
			return

static func coup(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var faction: String = str(r.plot.faction)
	var rebels: Array = partisans(sim,faction)
	r.plot = {}
	if rebels.is_empty():
		sim.log_fact("coup",{"faction":faction,"outcome":"fizzled"})
		return
	var result: Dictionary = fight(sim,day,rebels,faction)
	if str(result.outcome) == "held":
		sim.economy.ensure_organizations()
		if sim.state.economy.influence.has(faction): sim.state.economy.influence[faction] = maxf(0.0,float(sim.state.economy.influence[faction])-25.0)

# --- The fight ----------------------------------------------------------------------

# Rebels: the residents who rise (civilians and disloyal soldiers). Returns the
# fight report; a lost fight ends the run.
static func fight(sim, day: int, rebels: Array, faction: String) -> Dictionary:
	var r: Dictionary = ensure(sim.state)
	var g := rng(sim,"fight%d%s" % [day,faction])
	# A soldier is worth three times their army force (training, weapon, armour).
	var kit: Dictionary = Army.equipment(sim)
	var rebel_ids: Dictionary = {}
	for p in rebels: rebel_ids[p.id] = true
	# Disloyal soldiers always side with the rebels.
	for p in guards(sim):
		if int(p.support) < GUARD_LOYAL: rebel_ids[p.id] = true
	var defenders: Array = adults(sim).filter(func(p): return not rebel_ids.has(p.id) and (int(p.support) >= LOYAL or (p.occupation_id == "guard" and p.work_id != "")))
	var attackers: Array = adults(sim).filter(func(p): return rebel_ids.has(p.id))
	var defence: float = 0.0
	for p in defenders: defence += 3.0*Army.soldier_force(sim,p,kit.get(p.id,{})) if p.occupation_id == "guard" and p.work_id != "" else CIVILIAN
	var attack: float = 0.0
	for p in attackers: attack += 3.0*Army.soldier_force(sim,p,kit.get(p.id,{})) if p.occupation_id == "guard" else INSURGENT
	# Advisors in the plot bring their followers; a plot the leader let run is a trap.
	var plotters: Array = conspirators(sim,faction)
	attack *= 1.0+0.15*plotters.filter(func(a): return not bool(a.get("watched",false))).size()
	if plotters.any(func(a): return bool(a.get("watched",false))): defence *= 1.5
	defence *= g.randf_range(0.8,1.2)
	attack *= g.randf_range(0.8,1.2)
	var held: bool = defence >= attack
	var dead: Array = []
	if held:
		var toll: int = int(ceil(float(attackers.size())*g.randf_range(0.1,0.25)))
		for i in range(mini(toll,attackers.size())):
			var p: Dictionary = attackers[g.randi_range(0,attackers.size()-1)]
			if not p.alive: continue
			kill(sim,p)
			dead.append(p.id)
		# Soldiers who turned against the leader are thrown out of the guard.
		for p in attackers:
			if p.alive and p.occupation_id == "guard":
				p.work_id = ""
				p.occupation_id = "unemployed"
		for p in adults(sim):
			if rebel_ids.has(p.id): Support.change(p,-5,"revolt")
			elif int(p.support) >= LOYAL: Support.change(p,3,"revolt")
		r.anger = mini(int(r.anger),35)
		r.stage = 1
		r.repression = int(r.repression)+20
		push(sim,{"power":10,"army":5},day)
	var report: Dictionary = {"day":day,"faction":faction,"defence":int(defence),"attack":int(attack),"outcome":"held" if held else "overthrown","dead":dead.size(),"defenders":defenders.size(),"rebels":attackers.size()}
	r.fights.append(report)
	if r.fights.size() > 10: r.fights.pop_front()
	sim.log_fact("insurrection",report)
	if held:
		# The advisors who plotted are unmasked and replaced.
		for a in plotters:
			sim.log_fact("advisor_unmasked",{"advisor":str(a.name),"faction":faction})
			events_script().replace_advisor(sim,str(a.id),day)
	if not held: sim.lose_power("revolution_"+faction)
	return report

# --- Advisor plots ---------------------------------------------------------------------

static func conspirators(sim, faction: String) -> Array:
	if not sim.state.has("council"): return []
	return sim.state.council.get("advisors",[]).filter(func(a): return str(a.get("plot","")) == faction)

static func plot_faction(sim, a: Dictionary) -> String:
	var leaning: String = str(a.leaning)
	if leaning == "faith": return "faith%d" % int(a.faith)
	if leaning == "traditionalist":
		# The faith with the most influence, if any.
		sim.economy.ensure_organizations()
		var best: String = ""
		for i in range(4):
			var f: String = "faith%d" % i
			if float(sim.state.economy.influence.get(f,0.0)) > (0.0 if best == "" else float(sim.state.economy.influence.get(best,0.0))): best = f
		return best if best != "" else "guard"
	return str(LEANING_FACTION.get(leaning,"lower"))

static func advisor_plots(sim, day: int) -> void:
	if not sim.state.has("council"): return
	var r: Dictionary = ensure(sim.state)
	var g := rng(sim,"advisors%d" % day)
	for a in sim.state.council.get("advisors",[]):
		if str(a.get("plot","")) != "":
			# A plotting advisor may be uncovered: by loyal guards, by the Council's informants.
			var chance: int = DISCOVERY+LeaderEffects.plot_discovery(sim.state)+(3 if not loyal_guards(sim).is_empty() else 0)+int(sim.state.get("intel",{}).get("knowledge",{}).get("council",0))/4
			if not bool(a.get("known",false)) and g.randi_range(1,100) <= chance:
				a.known = true
				r.unmasked = str(a.id)
				queue(r,"advisor_plot")
				sim.log_fact("advisor_plot",{"advisor":str(a.name),"faction":str(a.plot)})
			continue
		a.low_days = int(a.get("low_days",0))+1 if int(a.trust) <= PLOT_TRUST else 0
		if int(a.low_days) >= PLOT_LOW_DAYS and g.randi_range(1,100) <= PLOT_CHANCE:
			a.plot = plot_faction(sim,a)
			a.low_days = 0
			sim.log_fact("advisor_conspires",{"advisor":str(a.name),"faction":str(a.plot)})

static func unmasked(sim) -> Dictionary:
	var id: String = str(ensure(sim.state).get("unmasked",""))
	for a in sim.state.get("council",{}).get("advisors",[]):
		if str(a.id) == id: return a
	return {}

static func kill(sim, p: Dictionary) -> void:
	sim.agents.die(p,"revolution",sim.economy)
	sim.log_fact("death",{"id":p.id,"cause":"revolution"})

static func push(sim, deltas: Dictionary, day: int) -> void:
	var soc: Dictionary = Society.ensure(sim.state)
	for a in deltas:
		if soc.axes.has(a): soc.axes[a] = clampi(int(soc.axes[a])+int(deltas[a]),-100,100)
	Society.update(sim,day)

# --- The leader's answers ------------------------------------------------------------

static func ids() -> Array:
	return ["unrest_murmurs","unrest_strikes","unrest_riots","insurrection","coup_plot","advisor_plot"]

static func prepare(sim, id: String) -> Dictionary:
	var r: Dictionary = ensure(sim.state)
	var people: Array = adults(sim)
	var d: Dictionary = {"discontent":people.filter(func(p): return int(p.support) <= DISCONTENT).size(),"guards":guards(sim).size(),"loyal_guards":loyal_guards(sim).size(),"strikers":strikers(sim).size()}
	if id == "coup_plot":
		if r.plot.is_empty(): return {"cancel":true}
		d.faction = str(r.plot.faction)
		d.partisans = partisans(sim,d.faction).size()
	if id == "insurrection": d.rebels = d.discontent
	if id == "advisor_plot":
		var a: Dictionary = unmasked(sim)
		if a.is_empty() or str(a.get("plot","")) == "": return {"cancel":true}
		d.advisor = str(a.name)
		d.faction = str(a.plot)
		d.gender = str(a.gender)
	return d

static func options(sim, id: String) -> Array:
	match id:
		"unrest_murmurs": return [opt("listen",{"freedom":2,"morale":1}),opt("promise",{"morale":2,"order":-1}),opt("ignore",{"order":1,"morale":-1})]
		"unrest_strikes": return [opt("concede",{"money":-2,"morale":2}),opt("break",{"order":3,"freedom":-3,"morale":-2}),opt("wait",{"money":1,"order":-1})]
		"unrest_riots": return [opt("curfew",{"order":3,"freedom":-2}),opt("share",{"food":-2,"morale":3}),opt("repress",{"order":4,"freedom":-4,"morale":-3})]
		"insurrection": return [opt("resist",{"order":4,"freedom":-3,"safety":-2}),opt("concede",{"money":-3,"morale":3,"order":-2}),opt("abdicate",{"safety":2,"order":-4})]
		"coup_plot": return [opt("arrest",{"order":3,"freedom":-3}),opt("negotiate",{"morale":1,"money":-1,"order":-1}),opt("ignore",{"freedom":1,"safety":-3})]
		"advisor_plot": return [opt("exile",{"order":2,"safety":1}),opt("trial",{"order":4,"freedom":-3}),opt("pardon",{"morale":2,"freedom":2,"safety":-2}),opt("watch",{"safety":-1,"order":1})]
	return []

static func opt(id: String, tags: Dictionary) -> Dictionary:
	return {"id":id,"tags":tags}

static func shift(people: Array, amount: int) -> void:
	for p in people: Support.change(p,amount)

# Returns the outcome key to show (empty: none) and its values.
static func apply(sim, id: String, option: String, day: int) -> Dictionary:
	var r: Dictionary = ensure(sim.state)
	var unhappy: Array = adults(sim).filter(func(p): return int(p.support) <= DISCONTENT)
	match id:
		"unrest_murmurs":
			if option == "listen":
				r.anger = maxi(0,int(r.anger)-8)
				shift(unhappy,2)
			elif option == "promise":
				r.anger = maxi(0,int(r.anger)-12)
				r.promise_until = day+20
		"unrest_strikes":
			if option == "concede":
				var list: Array = strikers(sim)
				for p in list: sim.economy.transfer("public",p.id,mini(100,sim.economy.balance("public")),"strike_settlement")
				r.anger = maxi(0,int(r.anger)-15)
				r.strike_off_until = day+10
				shift(list,3)
				update_strike(sim,day)
				return {"key":"settled","values":{"count":list.size()}}
			elif option == "break":
				if loyal_guards(sim).is_empty():
					r.anger = mini(100,int(r.anger)+5)
					return {"key":"no_guard","values":{}}
				shift(strikers(sim),-4)
				r.strike_off_until = day+10
				r.repression = int(r.repression)+10
				r.anger = mini(100,int(r.anger)+5)
				update_strike(sim,day)
				return {"key":"broken","values":{}}
		"unrest_riots":
			if option == "curfew":
				r.curfew_until = day+7
				r.repression = int(r.repression)+5
			elif option == "share":
				var qty: int = mini(sim.ledger.amount(RAW),unhappy.size()*1000)
				if qty > 0: sim.ledger.apply({RAW:-qty},"riot_share","public")
				shift(unhappy,4)
				r.anger = maxi(0,int(r.anger)-15)
				return {"key":"shared","values":{"portions":int(qty/1000)}}
			elif option == "repress":
				if loyal_guards(sim).is_empty():
					r.anger = mini(100,int(r.anger)+5)
					return {"key":"no_guard","values":{}}
				var g := rng(sim,"repress%d" % day)
				var dead: int = 0
				for i in range(mini(unhappy.size(),g.randi_range(1,3))):
					var p: Dictionary = unhappy[g.randi_range(0,unhappy.size()-1)]
					if p.alive:
						kill(sim,p)
						dead += 1
				r.anger = maxi(0,int(r.anger)-20)
				r.repression = int(r.repression)+25
				shift(unhappy,-5)
				return {"key":"repressed","values":{"dead":dead}}
		"insurrection":
			if option == "resist":
				var report: Dictionary = fight(sim,day,unhappy,"people")
				return {"key":str(report.outcome),"values":{"dead":int(report.dead)}}
			elif option == "concede":
				var tax: int = int(sim.state.economy.get("tax_percent",20))
				sim.state.economy.tax_percent = maxi(5,tax-10)
				shift(adults(sim),5)
				r.anger = 55
				r.stage = 2
				r.repression = maxi(0,int(r.repression)-10)
				return {"key":"conceded","values":{"tax":int(sim.state.economy.tax_percent)}}
			else:
				sim.lose_power("abdication")
		"advisor_plot":
			var a: Dictionary = unmasked(sim)
			r.unmasked = ""
			if a.is_empty(): return {}
			var faction: String = str(a.plot)
			var name: String = str(a.name)
			sim.economy.ensure_organizations()
			var influence: Dictionary = sim.state.economy.influence
			match option:
				"exile":
					events_script().replace_advisor(sim,str(a.id),day)
					if influence.has(faction): influence[faction] = maxf(0.0,float(influence[faction])-10.0)
					shift(partisans(sim,faction),-2)
					return {"key":"exiled","values":{"advisor":name}}
				"trial":
					events_script().replace_advisor(sim,str(a.id),day)
					if influence.has(faction): influence[faction] = maxf(0.0,float(influence[faction])-20.0)
					r.repression = int(r.repression)+10
					r.anger = mini(100,int(r.anger)+5)
					for other in events_script().advisors(sim): other.trust = maxi(0,int(other.trust)-5)
					return {"key":"tried","values":{"advisor":name}}
				"pardon":
					a.plot = ""
					a.known = false
					a.low_days = 0
					a.trust = 45
					return {"key":"pardoned","values":{"advisor":name}}
				_:
					# Let it run: the leader now knows whom to watch. If the faction rises,
					# the loyal defence is ready for it.
					a.watched = true
					return {"key":"watched","values":{"advisor":name}}
		"coup_plot":
			if r.plot.is_empty(): return {}
			var faction: String = str(r.plot.faction)
			var list: Array = partisans(sim,faction)
			if option == "arrest":
				if loyal_guards(sim).is_empty(): return {"key":"no_guard","values":{}}
				shift(list,-6)
				r.repression = int(r.repression)+15
				r.anger = mini(100,int(r.anger)+5)
				sim.economy.ensure_organizations()
				if sim.state.economy.influence.has(faction): sim.state.economy.influence[faction] = maxf(0.0,float(sim.state.economy.influence[faction])-20.0)
				r.plot = {}
				return {"key":"arrested","values":{"count":list.size()}}
			elif option == "negotiate":
				shift(list,8)
				r.anger = maxi(0,int(r.anger)-5)
				sim.economy.ensure_organizations()
				if sim.state.economy.influence.has(faction): sim.state.economy.influence[faction] = minf(100.0,float(sim.state.economy.influence[faction])+10.0)
				r.plot = {}
				return {"key":"negotiated","values":{}}
	return {}

# --- For the player -------------------------------------------------------------------

static func lines(state: Dictionary, lang: String) -> Array:
	var r: Dictionary = ensure(state)
	var names := {"calm":["Calm","Calme"],"murmurs":["Murmurs","Murmures"],"strikes":["Strikes","Grèves"],"riots":["Riots","Émeutes"],"insurrection":["Insurrection","Insurrection"]}
	var pair: Array = names[STAGES[int(r.stage)]]
	var out: Array = [Locale.text(lang,"Social climate: ","Climat social : ")+Locale.text(lang,pair[0],pair[1])]
	if not r.fights.is_empty():
		var last: Dictionary = r.fights.back()
		var outcome := Locale.text(lang,"put down","maté") if str(last.outcome) == "held" else Locale.text(lang,"victorious","victorieux")
		out.append(Locale.text(lang,"Last uprising: day %d, %s","Dernier soulèvement : jour %d, %s") % [int(last.day),outcome])
	return out

static func errors(state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not state.has("revolution"): return out
	var r: Dictionary = state.revolution
	if int(r.anger) < 0 or int(r.anger) > 100: out.append("revolution anger out of range")
	if int(r.stage) < 0 or int(r.stage) > 4: out.append("revolution stage out of range")
	return out

# events.gd preloads this script, so it is loaded at run time here.
static func events_script() -> GDScript:
	return load("res://simulation/events.gd")
