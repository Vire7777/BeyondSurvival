extends RefCounted
# Political events (decision 2026-12-12). Every 3 to 6 days, the game draws one event
# among those whose conditions hold, and the leader decides. At most one event waits
# at a time. Most events offer two extra choices: ask the six advisors (once; their
# opinions are shown and the leader then picks) or let the advisors decide (their
# majority choice is applied). Left unanswered for 5 days, the Council decides.
# All effects go through the normal systems: policies, money transfers, stocks,
# residents' support (0-100), organisations and buildings.
# Texts live in content/events.json; conditions and effects are below.

const Agents = preload("res://simulation/agents.gd")
const Expeditions = preload("res://simulation/expeditions.gd")
const SOURCE := "res://content/events.json"
const FOOD := "R05.portion"
const INSECTS := "R07.insects"
const MIN_GAP := 3
const MAX_GAP := 6
const FIRST_DAY := 5
const ANSWER_DAYS := 5
const ADVISORS := 6
const ASSEMBLY_DAYS := 20
const MAFIA_BUILDINGS := ["B31","B30","B43","B28"]
# Buildings the player cannot build himself: the faiths and the mafia bring them in
# through events and requests. The assembly house is unlocked by the faithful's request.
const EVENT_ONLY := ["B23","B24","B25","B26","B27","B28","B30","B31","B43","B45"]

# Advisor leanings and the weight each gives to the stakes (tags) of a choice.
const LEANINGS := {
	"humanist":{"children":3,"safety":2,"morale":1,"freedom":1,"mafia":-1},
	"pragmatist":{"food":3,"money":2,"safety":1},
	"military":{"order":3,"safety":1,"food":1,"mafia":-2,"freedom":-1},
	"merchant":{"money":3,"freedom":1,"mafia":1,"morale":1},
	"traditionalist":{"order":2,"faith":2,"mafia":-2,"freedom":-1,"children":1},
	"mafia":{"mafia":4,"money":1,"freedom":2,"order":-1},
	"faith":{"faith":4,"children":1,"morale":1,"mafia":-2},
}
const TRAITS := {
	"cautious":{"safety":1},"ambitious":{"money":1},"compassionate":{"children":1,"morale":1},
	"strict":{"order":1},"devout":{"faith":1},"greedy":{"money":1,"mafia":1},
	"bold":{"food":1,"safety":-1},"idealist":{"freedom":1},
}

static var texts_cache: Dictionary = {}

static func texts() -> Dictionary:
	if texts_cache.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
		texts_cache = parsed if parsed is Dictionary else {}
	return texts_cache

static func rng_for(sim, salt: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int((str(sim.state.seed)+"|events|"+salt).hash())
	return rng

static func ensure(sim) -> Dictionary:
	var s: Dictionary = sim.state
	if not s.has("events"):
		var rng := rng_for(sim,"start")
		s.events = {"next_day":FIRST_DAY+rng.randi_range(0,MAX_GAP-MIN_GAP),"pending":{},"history":{},"log":[],"promises":[],"unlocked":{},"drawn":0}
	if not s.has("council"):
		s.council = {"advisors":draw_advisors(sim)}
	return s.events

static func draw_advisors(sim) -> Array:
	var rng := rng_for(sim,"council")
	var leanings: Array = LEANINGS.keys()
	leanings.sort()
	var traits: Array = TRAITS.keys()
	traits.sort()
	var result: Array = []
	for i in range(ADVISORS):
		var female: bool = rng.randf() < 0.5
		var first: String = Agents.FEMALE_NAMES[rng.randi_range(0,Agents.FEMALE_NAMES.size()-1)] if female else Agents.FIRST_NAMES[rng.randi_range(0,Agents.FIRST_NAMES.size()-1)]
		var leaning: String = leanings[rng.randi_range(0,leanings.size()-1)]
		var a: Dictionary = {"id":"advisor_%d" % (i+1),"name":first+" "+Agents.FAMILY_NAMES[rng.randi_range(0,Agents.FAMILY_NAMES.size()-1)],"gender":"female" if female else "male","age":rng.randi_range(30,68),"leaning":leaning,"faith":rng.randi_range(0,3) if leaning == "faith" else -1,"traits":[],"trust":50}
		while a.traits.size() < 2:
			var t: String = traits[rng.randi_range(0,traits.size()-1)]
			if not t in a.traits: a.traits.append(t)
		result.append(a)
	return result

static func advisors(sim) -> Array:
	ensure(sim)
	return sim.state.council.advisors

static func pending(sim) -> Dictionary:
	return ensure(sim).pending

static func unlocked(sim, definition_id: String) -> bool:
	return ensure(sim).unlocked.has(definition_id)

static func player_may_build(sim, definition_id: String) -> bool:
	return not definition_id in EVENT_ONLY or unlocked(sim,definition_id)

# --- Daily draw and follow-ups ---------------------------------------------------

static func daily(sim, day: int) -> void:
	var ev: Dictionary = ensure(sim)
	follow_promises(sim,day)
	var p: Dictionary = ev.pending
	if not p.is_empty():
		if day >= int(p.day)+ANSWER_DAYS: let_council_decide(sim,true)
		return
	if day < int(ev.next_day): return
	var rng := rng_for(sim,"draw%d" % day)
	ev.next_day = day+rng.randi_range(MIN_GAP,MAX_GAP)
	var pool: Array = []
	var weights: Array = []
	for id in ["rondes_children","mafia_first","mafia_next","assembly_request","food_strain","homeless","wage_petition","sick_insects","refugees","artist_mural","theft"]:
		var h: Dictionary = ev.history.get(id,{})
		if not h.is_empty() and day < int(h.get("again",0)): continue
		var w: float = weight(sim,id,day)
		if w <= 0.0: continue
		pool.append(id)
		weights.append(w)
	if pool.is_empty(): return
	var total: float = 0.0
	for w in weights: total += w
	var roll: float = rng.randf()*total
	var chosen: String = pool.back()
	for i in range(pool.size()):
		roll -= weights[i]
		if roll <= 0.0:
			chosen = pool[i]
			break
	open(sim,chosen,day,rng)

static func open(sim, id: String, day: int, rng: RandomNumberGenerator) -> void:
	var ev: Dictionary = ensure(sim)
	var data: Dictionary = prepare(sim,id,rng)
	if data.has("cancel"): return
	ev.pending = {"id":id,"day":day,"data":data,"advice":[]}
	ev.drawn = int(ev.drawn)+1
	sim.log_fact("event",{"id":id,"day":day})

# Condition and weight of each event (0 = not possible now).
static func weight(sim, id: String, day: int) -> float:
	var s: Dictionary = sim.state
	match id:
		"rondes_children":
			if Expeditions.rondes_min_age(s) >= 16: return 0.0
			for report in s.get("expeditions",{}).get("completed",[]):
				if report.mission == "rondes": return 3.0
			return 0.0
		"mafia_first":
			if day < 12 or has_mafia(sim) or not s.economy.get("project",{}).is_empty(): return 0.0
			return 2.0 if not free_mafia_plot(sim,MAFIA_BUILDINGS).is_empty() else 0.0
		"mafia_next":
			if not has_mafia(sim) or not s.economy.get("project",{}).is_empty(): return 0.0
			return 1.5 if not next_mafia_choices(sim).is_empty() else 0.0
		"assembly_request":
			if day < 15 or unlocked(sim,"B23") or not sim.agents.building_for("B23").is_empty(): return 0.0
			return 2.5 if believers(sim).size() >= adults(sim).size()*0.15 else 0.0
		"food_strain":
			return 3.0 if float(sim.supply_report().food_days) < 3.0 and int(s.ration) >= 3 else 0.0
		"homeless":
			return 2.0 if homeless(sim).size() >= 8 else 0.0
		"wage_petition":
			var workers: Array = workers(sim)
			if workers.size() < 10: return 0.0
			var total: int = 0
			for p in workers: total += int(p.support)
			return 2.0 if float(total)/workers.size() < 40.0 else 0.0
		"sick_insects":
			return 1.0 if not sim.agents.building_for("B09").is_empty() and day >= 8 else 0.0
		"refugees":
			return 1.0 if day >= 8 else 0.0
		"artist_mural":
			return 0.7 if day >= 10 and sim.economy.balance("public") >= 4000 else 0.0
		"theft":
			return 0.8 if day >= 6 else 0.0
	return 0.0

# Facts fixed when the event opens (who, what, which building).
static func prepare(sim, id: String, rng: RandomNumberGenerator) -> Dictionary:
	match id:
		"rondes_children":
			return {"age":Expeditions.rondes_min_age(sim.state)}
		"mafia_first":
			var choices: Array = []
			for bid in MAFIA_BUILDINGS:
				if not free_mafia_plot(sim,[bid]).is_empty(): choices.append(bid)
			if choices.is_empty(): return {"cancel":true}
			var bid: String = choices[rng.randi_range(0,choices.size()-1)]
			var notable: Dictionary = pick_notable(sim,rng)
			if notable.is_empty(): return {"cancel":true}
			return {"building":bid,"notable":notable.id,"notable_name":notable.name}
		"mafia_next":
			var choices: Array = next_mafia_choices(sim)
			if choices.is_empty(): return {"cancel":true}
			var bid: String = choices[rng.randi_range(0,choices.size()-1)]
			var notable: Dictionary = sim.agents.person(str(sim.state.economy.get("mafia_notable","")))
			var first: String = str(sim.state.economy.get("mafia_first_building","B31"))
			return {"building":bid,"notable":str(notable.get("id","")),"notable_name":str(notable.get("name","")),"first":first}
		"homeless":
			return {"count":homeless(sim).size()}
		"refugees":
			return {"adults":rng.randi_range(1,3),"children":rng.randi_range(0,3)}
		"theft":
			var poor: Array = adults(sim).filter(func(p): return p.presence == "resident")
			if poor.is_empty(): return {"cancel":true}
			poor.sort_custom(func(a,b): return sim.economy.balance(a.id) < sim.economy.balance(b.id) or (sim.economy.balance(a.id) == sim.economy.balance(b.id) and str(a.id) < str(b.id)))
			var culprit: Dictionary = poor[rng.randi_range(0,mini(4,poor.size()-1))]
			# The theft has already happened: the food is gone.
			var stolen: int = mini(sim.ledger.amount(FOOD),rng.randi_range(12,30))
			if stolen > 0: sim.ledger.apply({FOOD:-stolen},"theft","public")
			return {"culprit":culprit.id,"culprit_name":culprit.name,"stolen":stolen}
	return {}

# --- Choices -----------------------------------------------------------------------

# The concrete choices of the open event, each with its stakes for the advisors.
static func options(sim) -> Array:
	var p: Dictionary = pending(sim)
	if p.is_empty(): return []
	var d: Dictionary = p.data
	match str(p.id):
		"rondes_children":
			var age: int = int(d.age)
			var list: Array = [{"id":"keep","tags":{"food":2,"children":-3,"safety":-2}}]
			for limit in [10,13,16]:
				if limit > age: list.append({"id":"age%d" % limit,"tags":{"food":-1-int((limit-10)/3),"children":1+int((limit-10)/3),"safety":1+int((limit-10)/3)}})
			return list
		"mafia_first","mafia_next":
			return [{"id":"accept","tags":{"mafia":3,"money":1,"morale":2,"freedom":1,"order":-2}},{"id":"share","tags":{"mafia":1,"money":3,"order":0}},{"id":"refuse","tags":{"mafia":-3,"order":2,"morale":-1}}]
		"assembly_request":
			return [{"id":"promise","tags":{"faith":3}},{"id":"think","tags":{}}]
		"food_strain":
			return [{"id":"reduce","tags":{"food":3,"morale":-2}},{"id":"keep","tags":{"food":-2,"morale":1}},{"id":"leader_first","tags":{"morale":2,"order":1}}]
		"homeless":
			var list: Array = [{"id":"allowance","tags":{"money":-2,"children":1,"morale":2}},{"id":"close","tags":{"order":2,"safety":1,"morale":-1,"freedom":-2}},{"id":"ignore","tags":{"money":1,"morale":-2}}]
			return list
		"wage_petition":
			return [{"id":"bonus","tags":{"money":-2,"morale":3}},{"id":"tax_cut","tags":{"money":-1,"morale":2,"freedom":1}},{"id":"refuse","tags":{"money":2,"order":1,"morale":-3}}]
		"sick_insects":
			var list: Array = [{"id":"cull","tags":{"food":-1,"safety":2}}]
			if sim.ledger.amount("R10") >= 1000: list.append({"id":"treat","tags":{"money":-1,"food":1,"safety":1}})
			list.append({"id":"ignore","tags":{"food":1,"safety":-2}})
			return list
		"refugees":
			var list: Array = [{"id":"accept_all","tags":{"children":3,"morale":1,"food":-2}}]
			if int(d.children) > 0: list.append({"id":"adults_only","tags":{"food":-1,"money":1,"children":-2}})
			list.append({"id":"refuse","tags":{"food":1,"order":1,"children":-3}})
			return list
		"artist_mural":
			return [{"id":"fund","tags":{"morale":2,"money":-1,"freedom":1}},{"id":"refuse","tags":{"money":1}}]
		"theft":
			return [{"id":"punish","tags":{"order":3,"freedom":-1}},{"id":"repay","tags":{"money":2,"order":1}},{"id":"clemency","tags":{"children":1,"morale":1,"order":-2}}]
	return []

# The faithful's request offers no advisor choices: they want the leader's word.
static func council_allowed(sim) -> bool:
	return str(pending(sim).get("id","")) != "assembly_request"

static func weights_of(advisor: Dictionary) -> Dictionary:
	var weights: Dictionary = LEANINGS.get(str(advisor.leaning),{}).duplicate()
	for t in advisor.traits:
		for k in TRAITS.get(str(t),{}):
			weights[k] = int(weights.get(k,0))+int(TRAITS[t][k])
	return weights

static func score(advisor: Dictionary, option: Dictionary, event_id: String) -> float:
	var weights: Dictionary = weights_of(advisor)
	var total: float = 0.0
	for k in option.tags:
		total += float(weights.get(k,0))*float(option.tags[k])
	# A small personal tie-breaker, the same every time.
	total += float(abs(str(advisor.id+event_id+option.id).hash()) % 100)/200.0
	return total

static func preference(advisor: Dictionary, list: Array, event_id: String) -> Dictionary:
	var best: Dictionary = {}
	var best_score: float = -1e9
	for option in list:
		var value: float = score(advisor,option,event_id)
		if value > best_score:
			best_score = value
			best = option
	return best

# Main reason: the stake that weighs most in favour of the advisor's choice.
static func reason(advisor: Dictionary, option: Dictionary) -> String:
	var weights: Dictionary = weights_of(advisor)
	var best: String = ""
	var best_value: float = 0.0
	for k in option.tags:
		var value: float = float(weights.get(k,0))*float(option.tags[k])
		if value > best_value:
			best_value = value
			# A stake the advisor dislikes, avoided by this choice, reads differently.
			best = str(k) if float(option.tags[k]) > 0 else str(k)+"-"
	return best if best != "" else "none"

static func ask_advice(sim) -> Array:
	var p: Dictionary = pending(sim)
	if p.is_empty() or not council_allowed(sim): return []
	if p.advice.is_empty():
		var list: Array = options(sim)
		for a in advisors(sim):
			var choice: Dictionary = preference(a,list,str(p.id))
			p.advice.append({"advisor":a.id,"option":choice.id,"reason":reason(a,choice)})
	return p.advice

static func council_choice(sim) -> String:
	var p: Dictionary = pending(sim)
	var list: Array = options(sim)
	var votes: Dictionary = {}
	var trust: Dictionary = {}
	for a in advisors(sim):
		var choice: String = str(preference(a,list,str(p.id)).id)
		votes[choice] = int(votes.get(choice,0))+1
		trust[choice] = int(trust.get(choice,0))+int(a.trust)
	var best: String = str(list[0].id)
	for option in list:
		var id: String = str(option.id)
		if int(votes.get(id,0)) > int(votes.get(best,0)) or (int(votes.get(id,0)) == int(votes.get(best,0)) and int(trust.get(id,0)) > int(trust.get(best,0))): best = id
	return best

static func let_council_decide(sim, timeout: bool = false) -> bool:
	if pending(sim).is_empty(): return false
	if not council_allowed(sim): return resolve(sim,"think",true)
	return resolve(sim,council_choice(sim),true,timeout)

# Applies a choice. by_council: the advisors chose (asked or by default).
static func resolve(sim, option_id: String, by_council: bool = false, timeout: bool = false) -> bool:
	var ev: Dictionary = ensure(sim)
	var p: Dictionary = ev.pending
	if p.is_empty(): return false
	var list: Array = options(sim)
	var chosen: Dictionary = {}
	for option in list:
		if option.id == option_id: chosen = option
	if chosen.is_empty(): return false
	var day: int = sim.day()
	apply(sim,str(p.id),option_id,p.data,day)
	# Advisors whose advice was followed gain trust in the leader; the others lose some.
	if not by_council and council_allowed(sim):
		for a in advisors(sim):
			var wanted: String = str(preference(a,list,str(p.id)).id)
			a.trust = clampi(int(a.trust)+(2 if wanted == option_id else -2),0,100)
	var h: Dictionary = ev.history.get(p.id,{"count":0})
	h.count = int(h.count)+1
	h.last = day
	h.again = day+cooldown(str(p.id))
	ev.history[p.id] = h
	ev.log.append({"id":p.id,"day":int(p.day),"answered":day,"option":option_id,"by_council":by_council,"timeout":timeout})
	ev.pending = {}
	sim.log_fact("event_decision",{"event":str(p.id),"option":option_id,"by_council":by_council})
	return true

static func cooldown(id: String) -> int:
	return {"rondes_children":25,"mafia_first":20,"mafia_next":15,"assembly_request":9999,"food_strain":12,"homeless":15,"wage_petition":20,"sick_insects":25,"refugees":15,"artist_mural":30,"theft":20}.get(id,15)

# --- Effects -------------------------------------------------------------------------

static func apply(sim, id: String, option: String, d: Dictionary, day: int) -> void:
	var s: Dictionary = sim.state
	match id:
		"rondes_children":
			var young_parents: Array = parents_of(sim,7,15)
			if option == "keep":
				shift(young_parents,-4)
			else:
				var limit: int = int(option.substr(3))
				s.rondes_min_age = limit
				shift(parents_of(sim,7,limit-1),3)
				sim.log_fact("policy",{"rondes_min_age":limit})
		"mafia_first","mafia_next":
			var e: Dictionary = s.economy
			sim.economy.ensure_organizations()
			if option == "refuse":
				e.relations["mafia"] = maxf(0.0,float(e.relations["mafia"])-10.0)
				return
			var bid: String = str(d.building)
			var parcel: Dictionary = free_mafia_plot(sim,[bid])
			if parcel.is_empty() and bid != "B45": return
			var notable: Dictionary = sim.agents.person(str(d.notable))
			if id == "mafia_first":
				e.mafia_notable = str(d.notable)
				e.mafia_first_building = bid
				if not notable.is_empty(): notable.mafia_support = true
				# His outside connections bring the capital: wages and supplies are his.
				sim.economy.transfer("external","mafia",15000,"mafia_capital")
			e.project = {"org":"mafia","bid":bid,"level":1,"cost":0,"parcel":str(parcel.get("id","")),"approved":true,"requested":day,"finish":day+10,"deadline":-1}
			if option == "share":
				var pol: Dictionary = e.policies.get("mafia",{"control":2,"levy":0})
				sim.economy.policy("mafia",int(pol.control),maxi(25,int(pol.levy)))
				e.relations["mafia"] = maxf(0.0,float(e.relations["mafia"])-5.0)
			else:
				e.relations["mafia"] = minf(100.0,float(e.relations["mafia"])+5.0)
		"assembly_request":
			ensure(sim).unlocked["B23"] = true
			ensure(sim).promises.append({"kind":"assembly","deadline":day+ASSEMBLY_DAYS,"promised":option == "promise"})
		"food_strain":
			if option == "reduce":
				sim.command_ration(3)
				shift(adults(sim),-2)
			elif option == "leader_first":
				shift(adults(sim),1)
		"homeless":
			var people: Array = homeless(sim)
			if option == "allowance":
				var paid: Dictionary = {}
				for p in people:
					if paid.has(p.household_id): continue
					paid[p.household_id] = true
					sim.economy.transfer("public",p.id,300,"housing_allowance")
				shift(people,4)
			elif option == "close":
				s.immigration_closed_until = day+10
				shift(people,-1)
			else:
				shift(people,-4)
		"wage_petition":
			var people: Array = workers(sim)
			if option == "bonus":
				for p in people: sim.economy.transfer("public",p.id,300,"wage_bonus")
				shift(people,4)
			elif option == "tax_cut":
				sim.command_tax(maxi(5,int(s.economy.get("tax_percent",20))-5))
				shift(people,2)
			else:
				shift(people,-4)
		"sick_insects":
			var farm: Dictionary = sim.agents.building_for("B09")
			if option == "cull":
				var lost: int = int(sim.ledger.amount(INSECTS)*0.3)
				if lost > 0: sim.ledger.apply({INSECTS:-lost},"insect_cull","public")
			elif option == "treat":
				sim.ledger.apply({"R10":-1000},"insect_treatment","public")
			else:
				if rng_for(sim,"insects%d" % day).randf() < 0.5 and not farm.is_empty():
					farm.closed_until = day+3
					sim.log_fact("insect_disease",{"building":farm.id,"until":day+3})
		"refugees":
			if option != "refuse":
				sim.agents.admit_family(sim.economy,int(d.adults),0 if option == "adults_only" else int(d.children),rng_for(sim,"refugees%d" % day))
		"artist_mural":
			if option == "fund":
				var artist: Dictionary = pick_artist(sim)
				sim.economy.transfer("public",str(artist.get("id","external")) if not artist.is_empty() else "external",2000,"mural")
				shift(adults(sim),2)
		"theft":
			var culprit: Dictionary = sim.agents.person(str(d.culprit))
			if culprit.is_empty() or not culprit.alive: return
			var family: Array = s.residents.filter(func(p): return p.alive and p.household_id == culprit.household_id and p.id != culprit.id)
			if option == "punish":
				shift([culprit],-12)
				shift(family,-3)
			elif option == "repay":
				sim.economy.transfer(culprit.id,"public",mini(500,sim.economy.balance(culprit.id)),"theft_repayment")
				shift([culprit],-4)
			else:
				shift([culprit],5)

# Promises (the assembly house within 20 days).
static func follow_promises(sim, day: int) -> void:
	var ev: Dictionary = ensure(sim)
	for promise in ev.promises.duplicate():
		if str(promise.kind) != "assembly": continue
		var hall: Dictionary = sim.agents.building_for("B23")
		var built: bool = not hall.is_empty() and not hall.has("site")
		if built:
			shift(believers(sim),4 if bool(promise.promised) else 3)
			faith_relations(sim,10.0)
			ev.promises.erase(promise)
			sim.log_fact("promise_kept",{"kind":"assembly"})
		elif day >= int(promise.deadline):
			shift(believers(sim),-8 if bool(promise.promised) else -4)
			faith_relations(sim,-20.0 if bool(promise.promised) else -10.0)
			ev.promises.erase(promise)
			sim.log_fact("promise_broken",{"kind":"assembly","promised":promise.promised})

static func faith_relations(sim, amount: float) -> void:
	sim.economy.ensure_organizations()
	for org in ["faith0","faith1","faith2","faith3"]:
		sim.state.economy.relations[org] = clampf(float(sim.state.economy.relations[org])+amount,0.0,100.0)

# --- Helpers ---------------------------------------------------------------------------

static func shift(people: Array, amount: int) -> void:
	for p in people:
		if p.alive: p.support = clampi(int(p.support)+amount,0,100)

static func adults(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence != "departed" and int(p.age) >= 18)

static func workers(sim) -> Array:
	return adults(sim).filter(func(p): return p.work_id != "")

static func homeless(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and p.home_id == "")

static func believers(sim) -> Array:
	return adults(sim).filter(func(p): return int(p.get("faith",-1)) in [0,1,2,3])

# Adults whose household has a child aged lo..hi.
static func parents_of(sim, lo: int, hi: int) -> Array:
	var homes: Dictionary = {}
	for p in sim.state.residents:
		if p.alive and int(p.age) >= lo and int(p.age) <= hi: homes[p.household_id] = true
	return adults(sim).filter(func(p): return homes.has(p.household_id))

static func has_mafia(sim) -> bool:
	for bid in MAFIA_BUILDINGS+["B45"]:
		if not sim.agents.building_for(bid).is_empty(): return true
	return false

static func free_mafia_plot(sim, kinds: Array) -> Dictionary:
	for bid in kinds:
		if not sim.agents.building_for(bid).is_empty(): continue
		for parcel in sim.state.map.parcels:
			if sim.can_construct_at(bid,str(parcel.id)): return parcel
	return {}

static func next_mafia_choices(sim) -> Array:
	var result: Array = []
	for bid in MAFIA_BUILDINGS:
		if sim.agents.building_for(bid).is_empty() and not free_mafia_plot(sim,[bid]).is_empty(): result.append(bid)
	if result.is_empty() and sim.economy.project_eligible("B45",sim.agents) and sim.agents.building_for("B45").is_empty() and not free_mafia_plot(sim,["B45"]).is_empty():
		result.append("B45")
	return result

static func pick_notable(sim, rng: RandomNumberGenerator) -> Dictionary:
	var pool: Array = adults(sim).filter(func(p): return p.presence == "resident" and int(p.age) >= 30 and Agents.gender_of(p) == "male")
	if pool.is_empty(): return {}
	pool.sort_custom(func(a,b): return sim.economy.balance(a.id) > sim.economy.balance(b.id) or (sim.economy.balance(a.id) == sim.economy.balance(b.id) and str(a.id) < str(b.id)))
	return pool[rng.randi_range(0,mini(4,pool.size()-1))]

static func pick_artist(sim) -> Dictionary:
	var hall: Dictionary = sim.agents.building_for("B32")
	for p in adults(sim):
		if not hall.is_empty() and p.work_id == hall.id: return p
	var pool: Array = adults(sim)
	return {} if pool.is_empty() else pool[0]

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	var ev: Dictionary = state.get("events",{})
	if ev.is_empty(): return issues
	var p: Dictionary = ev.get("pending",{})
	if not p.is_empty() and (not p.has("id") or not p.has("day")): issues.append("Invalid pending event")
	if state.has("council") and state.council.get("advisors",[]).size() != ADVISORS: issues.append("Council must have %d advisors" % ADVISORS)
	return issues

# --- Texts for the interface ---------------------------------------------------------

static func say(entry, lang: String) -> String:
	if entry is Dictionary: return str(entry.get(lang,entry.get("fr","")))
	return str(entry)

static func fill(text: String, values: Dictionary) -> String:
	for k in values: text = text.replace("{"+str(k)+"}",str(values[k]))
	return text

# Title, body, choices and deadline of the open event, in the player's language.
static func describe(sim, lang: String) -> Dictionary:
	var p: Dictionary = pending(sim)
	if p.is_empty(): return {}
	var all: Dictionary = texts()
	var t: Dictionary = all.events.get(str(p.id),{})
	var d: Dictionary = p.data
	var values: Dictionary = {"days":ASSEMBLY_DAYS}
	for k in d: values[k] = d[k]
	if d.has("notable_name"): values.notable = d.notable_name
	if d.has("culprit_name"): values.culprit = d.culprit_name
	if d.has("first"): values.first = say(all.buildings.get(str(d.first),{}),lang)
	if d.has("stolen"): values.stolen = int(d.stolen)
	var body: String = say(t.variants.get(str(d.get("building","")),{}),lang) if t.has("variants") else say(t.get("text",""),lang)
	var choices: Array = []
	for option in options(sim):
		choices.append({"id":option.id,"label":fill(say(t.options.get(str(option.id),option.id),lang),values)})
	return {"id":p.id,"title":say(t.get("title",""),lang),"body":fill(body,values),"options":choices,"council":council_allowed(sim),"deadline":fill(say(all.meta.deadline,lang),{"day":int(p.day)+ANSWER_DAYS+1}),"ask":say(all.meta.ask,lang),"let":say(all.meta.council,lang),"advice_title":say(all.meta.advice_title,lang)}

# One line per advisor: name, leaning, traits, trust.
static func advisor_line(advisor: Dictionary, lang: String) -> String:
	var all: Dictionary = texts()
	var leaning: String = say(all.leanings.get(str(advisor.leaning),{}),lang)
	if str(advisor.leaning) == "faith": leaning += " "+say(all.faiths.get(str(int(advisor.faith)),{}),lang)
	var traits: Array = []
	for t in advisor.traits: traits.append(say(all.traits.get(str(t),{}),lang))
	return "%s, %d — %s (%s) · %s %d/100" % [advisor.name,int(advisor.age),leaning,", ".join(traits),"confiance" if lang == "fr" else "trust",int(advisor.trust)]

# The advice already given, as readable lines.
static func advice_lines(sim, lang: String) -> Array:
	var p: Dictionary = pending(sim)
	if p.is_empty() or p.advice.is_empty(): return []
	var all: Dictionary = texts()
	var desc: Dictionary = describe(sim,lang)
	var labels: Dictionary = {}
	for c in desc.options: labels[c.id] = c.label
	var lines: Array = []
	for item in p.advice:
		for a in advisors(sim):
			if a.id == item.advisor:
				lines.append("%s (%s) : « %s » — %s" % [a.name,say(all.leanings.get(str(a.leaning),{}),lang),labels.get(item.option,item.option),say(all.reasons.get(str(item.reason),{}),lang)])
	return lines
