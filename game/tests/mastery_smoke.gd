extends "res://tests/test_base.gd"
const Mastery = preload("res://simulation/mastery.gd")
const Simulation = preload("res://simulation/simulation.gd")
func run_test() -> void:
	var p = {"profession_hours":{"guard":80,"medic":200,"scout":800}}
	check(Mastery.percent(p,"guard")==20, "mastery_smoke:6")
	check(Mastery.percent(p,"medic")==40, "mastery_smoke:7")
	check(Mastery.percent(p,"scout")==100, "mastery_smoke:8")
	check(Mastery.percent({"profession_hours":{"guard":360}},"guard")==60, "mastery_smoke:9")
	check(Mastery.percent({"profession_hours":{"guard":560}},"guard")==80, "mastery_smoke:10")
	Mastery.learn(p,"guard")
	check(Mastery.hours(p,"guard")==81, "mastery_smoke:12")
	check(Mastery.hours(p,"medic")==200, "mastery_smoke:13")
	var sim = Simulation.new()
	check(sim.new_game(711), "mastery_smoke:15")
	var signatures: Dictionary = {}
	for citizen in sim.state.residents:
		if int(citizen.age)>=18:
			check(not citizen.profession_hours.is_empty(), "mastery_smoke:19")
			signatures[JSON.stringify(citizen.profession_hours)] = true
	check(signatures.size()>5, "mastery_smoke:21")
	var candidates = [{"id":"a","alive":true,"age":30,"work_id":"","occupation_id":"unemployed","presence":"resident","profession_hours":{"scout":800,"medic":200}},{"id":"b","alive":true,"age":30,"work_id":"","occupation_id":"unemployed","presence":"resident","profession_hours":{"medic":560}}]
	var a: Dictionary = candidates[0]
	var b: Dictionary = candidates[1]
	sim.agents.match_vacancies(candidates,[{"id":"clinic","job":"medic"},{"id":"yard","job":"scout"}])
	check(a.work_id=="yard" and b.work_id=="clinic", "mastery_smoke:26")
	var fallback = [{"id":"c","alive":true,"age":30,"work_id":"","occupation_id":"unemployed","presence":"resident","profession_hours":{"scout":800,"medic":200}}]
	var f: Dictionary = fallback[0]
	sim.agents.match_vacancies(fallback,[{"id":"clinic","job":"medic"}])
	check(f.work_id=="clinic", "mastery_smoke:30")
	var employed: Dictionary = {}
	for citizen in sim.state.residents:
		if citizen.work_id!="":
			employed=citizen
			break
	check(not employed.is_empty(), "mastery_smoke:36")
	var old: String = employed.work_id
	var role: String = employed.occupation_id
	var prior_activity: String = employed.activity
	var prior_inside: String = employed.inside_id
	employed.profession_hours[Mastery.domain(role)] = 80
	employed.activity = "work"
	employed.inside_id = ""
	sim.production.record([employed],sim.agents,1)
	check(Mastery.hours(employed,role)==80, "mastery_smoke:45")
	employed.inside_id = old
	sim.production.record([employed],sim.agents,1)
	check(Mastery.hours(employed,role)==81, "mastery_smoke:48")
	employed.inside_id = prior_inside
	employed.activity = prior_activity
	sim.agents.reconcile()
	check(employed.work_id==old, "mastery_smoke:52")
	check(sim.dismiss_worker(employed.id), "mastery_smoke:53")
	check(employed.work_id=="", "mastery_smoke:54")
	check(sim.errors().is_empty(), "mastery_smoke:56")
	var restored = Simulation.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(sim.snapshot()))), "mastery_smoke:58")
	check(restored.agents.person(employed.id).profession_hours==employed.profession_hours, "mastery_smoke:59")
	print("PASS mastery, matching, dismissal and save")
	finish()
