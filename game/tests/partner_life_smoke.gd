extends "res://tests/test_base.gd"
# The partner bastions' own lives (decision 2026-12-15): prosperity, crises and their
# letters, fall (ruin, refugees, lost caravans, burned land growing back), rebirth,
# and the four pacts.
const Simulation = preload("res://simulation/simulation.gd")
const Events = preload("res://simulation/events.gd")
const Life = preload("res://simulation/partner_life.gd")
const Market = preload("res://simulation/external_market.gd")
const Region = preload("res://simulation/region_resources.gd")
const Army = preload("res://simulation/army.gd")
const WorldMap = preload("res://presentation/world_map.gd")

func setup(seed: int = 6100):
	var sim = Simulation.new()
	sim.new_game(seed,{"mode":"sandbox","population":50,"difficulty":"normal"})
	sim.command_event_choice("walk")
	for h in range(24*2): sim.step()
	Events.ensure(sim).next_day = 9999
	sim.Demands.ensure(sim.state).next_day = 9999
	Life.ensure(sim.state)
	return sim

# Opens the next partner letter and returns its id ("" if none).
func open_letter(sim) -> String:
	Events.ensure(sim).pending = {}
	var id: String = Life.next_event(sim)
	if id == "": return ""
	Events.open(sim,id,sim.day(),Events.rng_for(sim,id))
	return str(Events.pending(sim).get("id",""))

func reads_well(sim) -> bool:
	var desc: Dictionary = Events.describe(sim,"fr")
	var text: String = str(desc.title)+str(desc.body)
	for o in desc.options: text += str(o.label)
	return str(desc.body) != "" and not text.contains("{") and not text.contains("}")

func start_crisis(sim, index: int, kind: String) -> void:
	var p: Dictionary = Life.partner(sim.state,index)
	p.crisis = {"kind":kind,"start":sim.day(),"end":sim.day()+(Life.SIEGE_DAYS if kind == "siege" else Life.CRISIS_DAYS),"help":0.0,"sent":[],"portions":40,"medicine":5}
	Life.queue(sim,"partner_"+kind,index,{})

func option_ids(sim) -> Array:
	return Events.options(sim).map(func(o): return str(o.id))

func run_test() -> void:
	var sim = setup()
	var list: Array = Life.partners(sim.state)
	check(list.size() == 3 and list.all(func(p): return int(p.prosperity) >= 50 and int(p.prosperity) <= 70),"three partners, each with a prosperity")
	check(list.all(func(p): return Life.status(p) in ["stable","thriving"]),"they start stable")

	# The map draws the simulation's terrain, which matches the generated one at the start.
	var generated: Dictionary = Region.new().generate_region(int(sim.state.seed))
	var same: bool = true
	for c in generated:
		var cell: Dictionary = sim.state.region.get(Region.key(c),{})
		if not cell.is_empty() and str(cell.terrain) != str(generated[c]): same = false
	check(same,"the regional map looks the same as before at the start")

	# Prosperity drifts, and shapes the market.
	var p0: Dictionary = list[0]
	var before: int = int(p0.prosperity)
	for d in range(3,13): Life.daily(sim,d)
	check(int(p0.prosperity) != before or int(list[1].prosperity) != int(Life.partners(sim.state)[1].prosperity)+1,"prosperity moves from day to day")
	p0.prosperity = 90
	check(Market.life_lots(p0) > 1.0 and Market.life_price(p0) < 1.0,"a thriving partner sells more, a little cheaper")
	p0.prosperity = 20
	check(Life.status(p0) == "struggling" and Market.life_lots(p0) < 1.0 and Market.life_price(p0) > 1.0,"a struggling one sells less, dearer")
	p0.prosperity = 60

	# Famine: a letter, the gift.
	sim.ledger.apply({"R05.portion":400*4},"test","public")
	start_crisis(sim,0,"famine")
	check(open_letter(sim) == "partner_famine" and reads_well(sim),"a famine letter, every blank filled")
	check(option_ids(sim) == ["gift","sell","refuse"],"give, sell or refuse")
	var trust: int = int(p0.trust)
	var food: int = sim.ledger.amount("R05.portion")
	Events.resolve(sim,"gift")
	check(sim.ledger.amount("R05.portion") == food-40*Life.PORTION and int(p0.trust) == trust+15,"the gift leaves our stores and raises trust by 15")
	Life.daily(sim,13)
	check(p0.crisis.is_empty(),"the famine is over")
	var market: Dictionary = Market.ensure(sim.state)
	p0.crisis = {"kind":"famine","end":99}
	Market.refresh_offer(p0,13,RandomNumberGenerator.new())
	check(not p0.offer.has("R05.portion") and not p0.offer.has("R06.potable"),"a starving partner sells no food or water")
	p0.crisis = {}

	# Epidemic: quarantine closes the road.
	start_crisis(sim,1,"epidemic")
	check(open_letter(sim) == "partner_epidemic" and reads_well(sim),"an epidemic letter")
	Events.resolve(sim,"quarantine")
	var p1: Dictionary = Life.partner(sim.state,1)
	check(Market.closed(p1) and Market.order_from(sim.state,sim.economy,1,"R05.portion",1) == 0,"quarantine: no caravan from it")
	Life.daily(sim,14)
	for d in range(15,26): Life.daily(sim,d)
	check(not Market.closed(p1),"the road opens again after the quarantine")

	# Siege: soldiers sent away, then back.
	var sieged = setup(6101)
	var soldiers: Array = Army.soldiers(sieged)
	check(soldiers.size() >= Life.SENT_SOLDIERS,"the bastion has soldiers to send (%d)" % soldiers.size())
	var sp: Dictionary = Life.partner(sieged.state,2)
	sp.prosperity = 100
	start_crisis(sieged,2,"siege")
	check(Life.status(sp) == "besieged" and Market.closed(sp),"a besieged partner does not trade")
	check(open_letter(sieged) == "partner_siege" and reads_well(sieged) and "soldiers" in option_ids(sieged),"a siege letter offers to send soldiers")
	Events.resolve(sieged,"soldiers")
	check(Army.soldiers(sieged).size() == soldiers.size()-Life.SENT_SOLDIERS,"three soldiers leave for the siege")
	sp.crisis.help = 1.0 # the siege will hold
	Life.daily(sieged,sieged.day()+Life.SIEGE_DAYS)
	check(sp.crisis.is_empty() and not bool(sp.fallen),"the siege is lifted")
	var away: int = sieged.state.residents.filter(func(p): return p.alive and str(p.id) in soldiers.map(func(s): return str(s.id)) and p.presence == "expedition").size()
	check(away == 0,"the soldiers come home (or died there)")
	check(open_letter(sieged) == "partner_siege_end" and reads_well(sieged),"a letter says the siege was lifted")

	# Refusing a besieged ally breaks the defence pact.
	var ally = setup(6102)
	var ap: Dictionary = Life.partner(ally.state,0)
	ap.trust = 90
	check(Life.pact_blocked(ally,0,"alliance") == "pacts","the alliance needs the three pacts first")
	ally.economy.transfer("external","public",10000,"test")
	check(ally.command_pact(0,"trade") and ally.command_pact(0,"defence") and ally.command_pact(0,"welcome"),"three pacts signed")
	check(ally.command_pact(0,"alliance") and Life.allies(ally.state) == 1,"then the full alliance")
	check(Life.defence_bonus(ally) == Life.DEFENCE_BONUS*2,"an ally sends twice the help in battle")
	check(Market.life_price(ap) < 0.9 and Market.life_pay(ap) > 1.1,"allies trade at better prices")
	start_crisis(ally,0,"siege")
	open_letter(ally)
	check(Life.defence_bonus(ally) == 0,"a besieged ally cannot help")
	Events.resolve(ally,"refuse")
	check(not bool(ap.pacts.defence) and not bool(ap.pacts.alliance) and bool(ap.pacts.trade) and int(ap.trust) == 70,"refusing breaks the defence pact (and the alliance) and costs 20 trust")
	check(ally.command_end_pact(0,"trade") and not bool(ap.pacts.trade),"a pact can be ended")
	var low = setup(6103)
	check(Life.pact_blocked(low,1,"trade") == "trust","a stranger will not sign")

	# The fall: ruin, lost caravans, refugees, burned land growing back, then rebirth.
	var fall = setup(6104)
	var fp: Dictionary = Life.partner(fall.state,1)
	var fc := Vector2i(int(fp.coord[0]),int(fp.coord[1]))
	var fm: Dictionary = Market.ensure(fall.state)
	fall.economy.transfer("external","public",100000,"test")
	var key: String = fp.offer.keys()[0] if not fp.offer.is_empty() else ""
	if key != "": Market.order_from(fall.state,fall.economy,1,key,1)
	var caravans: int = fm.caravans.filter(func(c): return int(c.partner) == 1).size()
	var ring: int = 0
	var region := Region.new()
	for k in fall.state.region:
		var c: Vector2i = Life.coord_of(str(k))
		if region.hex_distance(c-fc) == 1 and str(fall.state.region[k].terrain) in ["burned_plains","burned_forest"]: ring += 1
	var people: int = fall.state.residents.filter(func(p): return p.alive).size()
	fp.prosperity = 0
	Life.fall(fall,1,fall.day(),"decline",Life.rng(fall,"test"))
	check(bool(fp.fallen) and Life.status(fp) == "fallen" and fp.offer.is_empty(),"a partner at nothing falls and leaves the trade")
	check(str(fall.state.region[Region.key(fc)].terrain) == "ruined_building","its hex becomes a ruin")
	check(fm.caravans.filter(func(c): return int(c.partner) == 1).is_empty(),"its caravans are lost (%d)" % caravans)
	check(fp.regrow.size() == ring and ring > 0,"its burned ring will grow back (%d hexes)" % ring)
	check(open_letter(fall) == "partner_fallen" and reads_well(fall),"its fall comes by letter")
	Events.resolve(fall,"accept")
	check(fall.state.residents.filter(func(p): return p.alive).size() > people,"its survivors come in")
	var view := WorldMap.new()
	view.set_region(fall.state.region,fall.day())
	view.debug_reveal_all = true
	check(view.visible_terrain(fc) == "ruined_building","the map shows the ruin")
	view.free()
	var start: int = fall.day()+1
	var reborn_trust: int = -1
	for d in range(start,start+Life.REGROW[1]+1):
		Life.daily(fall,d)
		if reborn_trust < 0 and not bool(fp.fallen): reborn_trust = int(fp.trust)
	var burned: int = 0
	for k in fall.state.region:
		var c: Vector2i = Life.coord_of(str(k))
		if region.hex_distance(c-fc) == 1 and region.hex_distance(c) > 1 and str(fall.state.region[k].terrain) in ["burned_plains","burned_forest"]: burned += 1
	check(burned == 0,"the burned land has become plains and forests again")
	for d in range(start+Life.REGROW[1]+1,start+Life.REBIRTH[1]+2):
		Life.daily(fall,d)
		if reborn_trust < 0 and not bool(fp.fallen): reborn_trust = int(fp.trust)
	check(not bool(fp.fallen) and reborn_trust == 5,"survivors raise a bastion again, at low trust")
	var site := Vector2i(int(fp.coord[0]),int(fp.coord[1]))
	check(str(fall.state.region[Region.key(site)].terrain) == "partner_bastion","it stands on the map again")
	var letter: String = ""
	while letter != "partner_reborn" and not Life.ensure(fall.state).queue.is_empty(): letter = open_letter(fall)
	check(letter == "partner_reborn" and reads_well(fall),"a letter tells of its rebirth")
	check(fall.errors().is_empty(),"the state stays valid: %s" % str(fall.errors()))

	# A long played game: crises come by themselves and the state stays sound.
	var long = Simulation.new()
	long.new_game(6110,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var seen: Dictionary = {}
	for h in range(24*60):
		var p: Dictionary = Events.pending(long)
		if not p.is_empty():
			seen[str(p.id)] = true
			var choices: Array = Events.options(long)
			Events.resolve(long,"hold" if str(p.id) == "election_day" else str(choices[choices.size()-1].id))
		if not long.step() and str(long.state.status) != "active": break
	check(seen.keys().any(func(k): return str(k).begins_with("partner_")) or Life.partners(long.state).any(func(x): return not x.crisis.is_empty() or bool(x.fallen)),"in 60 days, a partner lives through a crisis")
	check(long.errors().is_empty(),"the state stays valid: %s" % str(long.errors()))
	finish()
