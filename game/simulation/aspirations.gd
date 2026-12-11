extends RefCounted
# Individual aspirations; all monetary movements use Economy.transfer.
const Beliefs = preload("res://simulation/beliefs.gd")
const Mastery = preload("res://simulation/mastery.gd")
const Production = preload("res://simulation/production.gd")
const PRICES = {"tool":1000,"clothing":800,"premium":200,"gift":200,"furniture":1600,"bar":200,"casino":300,"leisure":200,"culture":300,"relic":3000,"donation":100,"care":200}
const TRAITS = {"luxueux":"furniture","alcoolique":"bar","peureux":"care","travailleur":"tool","joueur":"casino","econome":"furniture","depensier":"leisure","gourmand":"premium","ambitieux":"furniture","croyant":"donation","collectionneur":"relic","cultive":"culture","aventurier":"tool","prudent":"tool","coquet":"clothing","casanier":"furniture","sociable":"bar","genereux":"gift","hedoniste":"leisure","studieux":"culture"}
const GOODS = {"tool":"R11","clothing":"R09","furniture":"R20","relic":"R21","premium":"R05.portion"}
const LIFE = {"tool":60,"clothing":90,"furniture":180}

static func initialize(p: Dictionary, rng: RandomNumberGenerator) -> void:
	if p.has("aspiration"): return
	var pool: Array = TRAITS.keys()
	var traits: Dictionary = {}
	for i in range(rng.randi_range(2,4)):
		var trait_key: String = pool.pop_at(rng.randi_range(0,pool.size()-1))
		traits[trait_key] = rng.randf_range(0.5,1.5)
	p.aspiration = {"traits":traits,"dream":"","completed":0,"abandoned":0,"possessions":{},"wear":LIFE.duplicate(),"basic_meals":0,"premium_streak":0,"opinion":50.0,"applied_opinion":50.0,"unavailable_attempts":0,"secondary_unmet":0,"blocked_by_cash_days":0,"last_status":""}

static func recipient(p: Dictionary, state: Dictionary, economy) -> String:
	var best: String = ""
	for other in state.residents:
		if not other.alive or other.id == p.id: continue
		if best.is_empty() or economy.balance(other.id)<economy.balance(best): best = other.id
	return best

# Finite service offers from actual recorded work, not nominal building capacity. The
# places are counted per day; a service is on offer when its staff worked today or
# yesterday, even outside their hours.
static func service_venue(item: String, state: Dictionary, require_slots: bool = true, location: String = "") -> Dictionary:
	if item == "culture": return art_venue(state,location)
	# Leisure: an evening out at the public restaurant, open from the first day.
	var bid: String = {"care":"B17","bar":"B31","casino":"B30","leisure":"B10"}.get(item,"")
	if bid.is_empty(): return {}
	var today: int = int(state.tick/24)+1
	for b in state.map.buildings:
		if b.definition_id != bid or (not location.is_empty() and b.id != location) or int(b.get("closed_until",0)) > today: continue
		if require_slots and int(state.production.get("service_slots",{}).get(b.id,0)) <= 0: continue
		if item != "leisure" and int(state.production.get("service_day",{}).get(b.id,-9)) < today-1: continue
		return b
	return {}

# Art studio: its works can be visited at any time once its artists have made some;
# the dearest (best) works are preferred.
static func art_venue(state: Dictionary, location: String = "") -> Dictionary:
	var best: Dictionary = {}
	for b in state.map.buildings:
		if b.definition_id != "B32" or (not location.is_empty() and b.id != location) or not open_today(b,state): continue
		if Production.art_price(b) <= 0: continue
		if best.is_empty() or float(b.art_quality) > float(best.art_quality): best = b
	return best

# Public faiths require their own shrine or the assembly on their office day.
static func donation_venue(p: Dictionary, state: Dictionary, economy, location: String = "") -> Dictionary:
	var best: Dictionary = {}
	var strength: float = 0.0
	var today: int = int(state.tick/24)+1
	for b in state.map.buildings:
		var bid: String = b.definition_id
		if not location.is_empty() and b.id != location: continue
		if bid not in ["B23","B24","B25","B26","B27"] or int(b.get("closed_until",0)) > today: continue
		var faith: int = (today-1)%4 if bid == "B23" else int(bid.substr(1))-24
		if Beliefs.value(p,faith) > strength and not economy.attending_clerk(b,faith).is_empty():
			strength = Beliefs.value(p,faith)
			best = b
	return best

# Goods made in the bastion are sold by the workshop that makes them (decision
# 2026-12-10): tools at the forge, clothing at the drying shed, furniture at the wood
# workshop. The trading post B36 handles trade with the outside: it sells imported
# goods that no workshop of the bastion makes. Relics only come from outside: sold at
# the trading post, at the expedition yard B20 (brought back by expeditions when the
# town has storage room), or by the smugglers of the mafia den B28, which sells its own
# stock when the public stock is empty.
const MAKERS = {"R11":"B12","R09":"B11","R20":"B13"}
const RELIC_SELLERS = ["B20","B36"]

static func open_today(b: Dictionary, state: Dictionary) -> bool:
	return int(b.get("closed_until",0)) <= int(state.tick/24)+1

# Official seller of a good from the public stock: its workshop, the expedition yard
# for relics, or the trading post for imports.
static func official_venue(item: String, state: Dictionary, ledger, require_slots: bool = true, location: String = "") -> Dictionary:
	var key: String = GOODS[item]
	if ledger.amount(key) < 1000: return {}
	var maker: String = MAKERS.get(key,"")
	var has_maker: bool = false
	for b in state.map.buildings:
		if maker.is_empty() or b.definition_id != maker: continue
		has_maker = true
		if (location.is_empty() or b.id == location) and open_today(b,state): return b
	if has_maker: return {}
	if key == "R21":
		for b in state.map.buildings:
			if b.definition_id == "B20" and (location.is_empty() or b.id == location) and open_today(b,state): return b
	for b in state.map.buildings:
		if b.definition_id == "B36" and (location.is_empty() or b.id == location) and open_today(b,state) and (not require_slots or int(state.production.get("service_slots",{}).get(b.id,0)) > 0): return b
	return {}

# The smugglers (B28) sell every good from their own stock, at 1.5 to 2 times the
# bastion price (see external_market.gd).
static func smuggler_venue(item: String, state: Dictionary, economy, require_slots: bool = true, location: String = "") -> Dictionary:
	if economy.black_retail_count(GOODS[item]) <= 0: return {}
	for b in state.map.buildings:
		if b.definition_id == "B28" and (location.is_empty() or b.id == location) and open_today(b,state) and (not require_slots or int(state.production.get("service_slots",{}).get(b.id,0)) > 0): return b
	return {}

# Where a good is bought: an official seller when one can serve it, otherwise the
# smugglers (decision 2026-12-10: everything can be bought from them, much dearer).
static func retail_venue(item: String, state: Dictionary, economy, ledger, require_slots: bool = true, location: String = "") -> Dictionary:
	var official: Dictionary = official_venue(item,state,ledger,require_slots,location)
	if not official.is_empty(): return official
	# Smugglers only when no official seller can serve it anywhere in the bastion.
	if not official_venue(item,state,ledger,require_slots).is_empty(): return {}
	return smuggler_venue(item,state,economy,require_slots,location)

static func from_smugglers(item: String, state: Dictionary, economy, ledger) -> bool:
	return GOODS.has(item) and item != "premium" and official_venue(item,state,ledger,false).is_empty() and not smuggler_venue(item,state,economy,false).is_empty()

# Physical service destination; capacity is checked again after all workers arrive.
static func travel_plan(p: Dictionary, state: Dictionary, economy, ledger, agents) -> Dictionary:
	if not p.has("aspiration") or int(p.age)<18 or p.work_id == "": return {}
	var item: String = str(p.aspiration.get("dream",""))
	for worn in LIFE:
		if int(p.aspiration.wear[worn]) <= 0 and not retail_venue(worn,state,economy,ledger,false).is_empty():
			item = worn
			break
	if item not in ["culture","care","bar","casino","donation","leisure"] and not (GOODS.has(item) and item != "premium"): return {}
	if economy.balance(p.id)-reserve_for(p,state) < offer_price(item,economy,ledger): return {}
	# Services with places only walk the resident there while a place is left today.
	var venue: Dictionary = donation_venue(p,state,economy) if item == "donation" else service_venue(item,state,item in ["care","bar","casino"])
	if GOODS.has(item) and item != "premium": venue = retail_venue(item,state,economy,ledger,false)
	if venue.is_empty(): return {}
	return {"activity":"aspiration_visit","target":venue,"meal":""}

static func available(item: String, p: Dictionary, state: Dictionary, economy, ledger, agents) -> bool:
	if item == "leisure": return not service_venue(item,state,false).is_empty()
	if item == "donation":
		return (Beliefs.value(p,4) > 0.0 and economy.active("root")) or not donation_venue(p,state,economy).is_empty()
	if item in ["bar","casino"]:
		return economy.factor("mafia") > 0.0 and not service_venue(item,state,false).is_empty() and (item != "casino" or economy.balance("mafia") >= int(PRICES[item]))
	if item in ["culture","care"]: return not service_venue(item,state,false).is_empty()
	if item == "gift": return not recipient(p,state,economy).is_empty()
	if GOODS.has(item):
		if item != "premium": return not retail_venue(item,state,economy,ledger,false).is_empty()
		# An improved meal only while the town holds a day of food for everyone.
		if item == "premium": return ledger.amount(GOODS[item]) >= 4+8*state.residents.filter(func(r): return r.alive).size()
		return ledger.amount(GOODS[item]) >= 1000 or (item != "premium" and economy.black_retail_count(GOODS[item]) > 0 and not agents.building_for("B28").is_empty())
	return false # Other services remain unavailable until their rules are ported.

# Expensive goods are wishes of the well-off; everything else is an everyday wish.
const LUXURY = ["tool","clothing","furniture","relic"]
const WEALTHY_SPARE := 800 # 8 j of savings above the vital reserve (price of clothing)

# A resident is well-off with savings of at least 8 j above the vital reserve, or as
# an upper-class resident.
static func wealthy(p: Dictionary, state: Dictionary, economy) -> bool:
	return str(p.get("class","")) == "upper" or economy.balance(p.id)-reserve_for(p,state) >= WEALTHY_SPARE

# Decision 2026-12-11: an aspiration whose establishment does not exist in the bastion
# is drawn far less often (weight x0.1); it gets its normal weight once built.
const VENUES = {"tool":["B12"],"clothing":["B11"],"furniture":["B13"],"relic":["B20","B36","B28"],"premium":["B10"],"leisure":["B10"],"bar":["B31"],"casino":["B30"],"culture":["B32"],"donation":["B23","B24","B25","B26","B27"],"care":["B17"]}
const MISSING_WEIGHT := 0.1

static func venue_built(item: String, state: Dictionary) -> bool:
	if not VENUES.has(item): return true
	for b in state.map.buildings:
		if b.definition_id in VENUES[item] and not b.has("site"): return true
	return false

# One draw among the aspirations not already found out of reach today. Modest residents
# only have everyday wishes; the well-off have both families, so they keep falling back
# on wishes within reach. The resident's traits weight the draw.
static func choose(p: Dictionary, failed: Array, state: Dictionary, economy, ledger, agents, rng: RandomNumberGenerator) -> void:
	var a: Dictionary = p.aspiration
	var everyday: Array = []
	var luxury: Array = []
	for item in PRICES:
		if item in failed: continue
		if item in LUXURY: luxury.append(item)
		else: everyday.append(item)
	var pool: Array = everyday
	if wealthy(p,state,economy): pool = everyday+luxury
	a.dream = ""
	if pool.is_empty(): return
	var weights: Array = []
	var total: float = 0.0
	for item in pool:
		var weight: float = 1.0
		for trait_key in a.traits:
			if TRAITS.get(trait_key,"") == item: weight += 4.0*float(a.traits[trait_key])
		if not venue_built(item,state): weight *= MISSING_WEIGHT
		weights.append(weight)
		total += weight
	var draw: float = rng.randf()*total
	for i in range(pool.size()):
		draw -= weights[i]
		if draw <= 0.0:
			a.dream = pool[i]
			return
	a.dream = pool.back()

# Items bought in person: the resident has to walk to the venue first.
static func needs_visit(item: String, p: Dictionary, state: Dictionary, economy) -> bool:
	if item in ["culture","care","bar","casino","leisure"]: return true
	if item == "donation": return not donation_venue(p,state,economy).is_empty()
	return GOODS.has(item) and item != "premium"

static func offer_price(item: String, economy, ledger) -> int:
	var price: int = PRICES[item]
	if item == "culture":
		var studio: Dictionary = art_venue(economy.state)
		return Production.art_price(studio) if not studio.is_empty() else price
	if from_smugglers(item,economy.state,economy,ledger): return preload("res://simulation/external_market.gd").smuggler_price(economy.state,GOODS[item])
	return price

static func buy(item: String, p: Dictionary, state: Dictionary, economy, ledger, agents, reserve: int) -> bool:
	var price: int = offer_price(item,economy,ledger)
	if economy.balance(p.id)-reserve < price or not available(item,p,state,economy,ledger,agents): return false
	var retail: Dictionary = {}
	if GOODS.has(item) and item != "premium":
		retail = retail_venue(item,state,economy,ledger,true)
		if retail.is_empty() or p.activity != "aspiration_visit" or p.inside_id != retail.id: return false
	if not retail.is_empty() and retail.definition_id == "B28":
		if not economy.buy_black_retail(p,GOODS[item],int(PRICES[item]),reserve,agents): return false
		if state.production.get("service_slots",{}).has(retail.id): state.production.service_slots[retail.id] -= 1
		p.aspiration.possessions[item] = int(p.aspiration.possessions.get(item,0))+1
		if LIFE.has(item): p.aspiration.wear[item] = LIFE[item]
		return true
	var dst: String = "public"
	var venue: Dictionary = {}
	if item == "gift": dst = recipient(p,state,economy)
	elif item == "donation":
		venue = donation_venue(p,state,economy)
		if venue.is_empty() and Beliefs.value(p,4) > 0.0 and economy.active("root"):
			dst = "root"
		else:
			venue = donation_venue(p,state,economy,p.inside_id)
			if venue.is_empty() or p.inside_id != venue.id or p.activity != "aspiration_visit": return false
			if int(state.production.service_slots.get(venue.id,0)) <= 0: return false
			var faith: int = int(state.tick/24)%4 if venue.definition_id == "B23" else int(venue.definition_id.substr(1))-24
			dst = "faith%d" % faith
	elif item in ["culture","care","bar","casino","leisure"]:
		venue = service_venue(item,state,item in ["care","bar","casino"],p.inside_id)
		if venue.is_empty() or p.inside_id != venue.id or p.activity != "aspiration_visit": return false
		if item == "culture": price = Production.art_price(venue) # the price of the works seen
		if item in ["bar","casino"]: dst = "mafia"
	else:
		var qty: int = 4 if item == "premium" else 1000
		if ledger.take(GOODS[item],qty,"aspiration_"+item,p.id) != qty: return false
	var reason: String = {"bar":"bar","casino":"casino_stakes"}.get(item,"aspiration_"+item)
	if economy.transfer(p.id,dst,price,reason,str(venue.get("id",""))) != price: return false
	if item == "donation" and dst.begins_with("faith"):
		var clerk: Dictionary = economy.attending_clerk(venue,int(dst.substr(5)))
		Beliefs.change(p,int(dst.substr(5)),0.02*Mastery.multiplier(clerk,"clerk"))
		state.production.service_slots[venue.id] -= 1
	if item in ["care","bar","casino"] and not venue.is_empty(): state.production.service_slots[venue.id] -= 1
	if item == "casino":
		var rng := RandomNumberGenerator.new()
		rng.state = int(state.economy.rng)
		if rng.randf() < 0.475: economy.transfer("mafia",p.id,price*2,"casino_payouts",venue.id)
		state.economy.rng = str(rng.state)
	if not retail.is_empty() and state.production.service_slots.has(retail.id): state.production.service_slots[retail.id] -= 1
	var a: Dictionary = p.aspiration
	a.possessions[item] = int(a.possessions.get(item,0))+1
	if LIFE.has(item): a.wear[item] = LIFE[item]
	if item == "premium": record_meal(p,true)
	return true

static func record_meal(p: Dictionary, improved: bool) -> void:
	if not p.has("aspiration") or Mastery.rank_for(p,p.occupation_id)<3: return
	var a: Dictionary = p.aspiration
	if improved:
		a.premium_streak += 1
		if a.premium_streak>=3: a.basic_meals = 0
	else:
		a.premium_streak = 0
		a.basic_meals += 1
		if int(a.basic_meals)%3 == 0: a.opinion = maxf(0.0,snappedf(float(a.opinion)-0.5,0.01))

static func reserve_for(p: Dictionary, state: Dictionary) -> int:
	var reserve: int = 200 + (200 if p["class"] == "upper" else 100)
	for child in state.residents:
		if not child.alive or int(child.age)>=18 or not p.id in child.get("parent_ids",[]): continue
		var adults: int = 0
		for adult in state.residents:
			if adult.alive and adult.id in child.get("parent_ids",[]) and adult.work_id != "" and adult.presence != "expedition": adults += 1
		var child_need: int = 200 + (200 if child["class"] == "upper" else 100)
		reserve += int(ceil(float(child_need)/maxi(1,adults)))
	return reserve

# Opinion and wear are settled at bedtime; the aspiration cycle runs in free time.
static func bedtime(p: Dictionary, state: Dictionary, economy, ledger, agents) -> void:
	if not p.alive or int(p.age)<18 or p.work_id == "": return
	ensure(p,state)
	var a: Dictionary = p.aspiration
	if int(state.tick)-int(a.get("last_bedtime_tick",-24)) < 20: return
	a.last_bedtime_tick = int(state.tick)
	var primary_ok: bool = int(p.get("demography_meals",0))>=2 and int(p.get("demography_drinks",0))>=2 and bool(p.get("daily_rent_paid",true))
	if not primary_ok:
		a.opinion = maxf(0.0,snappedf(float(a.opinion)-0.1,0.01))
		a.primary_unmet_days = int(a.get("primary_unmet_days",0))+1
	for item in LIFE: a.wear[item] = int(a.wear[item])-1

static func rng_for(state: Dictionary) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.seed)*917+31
	if state.has("aspiration_rng"): rng.state = int(state.aspiration_rng)
	return rng

static func ensure(p: Dictionary, state: Dictionary) -> void:
	# Old saves: savings ("reserve") is no longer an aspiration (decision 2026-12-11).
	if p.has("aspiration") and not PRICES.has(str(p.aspiration.get("dream",""))): p.aspiration.dream = ""
	if p.has("aspiration"): return
	var rng: RandomNumberGenerator = rng_for(state)
	initialize(p,rng)
	state.aspiration_rng = str(rng.state)

# First aspiration of every adult resident when the game starts (decision 2026-12-11).
static func start(state: Dictionary, economy, ledger, agents) -> void:
	for p in state.residents:
		if not p.alive or int(p.age)<18 or p.work_id == "": continue
		ensure(p,state)
		if str(p.aspiration.dream).is_empty(): draw(p,state,economy,ledger,agents)

# Aspiration cycle (decision 2026-12-11). A resident holds one aspiration at a time. A
# new one is drawn when the game starts, after an aspiration is fulfilled, and when the
# current one is affordable but cannot be had in the bastion (no product, no service).
# A draw retries up to three distinct aspirations; after three impossible ones the
# resident gives up until the next day (-0.5 opinion). An aspiration too dear is kept
# and saved for, whether or not it can be had today.
static func draw(p: Dictionary, state: Dictionary, economy, ledger, agents) -> void:
	var a: Dictionary = p.aspiration
	var today: int = int(state.tick/24)+1
	if int(a.get("miss_day",-1)) != today:
		a.miss_day = today
		a.misses = 0
		a.failed = []
	a.dream = ""
	var rng: RandomNumberGenerator = rng_for(state)
	while int(a.misses) < 3:
		choose(p,a.failed,state,economy,ledger,agents,rng)
		var item: String = a.dream
		if item.is_empty(): break
		var affordable: bool = economy.balance(p.id)-reserve_for(p,state) >= offer_price(item,economy,ledger)
		if not affordable or available(item,p,state,economy,ledger,agents):
			state.aspiration_rng = str(rng.state)
			return
		a.failed.append(item)
		a.misses = int(a.misses)+1
		a.abandoned = int(a.abandoned)+1
		a.dream = ""
	state.aspiration_rng = str(rng.state)
	a.misses = 3
	a.last_status = "unavailable"
	a.opinion = maxf(0.0,snappedf(float(a.opinion)-0.5,0.01))

# Free time: the resident pursues the aspiration, walking to the venue when the
# purchase is made in person, and draws the next one after each success.
static func free_hour(p: Dictionary, state: Dictionary, economy, ledger, agents) -> void:
	if not p.alive or int(p.age)<18 or p.work_id == "": return
	ensure(p,state)
	var a: Dictionary = p.aspiration
	var reserve: int = reserve_for(p,state)
	for item in LIFE:
		if int(a.wear[item])<=0:
			if buy(item,p,state,economy,ledger,agents,reserve): break
	var today: int = int(state.tick/24)+1
	for step in range(8):
		if str(a.dream).is_empty():
			if int(a.get("miss_day",-1)) == today and int(a.misses) >= 3: break
			draw(p,state,economy,ledger,agents)
			if str(a.dream).is_empty(): break
		var item: String = a.dream
		if economy.balance(p.id)-reserve < offer_price(item,economy,ledger):
			a.last_status = "cash" # kept: the resident saves for it
			break
		if not available(item,p,state,economy,ledger,agents):
			# Affordable but not to be had in the bastion: another one is drawn.
			if int(a.get("miss_day",-1)) != today:
				a.miss_day = today
				a.misses = 0
				a.failed = []
			a.failed.append(item)
			a.misses = int(a.misses)+1
			a.abandoned = int(a.abandoned)+1
			a.dream = ""
			if int(a.misses) >= 3:
				a.last_status = "unavailable"
				a.opinion = maxf(0.0,snappedf(float(a.opinion)-0.5,0.01))
				break
			continue
		if needs_visit(item,p,state,economy) and p.activity != "aspiration_visit":
			a.last_status = "travel" # travel_plan walks the resident to the venue
			break
		if not buy(item,p,state,economy,ledger,agents,reserve):
			a.last_status = "waiting" # no place left right now: tried again later
			break
		a.completed = int(a.completed)+1
		a.last_status = "completed"
		a.dream = ""
		a.misses = 0
		a.failed = []
	a.erase("plan")
