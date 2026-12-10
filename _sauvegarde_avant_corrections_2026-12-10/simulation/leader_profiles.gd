extends RefCounted

const BUDGET = 4
const MAX_FLAWS = 2
const MAX_TRAITS = 6
const CONFLICTS = [["robust","sickly"],["diplomatic","impatient"],["frugal","gambler"],["puritan","drinker"],["puritan","gambler"],["artistic","patron"],["wary","reckless"]]

static var cached: Dictionary = {}

static func data() -> Dictionary:
	if cached.is_empty():
		cached = JSON.parse_string(FileAccess.get_file_as_string("res://content/leader_profiles.json"))
	return cached

static func find_row(kind: String, id: String) -> Dictionary:
	for row in data()[kind]:
		if row.id == id: return row
	return {}

static func cost(ids: Array) -> int:
	var total := 0
	for id in ids:
		total += int(find_row("traits",str(id)).get("cost",0))
	return total

static func valid(ids: Array, background: String) -> bool:
	if not find_row("backgrounds",background).get("available",false): return false
	if ids.size() > MAX_TRAITS or cost(ids) > BUDGET: return false
	var seen := []
	var flaws := 0
	for id in ids:
		var row := find_row("traits",str(id))
		if row.is_empty() or id in seen: return false
		seen.append(id)
		if int(row.cost) < 0: flaws += 1
	if flaws > MAX_FLAWS: return false
	for pair in CONFLICTS:
		if pair[0] in ids and pair[1] in ids: return false
	return true

static func initial_support_bonus(background: String, ids: Array, district: String) -> int:
	var bonus := 5 if "charismatic" in ids else 0
	if background == "underclass" and district == "popular":
		bonus += 5
	return bonus

static func apply(state: Dictionary, leader: Dictionary, ids: Array) -> void:
	leader.leader_traits = ids.duplicate()
	for p in state.residents:
		var change := initial_support_bonus(leader.background,ids,p["class"])
		p.support = clampi(int(p.support)+change,0,100)
	var relation := (5 if "diplomatic" in ids else 0) - (5 if "impatient" in ids else 0)
	for org in ["mafia","faith0","faith1","faith2","faith3"]:
		state.economy.relations[org] = clampf(float(state.economy.relations[org])+relation,0,100)
	leader.health = clampi(int(leader.health)+(10 if "robust" in ids else 0)-(15 if "sickly" in ids else 0),1,100)
	var changes := {"frugal":["thrift",0.25],"artistic":["culture",0.25],"patron":["culture",0.25],"superstitious":["fervor",0.25],"gambler":["gambling",0.5],"drinker":["alcohol",0.5],"reckless":["risk",0.5]}
	for id in ids:
		if changes.has(id):
			var x: Array = changes[id]
			leader.economic_traits[x[0]] = clampf(float(leader.economic_traits[x[0]])+float(x[1]),0,1)
	if "puritan" in ids:
		for key in ["alcohol","gambling"]:
			leader.economic_traits[key] = clampf(float(leader.economic_traits[key])-0.25,0,1)
