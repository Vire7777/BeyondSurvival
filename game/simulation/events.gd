extends RefCounted
# Political events (decision 2026-12-12). Every 3 to 6 days, the game draws one event
# among those whose conditions hold, and the leader decides. At most one event waits
# at a time, and it must be answered when it arrives: the game stays paused and no
# time passes until the leader decides. Most events offer two extra choices: ask the
# six advisors (once; their opinions are shown and the leader then picks) or let the
# advisors decide (their majority choice is applied).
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
const ADVISORS := 6
const Region = preload("res://simulation/region_resources.gd")
const Burners = preload("res://simulation/burners.gd")
# Service buildings the residents may demand (ultimatum events).
const DEMANDED := ["B41","B32","B12","B17","B13","B11","B36","B15"]
const EVENT_IDS := ["rondes_children","mafia_first","mafia_next","assembly_request","food_strain","homeless","wage_petition","refugees","artist_mural","theft","burned_bastion","town_map","rare_object","ignifers","stray_animal","ultimatum","ghosts","voilard_hunt","brothel_question","faith_clash","mafia_racket","origin_demand","drug_trade"]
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
		s.events = {"next_day":FIRST_DAY+rng.randi_range(0,MAX_GAP-MIN_GAP),"pending":{},"history":{},"log":[],"promises":[],"unlocked":{},"drawn":0,"followups":[],"outcome":{}}
	for k in ["followups","outcome"]:
		if not s.events.has(k): s.events[k] = [] if k == "followups" else {}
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
	follow_ups(sim,day)
	ignifer_risk(sim,day)
	laws_daily(sim,day)
	# An open event waits for the leader: no other event is drawn meanwhile.
	if not ev.pending.is_empty(): return
	if day < int(ev.next_day): return
	var rng := rng_for(sim,"draw%d" % day)
	ev.next_day = day+rng.randi_range(MIN_GAP,MAX_GAP)
	var pool: Array = []
	var weights: Array = []
	for id in EVENT_IDS:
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
		"burned_bastion":
			return 1.0 if day >= 25 else 0.0
		"town_map":
			return 0.8 if day >= 10 and not unknown_cells(sim,["old_world_ruins","ruined_building"]).is_empty() else 0.0
		"rare_object":
			return 0.6 if day >= 12 and sim.economy.balance("public") >= 5000 else 0.0
		"ignifers":
			return 1.0 if not sim.agents.building_for("B12").is_empty() and int(s.get("ignifers_until",-1)) < day else 0.0
		"stray_animal":
			return 0.7 if day >= 10 and not ev_has(sim,"stray_animal") else 0.0
		"ultimatum":
			if day < 20 or has_promise(sim,"building"): return 0.0
			return 1.2 if not missing_services(sim).is_empty() else 0.0
		"ghosts":
			return 0.8 if day >= 14 and not unknown_cells(sim,[],4).is_empty() else 0.0
		"voilard_hunt":
			return 0.8 if day >= 8 and not forest_cells(sim).is_empty() else 0.0
		"refugees":
			return 1.0 if day >= 8 else 0.0
		"brothel_question":
			return 1.5 if not sim.agents.building_for("B43").is_empty() and str(laws(sim).prostitution) == "tolerated" else 0.0
		"faith_clash":
			if sim.agents.building_for("B23").is_empty() or str(laws(sim).worship) != "free": return 0.0
			var faiths: Dictionary = {}
			for p in believers(sim): faiths[int(p.faith)] = true
			return 1.5 if faiths.size() >= 2 else 0.0
		"mafia_racket":
			return 1.5 if has_mafia(sim) and str(laws(sim).mafia) == "tolerated" and day >= 25 else 0.0
		"origin_demand":
			return 1.0 if day >= 18 and str(laws(sim).origin) == "open" and not ev_has(sim,"origin_demand") else 0.0
		"drug_trade":
			return 1.0 if day >= 15 and str(laws(sim).drugs) == "none" else 0.0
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
		"faith_clash":
			var faiths: Array = []
			for p in believers(sim):
				if not int(p.faith) in faiths: faiths.append(int(p.faith))
			faiths.sort()
			if faiths.size() < 2: return {"cancel":true}
			var a: int = faiths[rng.randi_range(0,faiths.size()-1)]
			var b: int = a
			while b == a: b = faiths[rng.randi_range(0,faiths.size()-1)]
			return {"faith_a":a,"faith_b":b,"dominant":dominant_faith(sim)}
		"burned_bastion":
			var names: Array = ["Brisemont","Hautes-Cendres","Val-Tarn","Roche-Grise","Pierrelune"]
			return {"town":names[rng.randi_range(0,names.size()-1)],"families":rng.randi_range(3,5),"lost":rng.randi_range(4,12)}
		"town_map":
			var cells: Array = unknown_cells(sim,["old_world_ruins","ruined_building"])
			if cells.is_empty(): return {"cancel":true}
			return {"cell":cells[rng.randi_range(0,cells.size()-1)],"price":rng.randi_range(15,25)}
		"rare_object":
			var items: Array = ["compass","regulator","seed_box"]
			return {"item":items[rng.randi_range(0,items.size()-1)],"price":rng.randi_range(25,40)}
		"ignifers":
			if sim.agents.building_for("B12").is_empty(): return {"cancel":true}
			return {"price":rng.randi_range(15,25)}
		"stray_animal":
			return {"animal":"dog" if rng.randf() < 0.5 else "marmot","price":rng.randi_range(3,6)}
		"ultimatum":
			var wanted: Array = missing_services(sim)
			if wanted.is_empty(): return {"cancel":true}
			return {"building":wanted[rng.randi_range(0,wanted.size()-1)]}
		"ghosts":
			var cells: Array = unknown_cells(sim,[],4)
			if cells.is_empty(): return {"cancel":true}
			return {"cell":cells[rng.randi_range(0,cells.size()-1)]}
		"voilard_hunt":
			var cells: Array = forest_cells(sim)
			if cells.is_empty(): return {"cancel":true}
			return {"cell":cells[rng.randi_range(0,cells.size()-1)]}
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
		"burned_bastion":
			return [{"id":"accept","tags":{"children":3,"morale":1,"food":-2,"safety":-1}},{"id":"refuse","tags":{"food":1,"safety":1,"children":-3}},{"id":"select","tags":{"money":2,"food":-1,"children":-2,"order":1}}]
		"town_map":
			return [{"id":"buy","tags":{"money":-1,"food":1,"freedom":1}},{"id":"haggle","tags":{"money":1}},{"id":"refuse","tags":{"money":2,"safety":1}}]
		"rare_object":
			var list: Array = [{"id":"buy","tags":{"money":-2,"food":1}}]
			if not sim.agents.building_for("B12").is_empty() or not sim.agents.building_for("B15").is_empty(): list.append({"id":"examine","tags":{"money":1,"order":1}})
			list.append({"id":"refuse","tags":{"money":2}})
			return list
		"ignifers":
			return [{"id":"kill","tags":{"order":2,"safety":-2,"money":1}},{"id":"leave","tags":{"money":1,"safety":-3,"freedom":1}},{"id":"piper","tags":{"money":-2,"safety":2,"morale":1}}]
		"stray_animal":
			return [{"id":"adopt","tags":{"morale":3,"money":-1,"children":1}},{"id":"refuse","tags":{"money":1}}]
		"ultimatum":
			return [{"id":"promise","tags":{"morale":2,"order":-1}},{"id":"think","tags":{"order":1}}]
		"ghosts":
			return [{"id":"investigate","tags":{"safety":2,"morale":1,"money":-1}},{"id":"superstition","tags":{"order":2,"morale":-1,"faith":-1}},{"id":"forbid","tags":{"safety":1,"freedom":-2,"faith":1}}]
		"voilard_hunt":
			return [{"id":"hunt","tags":{"food":3,"safety":-1,"money":-1}},{"id":"refuse","tags":{"money":1,"safety":1,"food":-1}},{"id":"protect","tags":{"morale":1,"faith":1,"food":-2}}]
		"brothel_question":
			return [{"id":"legalize","tags":{"money":2,"freedom":2,"faith":-2,"order":1}},{"id":"forbid","tags":{"faith":2,"order":2,"freedom":-2,"mafia":-2}},{"id":"tolerate","tags":{"mafia":1,"freedom":1}}]
		"faith_clash":
			return [{"id":"free","tags":{"freedom":3,"faith":1,"order":-1}},{"id":"one","tags":{"faith":2,"order":2,"freedom":-3}},{"id":"forbid","tags":{"order":3,"faith":-4,"freedom":-3}},{"id":"arbitrate","tags":{"money":-1,"morale":1,"order":1}}]
		"mafia_racket":
			return [{"id":"fight","tags":{"order":3,"mafia":-4,"safety":-1}},{"id":"negotiate","tags":{"money":3,"mafia":1}},{"id":"tolerate","tags":{"mafia":3,"order":-2,"money":1}}]
		"origin_demand":
			var list: Array = [{"id":"ban","tags":{"order":1,"safety":1,"freedom":-3,"children":-2,"morale":-1}},{"id":"reject","tags":{"freedom":2,"children":1,"morale":1}}]
			if not sim.agents.building_for("B17").is_empty(): list.append({"id":"investigate","tags":{"safety":2,"order":1,"money":-1}})
			return list
		"drug_trade":
			var list: Array = [{"id":"forbid","tags":{"order":2,"safety":2,"freedom":-2,"mafia":-2}},{"id":"tolerate","tags":{"freedom":3,"mafia":2,"safety":-2}}]
			if not sim.agents.building_for("B17").is_empty(): list.append({"id":"public","tags":{"money":2,"safety":1,"faith":-1,"order":1}})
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
	return not str(pending(sim).get("id","")) in ["assembly_request","ultimatum"]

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

static func let_council_decide(sim) -> bool:
	if pending(sim).is_empty() or not council_allowed(sim): return false
	return resolve(sim,council_choice(sim),true)

# Applies a choice. by_council: the advisors chose (asked or by default).
static func resolve(sim, option_id: String, by_council: bool = false) -> bool:
	var ev: Dictionary = ensure(sim)
	var p: Dictionary = ev.pending
	if p.is_empty(): return false
	var list: Array = options(sim)
	var chosen: Dictionary = {}
	for option in list:
		if option.id == option_id: chosen = option
	if chosen.is_empty(): return false
	var day: int = sim.day()
	ev.outcome = {}
	apply(sim,str(p.id),option_id,p.data,day)
	sim.economy.sync_public()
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
	ev.log.append({"id":p.id,"day":int(p.day),"answered":day,"option":option_id,"by_council":by_council})
	ev.pending = {}
	sim.log_fact("event_decision",{"event":str(p.id),"option":option_id,"by_council":by_council})
	return true

static func cooldown(id: String) -> int:
	return {"rondes_children":25,"mafia_first":20,"mafia_next":15,"assembly_request":9999,"food_strain":12,"homeless":15,"wage_petition":20,"refugees":15,"artist_mural":30,"theft":20,"burned_bastion":40,"town_map":20,"rare_object":35,"ignifers":30,"stray_animal":99999,"ultimatum":25,"ghosts":30,"voilard_hunt":15,"brothel_question":30,"faith_clash":30,"mafia_racket":30,"origin_demand":99999,"drug_trade":40}.get(id,15)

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
		"brothel_question":
			var l: Dictionary = laws(sim)
			sim.economy.ensure_organizations()
			var e: Dictionary = s.economy
			if option == "legalize":
				l.prostitution = "legal"
				var pol: Dictionary = e.policies.get("mafia",{"control":2,"levy":0})
				sim.economy.policy("mafia",int(pol.control),mini(50,int(pol.levy)+10))
				shift(believers(sim),-2)
				shift(brothel_clients(sim),2)
			elif option == "forbid":
				l.prostitution = "forbidden"
				e.relations["mafia"] = maxf(0.0,float(e.relations["mafia"])-10.0)
				shift(brothel_clients(sim),-3)
				shift(believers(sim),2)
			else:
				shift(believers(sim),-1)
			laws_daily(sim,day)
		"faith_clash":
			var l: Dictionary = laws(sim)
			if option == "free":
				shift(believers(sim).filter(func(p): return int(p.faith) in [int(d.faith_a),int(d.faith_b)]),-1)
			elif option == "one":
				l.worship = "one"
				l.worship_faith = int(d.dominant)
				shift(believers(sim).filter(func(p): return int(p.faith) == int(d.dominant)),4)
				shift(believers(sim).filter(func(p): return int(p.faith) != int(d.dominant)),-6)
				sim.economy.ensure_organizations()
				for i in range(4):
					if i != int(d.dominant): s.economy.relations["faith%d" % i] = maxf(0.0,float(s.economy.relations["faith%d" % i])-25.0)
			elif option == "forbid":
				l.worship = "forbidden"
				shift(believers(sim),-8)
				faith_relations(sim,-30.0)
			else:
				sim.economy.transfer("public","external",1000,"repairs")
				shift(believers(sim),1)
			laws_daily(sim,day)
		"mafia_racket":
			var l: Dictionary = laws(sim)
			sim.economy.ensure_organizations()
			var e: Dictionary = s.economy
			var pol: Dictionary = e.policies.get("mafia",{"control":2,"levy":0})
			if option == "fight":
				l.mafia = "fought"
				sim.economy.policy("mafia",0,int(pol.levy))
				e.relations["mafia"] = maxf(0.0,float(e.relations["mafia"])-20.0)
				shift(adults(sim).filter(func(p): return bool(p.get("mafia_support",false))),-5)
			elif option == "negotiate":
				sim.economy.policy("mafia",int(pol.control),mini(50,int(pol.levy)+15))
				e.relations["mafia"] = maxf(0.0,float(e.relations["mafia"])-5.0)
			else:
				l.mafia = "accepted"
				sim.economy.policy("mafia",3,int(pol.levy))
				e.relations["mafia"] = minf(100.0,float(e.relations["mafia"])+10.0)
				shift(adults(sim).filter(func(p): return not bool(p.get("mafia_support",false))),-2)
		"origin_demand":
			var l: Dictionary = laws(sim)
			var afraid: Array = fearful(sim)
			if option == "ban":
				l.origin = "closed"
				shift(afraid,2)
				var afraid_ids: Dictionary = {}
				for p in afraid: afraid_ids[p.id] = true
				shift(adults(sim).filter(func(p): return not afraid_ids.has(p.id)),-3)
				sim.economy.ensure_organizations()
				s.economy.relations["faith1"] = maxf(0.0,float(s.economy.relations["faith1"])-15.0)
			elif option == "reject":
				shift(afraid,-3)
			else:
				shift(adults(sim),1)
				outcome(sim,"rumour_false",{})
		"drug_trade":
			var l: Dictionary = laws(sim)
			var users: Array = drug_users(sim)
			if option == "forbid":
				l.drugs = "forbidden"
				shift(users,-3)
				if has_mafia(sim):
					sim.economy.ensure_organizations()
					s.economy.relations["mafia"] = maxf(0.0,float(s.economy.relations["mafia"])-5.0)
			elif option == "tolerate":
				l.drugs = "tolerated"
				shift(users,2)
			else:
				l.drugs = "public"
				shift(users,1)
				shift(believers(sim),-2)
		"burned_bastion":
			var rng := rng_for(sim,"burned%d" % day)
			if option == "refuse": return
			var families: int = int(d.families)
			var arrived: int = 0
			for i in range(families if option == "accept" else maxi(1,int(families/2))):
				# The selection keeps able adults and turns away the children.
				arrived += sim.agents.admit_family(sim.economy,rng.randi_range(1,2) if option == "accept" else rng.randi_range(2,3),rng.randi_range(0,3) if option == "accept" else 0,rng).size()
			var burners: Dictionary = Burners.ensure(sim.state)
			burners.relation = clampi(int(burners.relation)-(5 if option == "accept" else 2),0,100)
			if option == "select": shift(altruists(sim),-3)
			outcome(sim,"arrived",{"count":arrived})
		"town_map":
			if option == "refuse": return
			var price: int = int(d.price)
			if option == "haggle":
				if rng_for(sim,"map%d" % day).randf() < 0.5:
					outcome(sim,"haggle_failed",{})
					return
				price = int(price*0.6)
			if sim.economy.transfer("public","external",price*100,"map_purchase") != price*100: return
			var cell: Dictionary = sim.state.region.get(str(d.cell),{})
			cell.visited = day
			cell.report = cell.stock.duplicate(true)
			cell.reported_danger = cell.danger
			outcome(sim,"map_revealed",{"price":price})
		"rare_object":
			if option == "buy":
				sim.economy.transfer("public","external",int(d.price)*100,"rare_object")
				ensure(sim).followups.append({"kind":"scam","day":day+3,"item":d.item})
			elif option == "examine":
				shift(adults(sim),1)
				outcome(sim,"scam_exposed",{})
		"ignifers":
			var forge: Dictionary = sim.agents.building_for("B12")
			if option == "kill":
				var rng := rng_for(sim,"ignifers%d" % day)
				var smiths: Array = s.residents.filter(func(p): return p.alive and p.work_id == forge.get("id",""))
				var dead: int = 0
				for p in smiths:
					if dead < 2 and rng.randf() < 0.25:
						sim.agents.die(p,"ignifers",sim.economy)
						dead += 1
				outcome(sim,"ignifers_killed",{"dead":dead})
			elif option == "leave":
				s.ignifers_until = day+20
			else:
				sim.economy.transfer("public","external",int(d.price)*100,"piper")
				outcome(sim,"piper",{})
		"stray_animal":
			if option == "adopt":
				sim.economy.transfer("public","external",int(d.price)*100,"animal")
				s.mascot = str(d.animal)
				shift(s.residents.filter(func(p): return p.alive),2)
		"ultimatum":
			ensure(sim).promises.append({"kind":"building","building":str(d.building),"deadline":day+ASSEMBLY_DAYS,"promised":option == "promise"})
		"ghosts":
			var cell: Dictionary = sim.state.region.get(str(d.cell),{})
			if option == "investigate":
				sim.economy.transfer("public","external",500,"investigation")
				cell.visited = day
				cell.report = cell.stock.duplicate(true)
				cell.reported_danger = cell.danger
				s.verriers_seen = true
				shift(adults(sim),2)
				outcome(sim,"verriers",{})
			elif option == "superstition":
				shift(adults(sim),-1)
			else:
				shift(believers(sim),1)
				shift(adults(sim).filter(func(p): return not int(p.get("faith",-1)) in [0,1,2,3]),-1)
		"voilard_hunt":
			if option == "hunt":
				var rng := rng_for(sim,"hunt%d" % day)
				var roll: float = rng.randf()
				var meat: int = 0
				var hides: int = 0
				if roll < 0.4:
					meat = rng.randi_range(30,60)*1000
					hides = rng.randi_range(4,8)*1000
				elif roll < 0.75:
					meat = rng.randi_range(8,20)*1000
					hides = rng.randi_range(1,3)*1000
				meat = mini(meat,sim.ledger.room("R05.raw"))
				hides = mini(hides,sim.ledger.room("R18"))
				if meat > 0: sim.ledger.apply({"R05.raw":meat},"hunt","public")
				if hides > 0: sim.ledger.apply({"R18":hides},"hunt","public")
				outcome(sim,"hunt_rich" if roll < 0.4 else ("hunt_modest" if roll < 0.75 else "hunt_empty"),{"meat":int(meat/1000),"hides":int(hides/1000)})
			elif option == "protect":
				shift(believers(sim),1)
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
		if str(promise.kind) == "building":
			var wanted: Dictionary = sim.agents.building_for(str(promise.building))
			if not wanted.is_empty() and not wanted.has("site"):
				shift(adults(sim),3 if bool(promise.promised) else 2)
				ev.promises.erase(promise)
				sim.log_fact("promise_kept",{"kind":"building","building":promise.building})
			elif day >= int(promise.deadline):
				shift(adults(sim),-6 if bool(promise.promised) else -3)
				ev.promises.erase(promise)
				sim.log_fact("promise_broken",{"kind":"building","building":promise.building,"promised":promise.promised})
			continue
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

# Delayed consequences (the worthless object is found out three days later).
static func follow_ups(sim, day: int) -> void:
	var ev: Dictionary = ensure(sim)
	for f in ev.followups.duplicate():
		if day < int(f.day): continue
		ev.followups.erase(f)
		if str(f.kind) == "scam":
			shift(adults(sim),-1)
			sim.log_fact("event_outcome",{"event":"rare_object","outcome":"scam_revealed"})
			ev.notice = {"event":"rare_object","key":"scam_revealed","values":{},"day":day}

# Ignifers left in the forge: each day, an accident may hurt or kill a smith.
static func ignifer_risk(sim, day: int) -> void:
	if int(sim.state.get("ignifers_until",-1)) < day: return
	var forge: Dictionary = sim.agents.building_for("B12")
	if forge.is_empty(): return
	var rng := rng_for(sim,"forge%d" % day)
	for p in sim.state.residents:
		if not p.alive or p.work_id != forge.id: continue
		var roll: float = rng.randf()
		if roll < 0.005:
			sim.agents.die(p,"ignifers",sim.economy)
			sim.log_fact("death",{"id":p.id,"cause":"ignifers"})
		elif roll < 0.04:
			p.health = maxi(1,int(p.health)-30)

static func outcome(sim, key: String, values: Dictionary) -> void:
	var ev: Dictionary = ensure(sim)
	ev.outcome = {"event":str(ev.pending.get("id","")),"key":key,"values":values}
	sim.log_fact("event_outcome",{"event":ev.outcome.event,"outcome":key})

static func ev_has(sim, id: String) -> bool:
	return ensure(sim).history.has(id)

static func has_promise(sim, kind: String) -> bool:
	for promise in ensure(sim).promises:
		if str(promise.kind) == kind: return true
	return false

static func missing_services(sim) -> Array:
	return DEMANDED.filter(func(bid): return sim.agents.building_for(bid).is_empty() and sim.player_may_build(bid))

# Unknown region cells within reach, optionally of given terrains.
static func unknown_cells(sim, terrains: Array, reach: int = 6) -> Array:
	var result: Array = []
	for k in sim.state.get("region",{}):
		var cell: Dictionary = sim.state.region[k]
		if int(cell.get("visited",-1)) >= 0: continue
		if not terrains.is_empty() and not str(cell.terrain) in terrains: continue
		if Region.catalog().get(str(cell.terrain),{}).get("kind","") == "settlement": continue
		var parts: PackedStringArray = str(k).split(",")
		var c := Vector2i(int(parts[0]),int(parts[1]))
		if maxi(absi(c.x),maxi(absi(c.y),absi(c.x+c.y))) > reach: continue
		result.append(str(k))
	result.sort()
	return result

static func forest_cells(sim) -> Array:
	var result: Array = []
	for k in sim.state.get("region",{}):
		var cell: Dictionary = sim.state.region[k]
		if int(cell.get("visited",-1)) >= 0 and str(cell.terrain) in ["forest","dense_forest"]: result.append(str(k))
	result.sort()
	return result

# The most altruistic residents (stable per person: about a third of them).
static func altruists(sim) -> Array:
	return adults(sim).filter(func(p): return abs(str(p.id).hash()) % 3 == 0 or int(p.get("faith",-1)) == 0)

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
	if d.has("building") and str(p.id) == "ultimatum": values.building = say(all.services.get(str(d.building),{}),lang)
	for k in ["faith_a","faith_b","dominant"]:
		if d.has(k): values[k] = say(all.faiths.get(str(int(d[k])),{}),lang)
	if d.has("animal"): values.animal = say(all.animals.get(str(d.animal),{}),lang)
	if d.has("item"): values.item = say(all.items.get(str(d.item),{}),lang)
	var choices: Array = []
	for option in options(sim):
		choices.append({"id":option.id,"label":fill(say(t.options.get(str(option.id),option.id),lang),values)})
	return {"id":p.id,"title":say(t.get("title",""),lang),"body":fill(body,values),"options":choices,"council":council_allowed(sim),"deadline":say(all.meta.wait,lang),"ask":say(all.meta.ask,lang),"let":say(all.meta.council,lang),"advice_title":say(all.meta.advice_title,lang)}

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

# The result of the last choice, or a delayed notice, to show once.
static func outcome_text(sim, lang: String) -> String:
	var ev: Dictionary = ensure(sim)
	var o: Dictionary = ev.outcome if not ev.outcome.is_empty() else ev.get("notice",{})
	if o.is_empty(): return ""
	var t: Dictionary = texts().events.get(str(o.event),{})
	return fill(say(t.get("outcomes",{}).get(str(o.key),""),lang),o.get("values",{}))

static func clear_outcome(sim) -> void:
	var ev: Dictionary = ensure(sim)
	ev.outcome = {}
	ev.erase("notice")

# --- Laws of society (decision 2026-12-12) -------------------------------------------
# Some events end in a lasting law. Laws close buildings, change the flow of newcomers
# or start a trade, every day, until another event changes them.
const LAW_DEFAULTS := {"prostitution":"tolerated","worship":"free","worship_faith":-1,"mafia":"tolerated","origin":"open","drugs":"none"}

static func laws(sim) -> Dictionary:
	var s: Dictionary = sim.state
	if not s.has("laws"): s.laws = LAW_DEFAULTS.duplicate()
	for k in LAW_DEFAULTS:
		if not s.laws.has(k): s.laws[k] = LAW_DEFAULTS[k]
	return s.laws

# Buildings a law keeps shut (closed for the next two days, renewed while the law holds).
static func law_closed(sim, b: Dictionary) -> bool:
	var l: Dictionary = laws(sim)
	var bid: String = str(b.definition_id)
	if bid == "B43" and str(l.prostitution) == "forbidden": return true
	if bid in ["B23","B24","B25","B26","B27"]:
		if str(l.worship) == "forbidden": return true
		if str(l.worship) == "one" and bid != "B23" and int(bid.substr(1))-24 != int(l.worship_faith): return true
	return false

static func laws_daily(sim, day: int) -> void:
	var l: Dictionary = laws(sim)
	for b in sim.state.map.buildings:
		if law_closed(sim,b): b.closed_until = maxi(int(b.get("closed_until",0)),day+2)
	if str(l.drugs) in ["tolerated","public"]:
		var seller: String = "public" if str(l.drugs) == "public" else ("mafia" if has_mafia(sim) else "external")
		for p in drug_users(sim):
			# A dose of mycelium water costs 2 tokens, taken every other day.
			if (day+abs(str(p.id).hash()))%2 == 0 and sim.economy.balance(p.id) >= 200: sim.economy.transfer(p.id,seller,200,"mycelium_water")
			if day % 5 == 0:
				p.support = clampi(int(p.support)+1,0,100)
				p.health = maxi(1,int(p.health)-(1 if str(l.drugs) == "public" else 2))

static func drug_users(sim) -> Array:
	return adults(sim).filter(func(p): return float(p.get("economic_traits",{}).get("alcohol",0.0)) >= 0.7)

# Residents who fear newcomers (stable per person, about a third).
static func fearful(sim) -> Array:
	return adults(sim).filter(func(p): return abs(str(p.id).hash()) % 3 == 1)

static func brothel_clients(sim) -> Array:
	return adults(sim).filter(func(p): return float(p.get("economic_traits",{}).get("brothel",0.0)) >= 0.6)

static func dominant_faith(sim) -> int:
	var counts: Array = [0,0,0,0]
	for p in believers(sim): counts[int(p.faith)] += 1
	var best: int = 0
	for i in range(4):
		if counts[i] > counts[best]: best = i
	return best

# Current laws, one line each, for the Politics tab.
static func law_lines(sim, lang: String) -> Array:
	var l: Dictionary = laws(sim)
	var t: Dictionary = texts().laws
	var lines: Array = []
	for k in ["prostitution","worship","mafia","origin","drugs"]:
		var value: String = say(t[k].get(str(l[k]),{}),lang)
		if k == "worship" and str(l.worship) == "one": value += " "+say(texts().faiths.get(str(int(l.worship_faith)),{}),lang)
		lines.append(say(t[k].label,lang)+" : "+value)
	return lines
