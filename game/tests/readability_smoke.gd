extends "res://tests/test_base.gd"
# Readability (2026-12-14): why support moves, what weighs on a resident, warnings
# before a crisis, and the Council's weekly letter.
const Support = preload("res://simulation/support.gd")

func run_test() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	await process_frame
	var sim = preload("res://simulation/simulation.gd").new()
	sim.new_game(712,{"mode":"sandbox","population":50,"difficulty":"normal"})
	main.enter_game(sim)
	await process_frame
	var p: Dictionary = sim.state.residents[0]
	var before := int(p.support)
	check(Support.change(p,-3,"tax") == -3 and int(p.support) == before-3,"a change is applied and returns what was applied")
	check(int(p.support_today.tax) == -3,"the change is recorded under its cause")
	p.support = 99
	check(Support.change(p,5,"tax") == 1,"only what the 0-100 bounds let through is recorded")
	Support.context = "event:theft"
	Support.change(p,-2)
	Support.context = ""
	check(int(p.support_today.get("event:theft",0)) == -2,"an event's effect is put down to the event")
	var letter_seen := false
	for h in range(24*8):
		if not sim.Events.pending(sim).is_empty():
			sim.Events.resolve(sim,str(sim.Events.options(sim)[0].id),true)
		var notice: Dictionary = sim.state.events.get("notice",{})
		if str(notice.get("event","")) == "weekly":
			letter_seen = true
			sim.Events.clear_outcome(sim)
		elif not sim.state.events.get("outcome",{}).is_empty() or not notice.is_empty():
			sim.Events.clear_outcome(sim)
		sim.step()
	check(sim.state.support_history.size() >= 7,"each evening is kept in the support history")
	check(not Support.bastion_causes(sim.state).is_empty(),"the bastion's causes over the week are known")
	check(letter_seen,"the Council's weekly letter arrives after seven days")
	check(sim.state.has("weekly_report") and int(sim.state.weekly_report.to.day) == 7,"the weekly figures cover the first week")
	var text: String = main.weekly_text()
	check(text.contains("population") and text.contains("trésor") and text.contains("soutien") and text.contains("disposition"),"the letter tells population, treasury and support, in sentences")
	check(not text.contains("→"),"the letter is written, not a table of figures")
	main.language = "en"
	var english: String = main.weekly_text()
	for l in ["es","hu"]:
		main.language = l
		var other: String = main.weekly_text()
		var same: int = 0
		var paragraphs: PackedStringArray = english.split("\n\n")
		for para in other.split("\n\n"):
			if para in paragraphs: same += 1
		check(same == 0,"the weekly letter is fully translated in "+l)
	main.language = "fr"
	var tip: String = main.support_tooltip()
	check(tip.contains("Soutien") and tip.count("\n") >= 1,"the support gauge explains what moved it")
	check(main.support_cause_label("event:theft").begins_with("Décision"),"an event cause is named after the event")
	var q: Dictionary = sim.state.residents.filter(func(r): return r.alive and r.presence == "resident" and int(r.age) >= 18)[0]
	q.home_id = ""
	q.satiety = 10
	var worries: Array = main.person_worries(q)
	check("sans logement" in worries and "faim" in worries,"a resident's sheet says what weighs on them")
	var b: Dictionary = sim.state.map.buildings.filter(func(x): return not x.has("site"))[0]
	b.condition = 0.2
	var warned := false
	for w in main.early_warnings():
		if str(w[0]).contains("ruine"): warned = true
	check(warned,"a building falling apart is flagged before it stops")
	sim.state.revolution = sim.state.get("revolution",{})
	sim.state.revolution.anger = 40
	warned = false
	for w in main.early_warnings():
		if str(w[0]).contains("colère"): warned = true
	check(warned,"rising anger is flagged")
	check(main.early_warnings().size() <= 4,"at most four warnings")
	finish()
