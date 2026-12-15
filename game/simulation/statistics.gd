extends RefCounted
# The reign's statistics (decision 2026-12-15): a sample of the bastion every day
# (population, treasury, average support, days of food and water), totals (deaths by
# cause, letters, elections…), a timeline of key moments and records. Shown in the
# Journal and on the end screen; the achievements are read from them too.
const Society = preload("res://simulation/society.gd")

const MAX_MOMENTS := 80
# Facts that count, and the moments worth a line in the timeline.
const MOMENT_KINDS := ["regime","election","burner_assault","insurrection","coup","partner_fallen","partner_reborn","partner_siege_held","pact_signed","scenario_won","creature_discovered","burner_refused","crocheuse_raid","expedition_vanished","root_raid"]

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("stats"):
		state.stats = {"series":[],"deaths":{},"moments":[],"records":{},"totals":{},"streak":0,"deaths_seen":int(state.get("deaths",0)),"regimes_reached":[]}
	return state.stats

static func bump(totals: Dictionary, key: String, amount: int = 1) -> void:
	totals[key] = int(totals.get(key,0))+amount

# Every fact of the chronicle passes here (simulation.log_fact).
static func on_fact(state: Dictionary, kind: String, data: Dictionary) -> void:
	var st: Dictionary = ensure(state)
	var t: Dictionary = st.totals
	var day: int = int(state.get("tick",0))/24
	match kind:
		"death":
			var cause: String = str(data.get("cause","unknown"))
			st.deaths[cause] = int(st.deaths.get(cause,0))+1
			if not bool(t.get("first_death",false)):
				t.first_death = true
				moment(st,day,"first_death",{"cause":cause})
		"birth": bump(t,"births")
		"event_decision":
			bump(t,"letters")
			t["choice_"+str(data.get("event",""))+"_"+str(data.get("option",""))] = true
		"election":
			bump(t,"elections")
			bump(t,"election_"+str(data.get("outcome","")))
		"burner_assault":
			bump(t,"assaults")
			if str(data.get("outcome","")) != "overrun": bump(t,"assaults_held")
		"burner_refused": bump(t,"tributes_refused")
		"burner_tribute": bump(t,"tributes_paid")
		"insurrection":
			if str(data.get("outcome","")) == "held": bump(t,"revolts_held")
		"regime":
			if bool(data.get("gained",false)) and not str(data.get("regime","")) in st.regimes_reached: st.regimes_reached.append(str(data.regime))
		"pact_signed":
			bump(t,"pacts")
			if str(data.get("kind","")) == "alliance": bump(t,"alliances")
		"partner_siege_held":
			if bool(data.get("helped",false)): bump(t,"partners_saved")
		"partner_fallen": bump(t,"partners_fallen")
		"scenario_won": t["scenario_stars"] = int(data.get("stars",0))
		"construction_done": bump(t,"built")
		"expedition_return": bump(t,"expeditions")
	if kind in MOMENT_KINDS:
		if kind == "regime" and not bool(data.get("gained",false)): return
		if kind == "pact_signed" and str(data.get("kind","")) != "alliance": return
		moment(st,day,kind,data)

static func moment(st: Dictionary, day: int, kind: String, data: Dictionary) -> void:
	st.moments.append({"day":day,"kind":kind,"data":data.duplicate(true)})
	if st.moments.size() > MAX_MOMENTS: st.moments.pop_front()

# Once a day, after the accounts are closed.
static func daily(sim, day: int) -> void:
	var st: Dictionary = ensure(sim.state)
	if not st.series.is_empty() and int(st.series.back().d) >= day: return
	var o: Dictionary = sim.overview()
	var supply: Dictionary = sim.supply_report()
	var sample: Dictionary = {"d":day,"pop":int(o.alive),"money":int(sim.economy.balance("public")/100),"support":int(o.support),"food":snappedf(float(supply.food_days),0.1),"water":snappedf(float(supply.water_days),0.1)}
	st.series.append(sample)
	record(st,"population",int(sample.pop),day)
	record(st,"treasury",int(sample.money),day)
	record(st,"support",int(sample.support),day)
	var deaths: int = int(sim.state.get("deaths",0))
	st.streak = int(st.streak)+1 if deaths == int(st.deaths_seen) else 0
	st.deaths_seen = deaths
	record(st,"streak",int(st.streak),day)

static func record(st: Dictionary, key: String, value: int, day: int) -> void:
	if not st.records.has(key) or value > int(st.records[key].value):
		st.records[key] = {"value":value,"day":day}

static func best(state: Dictionary, key: String) -> int:
	return int(ensure(state).records.get(key,{}).get("value",0))

static func total(state: Dictionary, key: String) -> int:
	return int(ensure(state).totals.get(key,0))

static func errors(state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not state.has("stats"): return out
	var last: int = -1
	for s in state.stats.series:
		if int(s.d) <= last: out.append("statistics days out of order")
		last = int(s.d)
	return out
