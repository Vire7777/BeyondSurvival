extends RefCounted

const Base = preload("res://presentation/menu_style.gd")
const GOLD := Base.GOLD
const IVORY := Color("f5ead5")
const MUTED := Base.MUTED
const INK := Color("30261c")
const PAPER_MUTED := Color("61503d")
const GREEN_INK := Color("304528")
const RED_INK := Color("722f25")

static var faces: Dictionary = {}
static var title_font: SystemFont
static var surface_shader := preload("res://art/menu/panel_surface.gdshader")

static func serif() -> SystemFont:
	if title_font == null:
		title_font = SystemFont.new()
		title_font.font_names = PackedStringArray(["Georgia","Liberation Serif","DejaVu Serif"])
	return title_font

static func label(value: String, font_size: int, color: Color = IVORY, title: bool = false) -> Label:
	var result := Base.heading(value,font_size) if title else Label.new()
	result.text = value
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_color_override("font_color",color)
	result.add_theme_font_size_override("font_size",font_size)
	if title:
		result.add_theme_font_override("font",serif())
	return result

static func rule(parent: Control, color: Color = Color("695b43")) -> void:
	var line := ColorRect.new()
	line.color = color
	line.custom_minimum_size.y = 1
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)

static func plate(variant: String, pad_x: int = 14, pad_y: int = 9) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	if not faces.has(variant):
		var palettes := {
			"steel": ["30261f","17120f","94724f","c5a376","57432e"],
			"hover": ["493629","291e17","c49b68","dbb986","795736"],
			"gold": ["6b4c23","3f2a17","c9a567","e1bf80","8f713f"],
			"gold_hover": ["946a33","573c20","edcd89","ffecba","a9844a"],
			"disabled": ["29221c","1e1814","594533","846b4d","3e3024"],
			"frame": ["201814","140f0c","8f6c4b","c39d70","523e2d"],
			"paper": ["e3cda0","cfb382","886744","dfc18d","9c7853"],
			"focus": ["000000","000000","e5c181","ebcf93","000000"],
		}
		var colors: Array = palettes[variant]
		var svg := """
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="64" viewBox="0 0 128 64">
 <defs><linearGradient id="face" x2="0" y2="1"><stop stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient></defs>
 <path d="M6 1.5H122L126.5 6V58L122 62.5H6L1.5 58V6Z" fill="%s" stroke="#%s" stroke-width=".8"/>
 <path d="M8 3.8H120L124.2 8V56L120 60.2H8L3.8 56V8Z" fill="none" stroke="#%s" stroke-width=".55"/>
 <path d="M1.5 11V6L6 1.5H13M115 1.5H122L126.5 6V11M1.5 53V58L6 62.5H13M115 62.5H122L126.5 58V53" fill="none" stroke="#%s" stroke-width="1"/>
 <path d="M5.5 10V8L8 5.5H10M118 5.5H120L122.5 8V10M5.5 54V56L8 58.5H10M118 58.5H120L122.5 56V54" fill="none" stroke="#%s" stroke-width=".6" opacity=".65"/>
</svg>"""
		var fill := "none" if variant == "focus" else "url(#face)"
		var img := Image.new()
		img.load_svg_from_string(svg % [colors[0],colors[1],fill,colors[2],colors[4],colors[3],colors[2]],2.0)
		faces[variant] = ImageTexture.create_from_image(img)
	style.texture = faces[variant]
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		style.set_texture_margin(side,14)
		style.set_content_margin(side,pad_x if side in [SIDE_LEFT,SIDE_RIGHT] else pad_y)
	return style

static func theme() -> Theme:
	var result := Base.create_theme()
	result.default_font_size = 16
	for type in ["Button","OptionButton","CheckButton"]:
		result.set_stylebox("normal",type,plate("steel"))
		result.set_stylebox("hover",type,plate("hover"))
		result.set_stylebox("pressed",type,plate("gold"))
		result.set_stylebox("hover_pressed",type,plate("gold_hover"))
		result.set_stylebox("disabled",type,plate("disabled"))
		result.set_stylebox("focus",type,plate("focus"))
		result.set_color("font_color",type,IVORY)
		result.set_color("font_pressed_color",type,IVORY)
		result.set_color("font_hover_color",type,IVORY)
		result.set_color("font_focus_color",type,IVORY)
		result.set_color("font_disabled_color",type,Base.MUTED)
		result.set_constant("h_separation",type,10)
	for state in ["normal","focus","read_only"]:
		var field := Base.style(Base.DEEP if state != "read_only" else Base.DISABLED,GOLD if state == "focus" else Base.LINE,8)
		result.set_stylebox(state,"LineEdit",field)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var fill := Base.DISABLED if state == "disabled" else Base.DEEP
		var border := GOLD if state in ["focus","hover","pressed"] else Base.LINE
		result.set_stylebox(state,"OptionButton",Base.style(fill,border,8))
	result.set_constant("arrow_margin","OptionButton",12)
	result.set_color("font_placeholder_color","LineEdit",Base.MUTED)
	result.set_stylebox("panel","PopupMenu",Base.style(Base.DARK,Color("aa8b57"),7))
	result.set_stylebox("hover","PopupMenu",Base.style(Base.HOVER,Color("b89b66"),5))
	result.set_color("font_disabled_color","PopupMenu",Base.MUTED)
	result.set_stylebox("separator","HSeparator",Base.style(Color("746345"),Color("746345"),0))
	return result

static func primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal",plate("gold"))
	button.add_theme_stylebox_override("hover",plate("gold_hover"))
	button.add_theme_stylebox_override("pressed",plate("gold_hover"))

static func surface(parent: Control, paper: bool = false) -> void:
	var grain := ColorRect.new()
	var material := ShaderMaterial.new()
	material.shader = surface_shader
	material.set_shader_parameter("paper",paper)
	grain.material = material
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(grain)
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,6)

static func pane(parent: Control, aspect: String = "frame", pad: int = 14) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",plate(aspect,pad,pad))
	parent.add_child(panel)
	return panel

static func picture(parent: Control, texture: Texture2D) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect
