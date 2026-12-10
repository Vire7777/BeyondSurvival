extends RefCounted
## Single writer for physical stocks. All quantities are integer units.
var state: Dictionary
var definitions: Dictionary

func _init(shared_state: Dictionary, resources: Dictionary) -> void:
	state = shared_state
	definitions = resources

func initialize(starting_scale: float = 1.0) -> void:
	state["stocks"] = {}
	state["initial_stocks"] = {}
	state["net_flows"] = {}
	state["daily_flows"] = {}
	state["last_daily_flows"] = {}
	state["transactions"] = []
	state["transaction_seq"] = 0
	for key in definitions:
		var amount: int = mini(roundi(float(definitions[key]["initial"])*starting_scale),int(definitions[key]["capacity"]))
		state.stocks[key] = amount
		state.initial_stocks[key] = amount
		state.net_flows[key] = 0
		state.daily_flows[key] = {"in": 0, "out": 0}

func amount(key: String) -> int:
	return int(state.stocks.get(key, 0))

# Dry goods use milli-units; water and prepared meals have separate limits.
const SEPARATE_STOCKS = ["R06.raw", "R06.potable", "R05.portion", "R05.free", "R07.insects"]
const BASE_STORAGE := 1000000 # Fixed 1000 shared units, independent of population.
const STORAGE_LEVELS = {"B08":[800000,1800000,3500000], "B38":[250000,600000,1200000]}

func storage_capacity() -> int:
	var capacity: int = BASE_STORAGE
	for b in state.get("map",{}).get("buildings",[]):
		if STORAGE_LEVELS.has(b.definition_id):
			capacity += int(STORAGE_LEVELS[b.definition_id][clampi(int(b.level),1,3)-1])
	return capacity

func storage_used() -> int:
	var used: int = 0
	for key in definitions:
		if key not in SEPARATE_STOCKS: used += amount(key) + black_amount(key)
	return used

static var default_policy: Dictionary = {}

# The default file is read once; get(key, default) would evaluate the default on every call.
func storage_policy() -> Dictionary:
	if default_policy.is_empty():
		default_policy = JSON.parse_string(FileAccess.get_file_as_string("res://content/storage_policy.json"))
	var policy: Dictionary = state["storage_policy"] if state.has("storage_policy") else default_policy.duplicate(true)
	if not policy.has("R20"):
		var share: int = mini(2,int(policy.get("R01",0)))
		policy["R01"] = int(policy.get("R01",0))-share
		policy["R20"] = share
	if not policy.has("R21"):
		var relic_share: int = mini(1,int(policy.get("R01",0)))
		policy["R01"] = int(policy.get("R01",0))-relic_share
		policy["R21"] = relic_share
	return policy

func set_storage_policy(policy: Dictionary) -> bool:
	var total: int = 0
	if policy.size() != storage_policy().size(): return false
	for key in storage_policy():
		if not policy.has(key) or int(policy[key]) < 0 or int(policy[key]) > 100: return false
		total += int(policy[key])
	if total != 100: return false
	state["storage_policy"] = policy.duplicate(true)
	return true

func black_amount(key: String) -> int:
	return int(state.get("economy",{}).get("black_retail",{}).get(key,0))*1000

func room(key: String) -> int:
	if not definitions.has(key): return 0
	var available: int = maxi(0,int(definitions[key].capacity)-amount(key)-black_amount(key))
	if key not in SEPARATE_STOCKS:
		available = mini(available,maxi(0,storage_capacity()-storage_used()))
		available = mini(available,maxi(0,int(storage_capacity()*float(storage_policy().get(key,0))/100.0)-amount(key)-black_amount(key)))
	return available

func apply(delta: Dictionary, reason: String, actor: String = "public") -> bool:
	for key in delta:
		if not definitions.has(key):
			return false
		var next_amount: int = amount(key) + int(delta[key])
		if next_amount < 0 or next_amount + black_amount(key) > int(definitions[key]["capacity"]):
			return false
	var dry_delta: int = 0
	for key in delta:
		if key not in SEPARATE_STOCKS:
			dry_delta += int(delta[key])
			if int(delta[key]) > 0 and amount(key)+black_amount(key)+int(delta[key]) > int(storage_capacity()*float(storage_policy().get(key,0))/100.0): return false
	if dry_delta > maxi(0,storage_capacity()-storage_used()): return false
	for key in delta:
		var change: int = int(delta[key])
		state.stocks[key] = amount(key) + change
		state.net_flows[key] = int(state.net_flows[key]) + change
		if change >= 0:
			state.daily_flows[key]["in"] = int(state.daily_flows[key]["in"]) + change
		else:
			state.daily_flows[key]["out"] = int(state.daily_flows[key]["out"]) - change
	state.transaction_seq = int(state.transaction_seq) + 1
	state.transactions.append({"id": state.transaction_seq, "tick": state.tick, "actor": actor, "reason": reason, "delta": delta.duplicate(true)})
	if state.transactions.size() > 160:
		state.transactions.pop_front()
	return true

func recipe(definition: Dictionary, reason: String, actor: String) -> bool:
	var delta: Dictionary = {}
	for key in definition.inputs:
		if amount(key) < int(definition.inputs[key]):
			return false
		delta[key] = -int(definition.inputs[key])
	for key in definition.outputs:
		delta[key] = int(delta.get(key, 0)) + int(definition.outputs[key])
	return apply(delta, reason, actor)

func take(key: String, requested: int, reason: String, actor: String) -> int:
	var count: int = mini(maxi(requested, 0), amount(key))
	if count > 0 and not apply({key: -count}, reason, actor):
		return 0
	return count

func close_day() -> void:
	state.last_daily_flows = state.daily_flows.duplicate(true)
	for key in definitions:
		state.daily_flows[key] = {"in": 0, "out": 0}

func errors() -> Array[String]:
	var issues: Array[String] = []
	for key in definitions:
		if not state.stocks.has(key) or not state.initial_stocks.has(key) or not state.net_flows.has(key):
			issues.append("Missing stock " + str(key))
			continue
		var qty: int = amount(key)
		if qty < 0 or qty > int(definitions[key]["capacity"]):
			issues.append("Stock bounds " + str(key))
		if qty != int(state.initial_stocks[key]) + int(state.net_flows[key]):
			issues.append("Ledger mismatch " + str(key))
	return issues
