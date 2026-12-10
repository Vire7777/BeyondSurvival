extends SceneTree
# Diagnostic only: a no-intervention run, not a balance acceptance test.
const Simulation = preload("res://simulation/simulation.gd")
func _initialize() -> void:
	print("population,seed,day,status,alive,public_tokens,parts,mean_condition,deliveries,pending")
	for population in [50,75,100]:
		for seed in [711,712,713]:
			var sim = Simulation.new()
			if not sim.new_game(seed,{"mode":"sandbox","population":population,"difficulty":"normal"}):
				quit(1)
				return
			while sim.day()<51 and sim.state.status=="active":
				sim.step()
				if not sim.errors().is_empty():
					printerr(sim.errors())
					quit(1)
					return
			var total: float = 0.0
			for b in sim.state.map.buildings: total += float(b.get("condition",100))
			var delivered: int = 0
			for qty in sim.state.industrial_supply.delivered_total.values(): delivered += int(qty)
			print("%d,%d,%d,%s,%d,%.2f,%.3f,%.2f,%.3f,%d" % [population,seed,sim.day()-1 if sim.day()==51 else sim.day(),sim.state.status,sim.overview().alive,sim.economy.balance("public")/100.0,sim.ledger.amount("R15")/1000.0,total/maxi(1,sim.state.map.buildings.size()),delivered/1000.0,sim.state.industrial_supply.pending.size()])
	quit()
