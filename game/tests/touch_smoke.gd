extends "res://tests/test_base.gd"
## Touch screens (2026-12-15): pinch to zoom, long press for tooltips, larger interface.

const TouchPinch = preload("res://presentation/touch_pinch.gd")
const WindowMode = preload("res://presentation/window_mode.gd")

func touch(index: int, pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	return e

func drag(index: int, pos: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	return e

func run_test() -> void:
	# Pinch arithmetic.
	var pinch := TouchPinch.new()
	pinch.feed(touch(0,Vector2(100,100),true))
	check(not pinch.active(),"one finger is not a pinch")
	pinch.feed(touch(1,Vector2(200,100),true))
	check(pinch.active(),"two fingers make a pinch")
	var grow: float = pinch.feed(drag(1,Vector2(220,100)))
	check(absf(grow-1.2) < 0.001,"spreading the fingers zooms in")
	var shrink: float = pinch.feed(drag(1,Vector2(160,100)))
	check(shrink < 1.0,"pinching them zooms out")
	pinch.feed(touch(1,Vector2(160,100),false))
	check(not pinch.active() and pinch.used,"after a pinch the remaining finger does not tap")

	# Pinch on the town view.
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	var sim = preload("res://simulation/simulation.gd").new()
	sim.new_game(4242,{"mode":"sandbox","population":50})
	main.enter_game(sim)
	main.set_view_mode(2)
	await process_frame
	var view = main.map_view
	var before: float = view.zoom_factor
	view._gui_input(touch(0,Vector2(500,400),true))
	view._gui_input(touch(1,Vector2(600,400),true))
	view._gui_input(drag(1,Vector2(620,400)))
	check(view.zoom_factor > before,"two fingers spread apart zoom the bastion in")
	view._gui_input(touch(1,Vector2(620,400),false))
	view._gui_input(touch(0,Vector2(500,400),false))
	var pan_before: Vector2 = view.pan
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(500,400)
	view._gui_input(press)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(40,10)
	motion.position = Vector2(540,410)
	view._gui_input(motion)
	check(view.pan == pan_before+Vector2(40,10),"one finger drags the map")

	# Long press shows the tooltip of what is under the finger.
	var tips = main.get_node("TouchTooltip")
	var button := Button.new()
	button.text = "Test"
	button.tooltip_text = "Ce bouton fait quelque chose."
	var layer := CanvasLayer.new()
	layer.layer = 100
	root.add_child(layer)
	layer.add_child(button)
	button.position = Vector2(300,300)
	button.size = Vector2(160,40)
	await process_frame
	check(tips.tooltip_at(Vector2(380,320)) == "Ce bouton fait quelque chose.","the tooltip under the finger is found")
	tips._input(touch(0,Vector2(380,320),true))
	tips._process(0.3)
	check(not tips.panel.visible,"a short touch shows nothing")
	tips._process(0.4)
	check(tips.panel.visible and tips.text_label.text == button.tooltip_text,"a long press shows the tooltip")
	tips._input(touch(0,Vector2(380,320),false))
	tips._process(3.0)
	check(not tips.panel.visible,"the tooltip fades a moment after the finger lifts")
	tips._input(touch(0,Vector2(380,320),true))
	tips._input(drag(0,Vector2(380,380)))
	tips._process(1.0)
	check(not tips.panel.visible,"moving the finger cancels the long press")
	tips._input(touch(0,Vector2(380,380),false))

	# Larger interface on small screens.
	check(WindowMode.ui_scale_for(6.4) > 1.3 and WindowMode.ui_scale_for(8.7) > 1.1 and WindowMode.ui_scale_for(13.0) == 1.0,"phones and small tablets get a larger interface")
	finish()
