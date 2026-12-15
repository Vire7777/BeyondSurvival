extends RefCounted

const LANGUAGES := ["en", "fr", "hu", "es"]
const LABELS := ["English", "Français", "Magyar", "Español"]
const PREFERENCES := "user://language.cfg"
const ERRORS_FR := {
	"Missing content/catalog.json": "Fichier content/catalog.json introuvable",
	"Invalid catalog JSON": "Catalogue JSON invalide",
	"Invalid leader profile": "Profil du dirigeant invalide",
	"Unsupported starting population or difficulty": "Population de départ ou difficulté non prise en charge",
	"Unsupported save version": "Version de sauvegarde non prise en charge",
	"Missing save field: ": "Champ de sauvegarde manquant : ",
	"Invalid save structure": "Structure de sauvegarde invalide",
	"Invalid map structure": "Structure de carte invalide",
	"Invalid map collections": "Collections de la carte invalides",
	"Invalid dictionary: ": "Dictionnaire invalide : ",
	"Invalid array: ": "Tableau invalide : ",
	"Invalid daily resource flow: ": "Flux quotidien de ressources invalide : ",
	"Invalid map height": "Hauteur de carte invalide",
	"Invalid map width": "Largeur de carte invalide",
	"Invalid resident": "Habitant invalide",
	"Missing resident field: ": "Champ d’habitant manquant : ",
	"Invalid resident data": "Données d’habitant invalides",
	"Invalid building data": "Données de bâtiment invalides",
	"Invalid building coordinates": "Coordonnées de bâtiment invalides",
	"Invalid household": "Ménage invalide",
	"DEBUG sessions cannot overwrite normal saves": "Les sessions DEBUG ne peuvent pas écraser les sauvegardes normales",
	"Cannot open temporary save": "Impossible d’ouvrir la sauvegarde temporaire",
	"Cannot rotate save": "Impossible d’archiver la sauvegarde précédente",
	"Cannot commit save": "Impossible d’enregistrer la sauvegarde",
	"No readable save": "Aucune sauvegarde lisible",
	"Invalid save envelope": "En-tête de sauvegarde invalide",
}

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

static func error_message(locale: String, message: String) -> String:
	if locale == "en" or message.is_empty():
		return message
	var separator := message.find(": ")
	var key := message if separator == -1 else message.left(separator+2)
	if ERRORS_FR.has(key):
		return text(locale,key,ERRORS_FR[key])+message.substr(key.length())
	push_warning(message)
	return text(locale,"See the game log for details.","Consultez le journal technique du jeu pour les détails.")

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
