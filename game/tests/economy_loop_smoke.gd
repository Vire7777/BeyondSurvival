extends "res://tests/test_base.gd"
## Closed money loop rules (decisions of 2026-12-10).
const Simulation = preload("res://simulation/simulation.gd")

func run_test() -> void:
	var sim = Simulation.new()
	check(sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"}),"sandbox start")
	var e: Dictionary = sim.state.economy
	# No mafia or religion at start: dormant, no black market, no donations.
	for org in ["mafia","faith0","faith1","faith2","faith3","root"]:
		check(not sim.economy.active(org),"no "+org+" at start")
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
	# Adaptive tax rises while the treasury is below its opening level, never above 80 %.
	var target: int = int(e.public_target)
	var spare: int = sim.economy.balance("public")
	sim.state.economy.balances["external"] += spare
	sim.state.economy.balances["public"] = 0
	for i in range(60): sim.economy.adjust_tax_rate()
	check(is_equal_approx(sim.economy.tax_rate(),0.80),"tax capped at 80 %")
	sim.state.economy.balances["public"] = target*2
	sim.state.economy.balances["external"] -= target*2-spare
	for i in range(80): sim.economy.adjust_tax_rate()
	check(is_equal_approx(sim.economy.tax_rate(),0.15),"tax falls back to the catalogue rate")
	# Immigration needs free housing and three days of food and water.
	var room: int = sim.agents.immigration_room()
	sim.state.stocks["R06.potable"] = 0
	check(room >= 0 and sim.agents.immigration_room() == 0,"no immigration without water")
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
	# Daily aspiration cycle: up to three impossible draws, keep a too-expensive wish,
	# buy an affordable one and start again.
	const Aspirations = preload("res://simulation/aspirations.gd")
	var shopper = Simulation.new()
	shopper.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var buyer: Dictionary = {}
	for p in shopper.state.residents:
		if p.alive and int(p.age) >= 18 and p.work_id != "":
			buyer = p
			break
	var seed_rng := RandomNumberGenerator.new()
	seed_rng.seed = 5
	Aspirations.initialize(buyer,seed_rng)
	buyer.activity = "home"
	shopper.state.economy.balances[buyer.id] = 5000
	shopper.state.economy.balances["public"] -= 5000
	var before_done: int = int(buyer.aspiration.completed)
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	var status: String = str(buyer.aspiration.last_status)
	check(status in ["unavailable","cash","travel"],"the cycle stops on three misses, money or a trip (%s)" % status)
	check(status != "unavailable" or int(buyer.aspiration.misses) == 3,"three impossible draws end the day")
	check(int(buyer.aspiration.misses) <= 3,"never more than three misses in a row")
	var done_first: int = int(buyer.aspiration.completed)
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	check(status != "unavailable" or (int(buyer.aspiration.completed) == done_first and str(buyer.aspiration.dream).is_empty()),"no new draw the same day after three misses")
	check(int(buyer.aspiration.completed) >= before_done,"purchases counted")
	buyer.aspiration.dream = "gift"
	buyer.aspiration.cycle_day = int(shopper.state.tick/24)
	buyer.aspiration.misses = 0
	var reserve: int = Aspirations.reserve_for(buyer,shopper.state)
	shopper.state.economy.balances["public"] += shopper.economy.balance(buyer.id)-reserve
	shopper.state.economy.balances[buyer.id] = reserve
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	check(buyer.aspiration.dream == "gift" and buyer.aspiration.last_status == "cash","a too-expensive wish is kept while saving")
	shopper.state.economy.balances[buyer.id] = reserve+200
	shopper.state.economy.balances["public"] -= 200
	Aspirations.free_hour(buyer,shopper.state,shopper.economy,shopper.ledger,shopper.agents)
	check(buyer.aspiration.dream != "gift" or buyer.aspiration.last_status != "cash","the saved-for wish is bought once affordable")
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
	# A full 30-day start at 50 residents: nobody dies, the council keeps money.
	var fresh = Simulation.new()
	fresh.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	for h in range(24*30): fresh.step()
	check(int(fresh.state.deaths) == 0,"no death in 30 days at 50 residents (deaths: %d)" % int(fresh.state.deaths))
	check(fresh.economy.balance("public") > 0,"council not drained after 30 days")
	var fractions: int = 0
	for k in fresh.state.economy.balances: fractions += int(fresh.state.economy.balances[k]) % 100
	check(fractions == 0,"every account holds whole tokens after 30 days")
	check(fresh.errors().is_empty(),"money conserved: "+"; ".join(fresh.errors()))
	finish()
