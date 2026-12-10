extends SceneTree
const Simulation = preload("res://simulation/simulation.gd")
func _initialize() -> void:
	var sim = Simulation.new()
	if not sim.new_game(711):
		quit(1)
		return
	var e = sim.economy
	var hh: String = sim.state.households[0].id
	var before: int = e.balance(hh)
	var paid: int = e.transfer(hh,"mafia",100,"test")
	assert(e.balance(hh)==before-paid)
	assert(e.errors().is_empty())
	assert(e.policy("mafia",0,50))
	assert(e.policy("faith0",4,0))
	assert(not e.policy("mafia",0,51))
	for i in range(72):
		sim.step()
		assert(sim.errors().is_empty())
	var restored = Simulation.new()
	assert(restored.restore(JSON.parse_string(JSON.stringify(sim.snapshot()))))
	assert(restored.economy.errors().is_empty())
	print("Economy smoke complete")
	quit()
