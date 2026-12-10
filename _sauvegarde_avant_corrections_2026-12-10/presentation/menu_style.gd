extends RefCounted

const GOLD = Color("e3bd89")
const IVORY = Color("ede2d1")
const MUTED = Color("bfb09e")
const DARK = Color("181411")
const DEEP = Color("120f0d")
const PANEL = Color("211a16")
const BUTTON = Color("30261f")
const HOVER = Color("453123")
const SELECTED = Color("60452e")
const DISABLED = Color("211c18")
const DISABLED_LINE = Color("554735")
const LINE = Color("85694d")

static func serif() -> SystemFont:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Georgia", "Cambria", "Liberation Serif", "DejaVu Serif"])
	return font

static func style(bg: Color, edge: Color = LINE, pad: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad
	s.content_margin_bottom = pad
	return s

static func create_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16
	t.set_color("font_color","CheckButton",IVORY)
	t.set_color("font_hover_color","CheckButton",GOLD)
	t.set_color("font_pressed_color","CheckButton",GOLD)
	t.set_color("font_disabled_color","CheckButton",MUTED)
	for type in ["Label","Button","LineEdit","OptionButton","ItemList","PopupMenu","SpinBox"]:
		t.set_color("font_color", type, IVORY)
	for type in ["Button","OptionButton"]:
		t.set_stylebox("normal",type,style(BUTTON,LINE,10))
		t.set_stylebox("hover",type,style(HOVER,GOLD,10))
		t.set_stylebox("pressed",type,style(SELECTED,GOLD,10))
		t.set_stylebox("hover_pressed",type,style(SELECTED.lightened(0.08),GOLD,10))
		t.set_stylebox("disabled",type,style(DISABLED,DISABLED_LINE,10))
		t.set_stylebox("focus",type,style(Color(0,0,0,0),GOLD,10))
		t.set_color("font_disabled_color",type,MUTED)
		t.set_color("font_hover_color",type,GOLD)
		t.set_color("font_pressed_color",type,GOLD)
	t.set_stylebox("panel","PanelContainer",style(DARK,LINE,16))
	t.set_stylebox("panel","PopupMenu",style(DARK,LINE,8))
	t.set_stylebox("hover","PopupMenu",style(HOVER,LINE,4))
	t.set_color("font_hover_color","PopupMenu",IVORY)
	t.set_color("font_disabled_color","PopupMenu",MUTED)
	t.set_color("font_placeholder_color","LineEdit",MUTED)
	t.set_stylebox("normal","LineEdit",style(DEEP,LINE,10))
	t.set_stylebox("read_only","LineEdit",style(DISABLED,LINE,10))
	t.set_stylebox("focus","LineEdit",style(DEEP,GOLD,10))
	t.set_stylebox("panel","ItemList",style(DEEP,LINE,8))
	t.set_stylebox("selected","ItemList",style(SELECTED,GOLD,5))
	t.set_stylebox("selected_focus","ItemList",style(SELECTED,GOLD,5))
	t.set_constant("v_separation","ItemList",12)
	t.set_constant("separation","VBoxContainer",10)
	t.set_constant("separation","HBoxContainer",12)
	apply_scrollbars(t)
	return t

static func apply_scrollbars(theme: Theme) -> void:
	for control in ["VScrollBar","HScrollBar"]:
		theme.set_stylebox("scroll",control,style(DEEP,DISABLED_LINE,3))
		theme.set_stylebox("grabber",control,style(Color("806349"),LINE,3))
		theme.set_stylebox("grabber_highlight",control,style(Color("a88055"),GOLD,3))
		theme.set_stylebox("grabber_pressed",control,style(Color("b58b5e"),GOLD,3))

static func heading(value: String, size: int = 30) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_override("font",serif())
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",GOLD)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func frame(bg: Color, edge: Color, pad: int) -> StyleBoxFlat:
	var s := style(bg,edge,pad)
	s.set_corner_radius_all(2)
	s.border_width_top = 2
	s.border_width_bottom = 2
	s.shadow_color = Color(0,0,0,0.45)
	s.shadow_size = 8
	return s
