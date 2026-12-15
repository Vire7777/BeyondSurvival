extends "res://tests/test_base.gd"
## Army and combat (decisions 2026-12-13): soldiers, training, armoury, recruiting,
## the militia (far weaker than soldiers) and the battle in three phases.
const Sim = preload("res://simulation/simulation.gd")
const Army = preload("res://simulation/army.gd")
const Burners = preload("res://simulation/burners.gd")
const Politics = preload("res://simulation/events_politics.gd")

func fresh(seed: int):
	var sim = Sim.new()
	sim.new_game(seed,{"mode":"sandbox","population":50,"difficulty":"normal"})
	return sim

func add_building(sim, id: String, definition: String, level: int = 1) -> Dictionary:
	var b: Dictionary = sim.state.map.buildings[0].duplicate(true)
	b.id = id
	b.definition_id = definition
	b.level = level
	b.condition = 100.0
	b.erase("closed_until")
	sim.state.map.buildings.append(b)
	return b

func make_soldiers(sim, post: Dictionary, count: int) -> Array:
	var list: Array = []
	for p in sim.state.residents:
		if list.size() >= count: break
		if p.alive and int(p.age) >= 18 and p.occupation_id != "guard":
			p.occupation_id = "guard"
			p.work_id = post.id
			list.append(p)
	return list

func clear_army(sim) -> void:
	for p in Army.soldiers(sim):
		p.occupation_id = "unemployed"
		p.work_id = ""
	for b in sim.state.map.buildings.duplicate():
		if str(b.definition_id) in Army.FORTIFICATIONS:
			for parcel in sim.state.map.parcels:
				if parcel.building_id == b.id: parcel.building_id = ""
			sim.state.map.buildings.erase(b)

func run_test() -> void:
	# --- The start: a gate and at least four guards ------------------------------------------
	for pop in [50,75,100]:
		var start = Sim.new()
		start.new_game(720+pop,{"mode":"sandbox","population":pop,"difficulty":"normal"})
		var gates: int = start.state.map.buildings.filter(func(b): return str(b.definition_id) == "B04").size()
		check(gates == 1,"%d residents: the bastion starts with its gate" % pop)
		check(Army.soldiers(start).size() >= 4,"%d residents: at least four guards at the gate" % pop)
		var vital_ok: bool = true
		for b in start.state.map.buildings:
			if str(b.definition_id) in Army.VITAL and start.agents.vacant_total(b) > 0: vital_ok = false
		check(vital_ok,"%d residents: the guards are not taken from vital posts" % pop)
	# --- Soldiers, training and armoury -----------------------------------------------------
	var sim = fresh(712)
	clear_army(sim)
	check(Army.defence(sim) == 0,"no walls, no soldiers: no defence")
	var post: Dictionary = add_building(sim,"test_barracks","B21")
	var men: Array = make_soldiers(sim,post,4)
	var p: Dictionary = men[0]
	p.profession_hours = {}
	var raw: float = Army.soldier_force(sim,p)
	check(is_equal_approx(raw,3.0*0.6),"an untrained soldier: force 1.8")
	p.profession_hours = {"guard":800}
	check(is_equal_approx(Army.soldier_force(sim,p),3.0*1.5),"training raises a soldier to 4.5")
	check(is_equal_approx(Army.soldier_force(sim,p,{"weapon":true,"armour":true}),3.0*1.5*1.5*1.25),"weapon and armour: half again and a quarter again")
	sim.ledger.apply({Army.WEAPONS:2000,Army.ARMOUR:1000},"test","public")
	var kit: Dictionary = Army.equipment(sim)
	var armed: int = 0
	var armoured: int = 0
	for id in kit:
		if kit[id].weapon: armed += 1
		if kit[id].armour: armoured += 1
	check(armed == 2 and armoured == 1,"the armoury is shared out: 2 weapons, 1 armour")
	check(Army.fortifications(sim) == 4,"a barracks adds 4 to the fortifications")
	check(Army.defence(sim) == 4+int(round(Army.army_force(sim))),"defence = walls + army")
	check(Burners.defence(sim) == Army.defence(sim),"the Burners face the same defence")

	# --- The militia is far weaker than soldiers -------------------------------------------
	check(Army.MILITIA < 3.0*0.6,"a militiaman is weaker than the greenest soldier")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var without: Dictionary = Army.battle(sim,20,"crocheuses",60,rng)
	check(int(without.militia) == 0,"no militia unless ordered")
	sim.command_militia(true)
	rng.seed = 1
	var with: Dictionary = Army.battle(sim,21,"crocheuses",60,rng)
	check(int(with.militia) > 10 and int(with.defence) > int(without.defence),"the militia adds its weight")
	check(int(with.militia_force) < int(with.militia)*1,"the militia's force is half a point each")
	var worker: Dictionary = {}
	for q in sim.state.residents:
		if q.alive and q.work_id != "" and q.occupation_id != "guard" and int(q.age) >= 18 and int(q.health) >= 60:
			worker = q
			break
	var works: bool = false
	for hour in range(24):
		if str(sim.agents.plan(worker,hour,21).activity) == "work": works = true
	check(not works,"on a militia day the workshops stand still")

	# --- The three phases --------------------------------------------------------------------
	sim = fresh(713)
	clear_army(sim)
	add_building(sim,"t1","B22",3)
	add_building(sim,"t2","B04",2)
	rng.seed = 2
	var report: Dictionary = Army.battle(sim,30,"crocheuses",50,rng)
	check(int(report.fortifications) == 28,"towers and gate counted by level")
	check(int(report.reaching) < 50 and int(report.reaching) >= int(50*(1.0-Army.WALL_CAP)),"the walls blunt the attack, at most 60 %%")
	rng.seed = 3
	var huge: Dictionary = Army.battle(sim,31,"crocheuses",10000,rng)
	check(int(huge.reaching) == int(round(10000*(1.0-28.0/10028.0))),"a huge attack is barely blunted")
	check(str(huge.outcome) == "overrun" and int(huge.damage) >= 15,"overrun: gate and wall badly damaged")
	check(Army.ensure(sim.state).reports.size() == 2,"every battle is reported")

	# --- The Burners and the Crocheuses -------------------------------------------------------
	sim = fresh(714)
	clear_army(sim)
	Burners.ensure(sim.state)
	Burners.assault(sim,60,RandomNumberGenerator.new())
	check(str(sim.state.status) == "defeat" and str(sim.state.defeat_reason) == "burners","no defence: the Burners take the bastion")
	sim = fresh(715)
	clear_army(sim)
	Burners.ensure(sim.state)
	var fort: Dictionary = add_building(sim,"fort","B22",3)
	var guards: Array = make_soldiers(sim,fort,12)
	for g in guards: g.profession_hours = {"guard":800}
	sim.ledger.apply({Army.WEAPONS:12000,Army.ARMOUR:12000},"test","public")
	Burners.assault(sim,30,RandomNumberGenerator.new())
	check(str(sim.state.status) == "active","a trained and equipped garrison holds")
	var last: Dictionary = sim.state.burners.assaults.back()
	check(str(last.outcome) == "repelled" and int(sim.state.burners.relation) == 30,"the Burners are repelled")
	sim = fresh(716)
	clear_army(sim)
	var alive_before: int = sim.state.residents.filter(func(q): return q.alive).size()
	var raid: Dictionary = Politics.crocheuse_raid(sim,40,5,0)
	check(str(raid.outcome) == "overrun" and str(sim.state.status) == "active","Crocheuses over the walls: the run goes on")
	check(sim.state.residents.filter(func(q): return q.alive).size() < alive_before,"and the bastion is decimated")

	# --- Recruiting ----------------------------------------------------------------------------
	sim = fresh(717)
	clear_army(sim)
	add_building(sim,"new_tower","B22")
	var open: int = Army.open_posts(sim)
	check(open == 5,"a tower opens 5 guard posts (%d)" % open)
	var vital_before: Dictionary = {}
	for q in sim.state.residents:
		if q.alive and q.work_id != "": vital_before[q.id] = str(sim.agents.building_by_id(q.work_id).get("definition_id",""))
	# Only the unemployed can be recruited (2026-12-15): first nobody, then three.
	var idle: Array = Army.unemployed(sim)
	for q in idle: q.work_id = "x"
	check(Army.recruitable(sim) == 0 and sim.command_recruit(3) == 0,"no unemployed: nobody can be recruited")
	for q in idle: q.work_id = ""
	var freed: int = idle.size()
	for q in sim.state.residents:
		if freed >= 3: break
		if q.alive and q.presence == "resident" and int(q.age) >= 18 and q.work_id != "" and not vital_before.get(q.id,"") in Army.VITAL+Army.GUARD_BUILDINGS:
			if sim.dismiss_worker(q.id): freed += 1
	var jobless: int = Army.unemployed(sim).size()
	check(Army.recruitable(sim) == mini(5,jobless),"recruitable = fewer of open posts and unemployed (%d)" % Army.recruitable(sim))
	check(sim.command_recruit(3) == 3,"three recruits")
	var recruits: Array = Army.soldiers(sim)
	check(recruits.size() == 3,"they serve in the tower")
	for q in recruits:
		check(vital_before.get(q.id,"") == "" or not vital_before.get(q.id,"") in Army.VITAL,"a recruit never comes from a vital job")
	check(Army.open_posts(sim) == 2,"two posts left")
	var left: int = Army.unemployed(sim).size()
	check(sim.command_recruit(10) == mini(2,left),"never more recruits than posts or unemployed")

	# --- The militia costs a little opinion while it is ordered (2026-12-15) ------------------
	sim = fresh(718)
	var pool: Array = Army.militia_pool(sim)
	var before: int = 0
	for q in pool: before += int(q.support)
	sim.command_militia(true)
	for i in range(8): Army.daily(sim)
	var after: int = 0
	for q in pool: after += int(q.support)
	check(after < before,"eight days of militia orders lower opinion (%d -> %d)" % [before,after])
	check(before-after <= pool.size()*2+1,"but only a little (%d points for %d adults)" % [before-after,pool.size()])
	sim.command_militia(false)
	var calm: int = 0
	for q in pool: calm += int(q.support)
	for i in range(8): Army.daily(sim)
	var calm_after: int = 0
	for q in pool: calm_after += int(q.support)
	check(calm_after == calm,"without militia orders, no such loss")
	var issues: Array = sim.errors().filter(func(e): return not str(e).contains("footprint"))
	check(issues.is_empty(),"no state errors: "+str(issues))
	finish()
