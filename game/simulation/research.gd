extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# Research (decision 2026-12-14: a tree by domain, worked by researchers).
#
# Only the bare necessities can be built at the start (content/research.json,
# open_at_start); the other buildings, and level 3 of the starting ones, wait for a
# technology. The leader picks the technology in progress. Science points come every
# evening from the Council house (its clerks study a little), the school, the library
# and the laboratory, in proportion to the hours their staff really worked. Plans
# brought back from a dig or a reconnaissance add points at once.
# A discovery opens an action: building still costs materials and workers.
# Buildings brought by the faiths and the mafia (events) are outside research.

const DATA_PATH := "res://content/research.json"
static var data: Dictionary = {}

static func content() -> Dictionary:
	if data.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		data = parsed if parsed is Dictionary else {}
	return data

static func techs() -> Dictionary:
	return content().get("technologies",{})

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("research"):
		state.research = {"done":[],"current":"","progress":{},"points_yesterday":0.0,"sources":{}}
	return state.research

# At the start of a game, a technology whose buildings already stand is known: the
# bastion could not have built them otherwise (75 and 100 resident starts).
static func setup(state: Dictionary) -> void:
	var r: Dictionary = ensure(state)
	var standing: Dictionary = {}
	for b in state.get("map",{}).get("buildings",[]):
		standing[str(b.definition_id)] = true
	for id in techs():
		var builds: Array = techs()[id].unlocks.filter(func(u): return not str(u).contains(":"))
		if not builds.is_empty() and builds.any(func(u): return standing.has(str(u))) and not id in r.done:
			r.done.append(id)

static func known(state: Dictionary, id: String) -> bool:
	return id in ensure(state).done

# Which technology opens this building (or this level of it); "" when none is needed.
static func needed_for(definition_id: String, level: int = 1) -> String:
	if level <= 1 and definition_id in content().get("open_at_start",[]): return ""
	var key: String = definition_id if level <= 1 else "%s:%d" % [definition_id,level]
	for id in techs():
		if key in techs()[id].unlocks: return id
	return ""

static func allows(state: Dictionary, definition_id: String, level: int = 1) -> bool:
	if state.get("game_setup",{}).get("mode","") == "debug": return true
	var need: String = needed_for(definition_id,level)
	return need == "" or known(state,need)

static func available(state: Dictionary, id: String) -> bool:
	if not techs().has(id) or known(state,id): return false
	for req in techs()[id].requires:
		if not known(state,str(req)): return false
	return true

static func choose(state: Dictionary, id: String) -> bool:
	if id != "" and not available(state,id): return false
	ensure(state).current = id
	return true

static func progress(state: Dictionary, id: String) -> float:
	return float(ensure(state).progress.get(id,0.0))

# Science points come with every hour worked, like any other production (decision
# 2026-12-15): a building's day rate is earned in full by its whole staff working 8
# hours, in proportion to the hours really worked and to the building's condition.
static func hourly(sim, worked: Dictionary, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var science: Dictionary = content().get("science",{})
	var today: Dictionary = r.get("today",{})
	var gained: float = 0.0
	for b in sim.state.map.buildings:
		var def: String = str(b.definition_id)
		if not science.has(def) or b.has("site") or not worked.has(b.id): continue
		if int(b.get("closed_until",0)) > day: continue
		var rates: Array = science[def]
		var rate: float = float(rates[clampi(int(b.get("level",1))-1,0,rates.size()-1)])
		var spec: Dictionary = sim.production.definition(b)
		var points: float = LeaderEffects.research(sim.state)*rate*sim.production.effective_fraction(float(worked[b.id]),maxi(1,int(spec.get("staff",1))),float(b.get("condition",100)))
		if points <= 0.0: continue
		today[str(b.id)] = float(today.get(str(b.id),0.0))+points
		gained += points
	r.today = today
	add(sim,gained,day)

# At midnight the day's points become "yesterday's" for the research page.
static func daily(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var sources: Dictionary = r.get("today",{})
	var total: float = 0.0
	for k in sources: total += float(sources[k])
	r.points_yesterday = total
	r.sources = sources
	r.today = {}
	announce(sim,day)

# A discovery is told by a short letter, as soon as no other letter is open.
static func announce(sim, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var waiting: Array = r.get("to_announce",[])
	if waiting.is_empty() or not sim.state.has("events"): return
	var ev: Dictionary = sim.state.events
	if not ev.get("pending",{}).is_empty() or not ev.get("outcome",{}).is_empty() or not ev.get("notice",{}).is_empty(): return
	ev.notice = {"event":"research","key":"done","values":{"id":str(waiting.pop_front())},"day":day}
	r.to_announce = waiting

static func add(sim, points: float, day: int) -> void:
	var r: Dictionary = ensure(sim.state)
	var id: String = str(r.current)
	if id == "" or not available(sim.state,id) or points <= 0.0: return
	r.progress[id] = progress(sim.state,id)+points
	if progress(sim.state,id) >= float(techs()[id].cost):
		r.done.append(id)
		r.progress.erase(id)
		r.current = ""
		var waiting: Array = r.get("to_announce",[])
		waiting.append(id)
		r.to_announce = waiting
		sim.log_fact("research_done",{"id":id,"day":day})

# Plans found in ruins or on a reconnaissance (decision 2026-12-14): the points go to
# the technology in progress; with none chosen they are kept for the next one.
static func expedition_find(sim, mission: String, rng: RandomNumberGenerator) -> int:
	var plans: Dictionary = content().get("plans",{})
	if not plans.has(mission) or rng.randf() >= float(plans[mission]): return 0
	var points: int = int(plans.get("points",25))
	var r: Dictionary = ensure(sim.state)
	if str(r.current) == "":
		r.banked = float(r.get("banked",0.0))+points
	else:
		add(sim,points,sim.day())
	sim.log_fact("research_plans",{"mission":mission,"points":points})
	return points

# Banked plans go to the technology the leader chooses next.
static func spend_banked(sim) -> void:
	var r: Dictionary = ensure(sim.state)
	var banked: float = float(r.get("banked",0.0))
	if banked > 0.0 and str(r.current) != "":
		r.banked = 0.0
		add(sim,banked,sim.day())

static func days_left(state: Dictionary, id: String) -> int:
	var per_day: float = float(ensure(state).get("points_yesterday",0.0))
	if per_day <= 0.0: return -1
	return ceili(maxf(0.0,float(techs()[id].cost)-progress(state,id))/per_day)
