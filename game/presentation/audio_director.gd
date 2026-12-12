extends Node
# Music, the Hum and building ambiences. Presentation only: it reads the
# simulation and never changes it. Sounds and their uses: content/audio.json.

const TABLE_PATH := "res://content/audio.json"
const SETTINGS_PATH := "user://audio.cfg"
const FADE := 2.5
const MOURNING_SECONDS := 150.0

var table: Dictionary = {}
var volumes: Dictionary = {"music":0.7,"ambience":0.6,"effects":0.8}
var music_a: AudioStreamPlayer
var music_b: AudioStreamPlayer
var music_current: AudioStreamPlayer
var music_name: String = ""
var bed: AudioStreamPlayer
var wind: AudioStreamPlayer
var ambience: AudioStreamPlayer
var ambience_name: String = ""
var spots: Array = []
var spot_timer: float = 0.0
var fx_player: AudioStreamPlayer
var streams: Dictionary = {}
var bed_target: float = 0.0
var bed_pitch: float = 1.0
var wind_target: float = 0.0
var mourning_left: float = 0.0
var last_deaths: int = -1
var rng := RandomNumberGenerator.new()
# What the simulation recorded since the last refresh (state.history keeps the last 200 facts).
var heard_run: String = ""
var heard_tick: int = -1
var heard_at_tick: int = 0
var heard_pending: String = ""

func _ready() -> void:
	var file := FileAccess.open(TABLE_PATH,FileAccess.READ)
	if file: table = JSON.parse_string(file.get_as_text())
	if typeof(table) != TYPE_DICTIONARY: table = {}
	load_settings()
	music_a = add_player()
	music_b = add_player()
	music_current = music_a
	bed = add_player()
	wind = add_player()
	ambience = add_player()
	fx_player = add_player()
	rng.randomize()
	get_tree().node_added.connect(_on_node_added)

# Every button of the interface clicks; closing buttons close.
func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(_on_button_pressed.bind(node)):
		node.pressed.connect(_on_button_pressed.bind(node))

func _on_button_pressed(button: BaseButton) -> void:
	var text: String = str(button.get("text")) if "text" in button else ""
	var closing: bool = text == "×" or text.begins_with("←")
	play_once(str(table.get("ui",{}).get("close" if closing else "click","")),volumes.effects*0.5)

func add_player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = -80.0
	add_child(p)
	return p

func stream(sound: String, loop: bool) -> AudioStream:
	var key: String = sound+("#loop" if loop else "")
	if streams.has(key): return streams[key]
	var path: String = sound_path(sound)
	if path == "": return null
	var s: AudioStream = load(path)
	if s == null: return null
	if loop:
		s = s.duplicate()
		if "loop" in s: s.loop = true
	streams[key] = s
	return s

# Sounds are .ogg (The Bastion) or .mp3 (converted from wav and m4a).
static func sound_path(sound: String) -> String:
	for ext in ["ogg","mp3"]:
		var path: String = "res://audio/%s.%s" % [sound,ext]
		if ResourceLoader.exists(path): return path
	return ""

func db(linear: float) -> float:
	return -80.0 if linear <= 0.001 else linear_to_db(linear)

# --- Settings ---------------------------------------------------------------

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK: return
	for k in volumes.keys(): volumes[k] = clampf(float(cfg.get_value("volume",k,volumes[k])),0.0,1.0)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	for k in volumes.keys(): cfg.set_value("volume",k,volumes[k])
	cfg.save(SETTINGS_PATH)

func set_volume(kind: String, value: float) -> void:
	volumes[kind] = clampf(value,0.0,1.0)
	save_settings()

# --- Music ------------------------------------------------------------------

func play_music(mood: String) -> void:
	var sound: String = str(table.get("music",{}).get(mood,""))
	if sound == "" or sound == music_name: return
	var s: AudioStream = stream(sound,true)
	if s == null: return
	music_name = sound
	var next: AudioStreamPlayer = music_b if music_current == music_a else music_a
	next.stream = s
	next.volume_db = -80.0
	next.play()
	music_current = next

func play_menu() -> void:
	play_music("menu")
	bed_target = 0.0
	wind_target = 0.0
	set_ambience("")

# The mood of the colony, from what the leader can see.
func update_game(sim, supply: Dictionary, selected_definition: String, ash: bool) -> void:
	var state: Dictionary = sim.state
	var deaths: int = int(state.get("deaths",0))
	if last_deaths >= 0 and deaths-last_deaths >= 3: mourning_left = MOURNING_SECONDS
	last_deaths = deaths
	var day: int = sim.day()
	var hum: Dictionary = state.get("hum",{})
	var hum_mode: String = str(hum.get("mode","")) if day <= int(hum.get("until",-1)) else ""
	var pending: String = str(state.get("events",{}).get("pending",{}).get("id",""))
	var food: float = float(supply.get("food_days",99.0))
	var water: float = float(supply.get("water_days",99.0))
	var burners: float = float(state.get("burners",{}).get("relation",50.0))
	var mood: String
	if str(state.get("status","active")) != "active": mood = "defeat"
	elif food < 2.0 or water < 2.0 or burners < 25.0 or hum_mode == "fast": mood = "crisis"
	elif mourning_left > 0.0: mood = "mourning"
	elif food < 5.0 or water < 5.0 or burners < 40.0: mood = "tension"
	elif sim.hour() >= 20 or sim.hour() < 6: mood = "night"
	else: mood = "day"
	play_music(mood)
	listen(state)
	# The Hum stops when the event says it did; it races or slows with it.
	bed_target = 0.0 if pending == "hum_silence" else 0.55
	bed_pitch = 1.35 if hum_mode == "fast" else (0.8 if hum_mode == "slow" else 1.0)
	wind_target = 0.7 if pending == "ash_storm" else (0.2 if ash else 0.0)
	set_ambience(selected_definition)

# --- What happened ----------------------------------------------------------

# Plays a sound for each kind of fact recorded since the last refresh: the bell
# for the dead, a cry for a birth, the Burner convoy, the alarm for an assault or
# a raid, a Ronde bursting. One sound per kind, however many facts.
func listen(state: Dictionary) -> void:
	var run: String = str(state.get("run_id",""))+"|"+str(state.get("seed",""))
	var history: Array = state.get("history",[])
	var pending: String = str(state.get("events",{}).get("pending",{}).get("id",""))
	var fresh: Array = []
	var last_tick: int = heard_tick
	var at_last: int = 0
	var seen_at: int = 0
	for fact in history:
		var t: int = int(fact.get("tick",0))
		if t < heard_tick: continue
		if t == heard_tick:
			seen_at += 1
			if seen_at <= heard_at_tick: continue
		fresh.append(fact)
	if run != heard_run or (not history.is_empty() and int(history[-1].tick) < heard_tick):
		fresh = [] # a new or loaded game: start listening from here
	if not history.is_empty():
		last_tick = int(history[-1].tick)
		at_last = 0
		for fact in history:
			if int(fact.tick) == last_tick: at_last += 1
	var opened: String = str(table.get("event_sounds",{}).get(pending,"")) if run == heard_run and pending != heard_pending else ""
	heard_run = run
	heard_tick = last_tick
	heard_at_tick = at_last
	heard_pending = pending
	var facts: Dictionary = table.get("facts",{})
	var kinds: Dictionary = {}
	for fact in fresh:
		var kind: String = str(fact.kind)
		if kind == "event_outcome" and str(fact.get("data",{}).get("outcome","")).begins_with("burst_"): kind = "burst"
		if facts.has(kind): kinds[kind] = true
	var delay: float = 0.0
	for kind in ["burner_assault","crocheuse_raid","burner_visit","burst","death","birth"]:
		if not kinds.has(kind): continue
		var sounds = facts[kind]
		for sound in (sounds if sounds is Array else [sounds]):
			play_later(str(sound),volumes.effects,delay)
			delay += 1.6
	if opened != "": play_later(opened,volumes.effects*0.8,0.4)

func play_later(sound: String, volume: float, delay: float) -> void:
	if delay <= 0.0:
		play_once(sound,volume)
		return
	get_tree().create_timer(delay).timeout.connect(play_once.bind(sound,volume))

# --- Building ambience ------------------------------------------------------

func set_ambience(definition_id: String) -> void:
	var entry: Dictionary = table.get("buildings",{}).get(definition_id,{})
	spots = entry.get("spots",[])
	var loop: String = str(entry.get("loop",""))
	if loop == ambience_name: return
	ambience_name = loop
	if loop == "":
		ambience.stop()
		return
	var s: AudioStream = stream(loop,true)
	if s == null: return
	ambience.stream = s
	ambience.volume_db = -80.0
	ambience.play()
	spot_timer = rng.randf_range(2.0,6.0)

# --- Effects ----------------------------------------------------------------

func fx(kind: String) -> void:
	var sound: String = str(table.get("fx",{}).get(kind,kind))
	play_once(sound,volumes.effects)

func play_once(sound: String, volume: float) -> void:
	var s: AudioStream = stream(sound,false)
	if s == null or volume <= 0.001: return
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db(volume)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

# --- Fades ------------------------------------------------------------------

func _process(delta: float) -> void:
	if mourning_left > 0.0: mourning_left -= delta
	var step: float = delta/FADE
	fade(music_current,volumes.music,step)
	fade(music_b if music_current == music_a else music_a,0.0,step)
	if bed_target > 0.0 and not bed.playing:
		bed.stream = stream(str(table.get("bed","")),true)
		if bed.stream: bed.play()
	fade(bed,bed_target*volumes.ambience,step)
	bed.pitch_scale = lerpf(bed.pitch_scale,bed_pitch,minf(1.0,delta))
	if wind_target > 0.0 and not wind.playing:
		wind.stream = stream(str(table.get("wind","")),true)
		if wind.stream: wind.play()
	fade(wind,wind_target*volumes.ambience,step)
	fade(ambience,volumes.ambience if ambience_name != "" else 0.0,step)
	if not spots.is_empty():
		spot_timer -= delta
		if spot_timer <= 0.0:
			spot_timer = rng.randf_range(6.0,14.0)
			play_once(str(spots[rng.randi_range(0,spots.size()-1)]),volumes.ambience*0.8)

func fade(p: AudioStreamPlayer, target: float, step: float) -> void:
	var current: float = 0.0 if p.volume_db <= -79.0 else db_to_linear(p.volume_db)
	var next: float = move_toward(current,target,step)
	p.volume_db = db(next)
	if next <= 0.001 and target <= 0.001 and p.playing: p.stop()

# Leave nothing playing or loaded when the game closes.
func _exit_tree() -> void:
	for child in get_children():
		if child is AudioStreamPlayer:
			child.stop()
			child.stream = null
	streams.clear()
