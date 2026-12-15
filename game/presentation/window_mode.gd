extends Node
# Full screen, toggled with F11 or from the options, and kept between sessions.
# Loaded as an autoload (WindowMode) so it works on every screen, menus included.

const SETTINGS_PATH := "user://display.cfg"

var fullscreen: bool = false
# Icons above residents (hunger, thirst, illness, no home, anger), kept between
# sessions; the player can hide them (decision 2026-12-15).
var status_icons: bool = true

func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		fullscreen = bool(cfg.get_value("display","fullscreen",false))
		status_icons = bool(cfg.get_value("display","status_icons",true))
	# A browser only allows full screen after a click or a key press, and itch.io
	# has its own button: on the web the game starts in its page.
	if fullscreen and not OS.has_feature("web"):
		apply()
	# Phones and small tablets: larger text and buttons (2026-12-15).
	if OS.has_feature("mobile"):
		var dpi: float = float(DisplayServer.screen_get_dpi())
		var pixels: Vector2 = Vector2(DisplayServer.screen_get_size())
		if dpi > 0.0:
			get_tree().root.content_scale_factor = ui_scale_for(pixels.length()/dpi)

# How much to enlarge the interface for a screen of this diagonal (inches): the game
# is laid out for a computer screen, about 1280 x 800 points.
static func ui_scale_for(diagonal: float) -> float:
	if diagonal < 7.5: return 1.35   # phone
	if diagonal < 10.5: return 1.15  # small tablet
	return 1.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle()
		get_viewport().set_input_as_handled()

func toggle() -> void:
	set_fullscreen(not is_fullscreen())

func is_fullscreen() -> bool:
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func set_fullscreen(value: bool) -> void:
	fullscreen = value
	apply()
	save()

func set_status_icons(value: bool) -> void:
	status_icons = value
	save()

func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("display","fullscreen",fullscreen)
	cfg.set_value("display","status_icons",status_icons)
	cfg.save(SETTINGS_PATH)

func apply() -> void:
	if DisplayServer.get_name() == "headless": return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
