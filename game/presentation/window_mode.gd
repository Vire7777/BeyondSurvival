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
