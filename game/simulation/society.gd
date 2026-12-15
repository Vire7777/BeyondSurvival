extends RefCounted
# Hidden orientation of the society (decision 2026-12-12). Every choice the leader
# makes in an event pushes the bastion along nine hidden axes, from -100 to +100:
#   power     republic (-)    <-> dictatorship (+)
#   army      civil (-)       <-> military (+)
#   faith     secular (-)     <-> theocracy (+)
#   equality  egalitarian (-) <-> segregated (+)
#   gender    matriarchal (-) <-> patriarchal (+)
#   market    controlled (-)  <-> free (+)
#   knowledge obscurantist (-) <-> cultured (+)
#   pleasure  ascetic (-)     <-> hedonist (+)
#   property  communal (-)    <-> capitalist (+)
# The player never sees the axes. When one passes 60 (either way), the bastion takes
# on that identity: its name and effects are shown, and its own events can occur. It
# loses the identity when the axis falls back under 40. Every week each axis drifts
# 1 point back towards 0: an identity has to be kept up by the leader's choices.
# Deltas per choice live in content/society.json (event -> option -> axis -> delta).
const Support = preload("res://simulation/support.gd")
const Locale = preload("res://presentation/localization.gd")

const SOURCE := "res://content/society.json"
const AXES := ["power","army","faith","equality","gender","market","knowledge","pleasure","property"]
const GAIN := 60
const KEEP := 40
# Identity reached at each end of each axis: [negative, positive].
const ENDS := {"power":["republic","dictatorship"],"army":["civil","military"],"faith":["secular","theocracy"],"equality":["egalitarian","segregated"],"gender":["matriarchal","patriarchal"],"market":["controlled","free_market"],"knowledge":["obscurantist","cultured"],"pleasure":["ascetic","hedonist"],"property":["communal","capitalist"]}

static var data_cache: Dictionary = {}

static func data() -> Dictionary:
	if data_cache.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
		data_cache = parsed if parsed is Dictionary else {}
	return data_cache

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("society"):
		var axes: Dictionary = {}
		for a in AXES: axes[a] = 0
		state.society = {"axes":axes,"regimes":[],"changes":[]}
	for a in AXES:
		if not state.society.axes.has(a): state.society.axes[a] = 0
	return state.society

static func axis(state: Dictionary, name: String) -> int:
	return int(ensure(state).axes.get(name,0))

static func has(state: Dictionary, regime: String) -> bool:
	return regime in ensure(state).regimes

static func regimes(state: Dictionary) -> Array:
	return ensure(state).regimes.duplicate()

# The push of one decision, then the identities it may bring or end.
static func push_choice(sim, event_id: String, option_id: String, day: int) -> void:
	var deltas: Dictionary = data().get("choices",{}).get(event_id,{}).get(option_id,{})
	if deltas.is_empty(): return
	var soc: Dictionary = ensure(sim.state)
	for a in deltas:
		if a in AXES: soc.axes[a] = clampi(int(soc.axes[a])+int(deltas[a]),-100,100)
	update(sim,day)

static func update(sim, day: int) -> void:
	var soc: Dictionary = ensure(sim.state)
	for a in AXES:
		var value: int = int(soc.axes[a])
		for side in [0,1]:
			var regime: String = ENDS[a][side]
			var signed: int = value if side == 1 else -value
			var held: bool = regime in soc.regimes
			if not held and signed >= GAIN:
				soc.regimes.append(regime)
				soc.changes.append({"regime":regime,"gained":true,"day":day})
				sim.log_fact("regime",{"regime":regime,"gained":true})
				announce(sim,regime,true,day)
			elif held and signed < KEEP:
				soc.regimes.erase(regime)
				soc.changes.append({"regime":regime,"gained":false,"day":day})
				sim.log_fact("regime",{"regime":regime,"gained":false})
				announce(sim,regime,false,day)
	if soc.changes.size() > 20: soc.changes = soc.changes.slice(soc.changes.size()-20)

# Once a week: drift back towards 0, then the lasting effects of each identity.
static func weekly(sim, day: int) -> void:
	if day % 7 != 0: return
	var soc: Dictionary = ensure(sim.state)
	for a in AXES:
		var v: int = int(soc.axes[a])
		if v != 0: soc.axes[a] = v-signi(v)
	update(sim,day)
	var people: Array = adults(sim)
	sim.economy.ensure_organizations()
	var rel: Dictionary = sim.state.economy.relations
	# A workshop sold to a resident pays its owner 2 tokens of profit each
	# week; it returns to the Council when the owner dies or leaves.
	for b in sim.state.map.buildings:
		var owner_id: String = str(b.get("private_owner",""))
		if owner_id == "": continue
		var owner: Dictionary = sim.agents.person(owner_id)
		if owner.is_empty() or not owner.alive or owner.presence != "resident":
			b.erase("private_owner")
			continue
		sim.economy.transfer("public",owner_id,200,"workshop_profit")
	for regime in soc.regimes:
		match str(regime):
			"dictatorship": shift(people,-1)
			"republic":
				shift(people,1)
				for adv in sim.state.get("council",{}).get("advisors",[]): adv.trust = mini(100,int(adv.trust)+1)
			"military":
				shift(people.filter(func(p): return p.occupation_id == "guard"),3)
				shift(people.filter(func(p): return p.occupation_id != "guard" and p.work_id != ""),-1)
			"civil": shift(people.filter(func(p): return p.work_id != "" and p.occupation_id != "guard"),1)
			"theocracy":
				shift(people.filter(func(p): return believer(p)),2)
				shift(people.filter(func(p): return not believer(p)),-2)
				for org in ["faith0","faith1","faith2","faith3"]: rel[org] = minf(100.0,float(rel[org])+3.0)
			"secular":
				shift(people.filter(func(p): return believer(p)),-1)
				for org in ["faith0","faith1","faith2","faith3"]: rel[org] = maxf(0.0,float(rel[org])-2.0)
			"segregated":
				var rich: Dictionary = tenants(sim,"B03")
				shift(people.filter(func(p): return rich.has(p.id)),2)
				shift(people.filter(func(p): return not rich.has(p.id)),-1)
			"egalitarian":
				var rich: Dictionary = tenants(sim,"B03")
				shift(people.filter(func(p): return rich.has(p.id)),-1)
				shift(people.filter(func(p): return not rich.has(p.id)),1)
			"patriarchal":
				shift(people.filter(func(p): return Agents.gender_of(p) == "female"),-2)
				shift(people.filter(func(p): return Agents.gender_of(p) == "male"),1)
			"matriarchal":
				shift(people.filter(func(p): return Agents.gender_of(p) == "male"),-1)
				shift(people.filter(func(p): return Agents.gender_of(p) == "female"),2)
			"free_market":
				rel["mafia"] = minf(100.0,float(rel["mafia"])+2.0)
				shift(people.filter(func(p): return sim.economy.balance(p.id) >= 2000),1)
				shift(people.filter(func(p): return sim.economy.balance(p.id) < 200),-1)
			"controlled":
				rel["mafia"] = maxf(0.0,float(rel["mafia"])-2.0)
				shift(people.filter(func(p): return sim.economy.balance(p.id) < 200),1)
			"cultured":
				shift(people.filter(func(p): return int(p.age) < 30),1)
				for org in ["faith0","faith1","faith2","faith3"]: rel[org] = maxf(0.0,float(rel[org])-1.0)
				for p in people: p.health = mini(100,int(p.health)+1)
			"communal":
				# Wealth above 20 tokens is partly pooled: 5 % a week goes to the Council,
				# in whole tokens, at least 1 token.
				for p in people:
					var extra: int = sim.economy.balance(p.id)-2000
					if extra >= 100: sim.economy.transfer(p.id,"public",mini(extra,maxi(100,int(extra/2000)*100)),"communal_share")
				shift(people.filter(func(p): return sim.economy.balance(p.id) < 200),1)
				shift(people.filter(func(p): return sim.economy.balance(p.id) >= 2000),-1)
			"capitalist":
				# The upper districts (well-off housing) gain; a fortune changes every day.
				var upper: Dictionary = tenants(sim,"B03")
				shift(people.filter(func(p): return upper.has(p.id)),2)
				shift(people.filter(func(p): return sim.economy.balance(p.id) < 200),-2)
			"hedonist":
				shift(people,1)
				rel["mafia"] = minf(100.0,float(rel["mafia"])+1.0)
				for p in people:
					if float(p.get("economic_traits",{}).get("alcohol",0.0)) >= 0.7: p.health = maxi(1,int(p.health)-1)
			"ascetic":
				shift(people.filter(func(p): return believer(p)),1)
				shift(people.filter(func(p): return float(p.get("economic_traits",{}).get("alcohol",0.0)) >= 0.7 or float(p.get("economic_traits",{}).get("brothel",0.0)) >= 0.6),-2)
				rel["mafia"] = maxf(0.0,float(rel["mafia"])-2.0)
			"obscurantist":
				shift(people.filter(func(p): return believer(p)),1)
				shift(people.filter(func(p): return int(p.age) < 30),-1)
				for org in ["faith0","faith1","faith2","faith3"]: rel[org] = minf(100.0,float(rel[org])+2.0)

# Hooks read by the other systems.
static func immigration_factor(state: Dictionary) -> float:
	var f: float = 1.0
	if has(state,"dictatorship"): f *= 0.8
	if has(state,"republic"): f *= 1.1
	if has(state,"segregated"): f *= 0.9
	return f

static func guard_strength(state: Dictionary) -> int:
	return 4 if has(state,"military") else 3

static func defence_bonus(state: Dictionary) -> int:
	return 10 if has(state,"military") else (-5 if has(state,"civil") else 0)

# Name and effect line of each identity held, in the player's language.
static func lines(state: Dictionary, lang: String) -> Array:
	var out: Array = []
	var t: Dictionary = data().get("regimes",{})
	for regime in ensure(state).regimes:
		var entry: Dictionary = t.get(str(regime),{})
		out.append("%s : %s" % [say(entry.get("name",{}),lang),say(entry.get("effects",{}),lang)])
	return out

# An identity gained or lost is told once, through the event notices (the texts are
# the "society" entry of content/events.json).
static func announce(sim, regime: String, gained: bool, day: int) -> void:
	if not sim.state.has("events"): return
	sim.state.events.notice = {"event":"society","key":regime+("_gained" if gained else "_lost"),"values":{},"day":day}

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	if not state.has("society"): return issues
	for a in AXES:
		var v: int = int(state.society.axes.get(a,0))
		if v < -100 or v > 100: issues.append("Society axis out of range: "+a)
	return issues

const Agents = preload("res://simulation/agents.gd")

# The Hum's rhythm for a while after it changed. Slow and even: the Rondes hold and
# the Crocheuses sleep. Racing: the flesh ferments faster and the Rondes burst.
static func set_hum(state: Dictionary, mode: String, until: int) -> void:
	state.hum = {"mode":mode,"until":until}

static func hum_factor(state: Dictionary, day: int) -> float:
	var hum: Dictionary = state.get("hum",{})
	if hum.is_empty() or day > int(hum.get("until",-1)): return 1.0
	match str(hum.get("mode","")):
		"fast": return 2.0
		"slow": return 0.5
	return 1.0

static func say(entry, lang: String) -> String:
	if entry is Dictionary: return Locale.localized(entry,lang)
	return str(entry)

static func adults(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 18)

static func believer(p: Dictionary) -> bool:
	return int(p.get("faith",-1)) in [0,1,2,3]

static func shift(people: Array, amount: int) -> void:
	for p in people: Support.change(p,amount,"regime")

static func tenants(sim, definition_id: String) -> Dictionary:
	var homes: Dictionary = {}
	for b in sim.state.map.buildings:
		if str(b.definition_id) == definition_id: homes[b.id] = true
	var result: Dictionary = {}
	for p in sim.state.residents:
		if p.alive and homes.has(p.home_id): result[p.id] = true
	return result
