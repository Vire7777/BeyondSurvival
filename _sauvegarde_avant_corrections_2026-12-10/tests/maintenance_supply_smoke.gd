extends SceneTree
const Simulation = preload("res://simulation/simulation.gd")

func _initialize() -> void:
	var sim = Simulation.new()
	assert(sim.new_game(711))
	var workshop := {"id":"workshop","definition_id":"B15","level":1,"condition":100.0}
	var water := {"id":"water","definition_id":"B06","level":1,"condition":80.0}
	var forge := {"id":"forge","definition_id":"B12","level":1,"condition":100.0}
	var store := {"id":"store","definition_id":"B08","level":3,"condition":100.0}
	sim.state.map.buildings = [store,forge,workshop,water]
	var parts: int = sim.ledger.amount("R15")
	# No workshop staff: neither maintenance nor consumption.
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,1)
	assert(water.condition==79.0)
	assert(sim.ledger.amount("R15")==parts)
	sim.state.production.hours = {"workshop":16.0}
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,2)
	assert(water.condition==80.0)
	assert(sim.ledger.amount("R15")<parts)
	assert(sim.state.maintenance.used>0)
	assert(sim.state.maintenance.used<=sim.state.maintenance.capacity)
	# With no parts, available workers still cannot maintain.
	assert(sim.ledger.apply({"R15":-sim.ledger.amount("R15")},"fixture"))
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,3)
	assert(water.condition==79.0 and sim.state.maintenance.used==0)
	# Scarce parts go to the vital water service first.
	assert(sim.ledger.apply({"R15":120},"fixture"))
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,4)
	assert(sim.state.maintenance.last.water.used==120)
	assert(sim.state.maintenance.last.forge.used==0)
	assert(sim.ledger.amount("R15")==0)
	# A closed workshop cannot do maintenance, even with hours recorded.
	workshop.closed_until = 7
	assert(sim.ledger.apply({"R15":1000},"fixture"))
	sim.maintenance.close_day(sim.production,sim.ledger,sim.economy,5)
	assert(sim.state.maintenance.capacity==0 and sim.ledger.amount("R15")==1000)
	workshop.closed_until = 0
	# Forge allocates one shared work budget, no free additional production.
	assert(not sim.command_forge("forge",60,60,0))
	assert(sim.command_forge("forge",50,25,25))
	forge.condition = 100.0
	for key in ["R02","R04"]:
		assert(sim.ledger.apply({key:100000},"fixture"))
	sim.state.production.hours = {"forge":16.0}
	sim.production.close_day(sim.ledger,5)
	var outputs: Dictionary = sim.state.production.last.forge.outputs
	assert(outputs.R11==2000 and outputs.R12==1000 and outputs.R13==1000)
	# Import stock is prepaid, finite and remains in transit until arrival.
	assert(sim.ledger.apply({"R15":-sim.ledger.amount("R15")},"fixture"))
	sim.economy.transfer("external","public",sim.economy.balance("external"),"fixture")
	var cash: int = sim.economy.balance("public")
	var foreign: int = sim.state.industrial_supply.external.R15
	sim.industrial_supply.close_day(sim.production,sim.ledger,sim.economy,sim.agents,6)
	assert(sim.state.industrial_supply.pending.size()>0)
	assert(sim.state.industrial_supply.external.R15<foreign)
	assert(sim.ledger.amount("R15")==0 and sim.economy.balance("public")<cash)
	var paid: int = sim.economy.balance("public")
	sim.command_industrial_import(false)
	sim.industrial_supply.close_day(sim.production,sim.ledger,sim.economy,sim.agents,7)
	assert(sim.ledger.amount("R15")==0)
	sim.industrial_supply.close_day(sim.production,sim.ledger,sim.economy,sim.agents,8)
	assert(sim.ledger.amount("R15")>0)
	assert(sim.economy.balance("public")==paid)
	assert(sim.state.industrial_supply.pending.is_empty())
	assert(sim.ledger.errors().is_empty() and sim.economy.errors().is_empty() and sim.industrial_supply.errors().is_empty())
	# Migration and replay with a real unmodified map.
	var fresh = Simulation.new()
	assert(fresh.new_game(711))
	var old: Dictionary = fresh.snapshot()
	old.erase("maintenance")
	old.erase("industrial_supply")
	for b in old.map.buildings: b.erase("condition")
	var migrated = Simulation.new()
	assert(migrated.restore(old))
	assert(migrated.state.maintenance.used==0 and migrated.state.industrial_supply.pending.is_empty())
	for b in migrated.state.map.buildings: assert(b.condition==100.0)
	print("PASS maintenance, shortage, priority, forge, prepaid imports, migration")
	quit()
