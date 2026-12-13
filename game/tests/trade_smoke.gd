extends "res://tests/test_base.gd"
## Trade screen (decision 2026-12-13): order from a partner, sell to a partner, buy
## from the smugglers, switch automatic trade off; and the screen that drives it.
const Sim = preload("res://simulation/simulation.gd")
const Market = preload("res://simulation/external_market.gd")
const UI = preload("res://presentation/bastion_ui.gd")

func add_building(sim, id: String, definition: String) -> void:
	var b: Dictionary = sim.state.map.buildings[0].duplicate(true)
	b.id = id
	b.definition_id = definition
	b.erase("closed_until")
	sim.state.map.buildings.append(b)

func first_offer(market: Dictionary) -> Array:
	for i in market.partners.size():
		for key in market.partners[i].offer:
			if int(market.partners[i].offer[key].lots) >= 2: return [i,key]
	return []

func run_test() -> void:
	call_deferred("run")

func run() -> void:
	var sim = Sim.new()
	sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var market: Dictionary = Market.ensure(sim.state)
	Market.daily(sim.state,sim.economy,sim.ledger)
	var pick: Array = first_offer(market)
	check(not pick.is_empty(),"partners have offers")
	# --- No trading post, no trade -----------------------------------------------------
	if not sim.agents.building_for("B36").is_empty():
		for b in sim.state.map.buildings:
			if b.definition_id == "B36": b.closed_until = 9999
	check(sim.command_trade_buy(pick[0],pick[1],1) == 0,"no open trading post: no order")
	for b in sim.state.map.buildings:
		if b.definition_id == "B36": b.erase("closed_until")
	if sim.agents.building_for("B36").is_empty(): add_building(sim,"test_post","B36")
	check(sim.trading_post_open(),"trading post open")
	# --- Buying from a partner -------------------------------------------------------------
	var offer: Dictionary = market.partners[pick[0]].offer[pick[1]]
	var lots_before: int = int(offer.lots)
	var money_before: int = sim.economy.balance("public")
	var caravans_before: int = market.caravans.size()
	check(sim.command_trade_buy(pick[0],pick[1],2) == 2,"two lots ordered")
	check(sim.economy.balance("public") == money_before-2*int(offer.price),"paid at once")
	check(int(offer.lots) == lots_before-2,"the offer shrinks")
	check(market.caravans.size() == caravans_before+1 and int(market.caravans.back().partner) == pick[0],"a caravan from that partner")
	check(sim.command_trade_buy(pick[0],pick[1],999) == lots_before-2,"cannot order more than the offer")
	# --- Selling to a partner --------------------------------------------------------------
	sim.ledger.apply({"R01":10000},"test","public")
	var wood: int = sim.ledger.amount("R01")
	check(sim.command_trade_sell(pick[0],"R01",4) == 4,"four units of wood sent")
	check(sim.ledger.amount("R01") == wood-4000,"the goods leave now")
	check(market.caravans.back().kind == "sell" and int(market.caravans.back().value) == 4*Market.export_price(market.partners[pick[0]],"R01"),"paid at the partner's price on arrival")
	check(sim.command_trade_sell(pick[0],"R01",99999) == int(sim.ledger.amount("R01")/1000) or sim.ledger.amount("R01") < 1000,"cannot sell more than the stock")
	sim.ledger.apply({"R21":2000},"test","public")
	check(sim.command_trade_sell(pick[0],"R21",1) == 1,"relics can be sold")
	# --- Smugglers --------------------------------------------------------------------------
	check(sim.command_smuggler_buy("R15",1) == 0,"no den: no smugglers")
	add_building(sim,"test_den","B28")
	var mafia_before: int = sim.economy.balance("mafia")
	money_before = sim.economy.balance("public")
	var parts: int = sim.ledger.amount("R15")
	var price: int = Market.smuggler_lot_price(sim.state,"R15")
	check(price >= int(Market.GOODS["R15"].price*1.5) and price <= int(Market.GOODS["R15"].price*2.0)+100,"smugglers charge 1.5 to 2 times")
	check(sim.command_smuggler_buy("R15",2) == 2,"two lots bought from the smugglers")
	check(sim.ledger.amount("R15") == parts+2*int(Market.GOODS["R15"].unit),"delivered at once")
	check(sim.economy.balance("public") == money_before-2*price,"the Council pays the full price")
	check(sim.economy.balance("mafia") == mafia_before+2*price-2*Market.whole(float(Market.GOODS["R15"].price)*Market.SMUGGLER_COST),"the mafia keeps its margin")
	# --- Automatic trade can be switched off -------------------------------------------------
	for kind in Market.AUTO:
		check(Market.auto_enabled(sim.state,kind),kind+" on by default")
		check(sim.command_trade_auto(kind,false) and not Market.auto_enabled(sim.state,kind),kind+" switched off")
	check(not bool(sim.state.industrial_supply.enabled),"industrial imports follow the switch")
	sim.ledger.apply({"R05.portion":-sim.ledger.amount("R05.portion")},"test","public")
	caravans_before = market.caravans.size()
	sim.economy.import_essentials(sim.agents,sim.ledger)
	check(market.caravans.size() == caravans_before,"no emergency import when switched off")
	sim.command_trade_auto("essentials",true)
	sim.economy.transfer("external","public",500000,"test")
	market.caravans.clear() # nothing already on its way
	caravans_before = 0
	sim.economy.import_essentials(sim.agents,sim.ledger)
	check(market.caravans.size() > caravans_before,"emergency import back on")
	var issues: Array = sim.errors().filter(func(e): return not str(e).contains("footprint test_"))
	check(issues.is_empty(),"no state errors: "+str(issues))

	# --- The screen ---------------------------------------------------------------------------
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	await process_frame
	var ui_sim = Sim.new()
	ui_sim.new_game(2026,{"mode":"sandbox","population":50,"difficulty":"normal"})
	add_building(ui_sim,"test_post","B36")
	main.enter_game(ui_sim)
	await process_frame
	main.management.open_economy(2)
	main.update_economy()
	await process_frame
	var m = main.management
	check(m.actions.buy.disabled,"nothing to order before choosing")
	var ui_market: Dictionary = Market.ensure(ui_sim.state)
	Market.daily(ui_sim.state,ui_sim.economy,ui_sim.ledger)
	var ui_pick: Array = first_offer(ui_market)
	UI.select(m.tables.trade,str(ui_pick[0]))
	m.refresh_trade()
	UI.select(m.tables.offer,str(ui_pick[1]))
	m.refresh_trade()
	check(not m.actions.buy.disabled,"order button enabled for a partner's good")
	check(m.summaries.buy.text.contains("Arrivée"),"the order shows journey and risk")
	var ui_lots: int = int(ui_market.partners[ui_pick[0]].offer[ui_pick[1]].lots)
	m.actions.buy.emit_signal("pressed")
	check(int(ui_market.partners[ui_pick[0]].offer[ui_pick[1]].lots) == ui_lots-1,"pressing Order buys one lot")
	check(m.trade_inputs.sell_good.get_item_text(0) != "R05.raw","goods have readable names")
	check(m.actions.smuggle.disabled and m.summaries.smuggle.text.contains("B28"),"no den: smugglers unavailable")
	m.trade_inputs.auto_retail.button_pressed = false
	check(not Market.auto_enabled(ui_sim.state,"retail"),"the switch turns automatic retail imports off")
	finish()
