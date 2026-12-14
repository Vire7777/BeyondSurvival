extends RefCounted
# The encyclopedia's creatures, discovered across all games (user design 2026-12-14):
# a creature met once stays revealed in later games. The simulation records what each
# game meets (state.bestiary.seen); this file keeps the union on the player's computer.
const Bestiary = preload("res://simulation/events_bestiary.gd")
const PATH := "user://encyclopedia.cfg"

static func load_known(path: String = PATH) -> Array:
	var cfg := ConfigFile.new()
	var list: Array = Bestiary.KNOWN_AT_START.duplicate()
	if cfg.load(path) == OK:
		for c in cfg.get_value("creatures","seen",[]):
			if not str(c) in list: list.append(str(c))
	return list

static func save_known(list: Array, path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("creatures","seen",list)
	cfg.save(path)

# Puts the creatures of earlier games into this game (no "new entry" message for them)
# and this game's discoveries into the known list. Returns true when the list grew.
static func merge(state: Dictionary, known: Array) -> bool:
	var seen: Array = Bestiary.seen(state)
	for c in known:
		if not c in seen: seen.append(c)
	var grew: bool = false
	for c in seen:
		if not c in known:
			known.append(c)
			grew = true
	return grew
