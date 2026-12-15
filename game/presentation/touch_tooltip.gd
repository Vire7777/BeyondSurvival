extends CanvasLayer
## Long press on a touch screen shows the tooltip of the control under the finger
## (2026-12-15): touch screens have no hover. The tooltip stays while the finger is
## down and a moment after; the press that opened it never clicks the control.

const HOLD_SECONDS := 0.55
const MOVE_TOLERANCE := 14.0
const LINGER_SECONDS := 2.5

var held: bool = false
var hold_time: float = 0.0
var start := Vector2.ZERO
var shown: bool = false
var swallow_release: bool = false
var linger: float = 0.0
var panel: PanelContainer
var text_label: Label

func _ready() -> void:
	layer = 120
	panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09,0.08,0.07,0.96)
	style.border_color = Color("8a6b45")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel",style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_label = Label.new()
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.custom_minimum_size.x = 200
	text_label.add_theme_color_override("font_color",Color("e3d3b8"))
	text_label.add_theme_font_size_override("font_size",16)
	panel.add_child(text_label)
	add_child(panel)
	panel.hide()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.index == 0:
		if event.pressed:
			hide_tip()
			held = true
			hold_time = 0.0
			start = event.position
		else:
			held = false
			if shown:
				linger = LINGER_SECONDS
			if swallow_release:
				get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == 0 and held:
		if event.position.distance_to(start) > MOVE_TOLERANCE:
			held = false
	elif event is InputEventMouseButton and swallow_release and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device == InputEvent.DEVICE_ID_EMULATION:
		# The real release of the long press: the control was already released.
		swallow_release = false
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if held and not shown:
		hold_time += delta
		if hold_time >= HOLD_SECONDS:
			held = false
			show_tip_at(start)
	elif shown and not held and linger > 0.0:
		linger -= delta
		if linger <= 0.0:
			hide_tip()

func show_tip_at(point: Vector2) -> bool:
	var text := tooltip_at(point)
	if text.is_empty():
		return false
	text_label.text = text
	var screen: Vector2 = get_viewport().get_visible_rect().size
	text_label.custom_minimum_size.x = minf(420.0,screen.x-40.0)
	panel.reset_size()
	panel.show()
	var size: Vector2 = panel.get_combined_minimum_size()
	var pos := point+Vector2(-size.x*0.5,-size.y-34.0)
	if pos.y < 8.0: pos.y = point.y+34.0
	pos.x = clampf(pos.x,8.0,maxf(8.0,screen.x-size.x-8.0))
	pos.y = clampf(pos.y,8.0,maxf(8.0,screen.y-size.y-8.0))
	panel.position = pos
	shown = true
	# Release the pressed control away from it, so the long press does not click it.
	var cancel := InputEventMouseButton.new()
	cancel.button_index = MOUSE_BUTTON_LEFT
	cancel.pressed = false
	cancel.position = Vector2(-10000,-10000)
	cancel.global_position = cancel.position
	Input.parse_input_event(cancel)
	swallow_release = true
	return true

func hide_tip() -> void:
	shown = false
	linger = 0.0
	panel.hide()

# The tooltip of the topmost control under the point (the one a tap would reach),
# or of its nearest parent that has one.
func tooltip_at(point: Vector2) -> String:
	var c: Control = topmost(get_tree().root,point)
	while c != null:
		var text: String = c.get_tooltip(c.get_global_transform().affine_inverse()*point)
		if not text.is_empty():
			return text
		c = c.get_parent() as Control
	return ""

func topmost(node: Node, point: Vector2) -> Control:
	if node == self or (node is CanvasItem and not (node as CanvasItem).visible):
		return null
	for i in range(node.get_child_count()-1,-1,-1):
		var hit: Control = topmost(node.get_child(i),point)
		if hit != null:
			return hit
	if node is Control:
		var c := node as Control
		if c.mouse_filter != Control.MOUSE_FILTER_IGNORE and c.get_global_rect().has_point(point):
			return c
	return null
