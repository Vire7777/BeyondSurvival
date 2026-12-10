extends "res://tests/test_base.gd"
const Simulation = preload("res://simulation/simulation.gd")
func run_test() -> void:
	var sim = Simulation.new()
	if not sim.new_game(711):
		quit(1)
		return
	var e = sim.economy
	var hh: String = sim.state.households[0].id
	var before: int = e.balance(hh)
	var paid: int = e.transfer(hh,"mafia",100,"test")
	check(e.balance(hh)==before-paid, "economy_smoke:12")
	check(e.errors().is_empty(), "economy_smoke:13")
	check(e.policy("mafia",0,50), "economy_smoke:14")
	check(e.policy("faith0",4,0), "economy_smoke:15")
	check(not e.policy("mafia",0,51), "economy_smoke:16")
	for i in range(72):
		sim.step()
		check(sim.errors().is_empty(), "economy_smoke:19")
	var restored = Simulation.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(sim.snapshot()))), "economy_smoke:21")
	check(restored.economy.errors().is_empty(), "economy_smoke:22")
	print("Economy smoke complete")
	finish()
