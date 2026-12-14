extends RefCounted

const Menu = preload("res://presentation/menu_style.gd")
const Front = preload("res://presentation/front_menu_style.gd")
const GOOD := Color("bdce9d")
const WARN := Color("efbd80")
const DANGER := Color("eda895")
const INFO := Color("b8ced7")

static func theme() -> Theme:
	var result := Front.theme()
	result.default_font_size = 15
	for variant in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
		var fill: Color = {"normal":Menu.BUTTON,"hover":Menu.HOVER,"pressed":Menu.SELECTED,"hover_pressed":Menu.SELECTED,"disabled":Menu.DISABLED,"focus":Color.TRANSPARENT}[variant]
		var edge: Color = Menu.GOLD if variant in ["pressed","hover_pressed","focus"] else Menu.DISABLED_LINE
		var face := Menu.style(fill,edge,8)
		face.content_margin_top = 5
		face.content_margin_bottom = 5
		result.set_stylebox(variant,"Button",face)
	result.set_constant("separation","VBoxContainer",10)
	result.set_constant("separation","HBoxContainer",10)
	result.set_constant("h_separation","HFlowContainer",7)
	result.set_constant("v_separation","HFlowContainer",7)
	result.set_stylebox("panel","Tree",Menu.style(Menu.DEEP,Menu.DISABLED_LINE,5))
	result.set_stylebox("selected","Tree",Menu.style(Menu.SELECTED,Menu.LINE,2))
	result.set_stylebox("selected_focus","Tree",Menu.style(Menu.SELECTED,Menu.GOLD,2))
	for state in ["title_button_normal","title_button_hover","title_button_pressed"]:
		result.set_stylebox(state,"Tree",Menu.style(Menu.PANEL,Menu.DISABLED_LINE,5))
	result.set_color("title_button_color","Tree",Menu.GOLD)
	result.set_font_size("title_button_font_size","Tree",13)
	result.set_constant("v_separation","Tree",5)
	result.set_font_size("font_size","Tree",14)
	for state in ["tab_selected","tab_unselected","tab_hovered"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Menu.PANEL if state == "tab_selected" else Menu.DEEP
		box.border_color = Menu.GOLD if state == "tab_selected" else Menu.DISABLED_LINE
		box.border_width_bottom = 2 if state == "tab_selected" else 1
		box.content_margin_left = 12
		box.content_margin_right = 12
		box.content_margin_top = 8
		box.content_margin_bottom = 8
		result.set_stylebox(state,"TabContainer",box)
	result.set_stylebox("panel","TabContainer",StyleBoxEmpty.new())
	result.set_color("font_selected_color","TabContainer",Menu.GOLD)
	result.set_color("font_unselected_color","TabContainer",Menu.IVORY)
	return result

static func label(parent: Node, value: String, height: int = 15, color: Color = Menu.IVORY) -> Label:
	var result := Front.label(value,height,color)
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(result)
	return result

static func heading(parent: Node, value: String, height: int = 23, color: Color = Menu.GOLD) -> Label:
	var result := Front.label(value,height,color,true)
	result.autowrap_mode = TextServer.AUTOWRAP_OFF
	result.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(result)
	return result

static func column(parent: Node, stretch: float = 1.0) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_stretch_ratio = stretch
	parent.add_child(box)
	return box

static func row(parent: Node) -> HBoxContainer:
	var box := HBoxContainer.new()
	parent.add_child(box)
	return box

static func flow(parent: Node) -> HFlowContainer:
	var box := HFlowContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box)
	return box

static func card(parent: Node, title: String = "", paper: bool = false) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if paper:
		panel.add_theme_stylebox_override("panel",Front.plate("paper",14,12))
	else:
		var frame := Menu.style(Menu.PANEL,Menu.DISABLED_LINE,13)
		panel.add_theme_stylebox_override("panel",frame)
	parent.add_child(panel)
	var box := column(panel)
	if title != "":
		heading(box,title,22,Front.INK if paper else Menu.GOLD)
		Front.rule(box)
	return box

static func show_card(box: Control, shown: bool) -> void:
	box.visible = shown
	(box.get_parent() as Control).visible = shown

static func scroll(parent: Node) -> ScrollContainer:
	var box := ScrollContainer.new()
	box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(box)
	return box

static func section(tabs: TabContainer, title: String) -> VBoxContainer:
	var container := scroll(tabs)
	container.name = title
	return column(container)

static func pages(parent: Node, titles: Array) -> VBoxContainer:
	var group := column(parent)
	var navigation := flow(group)
	var views: Array[VBoxContainer] = []
	var buttons: Array[Button] = []
	for i in titles.size():
		var selector := button(navigation,str(titles[i]),activate.bind(group,i))
		selector.toggle_mode = true
		buttons.append(selector)
	for _title in titles:
		views.append(column(group))
	group.set_meta("views",views)
	group.set_meta("buttons",buttons)
	activate(group,0)
	return group

static func view(group: Control, index: int) -> VBoxContainer:
	return group.get_meta("views")[index]

static func activate(group: Control, index: int) -> void:
	var views: Array = group.get_meta("views")
	var buttons: Array = group.get_meta("buttons")
	for i in views.size():
		views[i].visible = i == index
		buttons[i].set_pressed_no_signal(i == index)
	group.set_meta("page",index)

static func button(parent: Node, title: String, action: Callable, primary: bool = false) -> Button:
	var result := Button.new()
	result.text = title
	result.custom_minimum_size.y = 36
	result.pressed.connect(action)
	parent.add_child(result)
	if primary:
		Front.primary(result)
	return result

static func metric(parent: Node, title: String) -> Label:
	var box := card(parent)
	box.add_theme_constant_override("separation",1)
	label(box,title,13,Menu.MUTED)
	return heading(box,"—",24,Menu.IVORY)

static func table(parent: Node, headers: Array, minimum_height: int = 218) -> Tree:
	var result := Tree.new()
	result.columns = headers.size()
	result.column_titles_visible = true
	result.hide_root = true
	result.select_mode = Tree.SELECT_ROW
	result.custom_minimum_size.y = minimum_height
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for i in headers.size():
		result.set_column_title(i,str(headers[i]))
		result.set_column_expand_ratio(i,2 if i == 0 else 1)
	parent.add_child(result)
	return result

## Row format: stable id, followed by one value per visible column.
# Restoring or setting a selection from code is not a click: it must not fire the
# table's item_selected, or a refresh would open the screen behind it (user report
# 2026-12-14: the Buildings screen opened by itself when a building's row changed).
static func fill(table_node: Tree, content: Array, selected: String = "") -> void:
	if table_node.get_meta("content",[]) == content:
		if selected != "":
			select(table_node,selected)
		return
	var current := table_node.get_selected()
	if selected == "" and current:
		selected = str(current.get_metadata(0))
	table_node.set_meta("content",content)
	table_node.clear()
	var root := table_node.create_item()
	for data in content:
		var item := table_node.create_item(root)
		item.set_metadata(0,data[0])
		for i in table_node.columns:
			item.set_text(i,str(data[i+1]))
			item.set_tooltip_text(i,str(data[i+1]))
			item.set_text_overrun_behavior(i,TextServer.OVERRUN_TRIM_ELLIPSIS)
		if str(data[0]) == selected:
			table_node.set_block_signals(true)
			item.select(0)
			table_node.set_block_signals(false)

static func select(table_node: Tree, id: String) -> void:
	var current := table_node.get_selected()
	if current and str(current.get_metadata(0)) == id:
		return
	var root := table_node.get_root()
	if root == null:
		return
	var item := root.get_first_child()
	while item:
		if str(item.get_metadata(0)) == id:
			table_node.set_block_signals(true)
			item.select(0)
			table_node.set_block_signals(false)
			return
		item = item.get_next()

static func selection(table_node: Tree) -> String:
	var current := table_node.get_selected()
	return str(current.get_metadata(0)) if current else ""

static func number(value: float, french: bool = false) -> String:
	var out := "%.1f" % value if not is_equal_approx(value,roundf(value)) else str(roundi(value))
	return out.replace(".",",") if french else out
