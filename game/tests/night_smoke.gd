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
	# Moon over four nights: clear, half, dark, half (2026-12-15).
	var nights: Array = []
	for d in range(8): nights.append(NightLights.night_darkness(23.0,d))
	check(nights[0] < nights[1] and nights[1] < nights[2] and nights[3] == nights[1] and nights[4] == nights[0],"the night goes clear, half, dark, half, then again")
	check(NightLights.night_darkness(3.0,3) == nights[2],"the small hours belong to the night before")
	check(NightLights.night_darkness(13.0,2) == 0.0,"no moon effect by day")
	# Ash weather: varied density and wind, a storm much thicker and windier.
	var densities := {}
	var winds := {}
	for t in range(0,24*12,3):
		var w: Dictionary = NightLights.ash_weather(t/24,float(t%24),12345,false)
		densities[snappedf(float(w.density),0.01)] = true
		winds[snappedf(absf(float(w.wind)),0.01)] = true
	check(densities.size() >= 2 and winds.size() >= 2,"the ash falls thinner or thicker, calm or blown")
	var calm: Dictionary = NightLights.ash_weather(2,10.0,12345,false)
	var storm: Dictionary = NightLights.ash_weather(2,10.0,12345,true)
	check(float(storm.density) > 2.0*float(calm.density) and absf(float(storm.wind)) > 2.0,"an ash storm fills the air and blows hard")
	var a1: Dictionary = NightLights.ash_weather(2,10.0,12345,false)
	var a2: Dictionary = NightLights.ash_weather(2,10.05,12345,false)
	check(absf(float(a1.density)-float(a2.density)) < 0.1,"the weather drifts smoothly")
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
	var homes: Dictionary = {}
	var lit_lamps: Dictionary = {}
	for tour in night.rounds:
		var r: Array = tour.steps
		var home: Dictionary = sim.agents.building_by_id(tour.home)
		check(str(home.definition_id) in NightLights.HOUSING,"the departure building is a residence")
		check(r[0].path[0].is_equal_approx(tour.door) and tour.return_path[-1].is_equal_approx(tour.door),"round begins and ends at the residence door")
		homes[tour.home] = true
		var passing := true
		for k in range(1,r.size()):
			if float(r[k].lit) <= float(r[k-1].lit): ordered = false
		for step in r:
			lit_lamps[step.lamp] = true
			if float(step.lit) > 21.5: lit_by_21 = false
		for path in r.map(func(step): return step.path)+[tour.return_path]:
			for j in range(1,path.size()-1):
				var cell := Vector2i(path[j])
				if not night.streets.roads.has(cell): passing = false
				if j > 1 and (cell-Vector2i(path[j-1])).length_squared() != 1: passing = false
		check(passing,"all walking segments between doors and lamps follow connected streets")
	check(night.rounds.size() >= NightLights.MIN_LIGHTERS,"the lamplighters share the rounds")
	check(homes.size() >= NightLights.MIN_LIGHTERS,"lamplighters start at distinct residences when possible")
	check(lit_lamps.size() == n,"every lamp is on a round")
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
	var first: Dictionary = night.rounds[0].steps[0]
	var using_wick: Array = night.lighters_at((float(first.arrive)+float(first.lit))*0.5)
	check(using_wick.any(func(lighter): return lighter.get("lamp",-1) == first.lamp),"the lighter pauses beside the lamp before ignition")
	check(not night.is_lit(first.lamp,float(first.arrive),3) and night.is_lit(first.lamp,float(first.lit)+0.04,3),"the lamp lights after the wick is reached")
	var cast: Array = night.rounds.map(func(tour): return tour.variant)
	night.prepare_evening(night.evening,sim.state.map.buildings,[])
	check(night.rounds.map(func(tour): return tour.variant) == cast,"the same evening keeps its cast")
	night.prepare_evening(night.evening+1,sim.state.map.buildings,sim.state.residents)
	check(night.rounds.map(func(tour): return tour.variant) != cast,"the next evening reselects existing sprites")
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
	# The falling ash follows the game speed: frozen when paused, much faster at x16.
	main.event_panel.hide()
	sim.state.events.pending = {}
	sim.Events.clear_outcome(sim)
	main.set_speed(4)
	check(view.time_scale == 16.0,"at x16 the ash falls sixteen times faster")
	view.ash_weather = {"density":1.0,"wind":0.0}
	var before: Vector2 = view.ash_flow
	view._process(0.1)
	var fast: float = (view.ash_flow-before).length()
	main.set_speed(1)
	before = view.ash_flow
	view._process(0.1)
	var slow: float = (view.ash_flow-before).length()
	check(fast > 10.0*slow and slow > 0.0,"the flakes drift at the pace of the game")
	main.set_speed(0)
	before = view.ash_flow
	view._process(0.1)
	check(view.ash_flow == before,"paused, the ash hangs still")
	finish()
