extends "res://tests/test_base.gd"
## A saved and reloaded game must continue exactly like the uninterrupted game,
## including fractional production and an expedition in progress.
const Simulation = preload("res://simulation/simulation.gd")
const Expeditions = preload("res://simulation/expeditions.gd")

# Structural comparison; decimals may differ in the last digits after a JSON round trip
# (e.g. 28.800000000000026 vs 28.80000000000003), which is not a gameplay divergence.
func differences(a, b, path: String, out: Array) -> void:
	if out.size() >= 5: return
	if a is Dictionary and b is Dictionary:
		if a.size() != b.size(): out.append(path+" keys %d vs %d" % [a.size(),b.size()])
		for k in a:
			if not b.has(k): out.append(path+"/"+str(k)+" missing")
			else: differences(a[k],b[k],path+"/"+str(k),out)
	elif a is Array and b is Array:
		if a.size() != b.size():
			out.append(path+" size %d vs %d" % [a.size(),b.size()])
			return
		for i in range(a.size()): differences(a[i],b[i],path+"["+str(i)+"]",out)
	elif typeof(a) in [TYPE_INT,TYPE_FLOAT] and typeof(b) in [TYPE_INT,TYPE_FLOAT]:
		if absf(float(a)-float(b)) > 1e-9*maxf(1.0,absf(float(a))): out.append(path+": "+str(a)+" vs "+str(b))
	elif str(a) != str(b):
		out.append(path+": "+str(a)+" vs "+str(b))

func normalized(data: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(data,"",true,true))

func run_test() -> void:
	var sim = Simulation.new()
	check(sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"}),"sandbox start")
	for i in range(24*3+5): sim.step()
	# Launch a harvest on a known neighbouring cell, then save while it is under way.
	var launched: bool = false
	for coord in [Vector2i(1,0),Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(0,-1),Vector2i(1,-1)]:
		var cell: Dictionary = sim.state.region.get(sim.region_model.key(coord),{})
		if cell.is_empty() or cell.report.is_empty(): continue
		if Expeditions.launch(sim,coord,"harvest",[],2,0):
			launched = true
			break
	check(launched,"expedition launched before saving")
	for i in range(3): sim.step()
	var restored = Simulation.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(sim.snapshot(),"",true,true))),"restore: "+restored.last_error)
	var diverged_at: int = -1
	for hour in range(24*5):
		sim.step()
		restored.step()
		if diverged_at >= 0: continue
		var found: Array = []
		differences(normalized(sim.snapshot()),normalized(restored.snapshot()),"",found)
		if not found.is_empty():
			diverged_at = hour+1
			for line in found: printerr("  divergence ",line)
	check(diverged_at < 0,"reloaded game matches uninterrupted game over 5 days (first divergence at hour %d)" % diverged_at)
	check(int(sim.state.expeditions.completed.size()) > 0,"the saved expedition returned during the comparison")
	finish()
