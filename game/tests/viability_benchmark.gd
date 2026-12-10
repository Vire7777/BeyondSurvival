extends SceneTree
# Uses normal public construction commands; no fixture money, stocks or staff.
const Simulation = preload("res://simulation/simulation.gd")
const PROFILES = {"abandon":[],"survival":["B06","B07","B09","B10","B09","B10","B15","B08"],"economy":["B14","B13","B15","B06","B07","B09","B10","B09","B10","B08"],"balanced":["B06","B07","B09","B10","B14","B09","B10","B15","B17","B08"]}

func _initialize() -> void:
	print("profile,population,seed,day,status,alive,food_quarters,water_l,raw_food_g,public_cents,short_meals,storage_used,storage_capacity,builds")
	for population in [50,75,100]:
		for seed in [711,712,713]:
			for profile in PROFILES:
				if not run_case(profile,population,seed):
					quit(1)
					return
	quit(0)

func run_case(profile: String, population: int, seed: int) -> bool:
	var sim = Simulation.new()
	if not sim.new_game(seed,{"mode":"sandbox","population":population,"difficulty":"normal"}): return false
	var queue: Array = PROFILES[profile].duplicate()
	# Existing opening buildings count toward the plan, including duplicates.
	for b in sim.state.map.buildings:
		if b.definition_id in queue: queue.erase(b.definition_id)
	var builds: int = 0
	while sim.day() <= 50 and sim.state.status == "active":
		if sim.hour() == 6 and not queue.is_empty():
			for parcel in sim.state.map.parcels:
				if sim.can_construct_at(queue[0],str(parcel.id)):
					if not sim.construct(queue[0],str(parcel.id)).is_empty():
						queue.pop_front()
						builds += 1
					break
		sim.step()
		var issues: Array = sim.errors()
		if not issues.is_empty():
			printerr("FAIL ",profile," ",population," ",seed," ",issues)
			return false
		if sim.hour() == 0 or sim.state.status != "active":
			print("%s,%d,%d,%d,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d" % [profile,population,seed,sim.day()-1 if sim.hour()==0 else sim.day(),sim.state.status,sim.overview().alive,sim.ledger.amount("R05.portion"),sim.ledger.amount("R06.potable"),sim.ledger.amount("R05.raw"),sim.economy.balance("public"),sim.state.last_daily_shortage if sim.hour()==0 else sim.state.daily_shortage,sim.ledger.storage_used(),sim.ledger.storage_capacity(),builds])
	return true
