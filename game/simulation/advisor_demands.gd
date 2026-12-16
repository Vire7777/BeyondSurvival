extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# Advisors' personal demands (decision 2026-12-15). Every 6 to 10 days one advisor
# writes to the leader with a request that fits their character: more guards, a lower
# or higher tax, full rations, a food reserve, money for their faith or their friends
# of the underworld. Most requests come with a deadline. Granting and keeping the word
# raises the advisor's trust, and so their support at elections; refusing, or letting
# the deadline pass, lowers it.
const Revolution = preload("res://simulation/revolution.gd")
const Army = preload("res://simulation/army.gd")
const Locale = preload("res://presentation/localization.gd")

const FIRST_DAY := 9
const MIN_GAP := 6
const MAX_GAP := 10
const KEPT := 15
const BROKEN := -15
const REFUSED := -8
const PAID := 12
const DEADLINES := {"guards":10,"tax_down":5,"tax_up":5,"rations":10,"food":10}
const PAY := {"pay_mafia":4000,"pay_faith":3000}

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("demands"):
		state.demands = {"next_day":FIRST_DAY,"waiting":{},"open":[],"last_advisor":"","queue":[]}
	return state.demands

static func rng(sim, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = int((str(sim.state.seed)+"|demands|"+salt).hash())
	return r

static func advisor(sim, id: String) -> Dictionary:
	for a in sim.state.get("council",{}).get("advisors",[]):
		if str(a.id) == id: return a
	return {}

# What this advisor would ask for today (empty: nothing fitting).
static func request_for(sim, a: Dictionary) -> Dictionary:
	var tax: int = sim.economy.tax_percent()
	var food_days: float = float(sim.supply_report().food_days)
	match str(a.leaning):
		"military":
			if Army.open_posts(sim) > 0: return {"kind":"guards","target":Army.soldiers(sim).size()+mini(2,Army.open_posts(sim))}
			if tax <= 45: return {"kind":"tax_up","target":tax+5}
		"merchant":
			if tax >= 10: return {"kind":"tax_down","target":tax-5}
		"traditionalist":
			if tax <= 45: return {"kind":"tax_up","target":tax+5}
		"humanist":
			if int(sim.state.ration) < 4: return {"kind":"rations","target":4}
			if tax >= 10: return {"kind":"tax_down","target":tax-5}
		"pragmatist":
			if food_days < 6.0: return {"kind":"food","target":6}
			if tax >= 10: return {"kind":"tax_down","target":tax-5}
		"mafia":
			if sim.state.get("economy",{}).get("mafia_notable","") != "": return {"kind":"pay_mafia","target":0}
			if tax >= 10: return {"kind":"tax_down","target":tax-5}
		"faith":
			return {"kind":"pay_faith","target":int(a.get("faith",0))}
	return {}

static func met(sim, demand: Dictionary) -> bool:
	match str(demand.kind):
		"guards": return Army.soldiers(sim).size() >= int(demand.target)
		"tax_down": return sim.economy.tax_percent() <= int(demand.target)
		"tax_up": return sim.economy.tax_percent() >= int(demand.target)
		"rations": return int(sim.state.ration) >= int(demand.target)
		"food": return float(sim.supply_report().food_days) >= float(demand.target)
	return false

# --- Daily ---------------------------------------------------------------------------

static func daily(sim, day: int) -> void:
	if str(sim.state.status) != "active": return
	var dm: Dictionary = ensure(sim.state)
	follow(sim,day)
	if day < int(dm.next_day) or not dm.waiting.is_empty(): return
	var g := rng(sim,"draw%d" % day)
	dm.next_day = day+g.randi_range(MIN_GAP,MAX_GAP)
	var candidates: Array = []
	for a in sim.state.get("council",{}).get("advisors",[]):
		if str(a.id) == str(dm.last_advisor): continue
		if dm.open.any(func(o): return str(o.advisor) == str(a.id)): continue
		if str(a.get("plot","")) != "": continue
		if not request_for(sim,a).is_empty(): candidates.append(a)
	if candidates.is_empty(): return
	var a: Dictionary = candidates[g.randi_range(0,candidates.size()-1)]
	var request: Dictionary = request_for(sim,a)
	dm.waiting = {"advisor":str(a.id),"kind":str(request.kind),"target":int(request.target)}
	dm.last_advisor = str(a.id)
	dm.queue.append("demand_"+str(request.kind))

static func next_event(sim) -> String:
	var dm: Dictionary = ensure(sim.state)
	if dm.queue.is_empty(): return ""
	var id: String = str(dm.queue[0])
	dm.queue.remove_at(0)
	return id

static func follow(sim, day: int) -> void:
	var dm: Dictionary = ensure(sim.state)
	for demand in dm.open.duplicate():
		var a: Dictionary = advisor(sim,str(demand.advisor))
		if a.is_empty():
			dm.open.erase(demand)
			continue
		if met(sim,demand):
			# Rations are judged at the term: they must still be full that day.
			if str(demand.kind) == "rations" and day < int(demand.deadline): continue
			a.trust = clampi(int(a.trust)+KEPT,0,100)
			dm.open.erase(demand)
			sim.log_fact("demand_kept",{"advisor":str(a.name),"kind":str(demand.kind)})
		elif day >= int(demand.deadline):
			a.trust = clampi(int(a.trust)-LeaderEffects.refusal(sim.state,-BROKEN),0,100)
			dm.open.erase(demand)
			sim.log_fact("demand_broken",{"advisor":str(a.name),"kind":str(demand.kind)})

# --- The letter --------------------------------------------------------------------------

static func ids() -> Array:
	return ["demand_guards","demand_tax_down","demand_tax_up","demand_rations","demand_food","demand_pay_mafia","demand_pay_faith"]

static func prepare(sim, id: String) -> Dictionary:
	var w: Dictionary = ensure(sim.state).waiting
	var a: Dictionary = advisor(sim,str(w.get("advisor","")))
	if a.is_empty() or "demand_"+str(w.get("kind","")) != id:
		ensure(sim.state).waiting = {}
		return {"cancel":true}
	var d: Dictionary = {"advisor":str(a.id),"advisor_name":str(a.name),"gender":str(a.gender),"target":int(w.target),"days":int(DEADLINES.get(str(w.kind),0))}
	if str(w.kind) == "pay_mafia": d.amount = int(PAY.pay_mafia/100)
	if str(w.kind) == "pay_faith":
		d.amount = int(PAY.pay_faith/100)
		d.faith = int(w.target)
	if str(w.kind) == "guards": d.extra = int(w.target)-Army.soldiers(sim).size()
	return d

static func options(_sim, _id: String) -> Array:
	return [{"id":"accept","tags":{}},{"id":"refuse","tags":{}}]

static func apply(sim, id: String, option: String, d: Dictionary, day: int) -> Dictionary:
	var dm: Dictionary = ensure(sim.state)
	dm.waiting = {}
	var a: Dictionary = advisor(sim,str(d.get("advisor","")))
	if a.is_empty(): return {}
	var kind: String = id.substr(7)
	var name: String = str(a.name)
	if option == "refuse":
		a.trust = clampi(int(a.trust)-LeaderEffects.refusal(sim.state,-REFUSED),0,100)
		sim.log_fact("demand_refused",{"advisor":name,"kind":kind})
		return {"key":"refused","values":{"advisor":name}}
	if PAY.has(kind):
		var cents: int = int(PAY[kind])
		if sim.economy.balance("public") < cents:
			a.trust = clampi(int(a.trust)-4,0,100)
			return {"key":"no_money","values":{"advisor":name}}
		var account: String = "mafia" if kind == "pay_mafia" else "faith%d" % int(d.get("faith",0))
		sim.economy.ensure_organizations()
		sim.economy.transfer("public",account,cents,"advisor_demand")
		a.trust = clampi(int(a.trust)+PAID,0,100)
		sim.log_fact("demand_kept",{"advisor":name,"kind":kind})
		return {"key":"paid","values":{"advisor":name,"amount":int(cents/100)}}
	dm.open.append({"advisor":str(a.id),"kind":kind,"target":int(d.target),"deadline":day+int(DEADLINES.get(kind,10))})
	return {"key":"accepted","values":{"advisor":name,"day":day+int(DEADLINES.get(kind,10))+1}}

# --- For the player ----------------------------------------------------------------------

static func lines(sim, lang: String) -> Array:
	var out: Array = []
	for demand in ensure(sim.state).open:
		var a: Dictionary = advisor(sim,str(demand.advisor))
		var what: String = ""
		match str(demand.kind):
			"guards": what = Locale.text(lang,"%d soldiers","%d soldats") % int(demand.target)
			"tax_down": what = Locale.text(lang,"tax at %d %% or less","impôt à %d %% ou moins") % int(demand.target)
			"tax_up": what = Locale.text(lang,"tax at %d %% or more","impôt à %d %% ou plus") % int(demand.target)
			"rations": what = Locale.text(lang,"full rations","rations complètes")
			"food": what = Locale.text(lang,"%d days of food in store","%d jours de vivres en réserve") % int(demand.target)
		out.append(Locale.text(lang,"Promised to %s: %s by day %d.","Promis à %s : %s d’ici le jour %d.") % [str(a.get("name","")),what,int(demand.deadline)+1])
	return out

static func errors(state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not state.has("demands"): return out
	for demand in state.demands.open:
		if not str(demand.kind) in ["guards","tax_down","tax_up","rations","food"]: out.append("unknown advisor demand")
	return out
