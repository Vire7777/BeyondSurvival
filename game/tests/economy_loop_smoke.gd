extends "res://tests/test_base.gd"
## Closed money loop rules (decisions of 2026-12-10).
const Simulation = preload("res://simulation/simulation.gd")
const Aspirations = preload("res://simulation/aspirations.gd")
const ExternalMarket = preload("res://simulation/external_market.gd")
const Construction = preload("res://simulation/construction.gd")

func run_test() -> void:
	var sim = Simulation.new()
	check(sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"}),"sandbox start")
	var e: Dictionary = sim.state.economy
	# No mafia or religion at start: dormant, no black market, no donations. The
	# Patient Root, hidden, is there from the first day (decision 2026-12-14).
	for org in ["mafia","faith0","faith1","faith2","faith3"]:
		check(not sim.economy.active(org),"no "+org+" at start")
	check(sim.economy.active("root"),"the Patient Root is there from the start")
	var poor: Dictionary = {}
	for p in sim.state.residents:
		if int(p.age) >= 18:
			poor = p
			break
	sim.state.economy.balances[poor.id] = 10000
	check(sim.economy.clandestine_supply(poor,"R05.portion",4,sim.agents,sim.ledger) == 0,"no black market without a mafia building")
	# Vital buildings are sized for 50 residents (insect works at level 2).
	var b09: Dictionary = sim.agents.building_for("B09")
	check(int(b09.get("level",0)) == 2,"insect works level 2 at 50 residents")
	# Subsistence: a penniless resident is topped up to one day of basics by the council.
	var before_public: int = sim.economy.balance("public")
	var moved: int = sim.economy.balance(poor.id)
	sim.state.economy.balances["public"] += moved
	sim.state.economy.balances[poor.id] = 0
	sim.economy.subsistence_day(sim.agents)
	check(sim.economy.balance(poor.id) == sim.economy.basics_cost(poor,sim.agents),"subsistence tops up to one day of basics")
	sim.state.economy.balances[poor.id] = 0
	sim.state.economy.balances["public"] = before_public
	# Income tax is the player's choice (0 to 80 %), with an effect on opinion.
	check(sim.economy.tax_percent() == 20,"default income tax 20 %")
	check(sim.command_tax(35) and sim.economy.tax_percent() == 35,"player sets the tax to 35 %")
	check(not sim.command_tax(51) and sim.economy.tax_percent() == 35,"tax above 50 % refused")
	check(sim.economy.tax_mood() < 0,"a high tax lowers opinion")
	sim.command_tax(5)
	check(sim.economy.tax_mood() > 0,"a low tax raises opinion")
	sim.command_tax(20)
	# Immigration has no bed or stock condition: newcomers arrive even when the bastion is full.
	var full_sim = Simulation.new()
	full_sim.new_game(711,{"mode":"sandbox","population":50,"difficulty":"normal"})
	full_sim.state.stocks["R06.potable"] = 0
	var arrived: int = 0
	for d in range(1,8): arrived += full_sim.agents.immigrate(full_sim.economy,d)
	check(arrived > 0 and full_sim.agents.free_beds() < 0,"immigrants arrive without free beds or water stock, and are homeless")
	# Whole tokens only: meal 1 j at any ration, water 1 j, rents 1 j and 2 j.
	check(sim.economy.MEAL_PRICE == 100 and sim.economy.WATER_PRICE == 100,"meal and water cost 1 j")
	check(sim.economy.basics_cost(poor,sim.agents) % 100 == 0,"basics cost a whole number of tokens")
	var rich: Dictionary = {}
	for p in sim.state.residents:
		if int(p.age) >= 18 and p.id != poor.id:
			rich = p
			break
	sim.state.economy.balances[rich.id] = 1000
	sim.state.economy.balances["public"] -= 1000
	check(sim.economy.transfer(rich.id,"public",250,"test") == 200,"a transfer never moves a fraction of a token")
	sim.state.economy.balances[rich.id] = int(sim.state.economy.balances[rich.id]) + 37
	sim.state.economy.balances["public"] -= 37
	sim.economy.migrate_whole_tokens()
	check(sim.economy.balance(rich.id) % 100 == 0 and sim.economy.balance("public") % 100 == 0,"old cent fractions are cleared on load")
	# Aspiration cycle (decision 2026-12-11): drawn at the start, after a success, and
	# changed when affordable but not to be had in the bastion; too dear, it is kept.
	var shopper = Simulation.new()
	shopper.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var drawn: int = 0
	var adults: int = 0
	var buyer: Dictionary = {}
	for p in shopper.state.residents:
		if not p.alive or int(p.age) < 18 or p.work_id == "": continue
		adults += 1
		if p.has("aspiration") and (not str(p.aspiration.dream).is_empty() or int(p.aspiration.get("misses",0)) >= 3): drawn += 1
		if buyer.is_empty(): buyer = p
	check(adults > 0 and drawn == adults,"every adult draws an aspiration when the game starts (%d/%d)" % [drawn,adults])
	buyer.activity = "home"
	var reserve: int = Aspirations.reserve_for(buyer,shopper.state)
	shopper.state.economy.balances["public"] += shopper.economy.balance(buyer.id)-reserve
	shopper.state.economy.balances[buyer.id] = reserve
	# No relic can be had at the start: too dear, it is kept and saved for.
	buyer.aspiration.dream = "relic"
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	check(buyer.aspiration.dream == "relic" and buyer.aspiration.last_status == "cash","a too-dear aspiration is kept while saving")
	# Affordable but not to be had: another aspiration is drawn.
	shopper.state.economy.balances[buyer.id] = reserve+5000
	shopper.state.economy.balances["public"] -= 5000
	var abandoned_before: int = int(buyer.aspiration.abandoned)
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	check(buyer.aspiration.dream != "relic" and int(buyer.aspiration.abandoned) > abandoned_before,"an affordable aspiration out of reach is changed (%s)" % buyer.aspiration.dream)
	check(int(buyer.aspiration.misses) <= 3,"at most three impossible draws a day")
	# A fulfilled aspiration is replaced at once.
	buyer.aspiration.dream = "gift"
	buyer.aspiration.misses = 0
	buyer.aspiration.failed = []
	var done_before: int = int(buyer.aspiration.completed)
	var money_before: int = shopper.economy.balance(buyer.id)
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	check(int(buyer.aspiration.completed) > done_before and shopper.economy.balance(buyer.id) < money_before,"an affordable aspiration within reach is bought")
	check(not str(buyer.aspiration.dream).is_empty() or int(buyer.aspiration.misses) >= 3,"a new aspiration is drawn after a success")
	# Art studio: the day's works set the quality and the price of a visit.
	var studio_id: String = ""
	for parcel in shopper.state.map.parcels:
		if shopper.can_construct_at("B32",str(parcel.id)):
			studio_id = shopper.construct("B32",str(parcel.id),1,true)
			break
	var studio: Dictionary = shopper.agents.building_by_id(studio_id)
	check(not studio.is_empty() and not Aspirations.available("culture",buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents),"no culture before the artists have made works")
	shopper.state.production.art_work = {studio_id:{"sum":3.0,"hours":3}}
	shopper.production.publish_art(1)
	check(is_equal_approx(float(studio.get("art_quality",0.0)),1.0) and shopper.production.art_price(studio) == 300,"average quality 1.0: a visit costs 3 j")
	check(Aspirations.available("culture",buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents) and Aspirations.offer_price("culture",shopper.economy,shopper.ledger) == 300,"the works can be visited at any hour, at their price")
	shopper.state.production.art_work = {studio_id:{"sum":1.2,"hours":2}}
	shopper.production.publish_art(2)
	check(shopper.production.art_price(studio) == 100 and int(studio.art_day) == 2,"the new day's works replace the old ones (0.6: 1 j)")
	shopper.state.production.art_work = {studio_id:{"sum":4.5,"hours":3}}
	shopper.production.publish_art(3)
	check(shopper.production.art_price(studio) == 500,"master works: 5 j")
	buyer.aspiration.dream = "culture"
	buyer.activity = "aspiration_visit"
	buyer.inside_id = studio_id
	var visits_before: int = int(buyer.aspiration.possessions.get("culture",0))
	var paid_before: int = int(shopper.state.economy.daily.get("flows",{}).get("aspiration_culture",0)) if false else shopper.economy.balance(buyer.id)
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	check(int(buyer.aspiration.possessions.get("culture",0)) > visits_before and paid_before-shopper.economy.balance(buyer.id) >= 500,"the visit is bought at the works' price")
	# Wish families: modest residents only draw everyday wishes, the well-off draw both.
	var modest: Dictionary = buyer
	var family_rng := RandomNumberGenerator.new()
	family_rng.seed = 9
	shopper.state.economy.balances["public"] += shopper.economy.balance(modest.id)
	shopper.state.economy.balances[modest.id] = 0
	var luxury_seen: bool = false
	for i in range(200):
		Aspirations.choose(modest,[],shopper.state,shopper.economy,shopper.ledger,shopper.agents,family_rng)
		if modest.aspiration.dream in Aspirations.LUXURY and str(modest.get("class","")) != "upper": luxury_seen = true
	check(not luxury_seen,"a modest resident has no luxury wishes")
	shopper.state.economy.balances[modest.id] = 10000
	shopper.state.economy.balances["public"] -= 10000
	var seen: Dictionary = {}
	for i in range(400):
		Aspirations.choose(modest,[],shopper.state,shopper.economy,shopper.ledger,shopper.agents,family_rng)
		seen["luxury" if modest.aspiration.dream in Aspirations.LUXURY else "everyday"] = true
	check(seen.has("luxury") and seen.has("everyday"),"a well-off resident has luxury and everyday wishes")
	# Household sharing: above 35 j, the surplus goes to the
	# other members of the household who hold less.
	var home_sim = Simulation.new()
	home_sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var giver: Dictionary = {}
	var kin: Dictionary = {}
	for p in home_sim.state.residents:
		if not p.alive or int(p.age) < 18: continue
		for o in home_sim.state.residents:
			if o.alive and o.id != p.id and o.household_id == p.household_id:
				giver = p
				kin = o
				break
		if not giver.is_empty(): break
	var ceiling: int = home_sim.economy.HOUSEHOLD_CEILING
	var e2: Dictionary = home_sim.state.economy
	e2.balances["public"] += home_sim.economy.balance(giver.id)+home_sim.economy.balance(kin.id)
	e2.balances[giver.id] = ceiling+1000
	e2.balances[kin.id] = 0
	e2.balances["public"] -= ceiling+1000
	var kin_before: int = 0
	for o in home_sim.state.residents:
		if o.id != giver.id and o.household_id == giver.household_id: kin_before += home_sim.economy.balance(o.id)
	home_sim.economy.share_household_surplus()
	var kin_after: int = 0
	for o in home_sim.state.residents:
		if o.id != giver.id and o.household_id == giver.household_id: kin_after += home_sim.economy.balance(o.id)
	check(home_sim.economy.balance(giver.id) == ceiling,"a resident keeps at most 35 j when kin can receive")
	check(kin_after-kin_before == 1000,"the whole surplus goes to the household (%d)" % (kin_after-kin_before))
	check(home_sim.errors().is_empty(),"sharing conserves money")
	# Made goods are sold by their workshop; the trading post only sells what no workshop makes.
	var shop_sim = Simulation.new()
	shop_sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	shop_sim.state.stocks["R11"] = 5000
	shop_sim.state.stocks["R21"] = 5000
	var post: Dictionary = shop_sim.state.map.buildings[0].duplicate(true)
	post.id = "test_post"
	post.definition_id = "B36"
	shop_sim.state.map.buildings.append(post)
	if not shop_sim.state.production.has("service_slots"): shop_sim.state.production.service_slots = {}
	shop_sim.state.production.service_slots["test_post"] = 5
	check(Aspirations.retail_venue("tool",shop_sim.state,shop_sim.economy,shop_sim.ledger,true).get("id","") == "test_post","imported tools sold at the trading post when no forge exists")
	var forge: Dictionary = shop_sim.state.map.buildings[0].duplicate(true)
	forge.id = "test_forge"
	forge.definition_id = "B12"
	shop_sim.state.map.buildings.append(forge)
	check(Aspirations.retail_venue("tool",shop_sim.state,shop_sim.economy,shop_sim.ledger,true).get("id","") == "test_forge","tools sold at the forge that makes them")
	var relic_at: String = Aspirations.retail_venue("relic",shop_sim.state,shop_sim.economy,shop_sim.ledger,true).get("definition_id","")
	check(relic_at in Aspirations.RELIC_SELLERS,"relics sold at the expedition yard or the trading post (%s)" % relic_at)
	# Smugglers sell every good, at twice the price, when no official seller can.
	var den: Dictionary = shop_sim.state.map.buildings[0].duplicate(true)
	den.id = "test_den"
	den.definition_id = "B28"
	shop_sim.state.map.buildings.append(den)
	shop_sim.state.production.service_slots["test_den"] = 5
	shop_sim.state.economy.black_retail = {"R20":2}
	shop_sim.state.stocks["R20"] = 0 # no public furniture: no official seller
	check(Aspirations.retail_venue("furniture",shop_sim.state,shop_sim.economy,shop_sim.ledger,true).get("id","") == "test_den","no official furniture: bought from the smugglers")
	var dear: int = Aspirations.offer_price("furniture",shop_sim.economy,shop_sim.ledger)
	check(dear >= 2400 and dear <= 3200 and dear % 100 == 0,"smugglers charge 1.5 to 2 times the bastion price in whole tokens (%d)" % dear)
	check(ExternalMarket.smuggler_cost("R20") == 1200,"smugglers buy a 16 j good outside at 12 j (0.75)")
	check(Aspirations.offer_price("tool",shop_sim.economy,shop_sim.ledger) == int(Aspirations.PRICES.tool),"official price at the forge")
	# External market: each partner puts up a fixed offer every 5 to 10 days, at 0.90
	# to 1.35 times the bastion price (less with trust), with no refill in between.
	var market_sim = Simulation.new()
	market_sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var market: Dictionary = ExternalMarket.ensure(market_sim.state)
	var bounded: bool = true
	var cheapest_seen: int = 999999
	var cycles_ok: bool = true
	var sellers: Dictionary = {}
	var lists: Dictionary = {}
	for d in range(60):
		market_sim.state.tick = int(market_sim.state.tick)+24
		var before: Array = market.partners.map(func(x): return x.offer.duplicate(true))
		ExternalMarket.daily(market_sim.state,market_sim.economy,market_sim.ledger)
		var today: int = int(market_sim.state.tick)/24
		for i in range(market.partners.size()):
			var partner: Dictionary = market.partners[i]
			# What each partner sells, counted once a day.
			for key in partner.offer: sellers[key] = int(sellers.get(key,0))+1
			lists[str(partner.goods)] = true
			var span: int = int(partner.next)-today
			if span < 0 or span > 10: cycles_ok = false
			if span < 4 and partner.offer != before[i] and not before[i].is_empty(): cycles_ok = false # changed mid-cycle
			for key in partner.offer:
				var price: int = int(partner.offer[key].price)
				var base: int = int(ExternalMarket.GOODS[key].price)
				if price % 100 != 0 or price < int(base*0.9*0.8)-100 or price > int(base*1.35)+100: bounded = false
				if key == "R20": cheapest_seen = mini(cheapest_seen,price)
		for key in market.smuggler:
			if float(market.smuggler[key]) < 1.5 or float(market.smuggler[key]) > 2.0: bounded = false
	check(bounded,"partner prices and smuggler factors stay within bounds")
	check(cycles_ok,"offers last 5 to 10 days and do not change in between")
	check(int(sellers.get("R05.portion",0)) == 180 and int(sellers.get("R06.potable",0)) == 180,"food and water are always on sale at every partner")
	check(int(sellers.get("R21",0)) > 0 and int(sellers.get("R21",0)) < int(sellers.get("R11",0)),"relics show up, but less often than tools (%d / %d)" % [int(sellers.get("R21",0)),int(sellers.get("R11",0))])
	check(lists.size() >= 6,"the goods on sale change from one cycle to the next (%d lists)" % lists.size())
	check(cheapest_seen < 1800,"furniture is sometimes cheaper than 18 j outside (%d)" % cheapest_seen)
	# Orders: paid now, carried by a caravan, never above the price cap.
	for partner in market.partners:
		partner.distance = 2 # no risk on the way, one day of travel
		if partner.offer.has("R20"): partner.offer["R20"] = {"lots":20,"price":2000}
	var cash: int = market_sim.economy.balance("public")
	check(ExternalMarket.order(market_sim.state,market_sim.economy,"R20",8000,100000,"retail_imports",1600) == 0,"no order while every offer is dearer than at home")
	var cheap: int = -1
	for i in range(market.partners.size()):
		if market.partners[i].offer.has("R20") and cheap < 0:
			cheap = i
			market.partners[i].offer["R20"].price = 1500
	check(ExternalMarket.order(market_sim.state,market_sim.economy,"R20",8000,100000,"retail_imports",1600) == 8000 and int(market.partners[cheap].offer["R20"].lots) == 12,"orders 8 units from the cheaper partner, taken from its offer")
	check(market_sim.economy.balance("public") == cash-8*1500 and ExternalMarket.in_transit(market_sim.state,"R20") == 8000,"paid when ordered, goods on their way")
	var stock_before: int = market_sim.ledger.amount("R20")
	var trust_before: int = int(market.partners[cheap].trust)
	market_sim.state.tick = int(market_sim.state.tick)+24
	ExternalMarket.daily(market_sim.state,market_sim.economy,market_sim.ledger)
	check(market_sim.ledger.amount("R20") == stock_before+8000 and int(market.partners[cheap].trust) > trust_before,"the caravan delivers and trust grows")
	# A partner far away loses caravans more often.
	var far: Dictionary = {"distance":7}
	var near: Dictionary = {"distance":4}
	check(ExternalMarket.risk(far) > ExternalMarket.risk(near) and ExternalMarket.travel_days(far) > ExternalMarket.travel_days(near),"distance makes caravans slower and riskier")
	# Exports leave now and are paid when the caravan arrives (to a partner that asks for them).
	market.partners[0].demand["R03"] = {"units":5,"sent":0,"price":100}
	market_sim.ledger.apply({"R03":5000},"fixture")
	var public_before: int = market_sim.economy.balance("public")
	check(ExternalMarket.export(market_sim.state,market_sim.ledger,"R03",5000) == 5000 and market_sim.economy.balance("public") == public_before,"exports leave without immediate payment")
	market_sim.state.tick = int(market_sim.state.tick)+24
	ExternalMarket.daily(market_sim.state,market_sim.economy,market_sim.ledger)
	check(market_sim.economy.balance("public") > public_before,"exports paid on arrival")
	var money_errors: Array = market_sim.errors().filter(func(x): return not str(x).contains("footprint"))
	check(money_errors.is_empty(),"trade conserves money: "+"; ".join(money_errors))
	# Foreign bastions on the regional map: three partners and the Burners, each in a
	# burned ring; only their own hex is known; no expedition can target them.
	const Region = preload("res://simulation/region_resources.gd")
	const Expeditions = preload("res://simulation/expeditions.gd")
	var foreign: Array = Region.new().foreign_bastions(int(market_sim.state.seed))
	var kinds: Array = foreign.map(func(f): return f.kind)
	check(kinds.count("partner_bastion") == 3 and kinds.count("burner_bastion") == 1,"three partner bastions and the Burners' bastion")
	var rings_ok: bool = true
	var known_ok: bool = true
	for f in foreign:
		var own: Dictionary = market_sim.state.region.get(Region.key(f.coord),{})
		if own.get("terrain","") != f.kind or int(own.get("visited",-1)) < 0: known_ok = false
		for d in [Vector2i(1,0),Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(0,-1),Vector2i(1,-1)]:
			var ring: Dictionary = market_sim.state.region.get(Region.key(f.coord+d),{})
			if ring.is_empty() or ring.terrain in Region.SETTLEMENTS: continue
			if not ring.terrain in ["burned_plains","burned_forest"]: rings_ok = false
			if int(ring.get("visited",-1)) >= 0: known_ok = false
	check(rings_ok,"burned land around every foreign bastion")
	check(known_ok,"only the foreign bastions' own hex is known")
	check(not Expeditions.launch(market_sim,foreign[0].coord,"scout",[],1,0),"no expedition to a foreign bastion")
	# The council's own payments to the mafia are not levied profit.
	market_sim.economy.ensure_organizations()
	var profit_before: int = int(market_sim.state.economy.profit.mafia)
	market_sim.economy.transfer("public","mafia",500,"test_purchase")
	check(int(market_sim.state.economy.profit.mafia) == profit_before,"no levy on what the council itself pays the mafia")
	# Relics: only ruins hold some, rarely (about a third of old-world ruins).
	var ruins: int = 0
	var with_relics: int = 0
	var elsewhere: int = 0
	for sd in range(700,720):
		var rs = Simulation.new()
		rs.new_game(sd,{"mode":"sandbox","population":50,"difficulty":"normal"})
		for cell in rs.state.region.values():
			if cell.terrain == "old_world_ruins":
				ruins += 1
				if cell.stock.has("R21"): with_relics += 1
			elif cell.stock.has("R21") and cell.terrain != "ruined_building": elsewhere += 1
	check(elsewhere == 0 and ruins > 0 and with_relics > 0 and with_relics < ruins,"relics only in ruins and rare (%d of %d old-world ruins)" % [with_relics,ruins])
	# Construction costs materials and builders' work (decision 2026-12-11).
	const Construction = preload("res://simulation/construction.gd")
	var build_sim = Simulation.new()
	build_sim.new_game(713,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var forge_cost: Dictionary = Construction.cost("B12",1)
	check(forge_cost.R01 == 25000 and forge_cost.R02 == 30000 and forge_cost.R03 == 35000 and forge_cost.work == 30,"forge level 1 costs 25 wood, 30 metal, 35 stone, 30 person-days (GDD)")
	check(build_sim.ledger.amount("R01") >= 25000 and build_sim.ledger.amount("R03") >= 35000,"the bastion starts with enough materials for a first building")
	var free_plot: String = ""
	for parcel in build_sim.state.map.parcels:
		if build_sim.can_construct_at("B12",str(parcel.id)): free_plot = str(parcel.id); break
	var wood: int = build_sim.ledger.amount("R01")
	check(build_sim.command_build("B12",free_plot) == "","the forge waits for metallurgy (research, 2026-12-14)")
	build_sim.state.research.done.append("T10")
	var site_id: String = build_sim.command_build("B12",free_plot)
	var site: Dictionary = build_sim.agents.building_by_id(site_id)
	check(site_id != "" and site.has("site") and build_sim.ledger.amount("R01") == wood-25000,"building opens a site and takes the materials")
	check(build_sim.agents.workers(site).is_empty() if build_sim.agents.has_method("workers") else build_sim.state.residents.filter(func(x): return x.work_id == site_id).is_empty(),"nobody is hired in a building under construction")
	var idle: Array = []
	for person in build_sim.state.residents:
		if person.alive and int(person.age) >= 18 and idle.size() < 6:
			build_sim.agents.dismiss(person.id)
			person.work_id = ""
			idle.append(person)
	var public_cash: int = build_sim.economy.balance("public")
	var days: int = 0
	while site.has("site") and days < 20:
		days += 1
		for person in idle: person.work_id = ""
		Construction.daily(build_sim,days)
	check(not site.has("site") and int(site.closed_until) == 0 and days == 5,"six builders finish 30 person-days in 5 days (%d)" % days)
	check(build_sim.economy.balance("public") < public_cash,"the Council pays the builders")
	var poor_sim = Simulation.new()
	poor_sim.new_game(714,{"mode":"sandbox","population":50,"difficulty":"normal"})
	poor_sim.ledger.apply({"R03":-poor_sim.ledger.amount("R03")},"fixture")
	var plot2: String = ""
	for parcel in poor_sim.state.map.parcels:
		if poor_sim.can_construct_at("B12",str(parcel.id)): plot2 = str(parcel.id); break
	check(poor_sim.command_build("B12",plot2) == "","no stone, no forge")
	# Demography: one year = 30 days; ageing, births, old-age deaths.
	var life_sim = Simulation.new()
	life_sim.new_game(715,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var ages: Dictionary = {}
	for person in life_sim.state.residents: ages[person.id] = int(person.age)
	var born: int = 0
	for d in range(1,31): born += life_sim.agents.age_and_births(life_sim.economy,d).born.size()
	var aged_once: bool = true
	for person in life_sim.state.residents:
		if ages.has(person.id) and person.alive and int(person.age) != int(ages[person.id])+1: aged_once = false
	check(aged_once,"every resident is one year older after 30 days")
	var elder: Dictionary = life_sim.state.residents[0]
	elder.age = 85
	var elder_dead: bool = false
	for d in range(31,31+30*20):
		life_sim.agents.age_and_births(life_sim.economy,d)
		if not elder.alive: elder_dead = true; break
	check(elder_dead and elder.death_cause == "old_age","the very old die of old age")
	var babies: Array = life_sim.state.residents.filter(func(x): return x.has("parent_ids") and int(x.get("age",0)) < 25 and not ages.has(x.id))
	check(not babies.is_empty(),"couples have children over the years (%d births)" % babies.size())
	var baby: Dictionary = babies[0] if not babies.is_empty() else {}
	check(not baby.is_empty() and baby.parent_ids.size() == 2 and life_sim.economy.balance(baby.id) == 0,"a newborn has two parents and no money")
	var money_errors2: Array = life_sim.errors().filter(func(x): return not str(x).contains("footprint"))
	check(money_errors2.is_empty(),"demography keeps the books consistent: "+"; ".join(money_errors2))
	# The Burners: visits with gifts, tribute demands, assaults when chaotic.
	const Burners = preload("res://simulation/burners.gd")
	var burn_sim = Simulation.new()
	burn_sim.new_game(716,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var bstate: Dictionary = Burners.ensure(burn_sim.state)
	var today: int = int(burn_sim.state.tick)/24
	check(int(bstate.next_visit)-today >= 20 and int(bstate.next_visit)-today <= 30 and int(bstate.relation) == 50,"first Burner visit after 20 to 30 days, relation 50")
	bstate.next_visit = today
	Burners.daily(burn_sim,today)
	check(not bstate.demand.is_empty() and not bstate.demand.gifts.is_empty(),"they bring gifts (as far as storage allows) and make a demand")
	var children_before: int = Burners.living(burn_sim).filter(func(x): return int(x.age) >= 8 and int(x.age) <= 15).size()
	var women_before: int = Burners.living(burn_sim).filter(func(x): return int(x.age) >= 16 and int(x.age) <= 25 and Simulation.Agents.gender_of(x) == "female").size()
	var asked_women: int = int(bstate.demand.women)
	check(int(bstate.demand.escort) == 1 and int(bstate.demand.men) <= 1,"one escort goes with the children; sometimes a young man")
	var asked: int = int(bstate.demand.children)
	burn_sim.ledger.apply({"R05.raw":100000,"R02":40000},"fixture")
	check(burn_sim.command_burner_tribute(true),"the Council hands over the tribute")
	var full_tribute: bool = children_before >= asked and women_before >= asked_women
	check(Burners.living(burn_sim).filter(func(x): return int(x.age) >= 8 and int(x.age) <= 15).size() == children_before-mini(asked,children_before),"children of 8 to 15 taken for the Ronde harvest")
	check(Burners.living(burn_sim).filter(func(x): return int(x.age) >= 16 and int(x.age) <= 25 and Simulation.Agents.gender_of(x) == "female").size() == women_before-mini(asked_women,women_before),"young women taken")
	check(int(bstate.relation) == (65 if full_tribute else 35),"relation follows the tribute (%d)" % int(bstate.relation))
	bstate.relation = 65
	bstate.next_visit = today+1
	Burners.daily(burn_sim,today+1)
	check(burn_sim.command_burner_tribute(false) and int(bstate.relation) == 35,"a refusal costs 30 points of relation")
	bstate.next_visit = today+2
	Burners.daily(burn_sim,today+2)
	Burners.daily(burn_sim,today+2+Burners.ANSWER_DAYS+1)
	check(bstate.demand.is_empty() and int(bstate.relation) == 5,"no answer counts as a refusal")
	bstate.next_visit = today+10
	Burners.daily(burn_sim,today+10)
	check(bstate.assaults.size() == 1 and bstate.demand.is_empty(),"a chaotic relation brings an assault (%s)" % str(bstate.assaults.back().outcome if not bstate.assaults.is_empty() else "none"))
	bstate.relation = 0
	bstate.next_visit = 2000
	Burners.daily(burn_sim,2000)
	check(burn_sim.state.status == "defeat" and burn_sim.state.defeat_reason == "burners","an overwhelming assault ends the run")
	# A worker away on an expedition keeps the wage (expedition pay comes on top).
	var away = Simulation.new()
	away.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var worker: Dictionary = {}
	for p in away.state.residents:
		if p.alive and p.work_id != "" and away.economy.wage(p) > 0:
			worker = p
			break
	worker.presence = "expedition"
	worker.work_hours_today = 0
	var wages_before: int = int(away.state.economy.daily.get("wages",0))
	var due: int = away.economy.wage(worker)
	away.economy.pay_day(away.agents,away.ledger)
	check(int(away.state.economy.daily.get("wages",0))-wages_before >= due,"wage paid while on expedition")
	# A full 30-day start at 50 residents: nobody starves (old age aside), the council keeps money.
	var fresh = Simulation.new()
	fresh.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	for h in range(24*30): fresh.step()
	var starved: int = int(fresh.state.deaths)-int(fresh.state.get("death_causes",{}).get("old_age",0))
	check(starved == 0,"no death from hunger or thirst in 30 days at 50 residents (deaths: %d)" % starved)
	check(fresh.economy.balance("public") > 0,"council not drained after 30 days")
	var fractions: int = 0
	for k in fresh.state.economy.balances: fractions += int(fresh.state.economy.balances[k]) % 100
	check(fractions == 0,"every account holds whole tokens after 30 days")
	check(fresh.errors().is_empty(),"money conserved: "+"; ".join(fresh.errors()))
	# Lent workers: the player takes workers from their workplace to build.
	var crew_sim = Simulation.new()
	crew_sim.new_game(711,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var crew_plot := ""
	for parcel in crew_sim.state.map.parcels:
		if crew_sim.can_construct_at("B15",str(parcel.id)): crew_plot = str(parcel.id); break
	var crew_site: String = crew_sim.command_build("B15",crew_plot)
	var site_staff: int = 0
	for p in crew_sim.state.residents: if p.alive and p.work_id == crew_site: site_staff += 1
	check(crew_site != "" and site_staff == 0,"a building under construction hires no staff")
	check(crew_sim.command_site_crew(crew_site,6) == 6,"six workers lent to the site")
	var lent_jobs: Array = []
	for p in Construction.lent(crew_sim.state,crew_site): lent_jobs.append(crew_sim.agents.building_by_id(p.work_id).definition_id)
	check(lent_jobs.has("B01") and lent_jobs.has("B20"),"non-vital workplaces lend first (%s)" % str(lent_jobs))
	check(crew_sim.command_site_crew(crew_site,2) == 2 and Construction.lent(crew_sim.state,crew_site).size() == 2,"lending can be reduced")
	crew_sim.command_site_crew(crew_site,6)
	while crew_sim.agents.building_by_id(crew_site).has("site") and crew_sim.day() < 15: crew_sim.step()
	check(not crew_sim.agents.building_by_id(crew_site).has("site") and crew_sim.day() <= 6,"lent workers finish B15 within 5 days (day %d)" % crew_sim.day())
	check(Construction.lent(crew_sim.state,crew_site).is_empty(),"lent workers go back to their job when the site is finished")
	check(crew_sim.state.economy.get("account_flows",{}).get("public",{}).get("out",0) >= 0 and crew_sim.errors().is_empty(),"money conserved with lent workers: "+"; ".join(crew_sim.errors()))
	# Timetables (2026-12-11): every variant is 8 h of sleep, 8 h of work, 8 h free,
	# and leaves a free hour while each service is staffed.
	var book: Dictionary = sim.agents.schedules().schedules
	var open: Dictionary = {}
	for kind in ["commerce","care","nightlife","faith"]:
		open[kind] = {}
		for v in book[kind]:
			for h in range(24): if sim.agents.work_hour(v,h): open[kind][h] = true
	for kind in book:
		for i in range(book[kind].size()):
			var v: Dictionary = book[kind][i]
			var sleep: int = 0
			var work: int = 0
			var both: int = 0
			var free: Array = []
			for h in range(24):
				var asleep: bool = sim.agents.in_span(h,v.sleep)
				var working: bool = sim.agents.work_hour(v,h)
				if asleep: sleep += 1
				if working: work += 1
				if asleep and working: both += 1
				if not asleep and not working: free.append(h)
			check(sleep == 8 and work == 8 and both == 0,"%s %d: 8 h sleep, 8 h work (%d, %d)" % [kind,i,sleep,work])
			var unreachable: Array = []
			for service in open:
				if not free.any(func(h): return open[service].has(h)): unreachable.append(service)
			check(unreachable.is_empty(),"%s %d reaches every service %s" % [kind,i,str(unreachable)])
	# A barman may drink at his own bar during his break, served by the other team
	# (decision 2026-12-11): colleagues of one venue alternate timetable variants.
	var bar_sim = Simulation.new()
	bar_sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var bar_staff: Array = []
	for p in bar_sim.state.residents:
		if p.alive and int(p.age) >= 18 and bar_staff.size() < 2: bar_staff.append(p)
	bar_sim.state.map.buildings.append({"id":"test_bar","definition_id":"B31","pos":[0,0],"entry":[0,0]})
	for p in bar_staff: p.work_id = "test_bar"
	var first: Dictionary = bar_sim.agents.schedule_for(bar_staff[0])
	var second: Dictionary = bar_sim.agents.schedule_for(bar_staff[1])
	check(first != second,"two barmen of one bar follow different timetables")
	var served_break: bool = false
	for h in range(24):
		var off: bool = not bar_sim.agents.in_span(h,first.sleep) and not bar_sim.agents.work_hour(first,h)
		if off and bar_sim.agents.work_hour(second,h): served_break = true
	check(served_break,"a barman has a break while his colleague serves the bar")
	# No savings aspiration; establishments missing from the bastion weigh x0.1 (2026-12-11).
	check(not Aspirations.PRICES.has("reserve"),"savings is not an aspiration")
	var w_sim = Simulation.new()
	w_sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var dreamer: Dictionary = {}
	for p in w_sim.state.residents:
		if p.alive and int(p.age) >= 18 and p.has("aspiration"): dreamer = p; break
	dreamer["class"] = "upper"
	dreamer.aspiration.traits = {"travailleur":1.5}
	check(w_sim.agents.building_for("B12").is_empty() and not Aspirations.venue_built("tool",w_sim.state),"no forge at start")
	var w_rng := RandomNumberGenerator.new()
	w_rng.seed = 9
	var tools_without: int = 0
	for i in range(2000):
		Aspirations.choose(dreamer,[],w_sim.state,w_sim.economy,w_sim.ledger,w_sim.agents,w_rng)
		if dreamer.aspiration.dream == "tool": tools_without += 1
	w_sim.state.map.buildings.append({"id":"test_forge","definition_id":"B12","pos":[0,0],"entry":[0,0]})
	var tools_with: int = 0
	for i in range(2000):
		Aspirations.choose(dreamer,[],w_sim.state,w_sim.economy,w_sim.ledger,w_sim.agents,w_rng)
		if dreamer.aspiration.dream == "tool": tools_with += 1
	w_sim.state.map.buildings.pop_back()
	check(tools_with > 4*tools_without,"tools are wished far more once a forge exists (%d vs %d)" % [tools_with,tools_without])
	dreamer.aspiration.dream = "reserve"
	Aspirations.ensure(dreamer,w_sim.state)
	check(dreamer.aspiration.dream == "","an old savings wish is cleared")
	# Upgrades (decision 2026-12-11): next level for the cost difference, the building
	# keeps working during the works; level 2 has a few more jobs, far more output each.
	var up_sim = Simulation.new()
	up_sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var up_plot: String = ""
	for parcel in up_sim.state.map.parcels:
		if up_sim.can_construct_at("B12",str(parcel.id)): up_plot = str(parcel.id); break
	var forge_id: String = up_sim.construct("B12",up_plot)
	var up_forge: Dictionary = up_sim.agents.building_by_id(forge_id)
	check(forge_id != "" and int(up_forge.level) == 1 and up_sim.agents.total_jobs(up_forge) == 6,"a level 1 forge has 6 jobs")
	var up_cost: Dictionary = Construction.upgrade_cost("B12",1)
	var one: Dictionary = Construction.cost("B12",1)
	check(int(up_cost.R02) == int(one.R02) and int(up_cost.R01) == int(one.R01),"level 2 costs once more the level 1 materials")
	for k in ["R01","R02","R03"]: up_sim.ledger.apply({k:500000},"test_gift","public")
	var metal_before: int = up_sim.ledger.amount("R02")
	check(up_sim.command_upgrade(forge_id),"upgrade started")
	check(up_sim.ledger.amount("R02") == metal_before-int(up_cost.R02),"upgrade materials paid")
	check(int(up_forge.level) == 1 and int(up_forge.get("closed_until",0)) <= up_sim.day() and not up_forge.has("site"),"the forge keeps working at level 1 during the works")
	check(not up_sim.command_upgrade(forge_id),"no second upgrade while works run")
	check(up_sim.command_site_crew(forge_id,6) == 6,"workers can be lent to upgrade works")
	while up_forge.has("upgrade") and up_sim.day() < 30: up_sim.step()
	check(int(up_forge.level) == 2 and not up_forge.has("upgrade"),"the forge reaches level 2 (day %d)" % up_sim.day())
	var spec2: Dictionary = up_sim.production.definition(up_forge)
	check(up_sim.agents.total_jobs(up_forge) == 8 and int(spec2.staff) == 8,"level 2 forge: 8 jobs")
	check(float(spec2.capacity)/float(spec2.staff) > 1.5*4.0/6.0,"output per blacksmith rises by more than half at level 2")
	check(up_sim.errors().is_empty(),"invariants after upgrade: "+"; ".join(up_sim.errors()))
	# Passeur relay (B41): sets the daily immigration quota, 0 closes it.
	check(up_sim.agents.immigration_quota() == 3 and not up_sim.command_immigration_quota(0),"no quota without the relay")
	var relay_plot: String = ""
	for parcel in up_sim.state.map.parcels:
		if up_sim.can_construct_at("B41",str(parcel.id)): relay_plot = str(parcel.id); break
	check(up_sim.construct("B41",relay_plot) != "","relay built")
	check(up_sim.command_immigration_quota(0) and up_sim.agents.immigration_quota() == 0,"immigration closed by the relay")
	var relay_arrivals: int = 0
	for d in range(100,140): relay_arrivals += up_sim.agents.immigrate(up_sim.economy,d)
	check(relay_arrivals == 0,"no arrival while immigration is closed")
	check(up_sim.command_immigration_quota(1) and not up_sim.command_immigration_quota(4),"quota 1 accepted, 4 refused")
	relay_arrivals = 0
	for d in range(200,240):
		var n: int = up_sim.agents.immigrate(up_sim.economy,d)
		if n > 1: check(false,"at most one arrival a day with quota 1")
		relay_arrivals += n
	check(relay_arrivals > 0 and relay_arrivals <= 40,"quota 1 lets some in (%d in 40 days)" % relay_arrivals)
	# Organised emigration through the relay: 0 to 2 discontented emi_adults a day.
	check(not up_sim.agents.emigration_open(),"emigration closed by default")
	var mood_sim = Simulation.new()
	mood_sim.new_game(713,{"mode":"sandbox","population":50,"difficulty":"normal"})
	check(not mood_sim.command_emigration(true),"no organised emigration without the relay")
	var emi_mood_plot: String = ""
	for parcel in mood_sim.state.map.parcels:
		if mood_sim.can_construct_at("B41",str(parcel.id)): emi_mood_plot = str(parcel.id); break
	mood_sim.construct("B41",emi_mood_plot)
	var emi_adults: Array = []
	for p in mood_sim.state.residents:
		if p.alive and int(p.age) >= 18: emi_adults.append(p)
	for p in emi_adults: p.satisfaction = 80
	for k in range(5): emi_adults[k].satisfaction = 10+k
	check(mood_sim.command_emigration(true) and mood_sim.agents.emigration_open(),"organised emigration opened")
	var emi_gone: Array = []
	var emi_max_day: int = 0
	for d in range(300,310):
		for p in mood_sim.state.residents:
			p.demography_meals = 2
			p.demography_quarters = 8
			p.demography_drinks = 2
			p.hunger_stress = 0
			p.thirst_stress = 0
		var emi_left: Array = mood_sim.agents.close_demography(mood_sim.economy,d).filter(func(id): return int(mood_sim.agents.person(id).age) >= 18)
		emi_max_day = maxi(emi_max_day,emi_left.size())
		emi_gone.append_array(emi_left)
	var emi_only_unhappy: bool = true
	for id in emi_gone:
		if int(mood_sim.agents.person(id).satisfaction) >= 50: emi_only_unhappy = false
	check(emi_gone.size() > 0 and emi_gone.size() <= 5 and emi_only_unhappy,"only discontented emi_adults leave (%d)" % emi_gone.size())
	check(emi_max_day <= 2,"at most two departures a day")
	check(not emi_gone.is_empty() and str(emi_gone[0]) == str(emi_adults[0].id),"the most discontented leaves first")
	check(mood_sim.errors().is_empty(),"money conserved with emigration: "+"; ".join(mood_sim.errors()))
	# The last adult of a household takes the children along (decision 2026-12-12).
	var fam_sim = Simulation.new()
	fam_sim.new_game(714,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var family: Dictionary = {}
	for hh in fam_sim.state.households:
		var adults_n: int = 0
		var kids_n: int = 0
		for p in fam_sim.state.residents:
			if p.alive and p.household_id == hh.id:
				if int(p.age) >= 18: adults_n += 1
				else: kids_n += 1
		if adults_n == 2 and kids_n >= 1: family = hh; break
	check(not family.is_empty(),"a household with two adults and children")
	var parents: Array = []
	var kids: Array = []
	for p in fam_sim.state.residents:
		if p.alive and p.household_id == family.id:
			if int(p.age) >= 18: parents.append(p)
			else: kids.append(p)
	var first_gone: Array = fam_sim.agents.emigrate(parents[0],fam_sim.economy)
	check(first_gone.size() == 1 and kids.all(func(k): return k.alive),"children stay while a parent remains")
	var last_gone: Array = fam_sim.agents.emigrate(parents[1],fam_sim.economy)
	check(last_gone.size() == 1+kids.size() and kids.all(func(k): return not k.alive and k.presence == "departed"),"the last parent leaves with the children")
	check(fam_sim.errors().is_empty(),"money conserved when a family leaves: "+"; ".join(fam_sim.errors()))
	# A child trip_child on an expedition when the last parent leaves follows on return.
	var trip_sim = Simulation.new()
	trip_sim.new_game(714,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var trip_family: Dictionary = {}
	for hh in trip_sim.state.households:
		var a_n: int = 0
		var k_n: int = 0
		for p in trip_sim.state.residents:
			if p.alive and p.household_id == hh.id:
				if int(p.age) >= 18: a_n += 1
				else: k_n += 1
		if a_n >= 1 and k_n >= 1: trip_family = hh; break
	# Starts have no household with two children: another child joins this one.
	for p in trip_sim.state.residents:
		if p.alive and int(p.age) < 18 and p.household_id != trip_family.get("id",""):
			for hh in trip_sim.state.households: hh.members.erase(p.id)
			p.household_id = trip_family.id
			trip_family.members.append(p.id)
			break
	check(not trip_family.is_empty(),"a household with at least two children")
	var trip_adults: Array = []
	var trip_kids: Array = []
	for p in trip_sim.state.residents:
		if p.alive and p.household_id == trip_family.id:
			if int(p.age) >= 18: trip_adults.append(p)
			else: trip_kids.append(p)
	var trip_child: Dictionary = trip_kids[0]
	trip_child.presence = "expedition"
	trip_sim.state.expeditions.active.append({"account":"expedition_test","due":int(trip_sim.state.tick),"key":"0,1","mission":"scout","team":[trip_child.id],"priorities":[],"rates":[0],"chance":1.0})
	trip_sim.state.economy.balances["expedition_test"] = 0
	var trip_left: Array = []
	for adult in trip_adults: trip_left.append_array(trip_sim.agents.emigrate(adult,trip_sim.economy))
	check(not trip_left.has(trip_child.id) and trip_child.alive and bool(trip_child.get("follow_family",false)),"the child on expedition is not taken at once")
	check(trip_kids.slice(1).all(func(k): return not k.alive),"the other children leave with the last parent")
	trip_sim.step()
	check(not trip_child.alive and trip_child.presence == "departed" and not trip_child.has("follow_family"),"the child leaves on return from the expedition")
	check(trip_sim.errors().is_empty(),"money conserved: "+"; ".join(trip_sim.errors()))
	# Vacant posts and transfers (decision 2026-12-12).
	var tr_sim = Simulation.new()
	tr_sim.new_game(711,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var tr_plot: String = ""
	for parcel in tr_sim.state.map.parcels:
		if tr_sim.can_construct_at("B15",str(parcel.id)): tr_plot = str(parcel.id); break
	var tr_shop_id: String = tr_sim.construct("B15",tr_plot)
	var tr_shop: Dictionary = tr_sim.agents.building_by_id(tr_shop_id)
	if tr_shop.has("site"): tr_shop.erase("site")
	for p in tr_sim.state.residents:
		if p.alive and p.work_id == tr_shop_id: p.work_id = ""; p.occupation_id = "unemployed"; p.rehire_after_tick = 100000
	check(tr_sim.agents.vacant_total(tr_shop) == tr_sim.agents.total_jobs(tr_shop),"a new workshop without staff shows all its posts vacant (%d)" % tr_sim.agents.vacant_total(tr_shop))
	var tr_farm: Dictionary = tr_sim.agents.building_for("B09")
	var tr_farm_staff: int = 0
	for p in tr_sim.state.residents:
		if p.alive and p.work_id == tr_farm.id: tr_farm_staff += 1
	var tr_moved: int = tr_sim.command_transfer(tr_farm.id,tr_shop_id,4)
	var tr_shop_staff: int = 0
	var tr_farm_after: int = 0
	for p in tr_sim.state.residents:
		if p.alive and p.work_id == tr_shop_id: tr_shop_staff += 1
		if p.alive and p.work_id == tr_farm.id: tr_farm_after += 1
	check(tr_moved == 4 and tr_shop_staff >= 4 and tr_farm_after == tr_farm_staff-4,"four insect farmers tr_moved to the workshop")
	check(tr_sim.agents.vacant_total(tr_shop) == tr_sim.agents.total_jobs(tr_shop)-tr_shop_staff,"vacancies drop after the transfer")
	check(tr_sim.command_transfer(tr_farm.id,tr_shop_id,100) <= tr_sim.agents.total_jobs(tr_shop)-4,"a transfer never exceeds the vacant posts")
	check(tr_sim.command_transfer(tr_farm.id,tr_farm.id,1) == 0,"no transfer to the same building")
	check(tr_sim.errors().is_empty(),"invariants after transfers: "+"; ".join(tr_sim.errors()))
	# Supply report: reserves in days and yesterday's balance.
	var sup_sim = Simulation.new()
	sup_sim.new_game(711,{"mode":"sandbox","population":50,"difficulty":"normal"})
	for k in range(30): sup_sim.step()
	var sup: Dictionary = sup_sim.supply_report()
	var sup_alive: int = int(sup_sim.overview().alive)
	check(is_equal_approx(float(sup.water_days),float(sup_sim.ledger.amount("R06.potable"))/float(sup_alive*2)),"water days = potable stock / two drinks a resident")
	check(int(sup.water_need) == sup_alive*2 and int(sup.food_need) == sup_alive*8,"daily needs: 2 drinks and 8 quarter portions a resident")
	check(int(sup.water_used) > 0 and int(sup.meals_eaten_quarters) > 0,"yesterday's drinks and meals are counted (%d, %d)" % [int(sup.water_used),int(sup.meals_eaten_quarters)])
	# cl_Clearing waste ground inside the walls (decision 2026-12-12).
	var cl_sim = Simulation.new()
	cl_sim.new_game(711,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var cl_Clearing = Simulation.Construction.Clearing
	cl_Clearing.ensure(cl_sim)
	var cl_wilds: Array = cl_sim.state.map.wilds
	check(not cl_wilds.is_empty(),"the bastion has waste zones inside the walls (%d)" % cl_wilds.size())
	var cl_sizes_ok: bool = true
	for z in cl_wilds:
		if z.plots.size() > cl_Clearing.MAX_PLOTS or z.plots.size() < 1: cl_sizes_ok = false
	check(cl_sizes_ok,"each zone opens at most 5 plots")
	var cl_plots_before: int = cl_sim.state.map.parcels.size()
	var cl_first: Dictionary = cl_wilds[0]
	var cl_wood_before: int = cl_sim.ledger.amount("R01")+cl_sim.ledger.amount("R02")+cl_sim.ledger.amount("R03")
	check(cl_sim.command_clear_land() == str(cl_first.id),"the game picks the cl_first zone")
	check(cl_sim.command_clear_land() == "","only one clearing at a time")
	check(cl_sim.command_site_crew(cl_Clearing.CLEARING_ID,6) == 6,"workers can be lent to the clearing")
	while not cl_Clearing.current(cl_sim).is_empty() and cl_sim.day() < 40: cl_sim.step()
	check(cl_Clearing.current(cl_sim).is_empty() and cl_first.status == "cleared","the zone is cleared (day %d, %d person-days)" % [cl_sim.day(),int(cl_first.work)])
	check(cl_sim.state.map.parcels.size() == cl_plots_before+cl_first.plots.size(),"the cleared zone adds its plots (%d)" % cl_first.plots.size())
	var cl_new_free: int = 0
	for parcel in cl_sim.state.map.parcels:
		if str(parcel.get("sector_id","")) == str(cl_first.id) and cl_sim.can_construct_at("B12",str(parcel.id)): cl_new_free += 1
	check(cl_new_free == cl_first.plots.size() or cl_sim.unique_building_exists("B12"),"the new plots can be built on (%d)" % cl_new_free)
	var cl_mats_after: int = cl_sim.ledger.amount("R01")+cl_sim.ledger.amount("R02")+cl_sim.ledger.amount("R03")
	check(cl_mats_after > cl_wood_before - 5000,"the clearing yields materials")
	var cl_lent_left: int = 0
	for p in cl_sim.state.residents:
		if p.alive and str(p.get("site_id","")) == cl_Clearing.CLEARING_ID: cl_lent_left += 1
	check(cl_lent_left == 0,"lent workers go back to their jobs")
	check(cl_sim.errors().is_empty(),"invariants after clearing: "+"; ".join(cl_sim.errors()))
	# Political events, advisors and the Ronde harvest by the young (decision 2026-12-12).
	var ev_sim = Simulation.new()
	ev_sim.new_game(711,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var Events = Simulation.Events
	check(Events.advisors(ev_sim).size() == 6,"the Council has six advisors")
	check(not ev_sim.player_may_build("B31") and not ev_sim.player_may_build("B23") and ev_sim.player_may_build("B15"),"faction buildings are event-only")
	var ev_count: int = 0
	for ev_h in range(24*40):
		ev_sim.step()
		if not Events.pending(ev_sim).is_empty():
			var ev_desc: Dictionary = Events.describe(ev_sim,"fr")
			if ev_desc.title == "" or ev_desc.options.is_empty(): check(false,"event has text and choices: "+str(ev_desc.get("id","")))
			ev_count += 1
			if Events.council_allowed(ev_sim):
				check(ev_sim.command_event_advice().size() == 6,"six advisors give their advice") if ev_count == 1 else null
				ev_sim.command_event_choice(str(ev_desc.options[0].id))
			else:
				ev_sim.command_event_choice("promise")
	check(ev_count >= 4,"events arrive every 3 to 6 days (%d in 40 days)" % ev_count)
	check(ev_sim.errors().is_empty(),"invariants after events: "+"; ".join(ev_sim.errors()))
	# The faithful's request unlocks the assembly house, with a 20-day promise.
	var as_sim = Simulation.new()
	as_sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	for as_h in range(24*3): as_sim.step()
	Events.ensure(as_sim).next_day = 999
	Events.open(as_sim,"assembly_request",as_sim.day(),Events.rng_for(as_sim,"t"))
	check(not Events.council_allowed(as_sim) and Events.options(as_sim).size() == 2,"the faithful only ask for the leader's word")
	check(as_sim.command_event_choice("promise") and as_sim.player_may_build("B23"),"the assembly house is unlocked")
	var as_support: int = 0
	for p in Events.believers(as_sim): as_support += int(p.support)
	for as_h in range(24*21): as_sim.step()
	var as_after: int = 0
	for p in Events.believers(as_sim): as_after += int(p.support)
	check(Events.ensure(as_sim).promises.is_empty(),"the promise is settled after 20 days")
	check(as_sim.state.economy.relations["faith0"] < 50.0,"a broken promise angers the faiths")
	# The mafia arrives through the notable's proposal.
	var mf_sim = Simulation.new()
	mf_sim.new_game(713,{"mode":"sandbox","population":50,"difficulty":"normal"})
	for mf_h in range(24*3): mf_sim.step()
	Events.ensure(mf_sim).next_day = 999
	Events.open(mf_sim,"mafia_first",mf_sim.day(),Events.rng_for(mf_sim,"m"))
	var mf_bid: String = str(Events.pending(mf_sim).data.building)
	check(mf_sim.command_event_choice("share"),"the leader accepts if margins are shared")
	check(int(mf_sim.state.economy.policies.mafia.levy) >= 25,"the Council levies the mafia's profits")
	for mf_h in range(24*12): mf_sim.step()
	var mf_building: Dictionary = mf_sim.agents.building_for(mf_bid)
	check(not mf_building.is_empty() and str(mf_building.get("owner","")) == "mafia","the notable's establishment opens (%s)" % mf_bid)
	# No plot is reserved: with every plot taken, an approved project waits, then builds
	# on the first plot that frees.
	var wt_sim = Simulation.new()
	wt_sim.new_game(713,{"mode":"sandbox","population":50,"difficulty":"normal"})
	Events.ensure(wt_sim).next_day = 999
	Events.open(wt_sim,"mafia_first",wt_sim.day(),Events.rng_for(wt_sim,"m"))
	var wt_bid: String = str(Events.pending(wt_sim).data.building)
	check(wt_sim.command_event_choice("accept") and not wt_sim.state.economy.project.has("parcel"),"an accepted proposal reserves no plot")
	var wt_fillers: Array = []
	for parcel in wt_sim.state.map.parcels:
		if wt_sim.can_construct_at("B11",str(parcel.id)): wt_fillers.append(wt_sim.construct("B11",str(parcel.id),1,true))
	check(wt_sim.economy.free_plot(wt_sim,wt_bid) == "","every plot taken")
	for wt_h in range(24*12): wt_sim.step()
	check(wt_sim.agents.building_for(wt_bid).is_empty() and bool(wt_sim.state.economy.project.get("waiting",false)),"the finished project waits for a free plot")
	var wt_free: Dictionary = wt_sim.agents.building_by_id(str(wt_fillers.back()))
	for parcel in wt_sim.state.map.parcels:
		if parcel.building_id == wt_free.id: parcel.building_id = ""
	wt_sim.state.map.buildings.erase(wt_free)
	for wt_h in range(24*2): wt_sim.step()
	check(str(wt_sim.agents.building_for(wt_bid).get("owner","")) == "mafia","it builds as soon as a plot frees")
	check(not mf_sim.player_may_build("B28"),"the player still cannot build mafia premises")
	# Ronde harvest: the young of 10 to 19; the policy raises the minimum age.
	var rd_sim = Simulation.new()
	rd_sim.new_game(714,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var rd_yard: String = ""
	for parcel in rd_sim.state.map.parcels:
		if rd_sim.can_construct_at("B20",str(parcel.id)): rd_yard = rd_sim.construct("B20",str(parcel.id),1); break
	var rd_pool: Array = Simulation.Expeditions.candidates(rd_sim,0,"rondes")
	var rd_ok: bool = not rd_pool.is_empty()
	for p in rd_pool:
		if int(p.age) < 10 or int(p.age) > 19: rd_ok = false
	check(rd_ok,"Ronde cutters are aged 10 to 19 (%d available)" % rd_pool.size())
	rd_sim.state.rondes_min_age = 13
	var rd_old: bool = true
	for p in Simulation.Expeditions.candidates(rd_sim,0,"rondes"):
		if int(p.age) < 13: rd_old = false
	check(rd_old,"the policy keeps children under 13 at home")
	check(Simulation.Expeditions.rondes_risk(10) < Simulation.Expeditions.rondes_risk(13) and Simulation.Expeditions.rondes_risk(13) < Simulation.Expeditions.rondes_risk(19),"the heavier the cutter, the higher the risk")
	# Refugees and an unanswered event.
	var rf_sim = Simulation.new()
	rf_sim.new_game(715,{"mode":"sandbox","population":50,"difficulty":"normal"})
	for rf_h in range(24*2): rf_sim.step()
	Events.ensure(rf_sim).next_day = 999
	var rf_before: int = rf_sim.state.residents.size()
	Events.open(rf_sim,"refugees",rf_sim.day(),Events.rng_for(rf_sim,"r"))
	var rf_data: Dictionary = Events.pending(rf_sim).data
	check(rf_sim.command_event_choice("accept_all") and rf_sim.state.residents.size() == rf_before+int(rf_data.adults)+int(rf_data.children),"the refugee family is admitted")
	Events.open(rf_sim,"theft",rf_sim.day(),Events.rng_for(rf_sim,"x"))
	var rf_drawn: int = int(Events.ensure(rf_sim).drawn)
	for rf_h in range(24*12): rf_sim.step()
	check(str(Events.pending(rf_sim).get("id","")) == "theft" and int(Events.ensure(rf_sim).drawn) == rf_drawn,"an event waits for the leader's answer; no other event is drawn")
	check(rf_sim.command_event_council() and Events.pending(rf_sim).is_empty(),"the advisors can decide when asked")
	# New events: the stray animal comes once; the hunt and the ghosts have results.
	for parcel in rf_sim.state.map.parcels:
		if rf_sim.can_construct_at("B12",str(parcel.id)): rf_sim.construct("B12",str(parcel.id),1); break
	for rf_id in ["stray_animal","voilard_hunt","ignifers","burned_bastion","town_map","rare_object","ghosts","ultimatum","faith_clash","mafia_racket"]:
		if Events.weight(rf_sim,rf_id,rf_sim.day()) <= 0.0 and rf_id in ["stray_animal","burned_bastion","rare_object"]: pass
		Events.open(rf_sim,rf_id,rf_sim.day(),Events.rng_for(rf_sim,rf_id))
		if Events.pending(rf_sim).is_empty(): continue
		var rf_opts: Array = Events.options(rf_sim)
		var rf_text: Dictionary = Events.describe(rf_sim,"fr")
		check(rf_text.title != "" and rf_text.body.find("{") < 0,"event text is complete: "+rf_id)
		check(rf_sim.command_event_choice(str(rf_opts[0].id)),"event choice applies: "+rf_id)
	check(rf_sim.state.has("mascot") and Events.weight(rf_sim,"stray_animal",rf_sim.day()) == 0.0,"only one animal per game")
	check(rf_sim.errors().is_empty(),"invariants after refugees: "+"; ".join(rf_sim.errors()))
	# Events from the SOUPIR canon (decision 2026-12-12): every choice of every new event applies.
	var cn_ids: Array = ["white_death","ash_storm","cendriers","sealed_warehouse","crocheuse_chant","offerts","bribed_councillor","meat_restaurant","lender","apple_counter","closed_ward","tribute_extra"]
	var cn_sim = Simulation.new()
	cn_sim.new_game(717,{"mode":"sandbox","population":100,"difficulty":"normal"})
	for cn_h in range(24*2): cn_sim.step()
	Events.ensure(cn_sim).next_day = 9999
	cn_sim.ledger.apply({"R04":60000,"R05.raw":50000},"fixture")
	for cn_id in cn_ids:
		for cn_round in range(3):
			Events.open(cn_sim,cn_id,cn_sim.day(),Events.rng_for(cn_sim,cn_id+str(cn_round)))
			if Events.pending(cn_sim).is_empty(): continue
			var cn_opts: Array = Events.options(cn_sim)
			if cn_round >= cn_opts.size():
				cn_sim.command_event_choice(str(cn_opts[0].id))
				continue
			var cn_text: Dictionary = Events.describe(cn_sim,"fr")
			var cn_full: bool = cn_text.title != "" and cn_text.body.find("{") < 0
			for c in cn_text.options: cn_full = cn_full and str(c.label).find("{") < 0 and str(c.label) != str(c.id)
			check(cn_full,"canon event text is complete: %s/%s" % [cn_id,cn_opts[cn_round].id])
			check(cn_sim.command_event_choice(str(cn_opts[cn_round].id)),"canon event choice applies: %s/%s" % [cn_id,cn_opts[cn_round].id])
			var cn_out: String = Events.outcome_text(cn_sim,"fr")
			check(cn_out.find("{") < 0,"canon event outcome is complete: "+cn_id)
			Events.clear_outcome(cn_sim)
	for cn_h in range(24*16): cn_sim.step()
	check(cn_sim.errors().is_empty(),"invariants after canon events: "+"; ".join(cn_sim.errors()))
	# Second series and the events of each identity (decision 2026-12-12).
	const Society = preload("res://simulation/society.gd")
	const Politics = preload("res://simulation/events_politics.gd")
	var po_sim = Simulation.new()
	po_sim.new_game(718,{"mode":"sandbox","population":100,"difficulty":"normal"})
	for po_h in range(24*2): po_sim.step()
	Events.ensure(po_sim).next_day = 9999
	for po_id in Politics.ids():
		var po_regime: String = str(Politics.REGIME_EVENTS.get(po_id,""))
		for po_round in range(3):
			if po_regime != "": Society.ensure(po_sim.state).regimes = [po_regime]
			Events.open(po_sim,po_id,po_sim.day(),Events.rng_for(po_sim,po_id+str(po_round)))
			if Events.pending(po_sim).is_empty(): continue
			var po_opts: Array = Events.options(po_sim)
			if po_round >= po_opts.size():
				po_sim.command_event_choice(str(po_opts[0].id))
				continue
			var po_text: Dictionary = Events.describe(po_sim,"fr")
			var po_full: bool = po_text.title != "" and po_text.body.find("{") < 0
			for c in po_text.options: po_full = po_full and str(c.label).find("{") < 0 and str(c.label) != str(c.id)
			check(po_full,"political event text is complete: %s/%s" % [po_id,po_opts[po_round].id])
			check(po_sim.command_event_choice(str(po_opts[po_round].id)),"political event choice applies: %s/%s" % [po_id,po_opts[po_round].id])
			check(Events.outcome_text(po_sim,"fr").find("{") < 0,"political event outcome is complete: "+po_id)
			Events.clear_outcome(po_sim)
			Events.clear_outcome(po_sim)
	check(po_sim.errors().is_empty(),"invariants after political events: "+"; ".join(po_sim.errors()))
	# The Hum, the Crocheuses and the distant signal (decision 2026-12-12).
	var hu_sim = Simulation.new()
	hu_sim.new_game(720,{"mode":"sandbox","population":100,"difficulty":"normal"})
	Events.ensure(hu_sim).next_day = 9999
	var hu_day: int = hu_sim.day()
	Society.set_hum(hu_sim.state,"fast",hu_day+10)
	check(Society.hum_factor(hu_sim.state,hu_day) == 2.0 and Society.hum_factor(hu_sim.state,hu_day+11) == 1.0,"a racing Hum doubles the cutters' risk for ten days")
	Society.set_hum(hu_sim.state,"slow",hu_day+10)
	check(Society.hum_factor(hu_sim.state,hu_day) == 0.5,"a slow Hum halves the cutters' risk")
	var hu_alive: int = hu_sim.state.residents.filter(func(p): return p.alive).size()
	var hu_weak: Dictionary = Politics.crocheuse_raid(hu_sim,hu_day,7,-1000)
	var hu_after: int = hu_sim.state.residents.filter(func(p): return p.alive).size()
	check(hu_weak.outcome == "overrun" and hu_after < hu_alive and hu_after >= int(hu_alive*0.6) and str(hu_sim.state.status) == "active","an undefended bastion is decimated by the Crocheuses, not ended")
	var hu_strong: Dictionary = Politics.crocheuse_raid(hu_sim,hu_day,7,1000)
	check(hu_strong.outcome == "repelled" and int(hu_strong.dead) <= 2,"strong walls repel the Crocheuses")
	var hu_public: int = hu_sim.economy.balance("public")
	Events.open(hu_sim,"radio_signal",hu_day,Events.rng_for(hu_sim,"radio"))
	var hu_d: Dictionary = Events.pending(hu_sim).data
	hu_d.roll = 0.1
	hu_d.delay = 1
	hu_sim.command_event_choice("send")
	var hu_paid: int = hu_public-hu_sim.economy.balance("public")
	check(hu_paid == int(hu_d.ask_cents),"the whole sum leaves for the distant bastion")
	Events.follow_ups(hu_sim,hu_day+1)
	check(hu_sim.economy.balance("public") == hu_public-hu_paid+hu_paid*3 and str(Events.ensure(hu_sim).get("notice",{}).get("key","")) == "answered","an answer repays three times the sum")
	Events.clear_outcome(hu_sim)
	Events.clear_outcome(hu_sim)
	Events.open(hu_sim,"radio_signal",hu_day,Events.rng_for(hu_sim,"radio2"))
	Events.pending(hu_sim).data.roll = 0.9
	Events.pending(hu_sim).data.delay = 1
	var hu_before: int = hu_sim.economy.balance("public")
	hu_sim.command_event_choice("half")
	Events.follow_ups(hu_sim,hu_day+1)
	check(hu_sim.economy.balance("public") < hu_before and str(Events.ensure(hu_sim).get("notice",{}).get("key","")) == "silent","a silent bastion never pays back")
	check(hu_sim.errors().is_empty(),"invariants after the Hum and the signal: "+"; ".join(hu_sim.errors()))
	# The hidden axes: choices push them; an identity comes at 60 and goes under 40.
	var so_sim = Simulation.new()
	so_sim.new_game(719,{"mode":"sandbox","population":50,"difficulty":"normal"})
	Events.ensure(so_sim)
	var so_defence: int = Burners.defence(so_sim)
	for i in range(5): Society.push_choice(so_sim,"guard_first","privilege",1)
	check(Society.axis(so_sim.state,"army") == 60 and Society.has(so_sim.state,"military"),"five privileges for the guard make a military bastion")
	check(Events.outcome_text(so_sim,"fr").contains("militaire"),"the new identity is announced")
	check(Burners.defence(so_sim) > so_defence,"a military bastion defends better")
	check(Society.lines(so_sim.state,"fr").size() == 1 and str(Society.lines(so_sim.state,"fr")[0]).begins_with("Bastion militaire"),"the identity is listed with its effects")
	for i in range(2): Society.push_choice(so_sim,"guard_first","punish",8)
	check(Society.axis(so_sim.state,"army") == 44 and Society.has(so_sim.state,"military"),"the identity holds down to 40")
	Society.push_choice(so_sim,"guard_first","punish",9)
	check(not Society.has(so_sim.state,"military"),"under 40, the identity is lost")
	Society.weekly(so_sim,14)
	check(Society.axis(so_sim.state,"army") == 35,"every week the axes drift back towards 0")
	for i in range(6): Society.push_choice(so_sim,"women_guard","refuse",15)
	var so_women: Array = so_sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 18 and Simulation.Agents.gender_of(p) == "female")
	var so_before: int = 0
	for p in so_women: so_before += int(p.support)
	Society.weekly(so_sim,21)
	var so_after: int = 0
	for p in so_women: so_after += int(p.support)
	check(Society.has(so_sim.state,"patriarchal") and so_after < so_before,"a patriarchal bastion costs women's support every week")
	check(Events.weight(so_sim,"women_council",so_sim.day()) > 0.0 and Events.weight(so_sim,"men_complaint",so_sim.day()) == 0.0,"identity events only come with their identity")
	# Culture, pleasure and property (decision 2026-12-12).
	for i in range(5): Society.push_choice(so_sim,"school","open",22)
	check(Society.has(so_sim.state,"cultured"),"schools make a bastion of learning")
	for i in range(5): Society.push_choice(so_sim,"feast","feast",22)
	check(Society.has(so_sim.state,"hedonist"),"feasts make a hedonist bastion")
	for i in range(5): Society.push_choice(so_sim,"common_kitchen","pool",22)
	check(Society.has(so_sim.state,"communal"),"common pots make a communal bastion")
	var so_rich: Dictionary = so_sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 18)[0]
	so_sim.economy.transfer("public",so_rich.id,3000,"test")
	var so_rich_before: int = so_sim.economy.balance(so_rich.id)
	var so_public_before: int = so_sim.economy.balance("public")
	Society.weekly(so_sim,28)
	check(so_sim.economy.balance(so_rich.id) < so_rich_before and so_sim.economy.balance("public") > so_public_before,"a communal bastion pools part of the wealth above 20 tokens")
	check(Events.weight(so_sim,"free_riders",so_sim.day()) > 0.0 and Events.weight(so_sim,"strike",so_sim.day()) == 0.0,"communal events only in a communal bastion")
	check(Society.lines(so_sim.state,"fr").size() >= 4,"every identity reached is listed")
	var so_shop: Dictionary = so_sim.state.map.buildings.filter(func(x): return str(x.get("owner","public")) == "public" and not x.has("site"))[0]
	if not so_shop.is_empty():
		so_shop.private_owner = so_rich.id
		var so_owner_before: int = so_sim.economy.balance(so_rich.id)
		Society.weekly(so_sim,35)
		check(so_sim.economy.balance(so_rich.id) >= so_owner_before+100,"a sold workshop pays its owner every week")
		so_sim.agents.die(so_rich,"age",so_sim.economy)
		Society.weekly(so_sim,42)
		check(not so_shop.has("private_owner"),"a sold workshop returns to the Council when its owner dies")
	check(so_sim.errors().is_empty(),"invariants after the society checks: "+"; ".join(so_sim.errors()))
	# Laws of society set by events (decision 2026-12-12).
	var lw_sim = Simulation.new()
	lw_sim.new_game(716,{"mode":"sandbox","population":50,"difficulty":"normal"})
	for lw_h in range(24*2): lw_sim.step()
	Events.ensure(lw_sim).next_day = 9999
	var lw_plot: String = ""
	for parcel in lw_sim.state.map.parcels:
		if lw_sim.can_construct_at("B43",str(parcel.id)): lw_plot = str(parcel.id); break
	var lw_house: String = lw_sim.construct("B43",lw_plot,1)
	Events.open(lw_sim,"brothel_question",lw_sim.day(),Events.rng_for(lw_sim,"b"))
	check(lw_sim.command_event_choice("forbid") and str(Events.laws(lw_sim).prostitution) == "forbidden","prostitution can be forbidden")
	check(int(lw_sim.agents.building_by_id(lw_house).closed_until) > lw_sim.day(),"a forbidden house of pleasure is closed")
	Events.open(lw_sim,"origin_demand",lw_sim.day(),Events.rng_for(lw_sim,"o"))
	check(Events.describe(lw_sim,"fr").body.find("{") < 0 and lw_sim.command_event_choice("ban") and str(Events.laws(lw_sim).origin) == "closed","newcomers of another origin can be turned away")
	Events.open(lw_sim,"drug_trade",lw_sim.day(),Events.rng_for(lw_sim,"d"))
	check(lw_sim.command_event_choice("tolerate") and str(Events.laws(lw_sim).drugs) == "tolerated","mycelium water sale can be tolerated")
	var lw_users: Array = Events.drug_users(lw_sim)
	var lw_money: int = 0
	for p in lw_users: lw_money += lw_sim.economy.balance(p.id)
	for lw_h in range(24*3): lw_sim.step()
	var lw_after: int = 0
	for p in lw_users: lw_after += lw_sim.economy.balance(p.id)
	check(lw_users.is_empty() or lw_after < lw_money+lw_users.size()*3000,"users spend on mycelium water")
	check(Events.law_lines(lw_sim,"fr").size() == 5,"the Politics tab lists the laws")
	check(lw_sim.errors().is_empty(),"invariants after laws: "+"; ".join(lw_sim.errors()))
	finish()
