extends Control
## A rate chosen on a coloured scale (2026-12-15): green and a smiling face at 0, red
## and a sulking face at the maximum. The marker is dragged or clicked; a thin notch
## shows the value in force, so the player sees how far the draft moves from it.
## The owner shows the expected effect below it (value_changed gives the draft).

signal value_changed(value: int)

const GREEN := Color("6f9a4f")
const AMBER := Color("c99a3e")
const RED := Color("b0493a")
const INK := Color("1d1712")
const IVORY := Color("efe4cf")

var max_value: int = 50
var value: int = 0
var applied: int = -1 # the value in force; -1 hides the notch
var editable: bool = true
var face := 15.0
var dragging := false

func _init() -> void:
	custom_minimum_size = Vector2(240,46)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL

func set_value_no_signal(v: int) -> void:
	value = clampi(v,0,max_value)
	queue_redraw()

func set_applied(v: int) -> void:
	applied = v
	queue_redraw()

func bar_rect() -> Rect2:
	var left: float = face*2.0+10.0
	return Rect2(left,size.y*0.5-6.0,maxf(20.0,size.x-left*2.0),12.0)

static func colour_at(t: float) -> Color:
	t = clampf(t,0.0,1.0)
	return GREEN.lerp(AMBER,t*2.0) if t < 0.5 else AMBER.lerp(RED,(t-0.5)*2.0)

func _draw() -> void:
	var r := bar_rect()
	var steps := 40
	for i in range(steps):
		var a: float = float(i)/steps
		draw_rect(Rect2(r.position.x+r.size.x*a,r.position.y,r.size.x/steps+1.0,r.size.y),colour_at(a))
	draw_rect(r,INK,false,1.5)
	# Quarter ticks, so that the middle of the scale can be read.
	for q in range(1,4):
		var x: float = r.position.x+r.size.x*q/4.0
		draw_line(Vector2(x,r.end.y),Vector2(x,r.end.y+4.0),Color(IVORY,0.5),1.0)
	paint_face(Vector2(face+2.0,size.y*0.5),GREEN,true)
	paint_face(Vector2(size.x-face-2.0,size.y*0.5),RED,false)
	if applied >= 0:
		var ax: float = r.position.x+r.size.x*float(applied)/max_value
		draw_line(Vector2(ax,r.position.y-6.0),Vector2(ax,r.end.y+6.0),IVORY,2.0)
	var x: float = r.position.x+r.size.x*float(value)/max_value
	var c: Color = colour_at(float(value)/max_value)
	draw_circle(Vector2(x,r.get_center().y),9.0,INK)
	draw_circle(Vector2(x,r.get_center().y),7.0,c if editable else c.darkened(0.4))
	var font := get_theme_default_font()
	var text := "%d %%" % value
	var w: float = font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
	draw_string(font,Vector2(clampf(x-w*0.5,r.position.x,r.end.x-w),r.position.y-5.0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,13,IVORY)

func paint_face(c: Vector2, colour: Color, happy: bool) -> void:
	draw_circle(c,face,INK)
	draw_circle(c,face-2.0,colour)
	draw_circle(c+Vector2(-face*0.35,-face*0.25),face*0.12,INK)
	draw_circle(c+Vector2(face*0.35,-face*0.25),face*0.12,INK)
	if happy:
		draw_arc(c+Vector2(0,face*0.05),face*0.5,PI*0.15,PI*0.85,10,INK,2.0)
	else:
		draw_arc(c+Vector2(0,face*0.6),face*0.45,PI*1.18,PI*1.82,10,INK,2.0)

func _gui_input(event: InputEvent) -> void:
	if not editable: return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if event.pressed: pick(event.position.x)
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		pick(event.position.x)
		accept_event()
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_LEFT: nudge(-1)
		elif event.keycode == KEY_RIGHT: nudge(1)

func pick(x: float) -> void:
	var r := bar_rect()
	var v: int = int(round((x-r.position.x)/r.size.x*max_value))
	change(clampi(v,0,max_value))

func nudge(step: int) -> void:
	change(clampi(value+step,0,max_value))
	accept_event()

func change(v: int) -> void:
	if v == value: return
	value = v
	queue_redraw()
	value_changed.emit(value)
