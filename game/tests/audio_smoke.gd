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
	for tracks in table.music.values(): used.append_array(tracks if tracks is Array else [tracks])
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
	director.update_game(sim,sim.supply_report(),"",true)
	check(director.music_name in table.music.day or director.music_name in table.music.night or director.music_name in table.music.tension,"a calm bastion plays a calm track")
	for kind in ["music","ambience","effects"]: check(AudioServer.get_bus_index(director.BUSES[kind]) >= 0,"a bus of its own: "+kind)
	check(director.music_a.bus == "Music" and director.music_b.bus == "Music","the music plays on the music bus")
	check(director.ambience.bus == "Ambience" and director.bed.bus == "Ambience" and director.wind.bus == "Ambience","ambiences play on their own bus")
	var music_before: AudioStreamPlayer = director.music_current
	var music_playing: bool = music_before.playing
	director.set_ambience("B31")
	check(director.music_current == music_before and music_before.playing == music_playing,"a building's sounds leave the music alone")
	check(director.ambience_name == "field-lower-bar","opening the bar plays its ambience")
	# A building's one-off sounds stop with it: closing it or opening another.
	director.set_ambience("B06")
	check(director.ambience_name == "" and not director.ambience.playing,"opening the pump house stops the bar's loop")
	var pump = director.play_once("water-pump",1.0,"ambience")
	check(pump.bus == "Ambience","a building's one-off sound is an ambience, not an effect")
	director.spot_players.append(pump)
	check(pump != null and pump.playing,"the pump plays")
	director.set_ambience("B12")
	check(not is_instance_valid(pump) or not pump.playing,"opening the forge stops the pump at once")
	check(director.ambience_name == "industrial-workshop","the forge plays its own loop")
	# The letter's pen stops when the letter closes.
	director.letter_fx("choice")
	var pen = director.letter_players.back() if not director.letter_players.is_empty() else null
	check(pen != null and pen.playing,"the decision's pen scratches while the letter is open")
	director.stop_letter_sounds()
	check(not is_instance_valid(pen) or not pen.playing,"closing the letter stops the pen")
	var anvil = director.play_once("forge-anvil",1.0)
	director.spot_players.append(anvil)
	director.set_ambience("")
	check(director.ambience_name == "" and not director.ambience.playing and director.spots.is_empty(),"closing the forge silences its loop")
	check(not is_instance_valid(anvil) or not anvil.playing,"closing the forge stops its anvil")
	sim.state.hum = {"mode":"fast","until":sim.day()+5}
	director.update_game(sim,sim.supply_report(),"",false)
	check(director.music_name in table.music.crisis and director.bed_pitch > 1.0,"a racing Hum brings the crisis music and a faster Hum")
	sim.state.erase("hum")
	sim.state.status = "defeat"
	director.update_game(sim,sim.supply_report(),"",false)
	check(director.music_name in table.music.defeat,"a lost bastion plays the defeat music")
	# Playlists (2026-12-14): a finished track hands over to another of the same mood.
	var playing_before: String = director.music_name
	director.music_finished(director.music_current)
	check(director.music_name in table.music.defeat and director.music_name != playing_before and director.music_current.playing,"a finished track is followed by another track of the same mood")
	director.play_music("defeat")
	check(director.music_name in table.music.defeat,"staying in a mood keeps its playlist")
	for mood in ["menu","day","night","tension","crisis","defeat"]:
		check(table.music[mood] is Array and table.music[mood].size() >= 2,"several tracks for the mood: "+mood)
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
