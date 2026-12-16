extends RefCounted
# Effects of the leader's traits and past life (decision 2026-12-16). The leader is the
# player (state.player), never a resident: these effects act on the bastion he runs,
# through the hooks listed below. Every number here is shown in leader_profiles.json.

# Past life (background): its staff works 5 % better in these buildings.
const WORK := {
	"craftsman":["B11","B12","B13","B15"],
	"councillor":["B01"],
	"doctor":["B17","B18"],
	"artist":["B32"],
	"insect_keeper":["B09"],
	"mechanic":["B16"],
	"mycelium_worker":["B06","B07","B14"],
	"cook":["B10","B29"],
}
# Traits that make some buildings work better.
const TRAIT_WORK := {"artistic":{"B32":1.10},"patron":{"B32":1.05,"B33":1.05,"B34":1.05}}
const GAMBLER_CHANCE := 20 # percent a week
const GAMBLER_LOSS := 0.02 # share of the public treasury

static func traits(state: Dictionary) -> Array:
	return state.get("player",{}).get("leader_traits",[])

static func background(state: Dictionary) -> String:
	return str(state.get("player",{}).get("background",""))

static func has(state: Dictionary, id: String) -> bool:
	return id in traits(state)

# Hourly work in a building (production, services, science).
static func work(state: Dictionary, def: String) -> float:
	var f: float = 1.0
	if def in WORK.get(background(state),[]): f *= 1.05
	for t in TRAIT_WORK:
		if has(state,t): f *= float(TRAIT_WORK[t].get(def,1.0))
	return f

static func research(state: Dictionary) -> float:
	return (1.10 if has(state,"inventive") else 1.0)*(0.95 if has(state,"superstitious") else 1.0)

# Expeditions: chance of a good trip, risk to the team, size of the haul.
static func expedition_chance(state: Dictionary, mission: String) -> float:
	var f: float = 1.0
	if background(state) == "explorer": f *= 1.05
	if has(state,"lucky"): f *= 1.05
	if has(state,"curious") and mission == "scout": f *= 1.10
	return f

static func expedition_risk(state: Dictionary, mission: String) -> float:
	var f: float = 1.0
	if has(state,"lucky"): f *= 0.90
	if has(state,"reckless"): f *= 1.15
	if background(state) == "gatherer" and mission == "rondes": f *= 0.95
	return f

static func expedition_haul(state: Dictionary, mission: String) -> float:
	var f: float = 1.0
	if background(state) == "scavenger" and mission != "rondes": f *= 1.05
	if background(state) == "gatherer" and mission == "rondes": f *= 1.05
	if has(state,"reckless"): f *= 1.05
	return f

# Building sites move faster.
static func site_speed(state: Dictionary) -> float:
	return (1.05 if background(state) == "worker" else 1.0)*(1.05 if has(state,"pragmatic") else 1.0)

# Spare parts needed for full maintenance.
static func parts(state: Dictionary) -> float:
	return (0.95 if background(state) == "mechanic" else 1.0)*(0.90 if has(state,"frugal") else 1.0)

# Trade with the partner bastions and the smugglers.
static func buy_price(state: Dictionary) -> float:
	return 0.95 if background(state) == "merchant" else 1.0

static func sell_price(state: Dictionary) -> float:
	return 1.05 if background(state) == "merchant" else 1.0

static func smuggler_price(state: Dictionary) -> float:
	return 0.90 if has(state,"opportunistic") else 1.0

# Strength of the soldiers on the walls.
static func defence(state: Dictionary) -> float:
	var f: float = 1.0
	if background(state) == "guard": f *= 1.05
	if has(state,"robust"): f *= 1.05
	if has(state,"sickly"): f *= 0.95
	return f

# Anger: an empathetic leader feels it coming and softens its rise.
static func anger(state: Dictionary, delta: int) -> int:
	if delta > 0 and has(state,"empathetic"): return int(floor(delta*0.75))
	return delta

# Trust an advisor loses when the leader says no.
static func refusal(state: Dictionary, loss: int) -> int:
	return int(round(loss/2.0)) if has(state,"resolute") else loss

# Daily chance (percent) of uncovering a plotting advisor.
static func plot_discovery(state: Dictionary) -> int:
	return 5 if has(state,"wary") else 0

# Points added to each adult's leaning towards the leader at the polls.
static func vote(state: Dictionary) -> float:
	return 3.0 if has(state,"ambitious") else 0.0

# Support of each newcomer: an old drifter knows what the road is like.
static func newcomer_support(state: Dictionary) -> int:
	return 5 if background(state) == "drifter" else 0

# Once, when the game starts (after the council exists).
static func start(sim) -> void:
	var state: Dictionary = sim.state
	var trust: int = (-5 if has(state,"wary") else 0)+(-5 if has(state,"drinker") else 0)+(-5 if has(state,"ambitious") else 0)
	if trust != 0:
		for a in state.get("council",{}).get("advisors",[]): a.trust = clampi(int(a.trust)+trust,0,100)
	var rel: Dictionary = state.get("economy",{}).get("relations",{})
	if has(state,"opportunistic") and rel.has("mafia"): rel.mafia = clampf(float(rel.mafia)+5.0,0.0,100.0)
	if has(state,"puritan") and rel.has("mafia"): rel.mafia = clampf(float(rel.mafia)-5.0,0.0,100.0)
	if has(state,"superstitious") or has(state,"puritan"):
		for f in ["faith0","faith1","faith2","faith3"]:
			if rel.has(f): rel[f] = clampf(float(rel[f])+3.0,0.0,100.0)
	if has(state,"drinker"):
		for p in state.residents: p.support = clampi(int(p.support)-3,0,100)

# Once a week: a gambling leader's debts are paid from the public purse.
static func weekly(sim, day: int) -> void:
	if day % 7 != 0 or not has(sim.state,"gambler"): return
	var g := RandomNumberGenerator.new()
	g.seed = int(sim.state.seed)*131+day
	if g.randi_range(1,100) > GAMBLER_CHANCE: return
	var cents: int = int(sim.economy.balance("public")*GAMBLER_LOSS)
	if cents <= 0: return
	sim.economy.transfer("public","external",cents,"leader_gambling")
	sim.log_fact("leader_gambling",{"amount":cents,"day":day})
