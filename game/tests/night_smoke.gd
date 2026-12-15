extends "res://tests/test_base.gd"
# Night, street lamps, event markers and residents' status icons (decision 2026-12-15).
# No electricity: lamplighters light the lamps one by one at dusk, and each lamp runs
# out of fuel at its own moment towards morning. The icons can be hidden in the options.
const NightLights = preload("res://presentation/night_lights.gd")

func run_test() -> void:
	call_deferred("run")

func run() -> void:
	check(NightLights.darkness(13.0) == 0.0,"no darkness in the afternoon")
	check(NightLights.darkness(23.0) == NightLights.MAX_DARKNESS and NightLights.darkness(3.0) == NightLights.MAX_DARKNESS,"full darkness in the night")
	check(NightLights.darkness(19.0) > 0.0 and NightLights.darkness(19.0) < NightLights.MAX_DARKNESS,"the light falls gradually at dusk")
	check(NightLights.darkness(5.75) > 0.0 and NightLights.darkness(5.75) < NightLights.MAX_DARKNESS,"and comes back gradually at dawn")
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	await process_frame
	var sim = preload("res://simulation/simulation.gd").new()
	sim.new_game(20261215,{"mode":"sandbox","population":50,"difficulty":"normal"})
	main.enter_game(sim)
	main.set_view_mode(2)
	await process_frame
	var view = main.map_view
	var night = view.night
	var n: int = night.lamps.size()
	check(n >= 6,"the streets have lamps (%d)" % n)
	var spaced := true
	for i in n:
		for j in range(i+1,n):
			var a: Vector2i = night.lamps[i].cell
			var b: Vector2i = night.lamps[j].cell
			if maxi(absi(a.x-b.x),absi(a.y-b.y)) < NightLights.MIN_SPACING: spaced = false
	check(spaced,"lamps are spread along the streets")
	var ordered := true
	var lit_by_21 := true
	for r in night.rounds:
		for k in range(1,r.size()):
			if float(r[k].lit) <= float(r[k-1].lit): ordered = false
		for step in r:
			if float(step.lit) > 21.5: lit_by_21 = false
	check(night.rounds.size() == NightLights.LIGHTERS,"two lamplighters share the rounds")
	check(ordered,"each lamplighter lights the lamps one after another")
	check(lit_by_21,"every lamp is lit before 21:30")
	var lit_at := func(hour: float) -> int:
		var c := 0
		for i in n:
			if night.is_lit(i,hour,3): c += 1
		return c
	check(lit_at.call(13.0) == 0,"no lamp burns by day")
	check(lit_at.call(18.7) < n and lit_at.call(18.7) < lit_at.call(19.5),"at dusk the lamps light up one by one")
	check(lit_at.call(23.0) == n and lit_at.call(2.0) == n,"all lamps burn in the night")
	check(lit_at.call(7.0) == 0,"all lamps are out after dawn")
	var outs: Dictionary = {}
	for i in n: outs[snappedf(night.off_hour(i,3),0.01)] = true
	check(outs.size() >= 3,"the lamps run out of fuel at different moments")
	check(night.lighters_at(19.0).size() >= 1,"the lamplighters are seen in the streets at dusk")
	check(night.lighters_at(14.0).is_empty() and night.lighters_at(2.0).is_empty(),"and not by day or late at night")
	# Status icons.
	var p: Dictionary = sim.state.residents[0].duplicate()
	p.satiety = 10
	check(view.status_of(p) == "hunger","a starving resident shows the hunger icon")
	p.satiety = 90
	p.hydration = 5
	check(view.status_of(p) == "thirst","a thirsty resident shows the thirst icon")
	p.hydration = 90
	p.health = 90
	p.support = 70
	check(view.status_of(p) == "","a resident who is fine shows nothing")
	var wm = root.get_node("WindowMode")
	var keep: bool = wm.status_icons
	check(view.status_icons_enabled == keep,"the map follows the saved option")
	wm.set_status_icons(false)
	var cfg := ConfigFile.new()
	cfg.load(wm.SETTINGS_PATH)
	check(cfg.get_value("display","status_icons",true) == false,"hiding the icons is kept between sessions")
	wm.set_status_icons(keep)
	# Event markers.
	var b: Dictionary = sim.state.map.buildings[0]
	b.closed_until = sim.day()+3
	check(view.marks_for(sim.state).get(str(b.id),"") == "closed","a building closed by an event is marked on the map")
	b.closed_until = 0
	check(not view.marks_for(sim.state).has(str(b.id)),"the mark goes when the building opens again")
	sim.state.events.pending = {"id":"smoke_hornets","day":sim.day(),"data":{"target":str(b.id),"place":str(b.definition_id)},"advice":[]}
	check(view.marks_for(sim.state).get(str(b.id),"") == "event","the building an event is about is marked")
	sim.state.events.pending = {}
	# Drawing by night does not break.
	view.clock_hour = 21.0
	view.queue_redraw()
	await process_frame
	await process_frame
	check(true,"the map is drawn by night")
	finish()
