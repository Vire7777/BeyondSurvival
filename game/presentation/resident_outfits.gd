extends RefCounted

const ART := "res://art/characters/tenues/"
const FRAME_SIZE := Vector2i(100, 180)
const DIRECTIONS := 4
const FRAMES := 5

var workplaces: Dictionary = {}
var outfits: Dictionary = {}

func set_buildings(buildings: Array) -> void:
	workplaces.clear()
	for building in buildings:
		workplaces[str(building.id)] = str(building.definition_id).to_lower()

func outfit_for(resident: Dictionary) -> String:
	var age := int(resident.age)
	if age < 12:
		return "child"
	# Newcomers keep the rags of the road until their first hour of work (2026-12-15).
	if bool(resident.get("newcomer", false)):
		return "homeless" if age >= 18 else "child"
	if age < 18:
		return "apprentice"
	if str(resident.get("home_id", "")) == "":
		return "homeless"
	return workplaces.get(str(resident.get("work_id", "")), "unemployed")

func frame_for(resident: Dictionary, side: int, frame: int) -> Texture2D:
	var outfit := outfit_for(resident)
	if not outfits.has(outfit):
		outfits[outfit] = load_frames(outfit)
	var textures: Array = outfits[outfit]
	return textures[side * FRAMES + frame] if not textures.is_empty() else null

func load_frames(outfit: String) -> Array:
	var path := ART + outfit + ".png"
	if not ResourceLoader.exists(path, "Texture2D"):
		return []
	var atlas := load(path) as Texture2D
	if atlas == null or atlas.get_size() != Vector2(FRAME_SIZE * Vector2i(FRAMES, DIRECTIONS)):
		return []
	var frames: Array = []
	for side in range(DIRECTIONS):
		for frame in range(FRAMES):
			var texture := AtlasTexture.new()
			texture.atlas = atlas
			texture.region = Rect2(Vector2(FRAME_SIZE * Vector2i(frame, side)), Vector2(FRAME_SIZE))
			texture.filter_clip = true
			frames.append(texture)
	return frames
