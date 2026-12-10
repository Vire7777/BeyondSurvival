extends SceneTree
const Mastery = preload("res://simulation/mastery.gd")
const Simulation = preload("res://simulation/simulation.gd")
func _initialize() -> void:
	var p = {"profession_hours":{"guard":80,"medic":200,"scout":800}}
	assert(Mastery.percent(p,"guard")==20)
	assert(Mastery.percent(p,"medic")==40)
	assert(Mastery.percent(p,"scout")==100)
	assert(Mastery.percent({"profession_hours":{"guard":360}},"guard")==60)
	assert(Mastery.percent({"profession_hours":{"guard":560}},"guard")==80)
	Mastery.learn(p,"guard")
	assert(Mastery.hours(p,"guard")==81)
	assert(Mastery.hours(p,"medic")==200)
	var sim = Simulation.new()
	assert(sim.new_game(711))
	var signatures: Dictionary = {}
	for citizen in sim.state.residents:
		if int(citizen.age)>=18:
			assert(not citizen.profession_hours.is_empty())
			signatures[JSON.stringify(citizen.profession_hours)] = true
	assert(signatures.size()>5)
	var candidates = [{"id":"a","profession_hours":{"scout":800,"medic":200}},{"id":"b","profession_hours":{"medic":560}}]
	var a: Dictionary = candidates[0]
	var b: Dictionary = candidates[1]
	sim.agents.match_vacancies(candidates,[{"id":"clinic","job":"medic"},{"id":"yard","job":"scout"}])
	assert(a.work_id=="yard" and b.work_id=="clinic")
	var fallback = [{"profession_hours":{"scout":800,"medic":200}}]
	var f: Dictionary = fallback[0]
	sim.agents.match_vacancies(fallback,[{"id":"clinic","job":"medic"}])
	assert(f.work_id=="clinic")
	var employed: Dictionary = {}
	for citizen in sim.state.residents:
		if citizen.id!=sim.state.leader_id and citizen.work_id!="":
			employed=citizen
			break
	assert(not employed.is_empty())
	var old: String = employed.work_id
	var role: String = employed.occupation_id
	var prior_activity: String = employed.activity
	var prior_inside: String = employed.inside_id
	employed.profession_hours[Mastery.domain(role)] = 80
	employed.activity = "work"
	employed.inside_id = ""
	sim.production.record([employed],sim.agents,1)
	assert(Mastery.hours(employed,role)==80)
	employed.inside_id = old
	sim.production.record([employed],sim.agents,1)
	assert(Mastery.hours(employed,role)==81)
	employed.inside_id = prior_inside
	employed.activity = prior_activity
	sim.agents.reconcile()
	assert(employed.work_id==old)
	assert(sim.dismiss_worker(employed.id))
	assert(employed.work_id=="")
	assert(not sim.dismiss_worker(sim.state.leader_id))
	assert(sim.errors().is_empty())
	var restored = Simulation.new()
	assert(restored.restore(JSON.parse_string(JSON.stringify(sim.snapshot()))))
	assert(restored.agents.person(employed.id).profession_hours==employed.profession_hours)
	print("PASS mastery, matching, dismissal and save")
	quit()
