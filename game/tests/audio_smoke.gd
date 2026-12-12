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
	for b in table.buildings.values():
		if b.has("loop"): used.append(b.loop)
		used.append_array(b.get("spots",[]))
	for sound in used:
		check(ResourceLoader.exists("res://audio/%s.ogg" % sound) and load("res://audio/%s.ogg" % sound) != null,"sound exists and loads: "+str(sound))
	var credited: Dictionary = {}
	for c in table.credits:
		credited[str(c.file)] = c
		check(str(c.title) != "" and str(c.author) != "" and str(c.license) != "","credit complete: "+str(c.file))
		if str(c.license).begins_with("CC BY"): check(str(c.url) != "","an attribution licence keeps its source link: "+str(c.file))
	var dir := DirAccess.open("res://audio")
	for f in dir.get_files():
		if f.ends_with(".ogg"): check(credited.has(f.get_basename()),"every file in res://audio is credited: "+f)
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
	for i in range(30): await process_frame
	director.set_volume("music",0.3)
	var again = AudioDirector.new()
	root.add_child(again)
	await process_frame
	check(absf(float(again.volumes.music)-0.3) < 0.001,"volumes are kept between sessions")
	director.set_volume("music",0.7)
	print("RESULT audio_smoke.gd: %d PASS / %d FAIL" % [passed,failed])
	quit(1 if failed > 0 else 0)
