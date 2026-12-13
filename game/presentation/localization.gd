extends RefCounted

const LANGUAGES := ["en", "fr", "hu", "es"]
const LABELS := ["English", "Français", "Magyar", "Español"]
const PREFERENCES := "user://language.cfg"

static var translations: Dictionary = {}

static func text(locale: String, english: String, french: String = "") -> String:
	if locale == "fr":
		return french if french != "" else english
	if locale not in ["es", "hu"] or english.is_empty():
		return english
	if not translations.has(locale):
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://content/localization/%s.json" % locale))
		translations[locale] = data if data is Dictionary else {}
	return str(translations[locale].get(english, english))

static func localized(value: Dictionary, locale: String, fallback: String = "") -> String:
	if value.has(locale):
		return str(value[locale])
	return text(locale, str(value.get("en", value.get("fr", fallback))), str(value.get("fr", fallback)))

static func saved(fallback: String) -> String:
	var config := ConfigFile.new()
	if config.load(PREFERENCES) == OK:
		var locale := str(config.get_value("display", "language", fallback))
		if locale in LANGUAGES:
			return locale
	return fallback

static func save(locale: String) -> void:
	var config := ConfigFile.new()
	config.set_value("display", "language", locale)
	config.save(PREFERENCES)
