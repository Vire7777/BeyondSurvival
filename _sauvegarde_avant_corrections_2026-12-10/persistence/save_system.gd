extends RefCounted
const Simulation = preload("res://simulation/simulation.gd")
const PATH = "user://sandbox_v016.json"
const TEMP = "user://sandbox_v016.tmp"
const BACKUP = "user://sandbox_v016.bak"
const LEGACY_SLOTS = ["user://sandbox_v015.json","user://sandbox_v015.bak","user://sandbox_v014.json","user://sandbox_v014.bak","user://sandbox_v013.json","user://sandbox_v013.bak","user://sandbox_v012.json","user://sandbox_v012.bak","user://sandbox_v011.json","user://sandbox_v011.bak","user://sandbox_v010.json","user://sandbox_v010.bak","user://sandbox_v009.json","user://sandbox_v009.bak","user://sandbox_v008.json","user://sandbox_v008.bak","user://sandbox_v007.json","user://sandbox_v007.bak","user://sandbox_v006.json","user://sandbox_v006.bak","user://sandbox_v005.json","user://sandbox_v005.bak","user://sandbox_v004.json","user://sandbox_v004.bak","user://sandbox_v003.json","user://sandbox_v003.bak","user://sandbox_v002.json","user://sandbox_v002.bak","user://sandbox_v001.json","user://sandbox_v001.bak"]
var error: String = ""

func save_game(sim) -> bool:
	error = ""
	if sim.is_debug():
		error = "DEBUG sessions cannot overwrite normal saves"
		return false
	var file := FileAccess.open(TEMP,FileAccess.WRITE)
	if file == null:
		error = "Cannot open temporary save"
		return false
	var envelope: Dictionary = {"save_schema_version":1,"build_version":"0.0.16","engine_version":Engine.get_version_info().string,"state":sim.snapshot()}
	file.store_string(JSON.stringify(envelope,"",true,true))
	file.flush()
	file.close()
	if load_path(TEMP) == null:
		return false
	var abs_path: String = ProjectSettings.globalize_path(PATH)
	var abs_temp: String = ProjectSettings.globalize_path(TEMP)
	var abs_backup: String = ProjectSettings.globalize_path(BACKUP)
	if FileAccess.file_exists(PATH):
		if FileAccess.file_exists(BACKUP):
			DirAccess.remove_absolute(abs_backup)
		if DirAccess.rename_absolute(abs_path,abs_backup) != OK:
			error = "Cannot rotate save"
			return false
	if DirAccess.rename_absolute(abs_temp,abs_path) != OK:
		if FileAccess.file_exists(BACKUP):
			DirAccess.rename_absolute(abs_backup,abs_path)
		error = "Cannot commit save"
		return false
	return true

func load_game():
	# Never write or rotate older slots. Import the most recent readable one
	# only if the new slot and its backup are absent.
	if not FileAccess.file_exists(PATH) and not FileAccess.file_exists(BACKUP):
		for legacy in LEGACY_SLOTS:
			if FileAccess.file_exists(legacy):
				var old = load_path(legacy)
				if old != null:
					return old
		error = "No readable save"
		return null
	var result = load_path(PATH)
	if result == null and FileAccess.file_exists(BACKUP):
		result = load_path(BACKUP)
	return result

func load_path(path: String):
	error = ""
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null:
		error = "No readable save"
		return null
	var raw = JSON.parse_string(file.get_as_text())
	file.close()
	if not raw is Dictionary or int(raw.get("save_schema_version",-1)) != 1 or str(raw.get("build_version","")) not in ["0.0.1","0.0.2","0.0.3","0.0.4","0.0.5","0.0.6","0.0.7","0.0.8","0.0.9","0.0.10","0.0.11","0.0.12","0.0.13","0.0.14","0.0.15","0.0.16"] or not raw.get("state",{}) is Dictionary:
		error = "Invalid save envelope"
		return null
	var candidate = Simulation.new()
	if not candidate.restore(raw.state):
		error = candidate.last_error
		return null
	return candidate
