extends Control
# A small line chart of one daily series (statistics screen): the curve over the whole
# reign, its lowest and highest values, and the last one.
const Menu = preload("res://presentation/menu_style.gd")

var values: Array = []
var color: Color = Menu.GOLD
var unit: String = ""

func _init() -> void:
	custom_minimum_size = Vector2(220,96)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

func set_series(list: Array, line_color: Color, value_unit: String = "") -> void:
	values = list
	color = line_color
	unit = value_unit
	queue_redraw()

func label_of(v: float) -> String:
	return (str(int(round(v))) if absf(v-round(v)) < 0.05 or absf(v) >= 10.0 else "%.1f" % v)+unit

func _draw() -> void:
	var area := Rect2(Vector2(4,14),size-Vector2(8,28))
	draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,0.18))
	draw_line(Vector2(area.position.x,area.end.y),area.end,Menu.LINE,1.0)
	var font: Font = get_theme_default_font()
	if values.size() < 2:
		draw_string(font,Vector2(6,size.y/2),"—",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Menu.MUTED)
		return
	var low: float = INF
	var high: float = -INF
	for v in values:
		low = minf(low,float(v))
		high = maxf(high,float(v))
	if is_equal_approx(low,high):
		low -= 1.0
		high += 1.0
	var points := PackedVector2Array()
	for i in range(values.size()):
		var x: float = area.position.x+area.size.x*float(i)/float(values.size()-1)
		var y: float = area.end.y-area.size.y*(float(values[i])-low)/(high-low)
		points.append(Vector2(x,y))
	draw_polyline(points,color,2.0,true)
	draw_string(font,Vector2(6,11),label_of(high),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Menu.MUTED)
	draw_string(font,Vector2(6,size.y-2),label_of(low),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Menu.MUTED)
	draw_string(font,Vector2(size.x-70,size.y-2),label_of(float(values.back())),HORIZONTAL_ALIGNMENT_RIGHT,64,12,color)
