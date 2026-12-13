extends RefCounted
# First native economy slice. All balances are integer hundredths of a token.
const Beliefs = preload("res://simulation/beliefs.gd")
var state: Dictionary
var config: Dictionary
const ORGS = ["mafia","faith0","faith1","faith2","faith3","root"]
const MAFIA = ["B28","B30","B31","B43","B45"]
func _init(shared: Dictionary) -> void:
	state = shared
	config = JSON.parse_string(FileAccess.get_file_as_string("res://content/economy.json"))

func initialize() -> void:
	if state.has("economy"):
		migrate_wallets()
		for account in ["housing","market","culture"]:
			if state.economy.balances.has(account):
				transfer(account,"public",balance(account),"ownership_migration")
				state.economy.balances.erase(account)
		ensure_audit()
		sync_public()
		return
	var e: Dictionary = {"balances":{},"policies":{},"profit":{},"relations":{},"daily":{},"last_daily":{},"initial":0,"arrears":{},"rng":"0"}
	state.economy = e
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.seed)*113+17
	for k in state.money:
		e.balances[k] = int(state.money[k])*100
	for org in ORGS:
		e.balances[org] = int(state.residents.size())*(300 if org == "mafia" else (10 if org == "root" else 50))
		e.policies[org] = {"control":2,"levy":0}
		e.profit[org] = 0
		e.relations[org] = 50.0
	e.balances["external"] = int(state.residents.size())*10000
	for p in state.residents:
		p.economic_traits = {}
		for trait_key in ["alcohol","gambling","risk","brothel","culture","thrift","fervor"]:
			p.economic_traits[trait_key] = rng.randf()
		p.faith = rng.randi_range(-1,4)
		p.job_xp = {}
	for k in e.balances:
		e.initial += int(e.balances[k])
	e.rng = str(rng.state)
	e.individual_wallets = true
	e.public_target = balance("public")
	e.tax_percent = TAX_DEFAULT
	sync_public()
	ensure_audit()

# Old pooled saves: distribute the existing balance without creating money.
func migrate_wallets() -> void:
	var e: Dictionary = state.economy
	if e.get("individual_wallets",false): return
	for hh in state.households:
		var members: Array = hh.members.duplicate()
		var pool: int = balance(hh.id)
		if members.is_empty(): continue
		for i in range(members.size()):
			var share: int = int(pool/members.size()) + (1 if i < pool % members.size() else 0)
			e.balances[members[i]] = balance(members[i])+share
		e.balances.erase(hh.id)
	e.individual_wallets = true
	sync_public()

func household_balance(id: String) -> int:
	var total: int = 0
	for p in state.residents:
		if p.alive and p.household_id == id: total += balance(p.id)
	return total

# Explicit family links (migrated from initial household membership).
func fund_child(p: Dictionary, cost: int) -> void:
	if int(p.age) >= 18: return
	for donor in state.residents:
		if not donor.alive or int(donor.age)<18 or not donor.id in p.get("parent_ids",[]) or donor.presence == "expedition": continue
		var need: int = maxi(0,cost-balance(p.id))
		var reserve: int = 200 + (RENT_HIGH if donor["class"] == "upper" else RENT_LOW)
		transfer(donor.id,p.id,mini(need,maxi(0,balance(donor.id)-reserve)),"child_support")
		if balance(p.id)>=cost: break

func close_wallet(p: Dictionary, reason: String = "death_outflow") -> void:
	transfer(p.id,"external",balance(p.id),reason)

func sync_public() -> void:
	# Legacy UI/accounting mirror; authoritative accounts are in economy.balances.
	state.money.public = int(balance("public")/100)
	for p in state.residents:
		state.money[p.id] = int(balance(p.id)/100)
	state.initial_money = 0
	for key in state.money: state.initial_money += int(state.money[key])

func balance(id: String) -> int:
	return int(state.economy.balances.get(id,0))

# Audit starts at the actual balance when installed, including mid-day saves.
func ensure_audit() -> void:
	var e: Dictionary = state.economy
	if e.has("audit_open"): return
	e.audit_open = balance("public")
	e.audit_start_tick = int(state.tick)
	e.audit_transactions = []
	e.audit_history = []
	e.audit_wages_due = 0
	e.audit_public_wages_due = 0
	e.audit_buildings = {}

func audit_transfer(src: String,dst: String,paid: int,reason: String,building_id: String) -> void:
	if paid <= 0: return
	var e: Dictionary = state.economy
	e.audit_transactions.append({"tick":int(state.tick),"src":src,"dst":dst,"amount":paid,"reason":reason,"building":building_id})
	if not building_id.is_empty():
		if not e.audit_buildings.has(building_id): e.audit_buildings[building_id] = {"in":0,"out":0}
		var flows: Dictionary = e.audit_buildings[building_id]
		if src.begins_with("resident_") and not dst.begins_with("resident_"): flows["in"] += paid
		if not src.begins_with("resident_") and dst.begins_with("resident_"): flows["out"] += paid

func transfer(src: String,dst: String,cents: int,reason: String, building_id: String = "") -> int:
	var e: Dictionary = state.economy
	if src == dst or not e.balances.has(src) or not e.balances.has(dst):
		return 0
	# Every movement of money is a whole number of tokens.
	var paid: int = whole(mini(maxi(cents,0),balance(src)))
	ensure_audit()
	audit_transfer(src,dst,paid,reason,building_id)
	e.balances[src] = balance(src)-paid
	e.balances[dst] = balance(dst)+paid
	e.daily[reason] = int(e.daily.get(reason,0))+paid
	if src.begins_with("resident_") and not dst.begins_with("resident_") and not reason in ["death_outflow","emigration_outflow"]:
		e.daily["household_outflow"] = int(e.daily.get("household_outflow",0))+paid
	if dst == "public": e.daily["public_receipts"] = int(e.daily.get("public_receipts",0))+paid
	if src == "public": e.daily["public_outflow"] = int(e.daily.get("public_outflow",0))+paid
	if not e.has("account_flows"): e.account_flows = {}
	for account in [src,dst]:
		if not e.account_flows.has(account): e.account_flows[account] = {"in":0,"out":0}
		var direction: String = "in" if account == dst else "out"
		e.account_flows[account][direction] = int(e.account_flows[account][direction])+paid
	if not building_id.is_empty():
		if not e.has("building_flows"): e.building_flows = {}
		if not e.building_flows.has(building_id): e.building_flows[building_id] = {}
		var flows: Dictionary = e.building_flows[building_id]
		flows[reason] = int(flows.get(reason,0))+paid
	if reason not in ["levy", "project_investment", "project_refund", "loan_principal", "loan_issued"]:
		# Money between the council and an organisation is not levied profit: when the
		# council itself buys from the mafia, it earns no levy on that purchase.
		if dst in ORGS and src != "public": e.profit[dst] += paid
		if src in ORGS and dst != "public": e.profit[src] -= paid
	return paid

func policy(org: String,control: int,levy: int) -> bool:
	if org not in ORGS or org == "root" or control < 0 or control > 4 or levy < 0 or levy > 50:
		return false
	state.economy.policies[org] = {"control":control,"levy":levy}
	return true

func factor(org: String) -> float:
	return float(config.controls[int(state.economy.policies[org].control)])

# An organization acts in the bastion only once it is present there: the mafia with
# one of its buildings, a faith with its shrine or the shared assembly (B23), the
# root faith once any religion exists. Before that its capital stays dormant (it can
# still propose its first project). Decision 2026-12-10: no mafia or religion at start.
func active(org: String) -> bool:
	if org == "root":
		for faith in range(4):
			if active("faith%d" % faith): return true
		return false
	for b in state.map.buildings:
		var o: String = owner(str(b.definition_id))
		if o == org or (o == "assembly" and org.begins_with("faith")): return true
	return false

# Daily cost of the basics for one resident: two meals at the current ration, two
# drinks and rent. All of it is paid to the council.
func basics_cost(p: Dictionary, agents) -> int:
	return MEAL_PRICE*2+WATER_PRICE*2+rent_for(agents.building_by_id(str(p.get("home_id",""))))

# Household sharing (decision 2026-12-10): 35 j buy any wish (relic 30 j plus the
# vital reserve), so a resident holding more passes the surplus to the other members of
# the household who hold less, in equal shares, each up to that same ceiling. A resident whose tastes
# find nothing to buy (culture lover without any art venue) stays discontent but no
# longer hoards. Someone living alone keeps the money.
const HOUSEHOLD_CEILING := 3500

func share_household_surplus() -> void:
	for p in state.residents:
		if not npc(p) or int(p.age) < 18 or p.presence == "expedition": continue
		var ceiling: int = HOUSEHOLD_CEILING
		var surplus: int = whole(balance(p.id)-ceiling)
		if surplus <= 0: continue
		var others: Array = []
		for o in state.residents:
			if o.id != p.id and npc(o) and o.household_id == p.household_id and balance(o.id) < ceiling: others.append(o)
		while surplus >= TOKEN and not others.is_empty():
			var share: int = maxi(TOKEN,whole(int(surplus/others.size())))
			var next: Array = []
			for o in others:
				if surplus < TOKEN: break
				var room: int = whole(ceiling-balance(o.id))
				var given: int = transfer(p.id,o.id,mini(share,mini(room,surplus)),"household_sharing")
				surplus -= given
				if balance(o.id) < ceiling and given > 0: next.append(o)
			others = next

# Subsistence allowance: after wages, any resident left without the means of one day of
# basics (unemployed adult, unpaid worker, child whose parents cannot pay) is topped up to that amount. The money
# returns to the council the same day through meals, water and rent, so the loop
# stays closed; it only prevents a penniless resident from starving.
func subsistence_day(agents) -> void:
	if not bool(state.economy.get("subsistence",true)): return
	# Children first: parents fund them, then the council covers the rest. Adults come
	# after, so a parent emptied by a child's needs is topped up in turn.
	for children in [true,false]:
		for p in state.residents:
			if not npc(p) or p.presence == "expedition" or (int(p.age) < 18) != children: continue
			var need: int = basics_cost(p,agents)
			# Parents fund their children at pay time, so the child holds the money at
			# the fixed meal and drinking hours; the council only covers the remainder.
			if children: fund_child(p,need)
			var missing: int = need-balance(p.id)
			if missing > 0: transfer("public",p.id,missing,"subsistence")

# Whole-token prices (cents). Nothing in the bastion costs a fraction of a token
# (decision 2026-12-10): a meal costs 1 j at any ration, water 1 j a drink.
const TOKEN := 100
const MEAL_PRICE := 100
const PREMIUM_MEAL_PRICE := 200
const WATER_PRICE := 100
const RENT_LOW := 100
const RENT_HIGH := 200

static func whole(cents: int) -> int:
	return int(cents/TOKEN)*TOKEN

static func whole_round(cents: float) -> int:
	return int(round(cents/float(TOKEN)))*TOKEN

func rent_for(home: Dictionary) -> int:
	if home.is_empty(): return 0
	return RENT_HIGH if home.definition_id == "B03" else RENT_LOW

# Old saves held cent fractions: the odd cents of each account go to the outside so
# every balance is a whole number of tokens and the total stays conserved.
func migrate_whole_tokens() -> void:
	var e: Dictionary = state.economy
	if not e.has("balances") or not e.balances.has("external"): return
	for k in e.balances.keys():
		if k == "external": continue
		var rest: int = int(e.balances[k]) % TOKEN
		if rest != 0:
			e.balances[k] = int(e.balances[k])-rest
			e.balances.external = int(e.balances.external)+rest
	if e.has("loan") and not e.loan.is_empty():
		e.loan.principal = whole(int(e.loan.principal))
		e.loan.interest = whole(int(e.loan.interest))

func owner(bid: String) -> String:
	if bid in MAFIA: return "mafia"
	if bid in ["B24","B25","B26","B27"]: return "faith%d" % (int(bid.substr(1))-24)
	if bid == "B23": return "assembly"
	return "public"

# Accounts that fund an owner. "assembly" (B23) is shared by the four public faiths.
func owner_accounts(owner_id: String) -> Array:
	if owner_id == "assembly": return ["faith0","faith1","faith2","faith3"]
	return [owner_id]

func owner_funds(owner_id: String) -> int:
	var total: int = 0
	for account in owner_accounts(owner_id): total += balance(account)
	return total

# Equal shares first, then any shortfall is covered by the accounts that still can.
func charge_owner(owner_id: String, dst: String, cents: int, reason: String, building_id: String = "") -> int:
	var accounts: Array = owner_accounts(owner_id)
	var paid: int = 0
	for i in range(accounts.size()):
		var share: int = int(cents/accounts.size()) + (1 if i < cents % accounts.size() else 0)
		paid += transfer(accounts[i],dst,share,reason,building_id)
	for account in accounts:
		if paid >= cents: break
		paid += transfer(account,dst,cents-paid,reason,building_id)
	return paid

# Simulated residents still alive (the leader is the player, kept in state.player);
# dead and departed people stay in state.residents for the record.
func npc(p: Dictionary) -> bool:
	return p.alive

func living_count() -> int:
	var count: int = 0
	for p in state.residents:
		if npc(p): count += 1
	return count

func wage(p: Dictionary) -> int:
	var role: String = p.occupation_id
	var grid: Array = config.wages.get(role,[])
	if grid.is_empty(): return 0
	var xp: int = int(preload("res://simulation/mastery.gd").hours(p,role)/8.0)
	var grade: int = 0
	for i in range(grid.size()):
		if xp >= int(config.thresholds[i]): grade = i
	return int(grid[grade])*100

# Budget reserve is based on actual assigned essential workers.
# Days of essential wages the Council keeps aside. Survival purchases (food, water,
# maintenance parts) keep only one day (decision 2026-12-11: the old seven-day reserve
# exceeded the whole treasury, so nothing vital was ever ordered).
const SURVIVAL_RESERVE_DAYS := 1
const SUPPLY_RESERVE_DAYS := 3

func essential_reserve(agents, days: int = 7) -> int:
	var daily: int = 0
	for person in state.residents:
		if person.alive and agents.building_by_id(person.work_id).get("definition_id", "") in ["B06","B07","B09","B10","B11","B14","B15","B17","B29","B39"]:
			daily += wage(person)
	return daily * days

const ExternalMarket = preload("res://simulation/external_market.gd")

# Weekly orders through the trading post: up to eight units of each crafted good,
# from the cheapest partner offering it, only while its price does not exceed the
# bastion price (making the good at home stays the better deal).
func import_retail(agents, ledger) -> void:
	if not ExternalMarket.auto_enabled(state,"retail"): return
	var post: Dictionary = agents.building_for("B36")
	if post.is_empty() or int(state.tick/24)%7 != 0: return
	if int(post.get("closed_until",0)) > int(state.tick/24): return
	for key in ExternalMarket.BASE:
		var need: int = mini(maxi(0,8000-ledger.amount(key)-ExternalMarket.in_transit(state,key)),ledger.room(key))
		if need >= 1000: ExternalMarket.order(state,self,key,need,maxi(0,balance("public")-3000),"retail_imports",int(ExternalMarket.BASE[key]))

# Separate mafia-owned durable inventory, sharing physical storage limits.
func black_retail_count(key: String) -> int:
	return int(state.economy.get("black_retail",{}).get(key,0))

# The smugglers buy their stock outside at 0.75 times the bastion price, weekly.
func import_black_retail(agents, ledger) -> void:
	var den: Dictionary = agents.building_for("B28")
	if den.is_empty() or int(state.tick/24)%7 != 0: return
	if not state.economy.has("black_retail"): state.economy.black_retail = {}
	for key in ExternalMarket.BASE:
		var cost: int = ExternalMarket.smuggler_cost(key)
		var qty: int = mini(maxi(0,3-black_retail_count(key)),int(ledger.room(key)/1000))
		qty = mini(qty,int(maxi(0,balance("mafia")-3000)/cost))
		if qty > 0 and transfer("mafia","external",qty*cost,"smuggling_goods",den.id) == qty*cost:
			state.economy.black_retail[key] = black_retail_count(key)+qty

# A sale at the smugglers' current price (1.5 to 2 times the bastion price). The whole
# price goes to the mafia; its margin over the 0.75 cost is shared with the council
# through the weekly levy on the mafia's net profit.
func buy_black_retail(p: Dictionary, key: String, _price: int, reserve: int, agents) -> bool:
	var price: int = ExternalMarket.smuggler_price(state,key)
	if black_retail_count(key) <= 0 or balance(p.id)-reserve < price: return false
	var den: Dictionary = agents.building_for("B28")
	if den.is_empty(): return false
	if transfer(p.id,"mafia",price,"black_retail_sales",den.id) != price: return false
	state.economy.black_retail[key] = black_retail_count(key)-1
	return true

# Weekly caravan demand, matching the integrated Lab raw-food export rule.
func export_food_surplus(agents, ledger) -> void:
	if not ExternalMarket.auto_enabled(state,"exports"): return
	var post: Dictionary = agents.building_for("B36")
	var today: int = int(state.tick/24)
	if post.is_empty() or today % 7 != 0 or int(post.get("closed_until",0)) > today: return
	var population: int = 0
	for person in state.residents:
		if npc(person): population += 1
	var qty: int = mini(40, maxi(0, int(ledger.amount("R05.raw")/1000)-population*2))
	if qty > 0: ExternalMarket.export(state,ledger,"R05.raw",qty*1000)

# Weekly material exports through partner caravans: keep 80% of each storage quota.
func export_material_surplus(agents, ledger) -> void:
	if not ExternalMarket.auto_enabled(state,"exports"): return
	var post: Dictionary = agents.building_for("B36")
	var today: int = int(state.tick/24)
	if post.is_empty() or today % 7 != 0 or int(post.get("closed_until",0)) > today: return
	var remaining: int = 40
	var policy: Dictionary = ledger.storage_policy()
	for key in ["R01","R02","R03","R04"]:
		var reserve: float = float(ledger.storage_capacity()) * float(policy.get(key,0)) / 100.0 * 0.8
		var qty: int = mini(remaining, maxi(0, int((ledger.amount(key)-reserve)/1000.0)))
		if qty > 0: remaining -= int(ExternalMarket.export(state,ledger,key,qty*1000)/1000)

# Emergency food and water: ordered from the partners to keep three days of needs,
# counting what is already on its way.
func import_essentials(agents, ledger) -> void:
	if agents.building_for("B36").is_empty() or not ExternalMarket.auto_enabled(state,"essentials"): return
	var budget: int = maxi(0,balance("public")-essential_reserve(agents,SURVIVAL_RESERVE_DAYS))
	# Emergency only (decision 2026-12-11): every import is money gone for good, so the
	# Council only tops the stock up to one day of consumption. Feeding a growing town
	# is the player's job (farms, expeditions), not an automatic import.
	for key in ["R05.portion", "R06.potable"]:
		var target: int = living_count() * (8 if key == "R05.portion" else 3)
		var need: int = target-ledger.amount(key)-ExternalMarket.in_transit(state,key)
		if need <= 0 or budget <= 0: continue
		var before: int = balance("public")
		ExternalMarket.order(state,self,key,need,budget,"official_import")
		budget -= before-balance("public")

# Direct consumption: goods imported from outside and immediately consumed.
func clandestine_supply(person: Dictionary, key: String, requested: int, agents, ledger) -> int:
	if not active("mafia"): return 0 # No mafia in the bastion yet: no black market.
	# One purchase covers the shortfall: sold 2 j, bought 1 j outside (whole tokens).
	var price: int = TOKEN
	var rng := RandomNumberGenerator.new()
	rng.state = int(state.economy.rng)
	var chance: float = minf(1.0, factor("mafia") * (0.65 if agents.building_for("B28").is_empty() else 1.0))
	var accepted: bool = rng.randf() < chance
	state.economy.rng = str(rng.state)
	if not accepted: return 0
	var qty: int = requested
	if qty <= 0 or balance(person.id) < price*2 or balance("mafia") < price: return 0
	if not ledger.apply({key:qty},"clandestine_import","mafia"): return 0
	transfer("mafia","external",price,"clandestine_cost")
	transfer(person.id,"mafia",price*2,"clandestine_sales")
	return ledger.take(key,qty,"clandestine_consumption",person.id)

func religious_shortfall(p: Dictionary, faith: int, due: int, paid: int, agents) -> void:
	if due <= 0 or paid >= due: return
	Beliefs.change(p,faith,-0.2*(1.0-float(paid)/due))
	if Beliefs.employer(p) == faith and Beliefs.value(p,faith) < 0.199999:
		agents.dismiss(p.id)

# Income tax (decision 2026-12-11): the player chooses the rate, in whole percent from
# 0 to 80. A high tax makes the taxed residents a little less content, a low one a
# little more; TAX_NEUTRAL is the rate with no effect on opinion.
const TAX_MAX := 80
const TAX_DEFAULT := 20
const TAX_NEUTRAL := 20
func tax_percent() -> int:
	var e: Dictionary = state.economy
	if not e.has("tax_percent"):
		# Older saves kept an automatic rate as a fraction.
		e.tax_percent = clampi(int(round(float(e.get("tax_rate",float(TAX_DEFAULT)/100.0))*100.0)),0,TAX_MAX) if e.has("tax_rate") else TAX_DEFAULT
		e.erase("tax_rate")
	return int(e.tax_percent)

func tax_rate() -> float:
	return float(tax_percent())/100.0

func set_tax(percent: int) -> bool:
	if percent < 0 or percent > TAX_MAX: return false
	tax_percent()
	state.economy.tax_percent = percent
	return true

# Daily opinion change from the tax for a taxed resident, in hundredths of a point:
# +0.6 a day at 0 %, nothing at 20 %, -0.6 at 40 %, -1.8 at 80 %.
func tax_mood() -> int:
	return (TAX_NEUTRAL-tax_percent())*3

func pay_day(agents, ledger = null) -> void:
	var e: Dictionary = state.economy
	var workers: Array = []
	for p in state.residents:
		# A resident with a job keeps the wage while away on an expedition; the
		# expedition pay comes on top at the return (decision 2026-12-10).
		if p.alive and p.work_id != "" and (int(p.work_hours_today)>0 or p.presence == "expedition"): workers.append(p)
	# Essential production gets first claim on available public funds.
	for essential in [true,false]:
		for p in workers:
			var bid: String = agents.building_by_id(p.work_id).get("definition_id","")
			if (bid in ["B06","B07","B09","B10","B11","B14","B15","B17","B29","B39"]) != essential: continue
			var employer: String = owner(bid)
			var due: int = wage(p)
			if due == 0: continue
			ensure_audit()
			e.audit_wages_due += due
			if employer == "public": e.audit_public_wages_due += due
			var paid: int = 0
			var shortfalls: Array = []
			if employer == "assembly":
				for faith in range(4):
					var share: int = int(due/4) + (1 if faith < due%4 else 0)
					var part: int = transfer("faith%d" % faith,p.id,share,"wages",p.work_id)
					paid += part
					if part < share: shortfalls.append([faith,share,part])
			elif employer != "public" or essential or balance("public") >= due + essential_reserve(agents)/7*3:
				paid = transfer(employer,p.id,due,"wages",p.work_id)
			if employer.begins_with("faith") and paid < due: shortfalls.append([int(employer.substr(5)),due,paid])
			transfer(p.id,"public",whole_round(paid*tax_rate()),"income_tax")
			if paid == due and p.presence != "expedition": p.job_xp[p.occupation_id] = int(p.job_xp.get(p.occupation_id,0))+1
			else: e.arrears[p.id] = int(e.arrears.get(p.id,0))+due-paid
			for shortfall in shortfalls: religious_shortfall(p,int(shortfall[0]),int(shortfall[1]),int(shortfall[2]),agents)
	share_household_surplus()
	subsistence_day(agents)
	for p in state.residents:
		if not npc(p): continue
		var home: Dictionary = agents.building_by_id(p.home_id)
		p.daily_rent_paid = false
		if home.is_empty(): continue
		var due: int = rent_for(home)
		fund_child(p,due)
		var paid: int = transfer(p.id,"public",due,"rent",p.home_id)
		p.daily_rent_paid = paid == due
		e.arrears[p.id] = int(e.arrears.get(p.id,0))+due-paid
	var rng := RandomNumberGenerator.new()
	rng.state = int(e.rng)
	for p in state.residents:
		if not npc(p) or int(p.age)<18: continue
		var faith: int = 4
		if Beliefs.value(p,faith) > 0.0 and rng.randf()<float(p.economic_traits.fervor) and active("root"):
			transfer(p.id,"root",100,"root_donations")

	e.rng = str(rng.state)
	# Recycle a limited share of positive operating surplus to actual members.
	for org in ORGS:
		if org == "root": continue
		var recipients: Array = []
		for person in state.residents:
			if not npc(person) or int(person.age)<18: continue
			if org == "mafia":
				if person.get("mafia_support",false) or owner(agents.building_by_id(person.work_id).get("definition_id","")) == org: recipients.append(person)
			elif Beliefs.value(person,int(org.substr(5))) >= 0.2:
				recipients.append(person)
		var budget: int = mini(int(maxi(0,int(e.profit[org]))/20),maxi(0,balance(org)-living_count()*100))
		if not recipients.is_empty() and budget > 0:
			for person in recipients:
				transfer(org,person.id,int(budget/recipients.size()),"organization_support")
	if ledger != null:
		import_essentials(agents,ledger)
		import_retail(agents,ledger)
		import_black_retail(agents,ledger)
		export_food_surplus(agents,ledger)
		export_material_surplus(agents,ledger)
	for org in ORGS:
		if org == "root": continue
		var pol: Dictionary = e.policies[org]
		var target: float = 50.0+(int(pol.control)-2)*18.0-int(pol.levy)*0.25
		e.relations[org] = move_toward(float(e.relations[org]),clampf(target,0,100),0.5)
		if int(state.tick/24)%7 == 0:
			transfer(org,"public",int(maxi(0,int(e.profit[org]))*int(pol.levy)/100),"levy")
			e.profit[org] = 0
	sync_public()

func close_daily_accounts() -> void:
	ensure_audit()
	var e: Dictionary = state.economy
	var report: Dictionary = {"day":int(state.tick/24),"start_tick":e.audit_start_tick,"opening":e.audit_open,"closing":balance("public"),"receipts":0,"outflow":0,"household_outflow":0,"wages_due":e.audit_wages_due,"public_wages_due":e.audit_public_wages_due,"wages_paid":0,"public_wages_paid":0,"expedition_reserve":0,"expedition_refund":0,"expedition_wages":0,"external_in":0,"external_out":0,"public_by_reason":{},"buildings":e.audit_buildings.duplicate(true)}
	for tx in e.audit_transactions:
		var amount: int = int(tx.amount)
		if tx.dst == "public": report.receipts += amount
		if tx.src == "public": report.outflow += amount
		if tx.dst == "public" or tx.src == "public":
			var signed_amount: int = amount if tx.dst == "public" else -amount
			report.public_by_reason[tx.reason] = int(report.public_by_reason.get(tx.reason,0))+signed_amount
		if tx.src.begins_with("resident_") and not tx.dst.begins_with("resident_") and tx.reason not in ["death_outflow","emigration_outflow"]: report.household_outflow += amount
		if tx.reason == "wages":
			report.wages_paid += amount
			if tx.src == "public": report.public_wages_paid += amount
		if tx.reason in ["expedition_reserve","expedition_refund","expedition_wages"]: report[tx.reason] += amount
		if tx.src == "external": report.external_in += amount
		if tx.dst == "external": report.external_out += amount
	report["residual"] = int(report.closing)-int(report.opening)-int(report.receipts)+int(report.outflow)
	report["money_errors"] = errors()
	e.audit_history.append(report)
	if e.audit_history.size()>365: e.audit_history.pop_front()
	e.audit_last_transactions = e.audit_transactions
	e.audit_transactions = []
	e.audit_open = balance("public")
	e.audit_start_tick = int(state.tick)
	e.audit_wages_due = 0
	e.audit_public_wages_due = 0
	e.audit_buildings = {}
	state.economy.last_daily = state.economy.daily.duplicate(true)
	state.economy.daily = {}

func errors() -> Array[String]:
	var issues: Array[String] = []
	var total: int = 0
	for k in state.economy.balances:
		var amount: int = balance(k)
		if amount < 0: issues.append("Negative economy balance: "+str(k))
		total += amount
	if total != int(state.economy.initial): issues.append("Economy money conservation")
	return issues

# Persistent organization state; also migrates v0.0.23 saves.
func ensure_organizations() -> void:
	var e: Dictionary = state.economy
	if not e.has("loan"): e.loan = {}
	if not e.has("root_cooldown"): e.root_cooldown = 0
	if not e.has("building_activity"): e.building_activity = {}
	for person in state.residents:
		if not person.has("mafia_support"): person.mafia_support = false
	if e.has("influence"): return
	e.influence = {}
	e.ceiling = {}
	e.project = {}
	e.project_retry = 0
	for org in ORGS:
		e.influence[org] = 0.0
		e.ceiling[org] = 5.0

func project_eligible(bid: String, agents) -> bool:
	if bid != "B45" or not agents.building_for(bid).is_empty(): return true
	var count: int = 0
	for key in ["B28","B30","B31","B43"]:
		if not agents.building_for(key).is_empty(): count += 1
	return count >= 3

func organization_day(sim) -> void:
	ensure_organizations()
	ExternalMarket.daily(state,self,sim.ledger)
	var e: Dictionary = state.economy
	var today: int = int(state.tick/24)
	update_membership(today)
	finance_day(sim,today)
	for org in ORGS:
		var cap: float = 5.0
		var followers: int = 0
		for person in state.residents:
			if not npc(person): continue
			if org == "mafia":
				if person.get("mafia_support",false) or owner(sim.agents.building_by_id(person.work_id).get("definition_id","")) == org: followers += 1
			elif org == "root":
				if Beliefs.value(person,4) >= 0.2: followers += 1
			elif Beliefs.value(person,int(org.substr(5))) >= 0.2: followers += 1
		for building in state.map.buildings:
			if owner(str(building.definition_id)) != org: continue
			var level: int = clampi(int(building.level),1,3)
			cap += float([3,7,12][level-1]) if org == "mafia" else float([15,30,50][level-1])
		if org == "root": cap = 100.0
		e.ceiling[org] = minf(80.0,cap) if org == "mafia" else minf(100.0,cap)
		var target: float = minf(float(e.ceiling[org]),2.0+followers*100.0/maxi(1,living_count()))
		if org == "mafia":
			var sales: int = 0
			for reason in ["clandestine_sales","bar","brothel","casino_stakes"]:
				sales += int(e.last_daily.get(reason,0))
			target = minf(float(e.ceiling[org]),target+sales/1000.0)
		if org != "root": target *= minf(1.0,factor(org))
		e.influence[org] = move_toward(float(e.influence[org]),target,0.35)
	var request: Dictionary = e.project
	if not request.is_empty():
		if not request.get("approved",false) and int(request.get("deadline",-1)) >= 0 and today >= int(request.deadline):
			e.relations[request.org] = maxf(0.0,float(e.relations[request.org])-8.0)
			sim.log_fact("organization_ultimatum_expired",{"organization":request.org,"building":request.bid})
			e.project = {}
			e.project_retry = today+7
			return
		if request.get("approved",false) and today >= int(request.finish):
			var existing: Dictionary = sim.agents.building_for(request.bid)
			var success: bool = false
			# No plot is reserved: the faction builds on any free plot when the work
			# is done, and waits for one if the bastion has none left.
			var plot: String = free_plot(sim,str(request.bid))
			if int(request.level) == 1 and existing.is_empty() and plot == "":
				if not request.get("waiting",false): sim.log_fact("organization_project_waiting",{"building":request.bid})
				request.waiting = true
				return
			if int(request.level) == 1 and existing.is_empty():
				var created: String = sim.construct(request.bid,plot,1)
				success = not created.is_empty()
				if success: sim.agents.building_by_id(created).owner = request.org
			elif not existing.is_empty() and int(existing.level)+1 == int(request.level):
				existing.level = int(request.level)
				sim.agents.reconcile()
				success = true
			if not success: transfer("public",request.org,int(request.cost),"project_refund")
			sim.log_fact("organization_project",{"building":request.bid,"completed":success})
			e.project = {}
		return
	if today % 7 != 0 or today < int(e.project_retry): return
	if restructure(sim, today): return
	for bid in ["B28","B31","B30","B43","B45","B24","B25","B26","B27"]:
		if not sim.catalog.data.buildings.has(bid) or not project_eligible(bid,sim.agents): continue
		var org: String = owner(bid)
		var existing: Dictionary = sim.agents.building_for(bid)
		var level: int = int(existing.get("level",0))+1
		if level > 3: continue
		# The mafia's new establishments come through events (the notable's proposals);
		# the faiths ask for their own temples only once the assembly house stands.
		if org == "mafia" and level == 1: continue
		if org != "mafia" and level == 1 and sim.agents.building_for("B23").is_empty(): continue
		if org != "mafia":
			var believers: int = 0
			for person in state.residents:
				if person.alive and Beliefs.value(person,int(org.substr(5))) >= 0.2: believers += 1
			if believers < living_count()*0.15: continue
		var cost: int = 6000*level
		if balance(org) < cost + living_count()*100: continue
		if level == 1 and free_plot(sim,bid) == "": continue
		e.project = {"org":org,"bid":bid,"level":level,"cost":cost,"approved":false,"requested":today,"deadline":today+20 if float(e.influence[org]) >= 45.0 else -1}
		sim.log_fact("organization_request",{"building":bid,"organization":org})
		break

# The first free plot where a building can stand, or "" if there is none.
func free_plot(sim, bid: String) -> String:
	for parcel in state.map.parcels:
		if sim.can_construct_at(bid,str(parcel.id)): return str(parcel.id)
	return ""

func resolve_project(sim, approved: bool) -> bool:
	var e: Dictionary = state.economy
	var request: Dictionary = e.project
	if request.is_empty() or request.get("approved",false): return false
	if not approved:
		e.relations[request.org] = maxf(0.0,float(e.relations[request.org])-2.0)
		e.project = {}
		e.project_retry = int(state.tick/24)+7
		return true
	if balance(request.org) < int(request.cost): return false
	if int(request.level) == 1 and free_plot(sim,str(request.bid)) == "": return false
	transfer(request.org,"public",int(request.cost),"project_investment")
	request.approved = true
	request.finish = int(state.tick/24)+14
	return true

# Weekly individual affiliation changes, using the persisted economy RNG.
func update_membership(today: int) -> void:
	if today % 7 != 0: return
	var e: Dictionary = state.economy
	var rng := RandomNumberGenerator.new()
	rng.state = int(e.rng)
	for person in state.residents:
		if not npc(person) or int(person.age)<18: continue
		var affinity: float = (float(person.economic_traits.risk)+float(person.economic_traits.gambling))/2.0
		var attraction: float = clampf((0.01+float(e.influence.mafia)/200.0)*affinity*factor("mafia"),0.0,0.5)
		if not person.mafia_support and rng.randf()<attraction:
			person.mafia_support = true
		elif person.mafia_support and rng.randf()<0.03*(2.0-minf(1.0,factor("mafia"))):
			person.mafia_support = false
		# Existing believers can change affiliation; the hidden faith is not publicly recruited.

		if rng.randf() >= 0.06*(1.0-float(person.economic_traits.fervor)): continue
		var candidate: int = rng.randi_range(0,3)
		var org: String = "faith%d" % candidate
		if rng.randf()<clampf((0.1+float(e.influence[org])/100.0)*factor(org),0.0,1.0):
			Beliefs.change(person,candidate,0.02)
	e.rng = str(rng.state)

# Conservative restructuring proxy: prolonged low liquidity and no recent sales.
# No independent building treasury is created.
func restructure(sim, today: int) -> bool:
	var e: Dictionary = state.economy
	for building in state.map.buildings.duplicate():
		var bid: String = str(building.definition_id)
		var org: String = owner(bid)
		if org not in ORGS or org == "root": continue
		var key: String = str(building.id)
		var low: bool = balance(org)<living_count()*50
		var reason: String = {"B28":"clandestine_sales","B30":"casino_stakes","B31":"bar","B43":"brothel"}.get(bid,"faith_donations")
		if bid == "B45": continue
		var inactive: bool = int(e.last_daily.get(reason,0))==0
		e.building_activity[key] = int(e.building_activity.get(key,0))+1 if low and inactive else 0
		if int(e.building_activity[key])<4: continue
		if int(building.level)>1:
			building.level = int(building.level)-1
			sim.agents.reconcile()
			sim.log_fact("organization_downgrade",{"organization":org,"building":bid})
		elif sim.demolish(key):
			sim.log_fact("organization_demolition",{"organization":org,"building":bid})
		e.building_activity.erase(key)
		e.project_retry = today+14
		return true
	return false


func finance_day(sim, today: int) -> void:
	var e: Dictionary = state.economy
	var debt: Dictionary = e.loan
	if not debt.is_empty() and today >= int(debt.due):
		var available: int = maxi(0,balance("public")-essential_reserve(sim.agents))
		var principal: int = transfer("public","mafia",mini(available,int(debt.principal)),"loan_principal")
		debt.principal = int(debt.principal)-principal
		var interest: int = transfer("public","mafia",mini(available-principal,int(debt.interest)),"loan_interest")
		debt.interest = int(debt.interest)-interest
		if principal+interest > 0: sim.log_fact("loan_repayment",{"amount":principal+interest})
		if int(debt.principal)+int(debt.interest)==0: e.loan = {}
	if today % 7 == 0:
		var rng := RandomNumberGenerator.new()
		rng.state = int(e.rng)
		# Abstract political patronage, with actual household transfers.
		if float(e.influence.mafia)>=15.0 and balance("mafia")>living_count()*200:
			var candidates: Array = []
			for person in state.residents:
				if person.alive and int(person.age)>=18 and person.occupation_id=="guard": candidates.append(person)
			if not candidates.is_empty() and rng.randf()<0.25:
				var recipient: Dictionary = candidates[rng.randi_range(0,candidates.size()-1)]
				if transfer("mafia",recipient.id,300,"political_patronage")==300:
					recipient.mafia_support = true
		# Hidden faction incident: abstract temporary disruption of a workplace.
		if today>=int(e.root_cooldown) and active("root") and balance("root")>=3000 and float(e.influence.root)>=5.0 and rng.randf()<0.14:
			var targets: Array = []
			for building in state.map.buildings:
				if building.definition_id in ["B06","B09","B10"] and int(building.get("closed_until",0))<=today: targets.append(building)
			if not targets.is_empty():
				var affected: Dictionary = targets[rng.randi_range(0,targets.size()-1)]
				transfer("root","external",3000,"root_incident_cost")
				affected.closed_until = today+5
				e.root_cooldown = today+30
				sim.log_fact("workplace_disruption",{"building":affected.id,"until":today+5})
		e.rng = str(rng.state)

func loan_offer(sim) -> int:
	ensure_organizations()
	if not state.economy.loan.is_empty() or sim.agents.building_for("B45").is_empty(): return 0
	if int(state.economy.policies.mafia.control)==0: return 0
	return mini(living_count()*500,maxi(0,balance("mafia")-living_count()*100))

func accept_loan(sim) -> bool:
	var amount: int = loan_offer(sim)
	if amount<=0: return false
	var paid: int = transfer("mafia","public",amount,"loan_issued")
	state.economy.loan = {"principal":paid,"interest":whole_round(paid*0.35),"due":int(state.tick/24)+20}
	sim.log_fact("loan_issued",{"amount":paid,"due":state.economy.loan.due})
	sync_public()
	return true

# Paid leisure is resolved only after a successful physical visit.
# Only an attending clerk can provide public worship.
func attending_clerk(venue: Dictionary, faith: int) -> Dictionary:
	var best: Dictionary = {}
	var mastery = preload("res://simulation/mastery.gd")
	for worker in state.residents:
		if worker.alive and worker.presence != "expedition" and worker.occupation_id == "clerk" and worker.work_id == venue.id and worker.inside_id == venue.id and worker.activity == "work" and Beliefs.employer(worker) == faith:
			if best.is_empty() or mastery.hours(worker,"clerk") > mastery.hours(best,"clerk"): best = worker
	return best

func visit_plan(p: Dictionary, agents, today: int, religious_only: bool = false) -> Dictionary:
	if int(p.age) < 18 or int(p.get("paid_visit_day",-1)) == today: return {}
	var rng := RandomNumberGenerator.new()
	rng.state = int(state.economy.rng)
	var candidates: Array = []
	var religious: Array = []
	var weights: Array = []
	for faith in range(4):
		var belief: float = Beliefs.value(p,faith)
		if belief <= 0.0: continue
		var shrine: Dictionary = agents.building_for("B%d" % (24+faith))
		if shrine.is_empty() and (today-1)%4 == faith: shrine = agents.building_for("B23")
		if not shrine.is_empty() and not attending_clerk(shrine,faith).is_empty():
			religious.append(shrine)
			weights.append(belief)
	if not religious.is_empty() and rng.randf() < float(p.economic_traits.fervor):
		candidates.append(religious[rng.rand_weighted(PackedFloat32Array(weights))])
	for pair in [["B30","gambling",0.25],["B31","alcohol",0.4],["B43","brothel",0.12]]:
		var venue: Dictionary = agents.building_for(pair[0])
		if not religious_only and not venue.is_empty() and int(state.production.get("service_slots",{}).get(venue.id,0)) > 0 and balance(p.id) >= (800 if pair[0] == "B43" else 200 if pair[0] == "B31" else 100) and rng.randf() < float(p.economic_traits[pair[1]])*factor("mafia")*float(pair[2]): candidates.append(venue)
	var selected: Dictionary = {}
	if not candidates.is_empty(): selected = candidates[rng.randi_range(0,candidates.size()-1)]
	state.economy.rng = str(rng.state)
	if selected.is_empty() or int(selected.get("closed_until",0)) > today: return {}
	return {"activity":"paid_visit","target":selected,"meal":""}

func settle_visit(p: Dictionary, venue: Dictionary, today: int) -> void:
	if not p.alive or int(p.age) < 18 or int(p.get("paid_visit_day",-1)) == today or venue.is_empty(): return
	if p.inside_id != venue.id or p.activity != "paid_visit" or int(venue.get("closed_until",0)) > today: return
	var bid: String = venue.definition_id
	if bid in ["B30","B31","B43"]:
		if int(state.production.get("service_slots",{}).get(venue.id,0)) <= 0: return
		var minimum: int = 800 if bid == "B43" else 200 if bid == "B31" else 100
		if balance(p.id) < minimum: return
		if bid == "B30" and balance("mafia") < mini(balance(p.id),maxi(100,whole(int(balance(p.id)*float(p.economic_traits.risk)*0.25)))): return
		state.production.service_slots[venue.id] -= 1
	if bid in ["B23","B24","B25","B26","B27"]:
		var faith: int = (today-1)%4 if bid == "B23" else int(bid.substr(1))-24
		var clerk: Dictionary = attending_clerk(venue,faith)
		if clerk.is_empty() or Beliefs.value(p,faith) <= 0.0 or int(state.production.service_slots.get(venue.id,0)) <= 0: return
		state.production.service_slots[venue.id] -= 1
		Beliefs.change(p,faith,0.02*preload("res://simulation/mastery.gd").multiplier(clerk,"clerk"))
	p.paid_visit_day = today
	var rng := RandomNumberGenerator.new()
	rng.state = int(state.economy.rng)
	match bid:
		"B30":
			for i in range(rng.randi_range(1,4)):
				var stake: int = mini(balance(p.id),maxi(100,whole(int(balance(p.id)*float(p.economic_traits.risk)*0.25))))
				if stake == 0 or balance("mafia") < stake: break
				transfer(p.id,"mafia",stake,"casino_stakes",venue.id)
				if rng.randf() < 0.475: transfer("mafia",p.id,stake*2,"casino_payouts",venue.id)
		"B31":
			if balance(p.id) >= 200: transfer(p.id,"mafia",200,"bar",venue.id)
		"B43":
			if balance(p.id) >= 800: transfer(p.id,"mafia",800,"brothel",venue.id)
		"B23","B24","B25","B26","B27":
			var faith: int = (today-1)%4 if bid == "B23" else int(bid.substr(1))-24
			if Beliefs.value(p,faith) > 0.0:
				if balance(p.id) >= 100 and rng.randf() < Beliefs.value(p,faith): transfer(p.id,"faith%d" % faith,100,"faith_donations",venue.id)
	state.economy.rng = str(rng.state)
