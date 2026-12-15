extends PanelContainer
const Locale = preload("res://presentation/localization.gd")
signal closed
const MenuStyle = preload("res://presentation/menu_style.gd")
var category_buttons: Array[Button] = []
var group_filter: OptionButton
var result_count: Label
var filter_groups: Array = []
const EvolutionArt = preload("res://presentation/evolution_art.gd")
const ENC = preload("res://encyclopedia/catalog.gd")
const FACTIONS = preload("res://encyclopedia/factions.gd")
const WORDS = preload("res://encyclopedia/bastion_texts.gd")
const WORLD = preload("res://presentation/world_map.gd")
var lang: String = "en"
var entries: Array = []
var category: int = 1
var descriptions: Dictionary = {}
var evolution_art: EvolutionArt
var building_reference: Dictionary = {}
var building_reference_text: Dictionary = {}
var job_reference: Dictionary = {}
var query: LineEdit
var listing: ItemList
var detail: VBoxContainer
var scroll: ScrollContainer
var shown: Array = []
func tr2(en: String, fr: String) -> String:
	return Locale.text(lang,en,fr)
func local(d: Dictionary) -> String:
	return ENC.local(d,lang)
func add_entry(cat: int, title: String, body: String, image_path: String = "", chapters: Array = []) -> void:
	entries.append({"cat":cat,"title":title,"body":body,"image":image_path,"chapters":chapters})
func describe(group: String, id: String) -> String:
	var pair: Array = descriptions.get(group,{}).get(id,[])
	return tr2(str(pair[0]),str(pair[1])) if pair.size() == 2 else ""
# seen: the creatures met in the current game; the others show as "???" (user design
# 2026-12-14). null shows every creature (tests and tools).
func setup(language: String, data: Dictionary, shared_art: EvolutionArt = null, seen = null) -> void:
	lang = language
	theme = MenuStyle.create_theme()
	job_reference = JSON.parse_string(FileAccess.get_file_as_string("res://encyclopedia/job_reference.json"))
	building_reference = JSON.parse_string(FileAccess.get_file_as_string("res://encyclopedia/building_reference.json"))
	building_reference_text = JSON.parse_string(FileAccess.get_file_as_string("res://encyclopedia/building_reference_text.json"))
	descriptions = JSON.parse_string(FileAccess.get_file_as_string("res://encyclopedia/descriptions.json"))
	evolution_art = shared_art
	if evolution_art == null:
		evolution_art = EvolutionArt.new()
		evolution_art.load_catalog()
	var economy: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/economy.json"))
	for creature in ENC.CREATURES:
		if seen is Array and not str(creature.id) in seen:
			add_entry(1,"???",tr2("A creature not yet met in this game. Its entry will appear here once the bastion comes across it.","Une créature encore jamais rencontrée dans cette partie. Sa fiche apparaîtra ici quand le bastion la croisera."))
			entries.back()["hidden"] = str(creature.id)
			continue
		add_entry(1,local(creature.names),local(creature.description)+"\n\n"+tr2("Habitat: ","Habitat : ")+local(creature.habitat),str(creature.image))
	for faction in FACTIONS.ENTRIES:
		add_entry(4,local(faction.names),local(faction.description))
	for id in WORLD.TERRAIN_IDS:
		add_entry(2,WORLD.terrain_name(id,lang),describe("terrain",id)+"\n\n"+tr2("Terrain from the regional map. Expedition yields and hazards are not yet implemented.","Terrain de la carte régionale. Rendements et dangers des expéditions non encore implémentés."),WORLD.ART+id+".png")
	for id in data.get("resources",{}):
		var r: Dictionary = data.resources[id]
		add_entry(3,Locale.localized(r,lang,id),describe("resources",id)+"\n\n"+tr2("Storage capacity: ","Capacité de stockage : ")+str(r.get("capacity","—")))
		entries.back()["group"] = "resources"
	var need_names: Dictionary = {"meal":["Food","Alimentation"],"water":["Drinking water","Eau potable"],"wash":["Hygiene","Hygiène"],"rent_low":["Lower district housing","Logement populaire"],"rent_high":["Upper district housing","Logement aisé"],"clothing":["Clothing","Vêtements"],"furniture":["Furniture","Mobilier"],"care":["Health","Santé"],"leisure":["Leisure","Loisirs"],"culture":["Culture","Culture"],"donation":["Spirituality","Spiritualité"],"tool":["Work equipment","Équipement professionnel"]}
	for id in need_names:
		var names: Array = need_names[id]
		add_entry(3,tr2(names[0],names[1]),describe("needs",id)+"\n\n"+tr2("Reference price (tokens): ","Tarif de référence (jetons) : ")+str(economy.get("prices",{}).get(id,"—")))
		entries.back()["group"] = "needs"
	var words: Dictionary = WORDS.TEXTS.get(lang,{})
	for id in data.get("occupations",{}):
		var d: Dictionary = data.occupations[id]
		var wages: Array = economy.get("wages",{}).get(id,[])
		var body: String = describe("jobs",id)+"\n\n"+str(words.get("occupation."+id+".description",""))
		add_entry(5,Locale.localized(d,lang,id),body)
		entries.back()["group"] = "jobs"
		entries.back()["wages"] = wages
		entries.back()["job_reference"] = local(job_reference.jobs.get(id,{}))
	for id in data.get("skills",{}):
		add_entry(5,Locale.localized(data.skills[id],lang,id),str(words.get("skill."+id+".description",tr2("Skill","Compétence"))))
		entries.back()["group"] = "skills"
		entries.back()["skill_domain"] = job_reference.skills.get(id,"")
	for id in building_reference:
		var d: Dictionary = data.get("buildings",{}).get(id,{"fr":"Maison du parrain","en":"Godfather’s house"})
		var body: String = describe("buildings",id)
		var refs: Array = building_reference.get(id,[])
		if not refs.is_empty():
			body += "\n\n"+reference_text(refs[0].function)
		add_entry(6,str(id)+" — "+Locale.localized(d,lang,id),body)
		entries.back()["building_id"] = id
		entries.back()["group"] = building_group(id)
	for book in ENC.BOOKS:
		add_entry(7,str(book.title),str(book.author)+"\n"+local(book.summary)+"\n\n"+tr2("Original English text","Texte original anglais"),str(book.cover),book.chapters)
	var root := VBoxContainer.new()
	add_child(root)
	var top := HBoxContainer.new()
	root.add_child(top)
	var heading := MenuStyle.heading(tr2("Bastion Archives","Archives du bastion"),36)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	button(top,tr2("✕  Close","✕  Fermer"),func(): closed.emit())
	root.add_child(HSeparator.new())
	var categories := HFlowContainer.new()
	root.add_child(categories)
	var labels := [tr2("Bestiary","Bestiaire"),tr2("Terrain & exploration","Terrains et exploration"),tr2("Resources & needs","Ressources et besoins"),tr2("Factions & religions","Factions et religions"),tr2("Jobs & skills","Métiers et compétences"),tr2("Buildings","Bâtiments"),tr2("Library","Bibliothèque")]
	for i in range(labels.size()):
		var b := Button.new()
		b.text = labels[i]
		b.toggle_mode = true
		b.pressed.connect(select_category.bind(i+1))
		categories.add_child(b)
		category_buttons.append(b)
	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(split)
	var nav := VBoxContainer.new()
	nav.custom_minimum_size.x = 280
	split.add_child(nav)
	query = LineEdit.new()
	query.placeholder_text = tr2("Search the archive…","Rechercher…")
	nav.add_child(query)
	group_filter = OptionButton.new()
	nav.add_child(group_filter)
	result_count = Label.new()
	result_count.add_theme_color_override("font_color",MenuStyle.MUTED)
	nav.add_child(result_count)
	listing = ItemList.new()
	listing.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav.add_child(listing)
	var reading := PanelContainer.new()
	reading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reading.add_theme_stylebox_override("panel",MenuStyle.style(MenuStyle.PANEL,MenuStyle.LINE,20))
	split.add_child(reading)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	reading.add_child(scroll)
	detail = VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation",14)
	scroll.add_child(detail)
	query.text_changed.connect(func(_value: String): refresh_list())
	group_filter.item_selected.connect(func(_index: int): refresh_list())
	listing.item_selected.connect(show_entry)
	select_category(1)

func building_group(id: String) -> String:
	var n := id.substr(1).to_int()
	if n in [2,3]:
		return "housing"
	if n in [28,30,31,43,45]:
		return "mafia"
	if n in [23,24,25,26,27]:
		return "religion"
	if n in [1,4,5,20,21,22,33,34,35,40,41,42,44]:
		return "civic"
	return "economy"

func groups() -> Array:
	match category:
		3: return [["resources",tr2("Resources","Ressources")],["needs",tr2("Needs","Besoins")]]
		5: return [["jobs",tr2("Professions","Métiers")],["skills",tr2("Skills","Compétences")]]
		6: return [["housing",tr2("Housing","Logements")],["economy",tr2("Economy & services","Économie et services")],["civic",tr2("Civic & security","Institutions et sécurité")],["religion",tr2("Religion","Religions")],["mafia",tr2("Mafia","Mafia")]]
	return []

func button(parent: Node, title: String, action: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.pressed.connect(action)
	parent.add_child(b)
func select_category(value: int) -> void:
	category = value
	for i in range(category_buttons.size()):
		category_buttons[i].set_pressed_no_signal(i+1 == category)
	filter_groups = groups()
	group_filter.clear()
	group_filter.add_item(tr2("All entries","Toutes les fiches"))
	for group in filter_groups:
		group_filter.add_item(str(group[1]))
	group_filter.visible = not filter_groups.is_empty()
	query.text = ""
	refresh_list()
func refresh_list() -> void:
	listing.clear()
	shown.clear()
	var selected_group: String = "" if group_filter.selected <= 0 else str(filter_groups[group_filter.selected-1][0])
	for entry in entries:
		if (selected_group.is_empty() or entry.get("group","") == selected_group) and entry.cat == category and (query.text.is_empty() or (entry.title+" "+entry.body).to_lower().contains(query.text.to_lower())):
			shown.append(entry)
			listing.add_item(entry.title)
	result_count.text = str(shown.size())+"  "+tr2("entries","fiches")
	clear_detail()
	if shown.is_empty():
		label(tr2("No matching entry.","Aucune fiche correspondante."))
	if not shown.is_empty():
		listing.select(0)
		show_entry(0)
func clear_detail() -> void:
	for child in detail.get_children():
		detail.remove_child(child)
		child.queue_free()
	scroll.set_deferred("scroll_vertical",0)
func label(value: String, font_size: int = 17) -> void:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",font_size)
	detail.add_child(l)
func show_entry(index: int) -> void:
	if index < 0 or index >= shown.size():
		return
	clear_detail()
	var entry: Dictionary = shown[index]
	detail.add_child(MenuStyle.heading(entry.title,34))
	detail.add_child(HSeparator.new())
	if not entry.image.is_empty() and ResourceLoader.exists(entry.image):
		var pic := TextureRect.new()
		pic.texture = load(entry.image) as Texture2D
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(0,280)
		detail.add_child(pic)
	label(entry.body)
	if not str(entry.get("job_reference","")).is_empty():
		detail.add_child(MenuStyle.heading(tr2("Workplaces & core skills","Lieux de travail et compétences dominantes"),24))
		label(str(entry.job_reference))
		label(tr2("Game design reference.","Référentiel de conception du jeu."),14)
	if entry.has("skill_domain"):
		var domains := {"physical":tr2("Physical","Physique"),"survival":tr2("Survival","Survie"),"practical":tr2("Practical","Pratique"),"social":tr2("Mental & social","Mentale et sociale")}
		label(tr2("Domain: ","Domaine : ")+str(domains.get(entry.skill_domain,"—")))
	if entry.has("wages") and not entry.wages.is_empty():
		detail.add_child(MenuStyle.heading(tr2("Salary progression","Évolution salariale"),24))
		var wages: Array = entry.wages
		var grid := HBoxContainer.new()
		detail.add_child(grid)
		for i in range(wages.size()):
			var c := PanelContainer.new()
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(c)
			var col := VBoxContainer.new()
			c.add_child(col)
			col.add_child(MenuStyle.heading("G"+str(i+1),22))
			col.add_child(cell_label(str(wages[i]),true))
			col.add_child(cell_label(tr2("tokens/day","jetons/jour")))
	if entry.has("wages") and entry.wages.is_empty():
		label(tr2("No salary grid available for this role.","Aucune grille de salaire disponible pour ce rôle."),14)
	if entry.has("building_id"):
		show_levels(str(entry.building_id))
	for chapter in entry.chapters:
		button(detail,str(chapter.number)+" — "+str(chapter.title),read_chapter.bind(index,chapter))
func read_chapter(index: int, chapter: Dictionary) -> void:
	clear_detail()
	button(detail,tr2("Back to book","Retour au livre"),show_entry.bind(index))
	var script: Script = load(str(chapter.path)) as Script
	if script == null:
		label(tr2("Chapter unavailable","Chapitre indisponible"))
		return
	var content: Dictionary = script.get_script_constant_map().get("DATA",{})
	label(str(content.get("title",chapter.title)),26)
	for paragraph in content.get("paragraphs",[]):
		label(str(paragraph))

func cell_label(value: String, emphasis: bool = false) -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override("font_size",16 if emphasis else 14)
	l.add_theme_color_override("font_color", MenuStyle.GOLD if emphasis else MenuStyle.IVORY)
	return l

func row(table: GridContainer, title: String, values: Array) -> void:
	var head := PanelContainer.new()
	head.custom_minimum_size.x = 132
	head.add_theme_stylebox_override("panel",MenuStyle.style(MenuStyle.BUTTON,MenuStyle.LINE,8))
	table.add_child(head)
	head.add_child(cell_label(title,true))
	for value in values:
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.add_theme_stylebox_override("panel",MenuStyle.style(MenuStyle.DARK,MenuStyle.LINE,8))
		table.add_child(panel)
		panel.add_child(cell_label(str(value)))

func reference_text(value: String) -> String:
	var translation: Dictionary = building_reference_text.get(value,{})
	return Locale.localized(translation,lang,value)

func show_levels(id: String) -> void:
	detail.add_child(MenuStyle.heading(tr2("Architectural evolution","Évolution architecturale"),26))
	var levels: Array = evolution_art.entries.get(id,{}).get("levels",[])
	var refs: Array = building_reference.get(id,[])
	var gallery := HBoxContainer.new()
	detail.add_child(gallery)
	for stage in levels:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gallery.add_child(card)
		var column := VBoxContainer.new()
		card.add_child(column)
		column.add_child(MenuStyle.heading(tr2("LEVEL ","NIVEAU ")+str(int(stage.level)),20))
		var texture: Texture2D = evolution_art.texture_for(id,int(stage.level))
		if texture != null:
			var pic := TextureRect.new()
			pic.texture = texture
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic.custom_minimum_size = Vector2(0,145)
			column.add_child(pic)
		else:
			column.add_child(cell_label(tr2("Illustration unavailable","Illustration indisponible")))
		column.add_child(cell_label(Locale.localized(stage,lang)))
	if levels.is_empty():
		label(tr2("Illustrations not yet available.","Illustrations non encore disponibles."),14)
	label(tr2("Design reference • Source values may differ from the current simulation.","Référentiel de conception • Les valeurs peuvent différer de la simulation actuelle."),14)
	if refs.is_empty():
		return
	var table := GridContainer.new()
	table.columns = refs.size()+1
	table.add_theme_constant_override("h_separation",3)
	table.add_theme_constant_override("v_separation",3)
	detail.add_child(table)
	var fields: Array = [
		[tr2("Level","Niveau"),"level"],[tr2("Capacity","Capacité"),"capacity"],[tr2("Unit","Unité"),"unit"],[tr2("Jobs","Emplois"),"jobs"],[tr2("Professions","Métiers"),"occupations"],
		[tr2("Wood","Bois"),"wood"],[tr2("Metal","Métal"),"metal"],[tr2("Stone","Pierre"),"stone"],[tr2("Tokens (excl. wages)","Jetons (hors salaires)"),"tokens"],
		[tr2("Person-days","Journées-personnes"),"labor"],[tr2("Days / 4 workers","Jours / 4 ouvriers"),"duration"],[tr2("Parts / day","Pièces / jour"),"parts"],[tr2("Payroll / day","Masse salariale / jour"),"payroll"],[tr2("Reference wage","Salaire de référence"),"wage"],
		[tr2("Effects","Effets"),"effects"],[tr2("Ownership","Propriété"),"owner"],[tr2("Condition","Condition"),"condition"],[tr2("Prerequisites","Prérequis"),"prerequisites"],[tr2("Source status","Statut source"),"status"]]
	for field in fields:
		if field[1] in ["wood","parts","effects"]:
			var title: String = {"wood":tr2("Construction & upgrades","Construction et améliorations"),"parts":tr2("Daily operation","Fonctionnement quotidien"),"effects":tr2("Conditions & effects","Conditions et effets")}[field[1]]
			detail.add_child(MenuStyle.heading(title,23))
			table = GridContainer.new()
			table.columns = refs.size()+1
			table.add_theme_constant_override("h_separation",3)
			table.add_theme_constant_override("v_separation",3)
			detail.add_child(table)
			row(table,tr2("Level","Niveau"),[1,2,3])
		var values: Array = []
		for ref in refs:
			var value = ref.get(field[1],"—")
			values.append(reference_text(value) if value is String else value)
		row(table,str(field[0]),values)
