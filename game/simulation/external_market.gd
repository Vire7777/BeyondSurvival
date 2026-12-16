extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# External trade (decisions 2026-12-10 and 2026-12-11).
#
# Partner bastions stand on the regional map (region_resources.foreign_bastions; the
# Burners do not trade). Each partner:
# - sells its own goods: some goods are found at one partner only, others at several;
# - every 5 to 10 days (it varies) puts up a new fixed offer: so many lots of each of
#   its goods, at a price around 1.125 times the bastion price (0.90 to 1.35). There is
#   no refill in between: what is not ordered before the offer changes is gone;
# - grows its trust with every caravan that reaches its destination, and trust lowers
#   its prices (up to 20 % off at full trust) and raises what it pays for exports;
# - sends caravans that travel longer the farther it is, and the farther it is the
#   likelier they are to run into trouble on the way (half or all of the load lost).
#
# Purchases are paid when ordered; exports are paid when the caravan arrives. Every
# amount of money is a whole number of tokens.
#
# The trade screen (decision 2026-12-13) lets the leader order lots from a chosen
# partner, sell surpluses to a chosen partner (materials, raw food, crafted goods and
# relics), buy any good from the smugglers at once (dearer), and switch each kind of
# automatic trade off: emergency food and water, workshop goods, industrial supplies
# and surplus exports.
#
# The smugglers sell every good at 1.5 to 2 times the bastion price (drifting over
# time) and buy their stock outside at 0.75 times; their margin is the mafia's, which
# the council levies through its weekly levy on the mafia's net profit.

const Region = preload("res://simulation/region_resources.gd")
const PARTNERS = ["Bastion de Ferrecombe","Bastion des Salines","Bastion de Hautevent"]
const VERSION := 3

# For each good: ledger amount in one lot, bastion price of a lot (cents), lots offered
# per cycle, and at how many partners it is found.
const GOODS = {
	"R05.portion":{"unit":40,"price":1000,"lots":[10,40],"sellers":3}, # 10 meals
	"R06.potable":{"unit":10,"price":1000,"lots":[10,40],"sellers":3}, # 10 litres
	"R11":{"unit":1000,"price":1000,"lots":[10,40],"sellers":2},
	"R09":{"unit":1000,"price":800,"lots":[10,40],"sellers":2},
	"R20":{"unit":1000,"price":1600,"lots":[5,30],"sellers":2},
	"R21":{"unit":1000,"price":3000,"lots":[1,8],"sellers":1},
	"R15":{"unit":1000,"price":1200,"lots":[5,25],"sellers":1},
	"R02":{"unit":1000,"price":500,"lots":[20,80],"sellers":2},
	"R04":{"unit":1000,"price":300,"lots":[20,80],"sellers":2},
	"R01":{"unit":1000,"price":200,"lots":[20,80],"sellers":2},
}
# Crafted goods sold in the bastion (aspirations): bastion price of one unit.
const BASE = {"R11":1000,"R09":800,"R20":1600,"R21":3000}
# What partners pay for one exported unit, before trust (cents).
const EXPORTS = {"R05.raw":200,"R01":200,"R02":300,"R03":100,"R04":300,"R11":600,"R09":500,"R20":1000,"R21":2000}
# What a partner may ask for in a cycle (decision 2026-12-14): units wanted, min-max.
# Each cycle a partner asks for 2 or 3 goods it does not sell itself, at a price that
# moves like its offers. Selling is only possible against these demands.
const DEMANDS = {"R05.raw":[10,40],"R01":[10,40],"R02":[5,25],"R03":[10,40],"R04":[10,30],"R11":[2,10],"R09":[2,10],"R20":[1,6],"R21":[1,2]}
# Trust gained by filling a whole demand; a part gives its share (half: 2.5).
const DEMAND_TRUST := 5.0
# Kinds of automatic trade the leader can switch off (all on by default).
const AUTO := ["essentials","retail","industrial","exports"]
const FACTOR_MIN := 0.90
const FACTOR_MAX := 1.35
const TRUST_START := 10
const SMUGGLER_MIN := 1.5
const SMUGGLER_MAX := 2.0
const SMUGGLER_COST := 0.75

static func whole(cents: float) -> int:
	return maxi(100,int(round(cents/100.0))*100)

static func ensure(state: Dictionary) -> Dictionary:
	if state.has("external_market") and int(state.external_market.get("version",1)) >= VERSION:
		return state.external_market
	var old: Dictionary = state.get("external_market",{})
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.get("seed",0))*7919+17
	var foreign: Array = Region.new().foreign_bastions(int(state.get("seed",0))).filter(func(f): return f.kind == "partner_bastion")
	var partners: Array = []
	for i in range(foreign.size()):
		var coord: Vector2i = foreign[i].coord
		partners.append({"name":PARTNERS[i % PARTNERS.size()],"coord":[coord.x,coord.y],"distance":Region.new().hex_distance(coord),"trust":TRUST_START,"trust_tenths":0,"goods":[],"offer":{},"demand":{},"next":0})
	# Each good is given to as many partners as its "sellers" count, chosen at random.
	for key in GOODS:
		var order: Array = range(partners.size())
		for j in range(order.size()-1,0,-1):
			var k: int = rng.randi_range(0,j)
			var t = order[j]; order[j] = order[k]; order[k] = t
		for n in range(mini(int(GOODS[key].sellers),partners.size())):
			partners[order[n]].goods.append(key)
	var smuggler: Dictionary = {}
	for key in BASE:
		smuggler[key] = float(old.get("smuggler",{}).get(key,snappedf(rng.randf_range(1.6,1.9),0.01)))
	state.external_market = {"version":VERSION,"partners":partners,"caravans":[],"smuggler":smuggler,"day":-1,"seq":0,"rng":str(rng.state)}
	return state.external_market

static func travel_days(partner: Dictionary) -> int:
	return maxi(1,int(partner.distance)-2)

# Chance, in percent, that a caravan runs into trouble on the way.
# Informants who know the roads cut it by a quarter or a half (intel.gd).
static func risk(partner: Dictionary) -> int:
	return int(partner.distance)*2*(100-int(partner.get("scouted",0)))/100

static func trust_factor(partner: Dictionary) -> float:
	return 1.0-float(int(partner.trust))*0.002

# Each cycle a partner sells a new random choice of goods (decision 2026-12-14): food
# and water always, every other good with a chance of its "sellers" count out of
# three (relics and parts one cycle in three, tools or furniture two in three).
static func draw_goods(partner: Dictionary, rng: RandomNumberGenerator) -> void:
	var keys: Array = GOODS.keys()
	keys.sort()
	partner.goods = []
	for key in keys:
		if int(GOODS[key].sellers) >= 3 or rng.randi_range(1,3) <= int(GOODS[key].sellers):
			partner.goods.append(key)

# --- The partners' own lives (partner_life.gd) ---------------------------------------------

# A fallen or besieged partner, or one in quarantine, neither sells nor buys.
static func closed(partner: Dictionary) -> bool:
	return bool(partner.get("fallen",false)) or str(partner.get("crisis",{}).get("kind","")) == "siege" or int(partner.get("quarantine_until",-1)) >= 0

# More to sell, a little cheaper, when it thrives; less and dearer when it struggles.
static func life_lots(partner: Dictionary) -> float:
	var value: int = int(partner.get("prosperity",60))
	return 1.3 if value >= 75 else (1.0 if value >= 45 else 0.6)

static func life_price(partner: Dictionary) -> float:
	var value: int = int(partner.get("prosperity",60))
	var factor: float = 0.95 if value >= 75 else (1.0 if value >= 45 else 1.15)
	var pacts: Dictionary = partner.get("pacts",{})
	if bool(pacts.get("alliance",false)): factor *= 0.85
	elif bool(pacts.get("trade",false)): factor *= 0.9
	return factor

static func life_pay(partner: Dictionary) -> float:
	var pacts: Dictionary = partner.get("pacts",{})
	return 1.15 if bool(pacts.get("alliance",false)) else (1.1 if bool(pacts.get("trade",false)) else 1.0)

static func refresh_offer(partner: Dictionary, today: int, rng: RandomNumberGenerator, state: Dictionary = {}) -> void:
	partner.next = today+rng.randi_range(5,10)
	draw_goods(partner,rng)
	partner.offer = {}
	if closed(partner):
		partner.demand = {}
		return
	var famine: bool = str(partner.get("crisis",{}).get("kind","")) == "famine"
	for key in GOODS:
		if not key in partner.goods: continue
		if famine and key in ["R05.portion","R06.potable"]: continue
		var spec: Dictionary = GOODS[key]
		var lots: int = maxi(1,int(round(rng.randi_range(int(spec.lots[0]),int(spec.lots[1]))*life_lots(partner))))
		var factor: float = rng.randf_range(FACTOR_MIN,FACTOR_MAX)
		partner.offer[key] = {"lots":lots,"price":whole(float(spec.price)*factor*trust_factor(partner)*life_price(partner)*LeaderEffects.buy_price(state))}
	refresh_demand(partner,rng,state)

static func refresh_demand(partner: Dictionary, rng: RandomNumberGenerator, state: Dictionary = {}) -> void:
	var wanted: Array = DEMANDS.keys().filter(func(k): return not k in partner.get("goods",[]))
	wanted.sort()
	for j in range(wanted.size()-1,0,-1):
		var k: int = rng.randi_range(0,j)
		var t = wanted[j]; wanted[j] = wanted[k]; wanted[k] = t
	partner.demand = {}
	for key in wanted.slice(0,rng.randi_range(2,3)):
		var units: int = rng.randi_range(int(DEMANDS[key][0]),int(DEMANDS[key][1]))
		var factor: float = rng.randf_range(FACTOR_MIN,FACTOR_MAX)
		var price: int = maxi(100,int(round(float(EXPORTS[key])*factor*(0.8+float(int(partner.trust))*0.002)*life_pay(partner)*LeaderEffects.sell_price(state)/100.0))*100)
		partner.demand[key] = {"units":units,"sent":0,"price":price}

# Units of a good a partner still wants this cycle.
static func demand_left(partner: Dictionary, key: String) -> int:
	var d: Dictionary = partner.get("demand",{}).get(key,{})
	return 0 if d.is_empty() else maxi(0,int(d.units)-int(d.sent))

static func drift(value: float, mean: float, low: float, high: float, step: float, rng: RandomNumberGenerator) -> float:
	var moved: float = value + rng.randf_range(-step,step) + (mean-value)*0.05
	return snappedf(clampf(moved,low,high),0.01)

# Once a day: new offers where the cycle ended, caravans that arrive, smuggler prices.
static func daily(state: Dictionary, economy, ledger) -> void:
	var m: Dictionary = ensure(state)
	var today: int = int(state.tick)/24
	if int(m.day) == today: return
	m.day = today
	var rng := RandomNumberGenerator.new()
	rng.state = int(m.rng)
	for partner in m.partners:
		if int(partner.next) <= today or (closed(partner) and not partner.offer.is_empty()): refresh_offer(partner,today,rng,state)
	var waiting: Array = []
	for caravan in m.caravans:
		if int(caravan.arrival) > today or not arrive(state,m,caravan,economy,ledger,rng):
			waiting.append(caravan)
	m.caravans = waiting
	for key in BASE:
		m.smuggler[key] = drift(float(m.smuggler[key]),(SMUGGLER_MIN+SMUGGLER_MAX)/2.0,SMUGGLER_MIN,SMUGGLER_MAX,0.05,rng)
	m.rng = str(rng.state)

# Returns true once the caravan is done (delivered, paid or lost).
static func arrive(state: Dictionary, m: Dictionary, caravan: Dictionary, economy, ledger, rng: RandomNumberGenerator) -> bool:
	var partner: Dictionary = m.partners[int(caravan.partner)]
	# A besieged partner's caravans wait for the siege to end.
	if str(partner.get("crisis",{}).get("kind","")) == "siege": return false
	if partner.has("prosperity") and not caravan.get("boosted",false):
		caravan.boosted = true
		partner.prosperity = mini(100,int(partner.prosperity)+1+int(int(caravan.value)/5000))
	# Trading on with a partner in an epidemic may bring the sickness home.
	if caravan.kind == "buy" and bool(partner.get("crisis",{}).get("open_trade",false)) and not caravan.get("checked",false):
		caravan.checked = true
		if rng.randf() < 0.4:
			var people: Array = state.residents.filter(func(p): return p.alive and p.presence == "resident")
			var count: int = mini(people.size(),rng.randi_range(3,6))
			for i in range(count):
				var p: Dictionary = people.pop_at(rng.randi_range(0,people.size()-1))
				p.health = maxi(1,int(p.health)-15)
			state.history.append({"tick":int(state.tick),"kind":"partner_sickness","data":{"partner":str(partner.name),"count":count}})
	if not caravan.get("rolled",false):
		caravan.rolled = true
		if rng.randi_range(1,100) <= risk(partner):
			var all_lost: bool = rng.randi_range(1,3) == 1
			caravan.trouble = "lost" if all_lost else "half"
			for key in caravan.items:
				caravan.items[key] = 0 if all_lost else int(caravan.items[key])/2
			caravan.value = 0 if all_lost else int(caravan.value)/2
	if caravan.kind == "sell":
		var paid: int = mini(int(caravan.value),economy.balance("external"))
		paid = int(paid/100)*100
		if paid > 0: economy.transfer("external","public",paid,"exports")
		var delivered: int = 0
		for key in caravan.items: delivered += int(caravan.items[key])/1000
		gain_trust_share(partner,delivered,int(caravan.get("demanded",0)))
		log_caravan(state,caravan)
		return true
	var done: bool = true
	for key in caravan.items:
		var qty: int = mini(int(caravan.items[key]),ledger.room(key))
		if qty > 0 and ledger.apply({key:qty},str(caravan.reason),"external"):
			caravan.items[key] = int(caravan.items[key])-qty
		if int(caravan.items[key]) > 0: done = false # waits at the gate until there is room
	if done:
		gain_trust(partner,int(caravan.value))
		log_caravan(state,caravan)
	return done

static func gain_trust(partner: Dictionary, value: int) -> void:
	partner.trust = mini(100,int(partner.trust)+1+int(value/5000))

# Filling a demand: 5 trust for the whole of it, its share for a part (kept in tenths).
static func gain_trust_share(partner: Dictionary, delivered: int, demanded: int) -> void:
	if demanded <= 0 or delivered <= 0: return
	var tenths: int = int(partner.get("trust_tenths",0))+int(round(DEMAND_TRUST*10.0*float(mini(delivered,demanded))/float(demanded)))
	partner.trust = mini(100,int(partner.trust)+int(tenths/10))
	partner.trust_tenths = tenths % 10 if int(partner.trust) < 100 else 0

static func log_caravan(state: Dictionary, caravan: Dictionary) -> void:
	if not state.has("history"): return
	state.history.append({"tick":int(state.tick),"kind":"caravan","data":{"partner":int(caravan.partner),"kind":caravan.kind,"trouble":caravan.get("trouble","")}})
	if state.history.size() > 200: state.history.pop_front()

# Ledger amount of a good already ordered and on its way.
static func in_transit(state: Dictionary, key: String) -> int:
	var total: int = 0
	for caravan in ensure(state).caravans:
		if caravan.kind == "buy": total += int(caravan.items.get(key,0))
	return total

# Orders up to `need` (ledger amount) of a good from the cheapest partners offering
# it, within `budget` cents, never above `max_price` per lot when it is given.
# Pays now; the goods come with a caravan. Returns the ledger amount ordered.
static func order(state: Dictionary, economy, key: String, need: int, budget: int, reason: String, max_price: int = -1) -> int:
	var m: Dictionary = ensure(state)
	var spec: Dictionary = GOODS[key]
	var unit: int = int(spec.unit)
	var ordered: int = 0
	var tried: Array = []
	while need-ordered > 0:
		var best: int = -1
		for i in range(m.partners.size()):
			if i in tried or closed(m.partners[i]): continue
			var offer: Dictionary = m.partners[i].offer.get(key,{})
			if offer.is_empty() or int(offer.lots) <= 0: continue
			if max_price >= 0 and int(offer.price) > max_price: continue
			if best < 0 or int(offer.price) < int(m.partners[best].offer[key].price): best = i
		if best < 0: break
		tried.append(best)
		var partner: Dictionary = m.partners[best]
		var offer: Dictionary = partner.offer[key]
		var price: int = int(offer.price)
		var lots: int = mini(ceili(float(need-ordered)/unit),mini(int(offer.lots),int(budget/price)))
		if lots <= 0: continue
		var cost: int = lots*price
		if economy.transfer("public","external",cost,reason) != cost: break
		budget -= cost
		offer.lots = int(offer.lots)-lots
		m.seq = int(m.seq)+1
		var today: int = int(state.tick)/24
		m.caravans.append({"id":int(m.seq),"partner":best,"kind":"buy","items":{key:lots*unit},"value":cost,"arrival":today+travel_days(partner),"reason":reason})
		ordered += lots*unit
	return ordered

# Automatic surplus exports: sold to the partner that wants the most of the good this
# cycle, never beyond what it asked for. Returns the ledger amount sent.
static func export(state: Dictionary, ledger, key: String, qty: int) -> int:
	var m: Dictionary = ensure(state)
	if qty < 1000 or m.partners.is_empty(): return 0
	var best: int = -1
	for i in range(m.partners.size()):
		if demand_left(m.partners[i],key) > 0 and (best < 0 or demand_left(m.partners[i],key) > demand_left(m.partners[best],key)): best = i
	if best < 0: return 0
	return send(state,ledger,best,key,int(qty/1000),"exports")*1000

# --- Trade screen ----------------------------------------------------------------------

static func auto_enabled(state: Dictionary, kind: String) -> bool:
	if kind == "industrial": return bool(state.get("industrial_supply",{}).get("enabled",true))
	return bool(state.get("economy",{}).get("trade_auto",{}).get(kind,true))

static func set_auto(state: Dictionary, kind: String, on: bool) -> void:
	if kind == "industrial":
		state.industrial_supply.enabled = on
		return
	if not state.economy.has("trade_auto"): state.economy.trade_auto = {}
	state.economy.trade_auto[kind] = on

# Orders lots of one good from one partner. Pays now; a caravan brings them.
# Returns the number of lots ordered.
static func order_from(state: Dictionary, economy, index: int, key: String, lots: int, reason: String = "player_import") -> int:
	var m: Dictionary = ensure(state)
	if index < 0 or index >= m.partners.size() or not GOODS.has(key): return 0
	var partner: Dictionary = m.partners[index]
	if closed(partner): return 0
	var offer: Dictionary = partner.offer.get(key,{})
	if offer.is_empty(): return 0
	var price: int = int(offer.price)
	lots = mini(lots,mini(int(offer.lots),int(economy.balance("public")/price)))
	if lots <= 0: return 0
	var cost: int = lots*price
	if economy.transfer("public","external",cost,reason) != cost: return 0
	offer.lots = int(offer.lots)-lots
	m.seq = int(m.seq)+1
	m.caravans.append({"id":int(m.seq),"partner":index,"kind":"buy","items":{key:lots*int(GOODS[key].unit)},"value":cost,"arrival":int(state.tick)/24+travel_days(partner),"reason":reason})
	return lots

# What one partner pays for one unit of a good it asks for (cents, before the caravan
# risk); 0 when it does not want it this cycle.
static func export_price(partner: Dictionary, key: String) -> int:
	return int(partner.get("demand",{}).get(key,{}).get("price",0))

# Sells units of a good to one partner, up to what it still asks for. The goods leave
# now; the money comes when the caravan arrives. Returns the number of units sent.
static func export_to(state: Dictionary, ledger, index: int, key: String, units: int) -> int:
	var m: Dictionary = ensure(state)
	if index < 0 or index >= m.partners.size() or not EXPORTS.has(key): return 0
	return send(state,ledger,index,key,units,"player_exports")

static func send(state: Dictionary, ledger, index: int, key: String, units: int, reason: String) -> int:
	var m: Dictionary = ensure(state)
	var partner: Dictionary = m.partners[index]
	if closed(partner): return 0
	units = mini(units,mini(demand_left(partner,key),int(ledger.amount(key)/1000)))
	if units <= 0: return 0
	var value: int = export_price(partner,key)*units
	if value <= 0 or not ledger.apply({key:-units*1000},reason,"public"): return 0
	var d: Dictionary = partner.demand[key]
	d.sent = int(d.sent)+units
	m.seq = int(m.seq)+1
	m.caravans.append({"id":int(m.seq),"partner":index,"kind":"sell","items":{key:units*1000},"value":value,"demanded":int(d.units),"arrival":int(state.tick)/24+travel_days(partner),"reason":"exports"})
	return units

# Price of one lot of any good at the smugglers: the bastion price of the lot times
# their current factor (1.5 to 2, drifting).
static func smuggler_lot_price(state: Dictionary, key: String) -> int:
	var m: Dictionary = ensure(state)
	var factor: float = float(m.smuggler.get(key,0.0))
	if factor <= 0.0:
		for k in m.smuggler: factor += float(m.smuggler[k])
		factor = factor/maxf(1.0,float(m.smuggler.size()))
	return whole(float(GOODS[key].price)*factor*LeaderEffects.smuggler_price(state))

# The Council buys from the smugglers: delivered at once, paid to the mafia, which
# buys outside at 0.75 times the bastion price. Returns the number of lots bought.
static func smuggler_buy(state: Dictionary, economy, ledger, key: String, lots: int) -> int:
	if not GOODS.has(key): return 0
	var unit: int = int(GOODS[key].unit)
	var price: int = smuggler_lot_price(state,key)
	var cost: int = whole(float(GOODS[key].price)*SMUGGLER_COST)
	lots = mini(lots,mini(int(economy.balance("public")/price),int(ledger.room(key)/unit)))
	if lots <= 0: return 0
	if economy.transfer("public","mafia",lots*price,"smuggler_purchase") != lots*price: return 0
	economy.transfer("mafia","external",lots*cost,"smuggling_goods")
	ledger.apply({key:lots*unit},"smuggler_purchase","external")
	return lots

static func smuggler_price(state: Dictionary, key: String) -> int:
	return whole(float(BASE[key])*float(ensure(state).smuggler[key]))

static func smuggler_cost(key: String) -> int:
	return whole(float(BASE[key])*SMUGGLER_COST)

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	if not state.has("external_market"): return issues
	for caravan in state.external_market.get("caravans",[]):
		if caravan.kind not in ["buy","sell"] or int(caravan.value) < 0: issues.append("Invalid caravan")
		for key in caravan.items:
			if int(caravan.items[key]) < 0: issues.append("Invalid caravan load "+str(key))
	return issues
