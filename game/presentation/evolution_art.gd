extends RefCounted
## Art-only catalogue. Never writes to simulation or economy definitions.
const Locale = preload("res://presentation/localization.gd")
const PATH := "res://art/buildings/"
var entries: Dictionary = {}
var textures: Dictionary = {}
var masks: Dictionary = {}

func load_catalog() -> bool:
	var raw = JSON.parse_string(FileAccess.get_file_as_string("res://content/evolution_art.json"))
	if not raw is Dictionary:
		return false
	entries = raw.get("buildings",{})
	return entries.size() == 45

func type_for_building(b: Dictionary) -> String:
	# The old B04 plot is the gate service / barracks. B04 proper is the gate.
	var id: String = str(b.get("definition_id",""))
	return "B21" if id == "B04" else id

func name_for(id: String,level: int,language: String) -> String:
	var levels: Array = entries.get(id,{}).get("levels",[])
	if levels.is_empty():
		return id
	return Locale.localized(levels[clampi(level,1,levels.size())-1],language,id)

func texture_for(id: String,level: int) -> Texture2D:
	var key: String = "%s_l%d" % [id.to_lower(),clampi(level,1,3)]
	if not textures.has(key):
		var path: String = PATH+key+".png"
		if ResourceLoader.exists(path):
			textures[key] = load(path) as Texture2D
	return textures.get(key)

func mask_for(id: String,level: int) -> Image:
	var key: String = "%s_l%d" % [id.to_lower(),clampi(level,1,3)]
	if not masks.has(key):
		var tex: Texture2D = texture_for(id,level)
		if tex == null:
			return null
		var image: Image = tex.get_image()
		if image == null or image.is_empty():
			return null
		if image.is_compressed() and image.decompress() != OK:
			return null
		masks[key] = image
	return masks.get(key)
