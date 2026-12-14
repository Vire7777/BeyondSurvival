extends "res://tests/test_base.gd"
const ExternalMarket = preload("res://simulation/external_market.gd")
const Simulation = preload("res://simulation/simulation.gd")

func run_test() -> void:
	var sim = Simulation.new()
	check(sim.new_game(711), "maintenance_supply_smoke:6")
	var workshop := {"id":"workshop","definition_id":"B15","level":1,"condition":100.0}
	var water := {"id":"water","definition_id":"B06","level":1,"condition":80.0}
	var forge := {"id":"forge","definition_id":"B12","level":1,"condition":100.0}
	var store := {"id":"store","definition_id":"B08","level":3,"condition":100.0}
	sim.state.map.buildings = [store,forge,workshop,water]
	var parts: int = sim.ledger.amount("R15")
	# No workshop staff: neither maintenance nor consumption.
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,1)
	check(water.condition==79.0, "maintenance_supply_smoke:15")
	check(sim.ledger.amount("R15")==parts, "maintenance_supply_smoke:16")
	sim.state.production.hours = {"workshop":16.0}
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,2)
	check(water.condition==80.0, "maintenance_supply_smoke:19")
	check(sim.ledger.amount("R15")<parts, "maintenance_supply_smoke:20")
	check(sim.state.maintenance.used>0, "maintenance_supply_smoke:21")
	check(sim.state.maintenance.used<=sim.state.maintenance.capacity, "maintenance_supply_smoke:22")
	# With no parts, available workers still cannot maintain.
	check(sim.ledger.apply({"R15":-sim.ledger.amount("R15")},"fixture"), "maintenance_supply_smoke:24")
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,3)
	check(water.condition==79.0 and sim.state.maintenance.used==0, "maintenance_supply_smoke:26")
	# Scarce parts go to the vital water service first.
	check(sim.ledger.apply({"R15":120},"fixture"), "maintenance_supply_smoke:28")
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,4)
	check(sim.state.maintenance.last.water.used==120, "maintenance_supply_smoke:30")
	check(sim.state.maintenance.last.forge.used==0, "maintenance_supply_smoke:31")
	check(sim.ledger.amount("R15")==0, "maintenance_supply_smoke:32")
	# A closed workshop cannot do maintenance, even with hours recorded.
	workshop.closed_until = 7
	check(sim.ledger.apply({"R15":1000},"fixture"), "maintenance_supply_smoke:35")
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,5)
	check(sim.state.maintenance.capacity==0 and sim.ledger.amount("R15")==1000, "maintenance_supply_smoke:37")
	workshop.closed_until = 0
	# Forge allocates one shared work budget, no free additional production.
	check(not sim.command_forge("forge",60,60,0), "maintenance_supply_smoke:40")
	check(sim.command_forge("forge",50,25,25), "maintenance_supply_smoke:41")
	forge.condition = 100.0
	for key in ["R02","R04"]:
		check(sim.ledger.apply({key:100000},"fixture"), "maintenance_supply_smoke:44")
	sim.state.production.hours = {"forge":48.0} # full nominal shift: 6 forge workers x 8 h
	sim.production.close_day(sim.ledger,5)
	var outputs: Dictionary = sim.state.production.last.forge.outputs
	check(outputs.R11==2000 and outputs.R12==1000 and outputs.R13==1000, "maintenance_supply_smoke:48")
	# Import stock is prepaid, finite and remains in transit until arrival.
	# Industrial orders need a trading post (B36) since v0.0.52q.
	sim.state.map.buildings.append({"id":"post","definition_id":"B36","level":1,"condition":100.0})
	check(sim.ledger.apply({"R15":-sim.ledger.amount("R15")},"fixture"), "maintenance_supply_smoke:50")
	sim.economy.transfer("external","public",sim.economy.balance("external"),"fixture")
	var cash: int = sim.economy.balance("public")
	# Industrial orders go to a partner bastion; a caravan brings them.
	var market: Dictionary = ExternalMarket.ensure(sim.state)
	sim.state.tick = 6*24
	ExternalMarket.daily(sim.state,sim.economy,sim.ledger)
	for partner in market.partners: partner.distance = 2 # one day, no risk
	# Parts are on sale only some cycles: this test puts some on sale at the first partner.
	if not "R15" in market.partners[0].goods: market.partners[0].goods.append("R15")
	market.partners[0].offer["R15"] = {"lots":20,"price":int(ExternalMarket.GOODS["R15"].price)}
	sim.industrial_supply.close_day(sim.production,sim.ledger,sim.economy,sim.agents,6)
	check(ExternalMarket.in_transit(sim.state,"R15")>0, "maintenance_supply_smoke:55")
	check(sim.ledger.amount("R15")==0 and sim.economy.balance("public")<cash, "maintenance_supply_smoke:57")
	var paid: int = sim.economy.balance("public")
	sim.command_industrial_import(false)
	sim.industrial_supply.close_day(sim.production,sim.ledger,sim.economy,sim.agents,7)
	check(sim.ledger.amount("R15")==0, "maintenance_supply_smoke:61")
	sim.state.tick = 7*24
	ExternalMarket.daily(sim.state,sim.economy,sim.ledger)
	check(sim.ledger.amount("R15")>0, "maintenance_supply_smoke:63")
	check(sim.economy.balance("public")==paid, "maintenance_supply_smoke:64")
	check(ExternalMarket.in_transit(sim.state,"R15")==0, "maintenance_supply_smoke:65")
	check(sim.ledger.errors().is_empty() and sim.economy.errors().is_empty() and sim.industrial_supply.errors().is_empty(), "maintenance_supply_smoke:66")
	# Migration and replay with a real unmodified map.
	var fresh = Simulation.new()
	check(fresh.new_game(711), "maintenance_supply_smoke:69")
	var old: Dictionary = fresh.snapshot()
	old.erase("maintenance")
	old.erase("industrial_supply")
	for b in old.map.buildings: b.erase("condition")
	var migrated = Simulation.new()
	check(migrated.restore(old), "maintenance_supply_smoke:75")
	check(migrated.state.maintenance.used==0 and migrated.state.industrial_supply.pending.is_empty(), "maintenance_supply_smoke:76")
	for b in migrated.state.map.buildings: check(b.condition==100.0, "maintenance_supply_smoke:77")
	print("PASS maintenance, shortage, priority, forge, prepaid imports, migration")
	finish()
