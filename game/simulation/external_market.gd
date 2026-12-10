extends RefCounted
# External trade (decision 2026-12-10).
#
# Partner bastions sell crafted goods through the trading post B36. Each partner has,
# for each good:
# - a price factor around 1.125 times the bastion price (a 16 j piece of furniture
#   costs 18 j on average outside), drifting day by day between 0.90 and 1.35, so a
#   good is sometimes cheaper in one partner than at home;
# - a limited stock that refills slowly every day, up to a ceiling that itself drifts
#   with the partner's resources (furniture at most 30 units, relics at most 8).
# Partners are the three partner bastions of the regional map (same order as
# region_resources.foreign_bastions); the Burners' bastion does not trade.
#
# The smugglers sell every good at 1.5 to 2 times the bastion price (drifting over
# time). They buy their stock outside at 0.75 times the bastion price; the rest of
# the sale is the mafia's margin, which the council levies according to its policy
# towards the mafia (weekly levy on the mafia's net profit).
#
# Every price is a whole number of tokens.

# Bastion price of each crafted good, in cents (same as the aspiration prices).
const BASE = {"R11":1000,"R09":800,"R20":1600,"R21":3000}
const PARTNERS = ["Bastion de Ferrecombe","Bastion des Salines","Bastion de Hautevent"]
const FACTOR_MEAN := 1.125
const FACTOR_MIN := 0.90
const FACTOR_MAX := 1.35
# Stock ceiling per good (units): it drifts within these bounds with the partner's
# resources.
const CEILING = {"R11":[10,40],"R09":[10,40],"R20":[5,30],"R21":[1,8]}
const SMUGGLER_MIN := 1.5
const SMUGGLER_MAX := 2.0
const SMUGGLER_COST := 0.75

static func ensure(state: Dictionary) -> Dictionary:
	if state.has("external_market"): return state.external_market
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.get("seed",0))*7919+17
	var partners: Array = []
	for name in PARTNERS:
		var goods: Dictionary = {}
		for key in BASE:
			var ceiling: int = rng.randi_range(int(CEILING[key][0]),int(CEILING[key][1]))
			goods[key] = {"factor":snappedf(rng.randf_range(1.0,1.25),0.01),"ceiling":ceiling,"stock":ceiling,"refill":0}
		partners.append({"name":name,"goods":goods})
	var smuggler: Dictionary = {}
	for key in BASE: smuggler[key] = snappedf(rng.randf_range(1.6,1.9),0.01)
	state.external_market = {"partners":partners,"smuggler":smuggler,"day":int(state.get("tick",0))/24,"rng":str(rng.state)}
	return state.external_market

static func whole(cents: float) -> int:
	return maxi(100,int(round(cents/100.0))*100)

# Random walk with a pull back towards the mean, kept inside its bounds.
static func drift(value: float, mean: float, low: float, high: float, step: float, rng: RandomNumberGenerator) -> float:
	var moved: float = value + rng.randf_range(-step,step) + (mean-value)*0.05
	return snappedf(clampf(moved,low,high),0.01)

# Once a day: prices, ceilings and smuggler margins drift; stocks refill slowly
# (about a fortieth of the ceiling a day, so a few weeks to fill up).
static func daily(state: Dictionary) -> void:
	var m: Dictionary = ensure(state)
	var today: int = int(state.tick)/24
	if int(m.day) == today: return
	m.day = today
	var rng := RandomNumberGenerator.new()
	rng.state = int(m.rng)
	for partner in m.partners:
		# Fixed order (BASE): a saved game sorts dictionary keys, and the random
		# draws must follow the same order after a reload.
		for key in BASE:
			var g: Dictionary = partner.goods[key]
			g.factor = drift(float(g.factor),FACTOR_MEAN,FACTOR_MIN,FACTOR_MAX,0.04,rng)
			var low: float = float(CEILING[key][0])
			var high: float = float(CEILING[key][1])
			g.ceiling = int(round(drift(float(g.ceiling),(low+high)/2.0,low,high,maxf(1.0,(high-low)/10.0),rng)))
			# Whole-number counter in fortieths of a unit, so a reloaded game refills
			# exactly like the original (no float rounding through the save).
			g.refill = int(g.refill) + int(g.ceiling)
			var units: int = int(g.refill)/40
			g.refill = int(g.refill) % 40
			g.stock = mini(int(g.ceiling),int(g.stock)+units)
	for key in BASE:
		m.smuggler[key] = drift(float(m.smuggler[key]),(SMUGGLER_MIN+SMUGGLER_MAX)/2.0,SMUGGLER_MIN,SMUGGLER_MAX,0.05,rng)
	m.rng = str(rng.state)

static func partner_price(state: Dictionary, partner: Dictionary, key: String) -> int:
	return whole(float(BASE[key])*float(partner.goods[key].factor))

# Cheapest partner that still has the good in stock: {"index","price","stock"} or {}.
static func best_offer(state: Dictionary, key: String) -> Dictionary:
	var m: Dictionary = ensure(state)
	var best: Dictionary = {}
	for i in range(m.partners.size()):
		var partner: Dictionary = m.partners[i]
		if int(partner.goods[key].stock) <= 0: continue
		var price: int = partner_price(state,partner,key)
		if best.is_empty() or price < int(best.price): best = {"index":i,"price":price,"stock":int(partner.goods[key].stock)}
	return best

static func take(state: Dictionary, index: int, key: String, qty: int) -> void:
	var g: Dictionary = ensure(state).partners[index].goods[key]
	g.stock = maxi(0,int(g.stock)-qty)

static func smuggler_price(state: Dictionary, key: String) -> int:
	return whole(float(BASE[key])*float(ensure(state).smuggler[key]))

static func smuggler_cost(key: String) -> int:
	return whole(float(BASE[key])*SMUGGLER_COST)
