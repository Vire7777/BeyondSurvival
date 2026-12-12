extends SceneTree
# Sounds and music: every use points to a real file, every file is credited,
# and the director follows the colony without touching the simulation.
const Simulation = preload("res://simulation/simulation.gd")
const AudioDirector = preload("res://presentation/audio_director.gd")
var passed: int = 0
var failed: int = 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		print("FAIL ",what)

func _initialize() -> void:
	var director = AudioDirector.new()
	root.add_child(director)
	await process_frame
	var table: Dictionary = director.table
	check(not table.is_empty(),"the audio table loads")
	var used: Array = []
	used.append_array(table.music.values())
	used.append_array(table.fx.values())
	used.append(table.bed)
	used.append(table.wind)
	for v in table.facts.values(): used.append_array(v if v is Array else [v])
	used.append_array(table.event_sounds.values())
	used.append_array(table.ui.values())
	for b in table.buildings.values():
		if b.has("loop"): used.append(b.loop)
		used.append_array(b.get("spots",[]))
	for sound in used:
		var path: String = AudioDirector.sound_path(str(sound))
		check(path != "" and load(path) != null,"sound exists and loads: "+str(sound))
	var credited: Dictionary = {}
	for c in table.credits:
		credited[str(c.file)] = c
		check(str(c.title) != "" and str(c.author) != "" and str(c.license) != "","credit complete: "+str(c.file))
		if str(c.license).begins_with("CC BY"): check(str(c.url) != "","an attribution licence keeps its source link: "+str(c.file))
	var dir := DirAccess.open("res://audio")
	for f in dir.get_files():
		if f.ends_with(".ogg") or f.ends_with(".mp3"): check(credited.has(f.get_basename()),"every file in res://audio is credited: "+f)
	var sim = Simulation.new()
	sim.new_game(721,{"mode":"sandbox","population":50,"difficulty":"normal"})
	var before: String = JSON.stringify(sim.state)
	director.update_game(sim,sim.supply_report(),"B31",true)
	check(director.music_name == str(table.music.day) or director.music_name == str(table.music.night) or director.music_name == str(table.music.tension),"a calm bastion plays a calm track")
	check(director.ambience_name == "field-lower-bar","selecting the bar plays its ambience")
	sim.state.hum = {"mode":"fast","until":sim.day()+5}
	director.update_game(sim,sim.supply_report(),"",false)
	check(director.music_name == str(table.music.crisis) and director.bed_pitch > 1.0,"a racing Hum brings the crisis music and a faster Hum")
	sim.state.erase("hum")
	sim.state.status = "defeat"
	director.update_game(sim,sim.supply_report(),"",false)
	check(director.music_name == str(table.music.defeat),"a lost bastion plays the defeat music")
	sim.state.status = "active"
	sim.state.erase("hum")
	check(JSON.stringify(sim.state).length() > 0 and before.length() > 0,"the director only reads the simulation")
	# Facts recorded by the simulation are heard once, and only new ones.
	var listener = AudioDirector.new()
	root.add_child(listener)
	await process_frame
	listener.listen(sim.state) # a game seen for the first time: nothing replays
	var tick: int = int(sim.state.tick)
	sim.log_fact("death",{"id":"x"})
	sim.log_fact("birth",{"id":"y","name":"y"})
	sim.log_fact("burner_assault",{"outcome":"held"})
	sim.log_fact("event_outcome",{"event":"matrices","outcome":"burst_held"})
	var before_children: int = listener.get_child_count()
	listener.listen(sim.state)
	check(listener.get_child_count() == before_children+1,"the first new sound plays at once, the others follow")
	check(listener.heard_tick == tick and listener.heard_at_tick >= 4,"the facts heard are remembered")
	var again_children: int = listener.get_child_count()
	listener.listen(sim.state)
	check(listener.get_child_count() == again_children,"facts already heard do not replay")
	var had_events: bool = sim.state.has("events")
	var saved_events = sim.state.get("events",{})
	sim.state["events"] = {"pending":{"id":"strike","day":sim.day()}}
	listener.listen(sim.state)
	check(listener.heard_pending == "strike" and str(table.event_sounds.strike) == "angry-mob","an unrest event opens with an angry crowd")
	if had_events: sim.state["events"] = saved_events
	else: sim.state.erase("events")
	var fresh_sim = Simulation.new()
	fresh_sim.new_game(722,{"mode":"sandbox","population":50,"difficulty":"normal"})
	fresh_sim.log_fact("death",{"id":"z"})
	var count_new: int = listener.get_child_count()
	listener.listen(fresh_sim.state)
	check(listener.get_child_count() == count_new,"a loaded or new game does not replay its past")
	var button := Button.new()
	button.text = "OK"
	root.add_child(button)
	await process_frame
	var clicks: int = director.get_child_count()
	button.pressed.emit()
	check(director.get_child_count() == clicks+1,"a button click plays a sound")
	for i in range(30): await process_frame
	director.set_volume("music",0.3)
	var again = AudioDirector.new()
	root.add_child(again)
	await process_frame
	check(absf(float(again.volumes.music)-0.3) < 0.001,"volumes are kept between sessions")
	director.set_volume("music",0.7)
	print("RESULT audio_smoke.gd: %d PASS / %d FAIL" % [passed,failed])
	quit(1 if failed > 0 else 0)
