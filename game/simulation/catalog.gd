extends RefCounted
const Locale = preload("res://presentation/localization.gd")

var data: Dictionary = {}
var error: String = ""

func _init() -> void:
	var file := FileAccess.open("res://content/catalog.json", FileAccess.READ)
	if file == null:
		error = "Missing content/catalog.json"
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		error = "Invalid catalog JSON"
		return
	data = parsed

func label(group: String, key: String, language: String) -> String:
	var definition: Dictionary = data.get(group, {}).get(key, {})
	return Locale.localized(definition,language,key)
