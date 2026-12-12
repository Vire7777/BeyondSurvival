extends Control
const LeaderProfiles = preload("res://simulation/leader_profiles.gd")
const MenuStyle = preload("res://presentation/menu_style.gd")
const FrontStyle = preload("res://presentation/front_menu_style.gd")
const ProfessionalMastery = preload("res://simulation/production.gd")
const FRONT_VERSION: String = "v"+preload("res://version.gd").GAME
const BastionSetup = preload("res://simulation/bastion_setup.gd")
const Encyclopedia = preload("res://presentation/encyclopedia.gd")
var encyclopedia_overlay: Control
const EvolutionArt = preload("res://presentation/evolution_art.gd")
const Simulation = preload("res://simulation/simulation.gd")
const SaveSystem = preload("res://persistence/save_system.gd")
const TownView = preload("res://presentation/graphic_lab_view.gd")
const NavigationMap = preload("res://presentation/navigation_map.gd")
const StrategicPlan = preload("res://presentation/strategic_plan.gd")
const ExternalMarket = preload("res://simulation/external_market.gd")
const WorldMap = preload("res://presentation/world_map.gd")
const AudioDirector = preload("res://presentation/audio_director.gd")
const BACK = MenuStyle.DARK
const PANEL = MenuStyle.PANEL
const TEXT = MenuStyle.IVORY
const MUTED = MenuStyle.MUTED
const ACCENT = MenuStyle.GOLD
var sim = Simulation.new()
var saves = SaveSystem.new()
var speed: int = 0
var accumulator: float = 0.0
var hour_seconds: float = 3.75
var language: String = "en"
var selected_resident: String = ""
var selected_building: String = ""
var snapshot: Dictionary = {}
var ui_root: Control
var map_view
var side_panel: PanelContainer
var tabs: TabContainer
var date_label: Label
var city_label: Label
var status_label: Label
var metrics: Dictionary = {}
var overview_label: Label
var building_label: Label
var expedition_yard_button: Button
var expedition_panel: PanelContainer
var expedition_active_label: Label
var expedition_history_label: Label
var expedition_content: VBoxContainer
var expedition_refresh: Callable
var expedition_coord := Vector2i.ZERO
var forge_controls: VBoxContainer
var forge_tools: SpinBox
var forge_weapons: SpinBox
var forge_armor: Label
var site_controls: VBoxContainer
var site_crew: SpinBox
var upgrade_controls: VBoxContainer
var upgrade_label: Label
var upgrade_button: Button
var relay_controls: VBoxContainer
var relay_quota: SpinBox
var transfer_controls: VBoxContainer
var transfer_source: OptionButton
var transfer_count: SpinBox
var transfer_button: Button
var transfer_sources: Array[String] = []
var vacancy_label: Label
var clearing_label: Label
var clearing_button: Button
var clearing_crew: SpinBox
var relay_emigration: CheckBox
var import_toggle: CheckButton
var ration_label: Label
var people_list: ItemList
var people_filter: LineEdit
var person_label: Label
var dismiss_button: Button
var journal_label: Label
var debug_label: Label
var seed_input: LineEdit
var ration_choice: OptionButton
var tax_spin: SpinBox
var burner_label: Label
var event_panel: PanelContainer
var event_title: Label
var event_body: Label
var event_advice: Label
var event_choices: VBoxContainer
var event_deadline: Label
var event_shown: String = ""
var council_label: Label
var burner_accept: Button
var burner_refuse: Button
var time_buttons: Dictionary = {}
var compact_button: Button
var compact_details: bool = false
var lab_mode: bool = true
var lab_ash: bool = true
var lab_labels: bool = false
var focus_city: bool = false
var lab_button: Button
var ash_button: Button
var labels_button: Button
var focus_button: Button
var compact: bool = false
var new_dialog: ConfirmationDialog
var load_dialog: ConfirmationDialog
var fps_elapsed: float = 0.0
var boot_error: String = ""
var view_mode: int = 2
var view_buttons: Dictionary = {}
var mini_label: Label
var time_panel: PanelContainer
var resources_panel: PanelContainer
var utility_panel: PanelContainer
var bottom_panel: PanelContainer
var mini_panel: PanelContainer
var settings_panel: PanelContainer
var audio: Node
var region_view
var strategic_view
var minimap
var detail_title: Label
var loan_label: Label
var loan_button: Button
var economy_label: Label
var project_label: Label
var project_accept: Button
var project_refuse: Button
var org_policy_controls: Dictionary = {}
var menu_buttons: Dictionary = {}
# Presentation-only state. Intentionally outside save-game and simulation state.
var evolution_art = EvolutionArt.new()
var visual_levels: Dictionary = {}
var lab_previews: Dictionary = {}
var demolished: Dictionary = {}
var lab_type: String = "B01"
var lab_level: int = 1
var lab_parcel: String = ""
var gate_open: bool = false
var fog_enabled: bool = true
var construction_controls: VBoxContainer
var lab_catalog: OptionButton
var lab_title: Label
var lab_status: Label
var level_buttons: Array[Button] = []
var level_images: Array[TextureRect] = []
var place_preview_button: Button
var remove_preview_button: Button
var demolish_button: Button
var demolish_dialog: ConfirmationDialog
var gate_pose_button: Button
var lab_render_key: String = ""


func tr2(en: String,fr: String) -> String:
	return fr if language == "fr" else en

var startup_menu: Control
var menu_column: VBoxContainer
var menu_error: Label
var setup_name: LineEdit
var setup_seed: LineEdit
var setup_leader: LineEdit
var setup_age: SpinBox
var setup_gender: OptionButton
var setup_background: OptionButton
var setup_description: Label
var setup_population: OptionButton
var setup_difficulty: OptionButton
var setup_start_summary: Label
var setup_draft: Dictionary = {}
var setup_locks: Dictionary = {}
const SCENARIOS = [["S01", "The announced war", "La Guerre annoncée", "Prepare for invasion and remain in power.", "préparer puis survivre à une invasion annoncée ; défense, réserves et maintien au pouvoir"], ["S02", "Days of ash", "Les Jours de cendre", "Survive 45 days and preserve people and reserves.", "survivre 45 jours, population et réserves minimales à la fin"], ["S03", "Age of merchants", "L'Âge des marchands", "Build and maintain public wealth.", "atteindre une richesse publique nette cible et la conserver 7 jours"], ["S04", "All for one", "Tous pour un", "Develop collective ownership and access to essentials.", "part majoritaire des actifs/production collective, accès aux besoins, maintien 7 jours"], ["S05", "Council of shadows", "Le Conseil des ombres", "Establish lasting mafia power.", "établir un pouvoir mafieux durable via influence, revenus et représentation"], ["S06", "The new faith", "La Foi nouvelle", "Build and sustain a major religious institution.", "obtenir une grande institution religieuse, la construire, assurer activité et soutien sur une durée"], ["S07", "Bastion of scholars", "Le Bastion des savants", "Develop knowledge in several fields.", "débloquer plusieurs développements dans au moins trois domaines et les mettre en service"], ["S08", "Open gates", "Les Portes ouvertes", "Welcome refugees and secure their needs.", "accueillir un quota de réfugiés, assurer leur logement et besoins pendant une période"], ["S09", "The republic", "La République", "Maintain free elections and civic support.", "maintenir élections libres et seuil de soutien/participation après un scrutin, besoins minimaux"], ["S10", "Iron fist", "Le Poing de fer", "Maintain a concentrated executive and loyal guard.", "régime exécutif concentré, stabilité et garde loyale pendant une durée"], ["S11", "The starving", "Les Affamés", "Overcome severe food shortages.", "partir avec pénurie grave et atteindre autonomie alimentaire et réserve durable"], ["S12", "The white death", "La Mort Blanche", "Protect residents from environmental threats.", "gérer une manifestation du réseau mycélien et ses dangers environnementaux, protéger la population"], ["S13", "The great desert", "Le Grand Désert", "Discover sites and establish trade.", "découvrir des sites et ouvrir des échanges réellement utilisés"], ["S14", "The final tribute", "Le Dernier Tribut", "Seek independence from the Burners.", "s'affranchir de l'autorité des Brûleurs selon condition diplomatique ou conflit"], ["S15", "The great alliance", "La Grande Alliance", "Honor pacts against a common threat.", "conclure et honorer des pactes avec plusieurs voisins contre une menace"]]
var leader_catalog: Dictionary = LeaderProfiles.data()
var leader_traits: Array = []
var trait_buttons: Dictionary = {}
var trait_budget: Label
var leader_summary: VBoxContainer
var menu_body: HBoxContainer
var leader_launch: Button
var dossier_right: VBoxContainer
var menu_footer: VBoxContainer

func _ready() -> void:
	audio = AudioDirector.new()
	audio.name = "Audio"
	add_child(audio)
	make_theme()
	if not evolution_art.load_catalog():
		push_warning("Evolution art catalogue incomplete")
	resized.connect(adapt_game_layout)
	show_start_menu()

func adapt_game_layout() -> void:
	if is_instance_valid(ui_root) and not ui_root.is_queued_for_deletion():
		adapt_layout()

func menu_art() -> Texture2D:
	return preload("res://art/menu/bastion_at_dusk.webp")

func menu_page(heading: String, home: bool = false, setup_stage: int = 0) -> void:
	if is_instance_valid(startup_menu):
		remove_child(startup_menu)
		startup_menu.queue_free()
	startup_menu = Control.new()
	startup_menu.name = "FrontMenu"
	startup_menu.theme = FrontStyle.theme()
	add_child(startup_menu)
	startup_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var art := FrontStyle.picture(startup_menu,menu_art())
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var atmosphere := ShaderMaterial.new()
	atmosphere.shader = preload("res://art/menu/menu_atmosphere.gdshader")
	atmosphere.set_shader_parameter("left_shade",0.48 if home else 0.64)
	shade.material = atmosphere
	startup_menu.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if home:
		build_home_layout()
		return

	var shell := Control.new()
	startup_menu.add_child(shell)
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if setup_stage == 0:
		shell.anchor_right = 0.62
		shell.custom_minimum_size.x = 465
	shell.offset_left = 28
	shell.offset_top = 25
	shell.offset_right = -28
	shell.offset_bottom = -25
	var shell_frame := FrontStyle.pane(shell,"frame",6)
	shell_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layer := Control.new()
	shell_frame.add_child(layer)
	FrontStyle.surface(layer)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation",0)
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,12)

	var eyebrow := "SOUPIR  /  BEYOND SURVIVAL"
	if setup_stage != 0:
		eyebrow = tr2("NEW GAME  /  SANDBOX","NOUVELLE PARTIE  /  BAC À SABLE")
		if setup_draft.get("mode") == "scenario":
			eyebrow = tr2("NEW GAME  /  PILOT SCENARIO","NOUVELLE PARTIE  /  SCÉNARIO PILOTE")
	add_menu_banner(root,eyebrow,heading)
	FrontStyle.rule(root,Color("ac8a56"))

	var content := MarginContainer.new()
	for side in ["top","bottom","left","right"]:
		content.add_theme_constant_override("margin_"+side,14)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(content)
	menu_body = HBoxContainer.new()
	menu_body.add_theme_constant_override("separation",14)
	content.add_child(menu_body)
	if setup_stage != 0:
		add_setup_rail(menu_body,setup_stage)
	if setup_stage == 0:
		menu_column = menu_scroll(menu_body)
	else:
		var form := FrontStyle.pane(menu_body,"frame",16)
		form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		form.size_flags_stretch_ratio = 1.18
		menu_column = menu_scroll(form)

	FrontStyle.rule(root,Color("ac8a56"))
	menu_footer = VBoxContainer.new()
	menu_footer.add_theme_constant_override("separation",4)
	root.add_child(menu_footer)
	if setup_stage == 0:
		menu_footer.add_child(FrontStyle.label("BEYOND SURVIVAL   ·   "+FRONT_VERSION,13,FrontStyle.MUTED))

func build_home_layout() -> void:
	var screen_border := Panel.new()
	screen_border.add_theme_stylebox_override("panel",FrontStyle.plate("focus",0,0))
	screen_border.modulate.a = 0.60
	screen_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	startup_menu.add_child(screen_border)
	screen_border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,15)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	startup_menu.add_child(column)
	column.anchor_left = 0.125
	column.anchor_top = 0.08
	column.anchor_right = 0.41
	column.anchor_bottom = 0.91
	var brand := FrontStyle.label("S O U P I R",65,FrontStyle.IVORY,true)
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_color_override("font_shadow_color",Color("0c0806"))
	brand.add_theme_constant_override("shadow_offset_y",3)
	column.add_child(brand)
	FrontStyle.rule(column,Color("b89760"))
	var subtitle := FrontStyle.label("B E Y O N D   S U R V I V A L",20,FrontStyle.GOLD,true)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)
	FrontStyle.rule(column,Color("b89760"))
	var gap := Control.new()
	gap.custom_minimum_size.y = 5
	column.add_child(gap)
	menu_column = menu_scroll(column)
	menu_column.add_theme_constant_override("separation",8)
	var version := FrontStyle.label(FRONT_VERSION,13,FrontStyle.IVORY)
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	startup_menu.add_child(version)
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	version.offset_left = 34
	version.offset_top = -43
	version.offset_right = 130
	version.offset_bottom = -23

func menu_scroll(parent: Control, gap: int = 8) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	parent.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",gap)
	scroll.add_child(column)
	return column

func add_menu_banner(parent: VBoxContainer, eyebrow: String, heading: String) -> void:
	var banner := Control.new()
	banner.custom_minimum_size.y = 98
	banner.clip_contents = true
	parent.add_child(banner)
	var image := FrontStyle.picture(banner,menu_art())
	image.anchor_left = 0.32
	image.anchor_right = 1.0
	image.anchor_bottom = 1.0
	image.modulate = Color(0.65,0.65,0.61,0.66)
	var shade := ColorRect.new()
	shade.color = Color("16100c65")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation",4)
	banner.add_child(titles)
	titles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,14)
	titles.add_child(FrontStyle.label(eyebrow,13,FrontStyle.IVORY))
	var title := FrontStyle.label(heading.to_upper(),35,FrontStyle.GOLD,true)
	title.add_theme_color_override("font_shadow_color",Color("100a07"))
	title.add_theme_constant_override("shadow_offset_y",2)
	titles.add_child(title)

func setup_back_to_bastion() -> void:
	remember_leader()
	show_setup()

func add_setup_rail(parent: HBoxContainer, stage: int) -> void:
	var rail := FrontStyle.pane(parent,"frame",8)
	rail.custom_minimum_size.x = 167
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	rail.add_child(stack)
	var names := [tr2("1  BASTION","1  LE BASTION"),tr2("2  LEADER","2  LE DIRIGEANT")]
	for i in range(names.size()):
		var current := i + 1 == stage
		var text: String = names[i]+("  ✓" if i + 1 < stage else "")
		var action := show_setup if i == 0 else advance_setup
		if stage == 2 and i == 0:
			action = setup_back_to_bastion
		var button := menu_control(stack,text,action,current)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size",13)
		button.disabled = i + 1 >= stage
		if current:
			button.add_theme_stylebox_override("disabled",FrontStyle.plate("gold"))
			button.add_theme_color_override("font_disabled_color",FrontStyle.IVORY)
	var rail_art := Control.new()
	rail_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rail_art.clip_contents = true
	stack.add_child(rail_art)
	var rail_texture := AtlasTexture.new()
	rail_texture.atlas = menu_art()
	var extent := rail_texture.atlas.get_size()
	rail_texture.region = Rect2(extent.x * (0.73 if stage == 1 else 0.004),0,extent.x * 0.20,extent.y)
	var illustration := FrontStyle.picture(rail_art,rail_texture)
	illustration.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	illustration.modulate = Color("a99a7c")

func menu_control(parent: Control, value: String, action: Callable, primary: bool = false, icon_id: String = "") -> Button:
	var button := make_button(parent,value,action)
	button.custom_minimum_size.y = 42
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_theme_font_override("font",FrontStyle.serif())
	button.add_theme_font_size_override("font_size",18)
	if not icon_id.is_empty():
		match icon_id:
			"random": button.icon = preload("res://art/menu/random.svg")
			"tools": button.icon = preload("res://art/menu/tools.svg")
			"exit": button.icon = preload("res://art/menu/exit.svg")
			_: button.icon = hud_icon(icon_id)
		button.add_theme_constant_override("icon_max_width",21)
	if primary:
		FrontStyle.primary(button)
	return button

func menu_action(value: String, action: Callable, primary: bool = false, icon_id: String = "") -> Button:
	var button := menu_control(menu_column,value,action,primary,icon_id)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 47
	return button

func show_start_menu() -> void:
	menu_page("",true)
	audio.play_menu()
	menu_action(tr2("NEW GAME","NOUVELLE PARTIE"),show_modes,true,"play")
	menu_action(tr2("LOAD GAME","CHARGER"),menu_load,false,"journal")
	menu_action(tr2("ENCYCLOPEDIA","ENCYCLOPÉDIE"),show_encyclopedia,false,"overview")
	menu_action(tr2("OPTIONS","OPTIONS"),show_start_settings,false,"settings")
	menu_action("DEBUG",begin_debug,false,"tools")
	menu_action(tr2("QUIT","QUITTER"),func(): get_tree().quit(),false,"exit")
	menu_error = FrontStyle.label("",14,Color("ffb9a2"))
	menu_column.add_child(menu_error)

func show_modes() -> void:
	menu_page(tr2("New game","Nouvelle partie"))
	menu_action(tr2("Sandbox","Bac à sable"),begin_sandbox,true,"buildings")
	menu_column.add_child(FrontStyle.label(tr2("Take charge of a bastion and govern without a scripted deadline.","Prenez la tête d’un bastion et gouvernez sans échéance imposée."),16,FrontStyle.MUTED))
	menu_action(tr2("Scenarios","Scénarios"),show_scenarios,false,"journal")
	menu_column.add_child(FrontStyle.label(tr2("Discover the challenges of Beyond Survival.","Découvrez les défis de Beyond Survival."),16,FrontStyle.MUTED))
	menu_action(tr2("‹ Main menu","‹ Menu principal"),show_start_menu)

func begin_debug() -> void:
	var candidate = Simulation.new()
	if not candidate.new_game(2026,{"mode":"debug","population":60,"difficulty":"normal","bastion_name":"DEBUG","leader_name":"Debug","age":35,"gender":"male","background":"gatherer"}):
		menu_error.text = candidate.last_error
		return
	enter_game(candidate)
	set_view_mode(2)
	show_tab(4)

func begin_sandbox() -> void:
	setup_draft = {"mode":"sandbox","population":BastionSetup.DEFAULT_POPULATION,"difficulty":BastionSetup.DEFAULT_DIFFICULTY,"bastion_name":"","seed":"","leader_name":"","age":35,"gender":"male","background":"gatherer"}
	setup_locks.clear()
	show_setup()

func show_scenarios() -> void:
	menu_page(tr2("Scenario archive","Archives des scénarios"))
	menu_column.add_child(make_label(tr2("Design catalog • Full objectives are not yet available. The pilot allows testing locked setup fields.","Catalogue de conception • Objectifs complets à venir. Le pilote permet de tester les paramètres verrouillés."),15,MenuStyle.MUTED))
	menu_action(tr2("PILOT / Founding a bastion →","PILOTE / Fondation d'un bastion →"),begin_pilot,true)
	for row in SCENARIOS:
		menu_action(str(row[0])+"  /  "+tr2(str(row[1]),str(row[2]))+"  —  "+tr2("planned","prévu"),show_scenario_details.bind(row))
	menu_action(tr2("← Back","← Retour"),show_modes)

func show_scenario_details(row: Array) -> void:
	menu_page(str(row[0])+"  /  "+tr2(str(row[1]),str(row[2])))
	menu_column.add_child(make_label(tr2("PROPOSED OBJECTIVE","OBJECTIF PROPOSÉ"),14,MenuStyle.GOLD))
	menu_column.add_child(make_label(tr2(str(row[3]),str(row[4])),20,MenuStyle.IVORY))
	menu_column.add_child(HSeparator.new())
	menu_column.add_child(make_label(tr2("Scenario rules and victory conditions are not implemented yet.","Les règles et conditions de victoire de ce scénario ne sont pas encore implémentées."),16,MenuStyle.MUTED))
	var unavailable := menu_action(tr2("Scenario unavailable","Scénario indisponible"),func(): pass)
	unavailable.disabled = true
	menu_action(tr2("← Scenario archive","← Archives des scénarios"),show_scenarios)

func begin_pilot() -> void:
	setup_draft = {"mode":"scenario","scenario_id":"pilot","population":60,"difficulty":"normal","bastion_name":"","seed":"2026","leader_name":"","age":35,"gender":"male","background":"gatherer"}
	setup_locks = {"seed":"2026","population":60,"difficulty":"normal","background":"gatherer"}
	show_setup()

func menu_field(label_text: String, hint: String, roll: Callable) -> LineEdit:
	menu_column.add_child(FrontStyle.label(label_text,15))
	var row := HBoxContainer.new()
	menu_column.add_child(row)
	var field := LineEdit.new()
	field.placeholder_text = hint
	field.max_length = 80
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(field)
	var dice := menu_control(row,"",roll,false,"random")
	dice.tooltip_text = tr2("Generate a value","Générer une valeur")
	dice.accessibility_name = dice.tooltip_text
	dice.custom_minimum_size.x = 42
	return field

func menu_options(label_text: String, items: Array) -> OptionButton:
	menu_column.add_child(FrontStyle.label(label_text,15))
	var choice := OptionButton.new()
	choice.fit_to_longest_item = false
	choice.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	choice.custom_minimum_size.y = 39
	for item in items:
		choice.add_item(str(item))
	menu_column.add_child(choice)
	return choice

func setup_caption(key: String, title: String) -> String:
	return title+"  •  "+tr2("FIXED BY SCENARIO","IMPOSÉ PAR LE SCÉNARIO") if setup_locks.has(key) else title

func show_setup() -> void:
	menu_page(tr2("Create the bastion","Créer le bastion"),false,1)
	var scenario: bool = setup_draft.get("mode") == "scenario"
	menu_column.add_child(FrontStyle.label(tr2("BASTION SETTINGS","PARAMÈTRES DU BASTION"),20,FrontStyle.GOLD,true))
	FrontStyle.rule(menu_column)
	setup_name = menu_field(setup_caption("bastion_name",tr2("Bastion name","Nom du bastion")),tr2("Generated if empty","Généré si vide"),roll_bastion_name)
	setup_name.text = str(setup_draft.get("bastion_name",""))
	setup_name.editable = not setup_locks.has("bastion_name")
	setup_seed = menu_field(setup_caption("seed",tr2("World seed","Graine du monde")),tr2("Generated if empty","Générée si vide"),roll_world_seed)
	setup_seed.text = str(setup_draft.get("seed",""))
	setup_seed.editable = not setup_locks.has("seed")
	for field in [setup_name,setup_seed]:
		field.get_parent().get_child(1).disabled = not field.editable
	var population_choices := BastionSetup.WORKER_HOUSING.keys()
	if setup_locks.has("population"):
		population_choices = [int(setup_locks.population)]
	var populations: Array = []
	for count in population_choices:
		populations.append(tr2("%d residents","%d habitants") % count)
	setup_population = menu_options(setup_caption("population",tr2("Starting population","Population initiale")),populations)
	for i in range(population_choices.size()):
		setup_population.set_item_id(i,int(population_choices[i]))
	setup_population.select(maxi(0,setup_population.get_item_index(int(setup_draft.population))))
	setup_population.disabled = setup_locks.has("population")

	var difficulty_ids := BastionSetup.DIFFICULTIES.keys()
	if setup_locks.has("difficulty"):
		difficulty_ids = [str(setup_locks.difficulty)]
	var difficulty_labels: Array = []
	for id in difficulty_ids:
		difficulty_labels.append(difficulty_name(id))
	setup_difficulty = menu_options(setup_caption("difficulty",tr2("Difficulty","Difficulté")),difficulty_labels)
	for i in range(difficulty_ids.size()):
		setup_difficulty.set_item_metadata(i,difficulty_ids[i])
	setup_difficulty.select(maxi(0,difficulty_ids.find(str(setup_draft.difficulty))))
	setup_difficulty.disabled = setup_locks.has("difficulty")
	var paper := paper_column(menu_body,tr2("PILOT SCENARIO","SCÉNARIO PILOTE") if scenario else tr2("SANDBOX","BAC À SABLE"),280)
	var intro := tr2("Take charge of an inhabited bastion. Develop its districts and govern through shortages, faction demands and pressure from outside the walls.","Prenez la tête d’un bastion peuplé. Développez ses quartiers et gouvernez malgré les pénuries, les demandes des factions et les pressions au-delà des murs.")
	if scenario:
		intro = tr2("The pilot uses a fixed world seed, population, difficulty and origin for the leader. Its scripted objectives are planned.","Le pilote fixe la graine du monde, la population, la difficulté et l’origine du dirigeant. Ses objectifs scénarisés sont prévus.")
	paper.add_child(FrontStyle.label(intro,17,FrontStyle.INK))
	FrontStyle.rule(paper,Color("947451"))
	paper.add_child(FrontStyle.label(tr2("Starting conditions","Conditions de départ"),18,FrontStyle.INK,true))
	setup_start_summary = FrontStyle.label("",16,FrontStyle.PAPER_MUTED)
	paper.add_child(setup_start_summary)
	setup_population.item_selected.connect(refresh_start_summary)
	setup_difficulty.item_selected.connect(refresh_start_summary)
	refresh_start_summary(0)
	var city := TextureRect.new()
	city.texture = preload("res://art/buildings/b01_l1.png")
	city.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	city.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	city.custom_minimum_size.y = 105
	city.modulate = Color("a88a60")
	city.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(city)
	var actions := setup_action_bar()
	menu_control(actions,tr2("‹  BACK","‹  RETOUR"),show_scenarios if scenario else show_modes)
	menu_spacer(actions)
	menu_control(actions,tr2("NEXT: CREATE THE LEADER  ›","SUIVANT : CRÉER LE DIRIGEANT  ›"),advance_setup,true)

func difficulty_name(id: String) -> String:
	match id:
		"easy": return tr2("Easy","Facile")
		"hard": return tr2("Hard","Difficile")
		_: return tr2("Normal","Normale")

func refresh_start_summary(_selected: int) -> void:
	var population := setup_population.get_selected_id()
	var difficulty := str(setup_difficulty.get_selected_metadata())
	var modifier := roundi((float(BastionSetup.DIFFICULTIES[difficulty])-1.0)*100.0)
	var summary := tr2("%d residents · %s","%d habitants · %s") % [population,difficulty_name(difficulty)]
	if modifier != 0:
		summary += "\n"+tr2("%+d%% starting supplies and treasury","%+d %% de réserves et de trésorerie au départ") % modifier
	setup_start_summary.text = summary

func roll_bastion_name() -> void:
	if not setup_name.editable:
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var town := Simulation.Town.new()
	setup_name.text = str(town.generate(rng).name)

func roll_world_seed() -> void:
	if setup_seed.editable:
		setup_seed.text = str(randi_range(0,2147483647))

func setup_action_bar() -> HBoxContainer:
	menu_error = FrontStyle.label("",14,Color("ffb9a2"))
	menu_error.custom_minimum_size.y = 19
	menu_footer.add_child(menu_error)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",10)
	menu_footer.add_child(actions)
	return actions

func menu_spacer(parent: Control) -> void:
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(spacer)

func paper_column(parent: Control, heading: String, width: int) -> VBoxContainer:
	var panel := FrontStyle.pane(parent,"paper",3)
	panel.custom_minimum_size = Vector2(width,180)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 0.90
	var layer := Control.new()
	panel.add_child(layer)
	FrontStyle.surface(layer,true)
	var paper := VBoxContainer.new()
	paper.add_theme_constant_override("separation",9)
	layer.add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,13)
	var title := FrontStyle.label(heading,21,FrontStyle.INK,true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paper.add_child(title)
	FrontStyle.rule(paper,Color("947451"))
	return menu_scroll(paper,10)

func advance_setup() -> void:
	var raw := setup_seed.text.strip_edges()
	if not raw.is_empty() and (not raw.is_valid_int() or raw.to_int() < 0 or raw.to_int() > 2147483647):
		menu_error.text = tr2("Invalid seed (0–2147483647).","Graine invalide (0–2147483647).")
		return
	setup_draft.bastion_name = setup_name.text.strip_edges()
	setup_draft.seed = raw
	setup_draft.population = setup_population.get_selected_id()
	setup_draft.difficulty = str(setup_difficulty.get_selected_metadata())
	for key in setup_locks:
		setup_draft[key] = setup_locks[key]
	show_leader_setup()

func profile_text(row: Dictionary, key: String = "") -> String:
	return str(row.get(key+language,row.get(key+"en","")))

func show_leader_setup() -> void:
	menu_page(tr2("Create the leader","Créer le dirigeant"),false,2)
	leader_traits = setup_draft.get("leader_traits",[]).duplicate()
	trait_buttons.clear()
	menu_column.add_child(FrontStyle.label(tr2("IDENTITY","IDENTITÉ"),21,FrontStyle.GOLD,true))
	FrontStyle.rule(menu_column)
	setup_leader = menu_field(setup_caption("leader_name",tr2("Name","Nom")),tr2("Generated if empty","Généré si vide"),roll_leader_name)
	setup_leader.text = str(setup_draft.leader_name)
	setup_leader.editable = not setup_locks.has("leader_name")
	setup_leader.get_parent().get_child(1).disabled = not setup_leader.editable
	menu_column.add_child(FrontStyle.label(setup_caption("age",tr2("Age","Âge")),15))
	setup_age = SpinBox.new()
	setup_age.min_value = 18
	setup_age.max_value = 80
	setup_age.value = int(setup_draft.age)
	setup_age.editable = not setup_locks.has("age")
	setup_age.custom_minimum_size.y = 36
	menu_column.add_child(setup_age)
	setup_gender = menu_options(setup_caption("gender",tr2("Gender","Genre")),[tr2("Male","Homme"),tr2("Female","Femme")])
	setup_gender.select(0 if setup_draft.gender == "male" else 1)
	setup_gender.disabled = setup_locks.has("gender")
	FrontStyle.rule(menu_column)
	menu_column.add_child(FrontStyle.label(tr2("BACKGROUND","PASSÉ"),21,FrontStyle.GOLD,true))
	add_background_field()

	var traits_panel := FrontStyle.pane(menu_body,"frame",15)
	traits_panel.custom_minimum_size.x = 275
	traits_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	traits_panel.size_flags_stretch_ratio = 1.14
	dossier_right = VBoxContainer.new()
	traits_panel.add_child(dossier_right)
	dossier_right.add_child(FrontStyle.label(tr2("LEADER TRAITS","TRAITS DU DIRIGEANT"),21,FrontStyle.GOLD,true))
	trait_budget = FrontStyle.label("",14,FrontStyle.IVORY)
	dossier_right.add_child(trait_budget)
	FrontStyle.rule(dossier_right)
	var trait_list := menu_scroll(dossier_right,4)
	for group in [1,-1,0]:
		var group_name := tr2("Qualities","Qualités") if group == 1 else (tr2("Flaws","Défauts") if group == -1 else tr2("Temperament","Tempérament"))
		trait_list.add_child(FrontStyle.label(group_name,15,FrontStyle.GOLD,true))
		for row in leader_catalog.traits:
			if signi(int(row.cost)) != group:
				continue
			add_trait_row(trait_list,row)
	leader_summary = paper_column(menu_body,tr2("LEADER PROFILE","PROFIL DU DIRIGEANT"),263)

	var actions := setup_action_bar()
	menu_control(actions,tr2("‹  PREVIOUS: BASTION","‹  PRÉCÉDENT : LE BASTION"),setup_back_to_bastion)
	menu_spacer(actions)
	var random := menu_control(actions,tr2("RANDOM PROFILE","PROFIL ALÉATOIRE"),randomize_leader_profile,false,"random")
	random.disabled = setup_locks.has("leader_traits") and setup_locks.has("background")
	menu_spacer(actions)
	leader_launch = menu_control(actions,tr2("START THE GAME  ›","COMMENCER LA PARTIE  ›"),start_configured_game,true)
	setup_leader.text_changed.connect(func(_value): refresh_leader_dossier())
	setup_age.value_changed.connect(func(_value): refresh_leader_dossier())
	setup_gender.item_selected.connect(func(_value): refresh_leader_dossier())
	setup_background.item_selected.connect(func(index):
		update_background_description(index)
		refresh_leader_dossier())
	refresh_leader_dossier()

func add_background_field() -> void:
	var names: Array = []
	var selected := 0
	for row in leader_catalog.backgrounds:
		if row.id == setup_draft.background:
			selected = names.size()
		names.append(profile_text(row)+(" · "+tr2("Locked","Verrouillé") if not row.available else ""))
	setup_background = menu_options(setup_caption("background",tr2("Origin / former occupation","Origine / ancien métier")),names)
	for i in range(leader_catalog.backgrounds.size()):
		var row: Dictionary = leader_catalog.backgrounds[i]
		setup_background.set_item_disabled(i,not row.available)
		setup_background.get_popup().set_item_tooltip(i,profile_text(row,"effect_") if row.available else tr2("Unlock planned: ","Déblocage prévu : ")+profile_text(row,"lock_"))
	setup_background.select(selected)
	setup_background.disabled = setup_locks.has("background")
	setup_description = FrontStyle.label("",15,FrontStyle.IVORY)
	menu_column.add_child(setup_description)
	update_background_description(selected)

func add_trait_row(parent: Control, row: Dictionary) -> void:
	var button := Button.new()
	button.toggle_mode = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text = profile_text(row)
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_theme_font_size_override("font_size",15)
	button.custom_minimum_size.y = 32
	for state in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
		var variant: String = {"normal":"steel","hover":"hover","pressed":"gold","hover_pressed":"gold_hover","disabled":"disabled","focus":"focus"}[state]
		var style := FrontStyle.plate(variant,8,4)
		style.content_margin_right = 38
		button.add_theme_stylebox_override(state,style)
	button.button_pressed = row.id in leader_traits
	button.tooltip_text = profile_text(row,"effect_")+"\n"+(tr2("Applied","Appliqué") if row.active else tr2("Planned","Prévu"))
	button.toggled.connect(toggle_leader_trait.bind(str(row.id)))
	parent.add_child(button)
	trait_buttons[row.id] = button
	var cost := FrontStyle.label("%+d" % int(row.cost) if int(row.cost) != 0 else "0",14,FrontStyle.GOLD)
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_child(cost)
	cost.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cost.offset_right = -11

func roll_leader_name() -> void:
	if not setup_leader.editable:
		return
	setup_leader.text = "%s %s" % [Simulation.Agents.FIRST_NAMES.pick_random(),Simulation.Agents.FAMILY_NAMES.pick_random()]
	refresh_leader_dossier()

func refresh_leader_dossier() -> void:
	var bg: Dictionary = leader_catalog.backgrounds[setup_background.selected]
	var remaining := LeaderProfiles.BUDGET-LeaderProfiles.cost(leader_traits)
	trait_budget.text = tr2("Points left: %d  ·  Traits: %d/%d","Points restants : %d  ·  Traits : %d/%d") % [remaining,leader_traits.size(),LeaderProfiles.MAX_TRAITS]
	refresh_profile_paper(bg)
	for id in trait_buttons:
		var button: Button = trait_buttons[id]
		button.set_pressed_no_signal(id in leader_traits)
		var candidate: Array = leader_traits.duplicate()
		if id not in candidate:
			candidate.append(id)
		button.disabled = setup_locks.has("leader_traits") or (id not in leader_traits and not LeaderProfiles.valid(candidate,bg.id))
	leader_launch.disabled = not LeaderProfiles.valid(leader_traits,bg.id)

func refresh_profile_paper(bg: Dictionary) -> void:
	for child in leader_summary.get_children():
		leader_summary.remove_child(child)
		child.queue_free()
	var identity := setup_leader.text.strip_edges()
	if identity.is_empty():
		identity = tr2("Generated name","Nom généré")
	leader_summary.add_child(FrontStyle.label(identity,24,FrontStyle.INK,true))
	var gender := tr2("Male","Homme") if setup_gender.selected == 0 else tr2("Female","Femme")
	leader_summary.add_child(FrontStyle.label(tr2("%d years old  ·  %s","%d ans  ·  %s") % [int(setup_age.value),gender],15,FrontStyle.PAPER_MUTED))
	leader_summary.add_child(FrontStyle.label(profile_text(bg),17,FrontStyle.INK))
	if not leader_traits.is_empty():
		var selection: PackedStringArray = []
		for id in leader_traits:
			selection.append(profile_text(LeaderProfiles.find_row("traits",id)))
		leader_summary.add_child(FrontStyle.label(" · ".join(selection),14,FrontStyle.PAPER_MUTED))

	var advantages: Array[String] = []
	var drawbacks: Array[String] = []
	var planned: Array[String] = []
	var tendencies: Array[String] = []
	if bg.active and bg.id != "underclass":
		advantages.append(profile_text(bg,"effect_"))
	elif not bg.active:
		planned.append(profile_text(bg,"effect_")+" · "+profile_text(bg))
	var public_support := LeaderProfiles.initial_support_bonus(bg.id,leader_traits,"")
	var popular_support := LeaderProfiles.initial_support_bonus(bg.id,leader_traits,"popular")
	if public_support > 0:
		advantages.append(tr2("Starting support: +%d points","Soutien initial : +%d points") % public_support)
	if popular_support > public_support:
		advantages.append(tr2("Lower districts: +%d total support points","Bas quartiers : +%d points de soutien au total") % popular_support)

	for id in leader_traits:
		var row: Dictionary = LeaderProfiles.find_row("traits",id)
		if row.is_empty() or id == "charismatic":
			continue
		var effect := profile_text(row,"effect_")
		if not row.active:
			planned.append(effect+" · "+profile_text(row))
		elif int(row.cost) < 0:
			drawbacks.append(effect)
		elif int(row.cost) > 0:
			advantages.append(effect)
		else:
			tendencies.append(effect)
	add_paper_section(tr2("Advantages","Atouts"),advantages,FrontStyle.GREEN_INK)
	add_paper_section(tr2("Drawbacks","Faiblesses"),drawbacks,FrontStyle.RED_INK)
	if not tendencies.is_empty():
		add_paper_section(tr2("Tendencies","Tendances"),tendencies,FrontStyle.PAPER_MUTED)
	if not planned.is_empty():
		add_paper_section(tr2("Planned effects","Effets prévus"),planned,FrontStyle.PAPER_MUTED)

func add_paper_section(title: String, lines: Array[String], ink: Color) -> void:
	FrontStyle.rule(leader_summary,Color("a58b64"))
	leader_summary.add_child(FrontStyle.label(title,19,ink,true))
	if lines.is_empty():
		leader_summary.add_child(FrontStyle.label(tr2("None","Aucun"),14,FrontStyle.PAPER_MUTED))
		return
	for line in lines:
		leader_summary.add_child(FrontStyle.label("•  "+line,15,FrontStyle.INK))

func toggle_leader_trait(on: bool, id: String) -> void:
	if setup_locks.has("leader_traits"): return
	var candidate := leader_traits.duplicate()
	if on and id not in candidate: candidate.append(id)
	elif not on: candidate.erase(id)
	# Removing a refunded flaw can make the draft overspent; keep prior selection.
	if LeaderProfiles.valid(candidate,leader_catalog.backgrounds[setup_background.selected].id):
		leader_traits = candidate
		menu_error.text = ""
	else:
		menu_error.text = tr2("Remove a quality before removing this flaw.","Retirez une qualité avant de retirer ce défaut.")
	refresh_leader_dossier()

func randomize_leader_profile() -> void:
	if not setup_locks.has("background"):
		var available: Array[int] = []
		for i in range(leader_catalog.backgrounds.size()):
			if leader_catalog.backgrounds[i].available: available.append(i)
		setup_background.select(available.pick_random())
		update_background_description(setup_background.selected)
	if not setup_locks.has("leader_traits"):
		leader_traits.clear()
		var rows: Array = leader_catalog.traits.duplicate()
		rows.shuffle()
		for row in rows:
			var candidate := leader_traits.duplicate()
			candidate.append(row.id)
			if LeaderProfiles.valid(candidate,leader_catalog.backgrounds[setup_background.selected].id):
				leader_traits = candidate
			if leader_traits.size() >= 4: break
	refresh_leader_dossier()

func remember_leader() -> void:
	setup_draft.leader_name = setup_leader.text.strip_edges()
	setup_draft.age = int(setup_age.value)
	setup_draft.gender = "male" if setup_gender.selected == 0 else "female"
	setup_draft.background = leader_catalog.backgrounds[setup_background.selected].id
	setup_draft.leader_traits = leader_traits.duplicate()
	for key in setup_locks:
		setup_draft[key] = setup_locks[key]

func update_background_description(index: int) -> void:
	var row: Dictionary = leader_catalog.backgrounds[index]
	setup_description.text = profile_text(row,"lore_")

func start_configured_game() -> void:
	remember_leader()
	var raw: String = str(setup_draft.seed)
	var value: int = int(Time.get_unix_time_from_system()) % 2147483647 if raw.is_empty() else raw.to_int()
	var candidate = Simulation.new()
	var options: Dictionary = setup_draft.duplicate(true)
	options.erase("seed")
	if not candidate.new_game(value,options):
		menu_error.text = candidate.last_error
		return
	enter_game(candidate)

func menu_load() -> void:
	var candidate = saves.load_game()
	if candidate == null:
		menu_error.text = saves.error
		return
	enter_game(candidate)

func enter_game(candidate) -> void:
	if is_instance_valid(startup_menu):
		remove_child(startup_menu)
		startup_menu.queue_free()
		startup_menu = null
	if is_instance_valid(ui_root):
		ui_root.show()
		install_sim(candidate)
		return
	sim = candidate
	speed = 0
	accumulator = 0.0
	hour_seconds = float(sim.catalog.data.parameters.hour_seconds)
	build_ui()
	refresh(true)
	adapt_layout()

func show_start_settings() -> void:
	menu_page(tr2("Settings","Paramètres"))
	menu_action(tr2("Language: English","Langue : français"),func():
		language = "fr" if language == "en" else "en"
		show_start_settings())
	add_volume_sliders(menu_column)
	menu_action(tr2("Credits","Crédits"),show_credits)
	menu_action(tr2("← Back","← Retour"),show_start_menu)

# Music, ambiences and effects, saved between sessions.
func add_volume_sliders(parent: Control) -> void:
	for row in [["music",tr2("Music","Musique")],["ambience",tr2("Ambience","Ambiances")],["effects",tr2("Effects","Effets")]]:
		var line := HBoxContainer.new()
		parent.add_child(line)
		var label := Label.new()
		label.text = str(row[1])
		label.custom_minimum_size.x = 110
		line.add_child(label)
		var slider := HSlider.new()
		slider.name = "Volume_"+str(row[0])
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = float(audio.volumes[row[0]])
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.custom_minimum_size.x = 160
		slider.value_changed.connect(func(v: float): audio.set_volume(str(row[0]),v))
		line.add_child(slider)

func show_credits() -> void:
	menu_page(tr2("Credits","Crédits"))
	var lines: Array[String] = [tr2("Sounds and music taken from SOUPIR: The Bastion.","Sons et musiques repris de SOUPIR : The Bastion."),""]
	for c in audio.table.get("credits",[]):
		lines.append("%s — %s · %s%s" % [str(c.title),str(c.author),str(c.license),("" if str(c.url) == "" else "\n   "+str(c.url))])
	var text := Label.new()
	text.name = "CreditsText"
	text.text = "\n".join(lines)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size",12)
	menu_column.add_child(text)
	menu_action(tr2("← Back","← Retour"),show_start_settings)

func show_encyclopedia() -> void:
	if is_instance_valid(encyclopedia_overlay):
		return
	encyclopedia_overlay = Encyclopedia.new()
	add_child(encyclopedia_overlay)
	encyclopedia_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	encyclopedia_overlay.setup(language, sim.catalog.data, evolution_art)
	encyclopedia_overlay.closed.connect(func():
		encyclopedia_overlay.queue_free()
		encyclopedia_overlay = null)


func make_style(bg: Color,border_color: Color,radius: int = 7) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border_color
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

func make_theme() -> void:
	var t := Theme.new()
	t.default_font_size = 15
	for typ in ["Label","Button","LineEdit","OptionButton","TabContainer","ItemList"]:
		t.set_color("font_color",typ,TEXT)
	t.set_stylebox("panel","PanelContainer",make_style(PANEL,MenuStyle.LINE))
	for type in ["Button","OptionButton"]:
		t.set_stylebox("normal",type,make_style(MenuStyle.BUTTON,MenuStyle.LINE))
		t.set_stylebox("hover",type,make_style(MenuStyle.HOVER,ACCENT))
		t.set_stylebox("pressed",type,make_style(MenuStyle.SELECTED,ACCENT))
		t.set_stylebox("hover_pressed",type,make_style(MenuStyle.SELECTED.lightened(0.08),ACCENT))
		t.set_stylebox("disabled",type,make_style(MenuStyle.DISABLED,MenuStyle.DISABLED_LINE))
		t.set_stylebox("focus",type,make_style(Color.TRANSPARENT,ACCENT))
		t.set_color("font_disabled_color",type,MUTED)
		t.set_color("font_hover_color",type,TEXT)
		t.set_color("font_pressed_color",type,TEXT)
	t.set_stylebox("panel","PopupMenu",MenuStyle.style(MenuStyle.DARK,MenuStyle.LINE,8))
	t.set_stylebox("hover","PopupMenu",MenuStyle.style(MenuStyle.HOVER,MenuStyle.LINE,4))
	t.set_color("font_color","PopupMenu",TEXT)
	t.set_color("font_hover_color","PopupMenu",TEXT)
	t.set_color("font_disabled_color","PopupMenu",MUTED)
	t.set_stylebox("separator","HSeparator",MenuStyle.style(MenuStyle.LINE,MenuStyle.LINE,0))
	MenuStyle.apply_scrollbars(t)
	t.set_stylebox("normal","LineEdit",make_style(MenuStyle.DEEP,MenuStyle.LINE))
	t.set_stylebox("focus","LineEdit",make_style(MenuStyle.DEEP,ACCENT))
	t.set_stylebox("panel","ItemList",make_style(MenuStyle.DEEP,MenuStyle.LINE))
	t.set_stylebox("selected","ItemList",make_style(MenuStyle.SELECTED,ACCENT,3))
	t.set_stylebox("selected_focus","ItemList",make_style(MenuStyle.SELECTED,ACCENT,3))
	t.set_stylebox("panel","TabContainer",make_style(PANEL,MenuStyle.LINE))
	t.set_stylebox("tab_selected","TabContainer",make_style(MenuStyle.SELECTED,ACCENT,4))
	t.set_stylebox("tab_unselected","TabContainer",make_style(MenuStyle.BUTTON,MenuStyle.LINE,4))
	t.set_stylebox("tab_hovered","TabContainer",make_style(MenuStyle.HOVER,MenuStyle.LINE,4))
	t.set_color("font_selected_color","TabContainer",TEXT)
	t.set_color("font_unselected_color","TabContainer",MUTED)
	t.set_constant("separation","VBoxContainer",7)
	t.set_constant("separation","HBoxContainer",7)
	t.set_constant("h_separation","HFlowContainer",6)
	t.set_constant("v_separation","HFlowContainer",6)
	theme = t

func make_label(value: String, font_size: int = 15, color: Color = TEXT, wrap: bool = true) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func make_button(parent: Node, value: String, callback: Callable, toggle: bool = false) -> Button:
	var button := Button.new()
	button.text = value
	button.toggle_mode = toggle
	button.custom_minimum_size.y = 36
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func hflow(parent: Node) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(flow)
	return flow

func add_metric(parent: Node,key: String,label_text: String) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size.x = 158
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",1)
	card.add_child(column)
	column.add_child(make_label(label_text,12,MUTED,false))
	var value := make_label("—",22,TEXT,false)
	column.add_child(value)
	metrics[key] = value

func tab_content(title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",10)
	scroll.add_child(content)
	return content

func hud_panel(node_name: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	var style := make_style(Color("#181411ee"),MenuStyle.LINE,5)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel",style)
	# Direct child of plain Control, never of a Container managing its rectangle.
	ui_root.add_child(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	return panel

func hud_icon(id: String) -> Texture2D:
	return load("res://art/hud/"+id+".svg") as Texture2D

func hud_button(parent: Node, value: String, icon_id: String, callback: Callable, toggle: bool = false) -> Button:
	var button: Button = make_button(parent,value,callback,toggle)
	button.add_theme_font_size_override("font_size",13)
	button.custom_minimum_size.y = 31
	button.icon = hud_icon(icon_id)
	button.add_theme_constant_override("icon_max_width",19)
	button.tooltip_text = value
	return button

func add_hud_metric(parent: Node,key: String,label_text: String) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation",5)
	row.tooltip_text = label_text
	parent.add_child(row)
	var icon := TextureRect.new()
	icon.texture = hud_icon(key)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(20,25)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var value: Label = make_label("—",16,TEXT,false)
	value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	value.tooltip_text = label_text
	row.add_child(value)
	metrics[key] = value

func build_ui() -> void:
	metrics.clear()
	time_buttons.clear()
	view_buttons.clear()
	menu_buttons.clear()
	level_buttons.clear()
	level_images.clear()
	lab_render_key = ""
	# This is intentionally a plain Control. MarginContainer resized every HUD
	# child to the entire window in v0.0.5, obscuring all of the city.
	ui_root = Control.new()
	ui_root.name = "FullScreenLayers"
	add_child(ui_root)
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	map_view = TownView.new()
	map_view.name = "LivingBastion"
	map_view.language = language
	map_view.evolution_art = evolution_art
	map_view.visual_levels = visual_levels
	map_view.demolished = demolished
	map_view.preview_buildings = lab_previews.values()
	map_view.gate_open = gate_open
	map_view.fog_enabled = fog_enabled
	map_view.resident_selected.connect(select_resident)
	map_view.building_selected.connect(select_building)
	ui_root.add_child(map_view)
	map_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_view.set_lab_enabled(lab_mode)
	map_view.set_ash_enabled(lab_ash)
	map_view.set_labels_enabled(lab_labels)

	strategic_view = StrategicPlan.new()
	strategic_view.name = "BastionPlan"
	strategic_view.language = language
	strategic_view.evolution_art = evolution_art
	strategic_view.gate_open = gate_open
	strategic_view.visual_levels = visual_levels
	strategic_view.demolished = demolished
	strategic_view.preview_buildings = lab_previews.values()
	strategic_view.building_selected.connect(select_building)
	strategic_view.parcel_selected.connect(select_parcel)
	ui_root.add_child(strategic_view)
	strategic_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strategic_view.hide()

	region_view = WorldMap.new()
	region_view.name = "KnownWorld"
	region_view.language = language
	region_view.bastion_requested.connect(set_view_mode.bind(2))
	region_view.contract_requested.connect(open_expedition_contract)
	ui_root.add_child(region_view)
	region_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	region_view.hide()

	time_panel = hud_panel("TimeHUD")
	var tl := VBoxContainer.new()
	tl.add_theme_constant_override("separation",2)
	time_panel.add_child(tl)
	var clock := HBoxContainer.new()
	clock.add_theme_constant_override("separation",3)
	tl.add_child(clock)
	date_label = make_label("",14,TEXT,false)
	date_label.custom_minimum_size.x = 104
	clock.add_child(date_label)
	for value in [0,1,2,4]:
		var button: Button = hud_button(clock,"" if value == 0 else "×%d" % value,"pause" if value == 0 else ("play" if value == 1 else "fast"),set_speed.bind(value),true)
		button.custom_minimum_size.x = 31 if value == 0 else 49
		button.tooltip_text = tr2("Pause","Pause") if value == 0 else "×%d" % value
		time_buttons[value] = button
	city_label = make_label("",12,MUTED,false)
	tl.add_child(city_label)

	resources_panel = hud_panel("ResourcesHUD")
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation",9)
	resources_panel.add_child(stats)
	add_hud_metric(stats,"people",tr2("Living residents / registered residents","Habitants vivants / enregistrés"))
	add_hud_metric(stats,"food",tr2("Food portions","Portions de nourriture"))
	add_hud_metric(stats,"water",tr2("Potable water","Eau potable"))
	add_hud_metric(stats,"money",tr2("Public tokens","Jetons publics"))
	add_hud_metric(stats,"support",tr2("Estimated support","Soutien estimé"))

	utility_panel = hud_panel("UtilityHUD")
	var utility := HBoxContainer.new()
	utility.add_theme_constant_override("separation",3)
	utility_panel.add_child(utility)
	var settings_button: Button = hud_button(utility,"","settings",toggle_settings)
	settings_button.custom_minimum_size.x = 36
	settings_button.tooltip_text = tr2("Settings and game controls","Options et commandes de partie")
	make_button(utility,"FR" if language == "en" else "EN",toggle_language).custom_minimum_size = Vector2(39,31)

	# All detailed content is on demand, not a permanent opaque sidebar.
	side_panel = hud_panel("DetailWindow")
	var detail := VBoxContainer.new()
	side_panel.add_child(detail)
	var detail_header := HBoxContainer.new()
	detail.add_child(detail_header)
	detail_title = make_label("",16,ACCENT,false)
	detail_header.add_child(detail_title)
	compact_button = make_button(detail_header,"×",close_details)
	compact_button.custom_minimum_size = Vector2(30,30)
	compact_button.tooltip_text = tr2("Close details","Fermer la fiche")
	tabs = TabContainer.new()
	tabs.tabs_visible = false
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(tabs)
	var overview := tab_content(tr2("Overview","Gestion"))
	overview.add_child(make_label(tr2("SOCIETY & STOCKS","SOCIÉTÉ ET STOCKS"),16,ACCENT))
	overview_label = make_label("",15,TEXT)
	overview.add_child(overview_label)
	var people := tab_content(tr2("Population","Population"))
	people.add_child(make_label(tr2("RESIDENT REGISTER","REGISTRE DES HABITANTS"),15,ACCENT))
	people_filter = LineEdit.new()
	people_filter.placeholder_text = tr2("Filter by name or job","Filtrer par nom ou métier")
	people_filter.custom_minimum_size.y = 36
	people_filter.text_changed.connect(_filter_people)
	people.add_child(people_filter)
	people_list = ItemList.new()
	people_list.custom_minimum_size.y = 150
	people_list.item_selected.connect(choose_from_list)
	people.add_child(people_list)
	person_label = make_label("",15,TEXT)
	people.add_child(person_label)
	dismiss_button = make_button(people,tr2("Dismiss worker","Licencier"),dismiss_selected_worker)
	dismiss_button.disabled = true
	var journal := tab_content(tr2("Journal","Journal"))
	journal.add_child(make_label(tr2("BASTION CHRONICLE","CHRONIQUE DU BASTION"),16,ACCENT))
	journal_label = make_label("",14,TEXT)
	journal.add_child(journal_label)
	var debug := tab_content("Debug")
	debug.add_child(make_label(tr2("DEVELOPMENT DIAGNOSTICS","DIAGNOSTIC DE DÉVELOPPEMENT"),16,ACCENT))
	debug.add_child(make_label(tr2("Internal simulation truth. Not final player information.","Vérité interne du moteur. Pas l'information définitive du joueur."),13,MUTED))
	make_button(debug,tr2("Check invariants","Vérifier les invariants"),check_invariants)
	debug_label = make_label("",14,TEXT)
	debug.add_child(debug_label)
	var buildings := tab_content(tr2("Buildings","Bâtiments"))
	construction_controls = VBoxContainer.new()
	construction_controls.add_theme_constant_override("separation",10)
	buildings.add_child(construction_controls)
	construction_controls.add_child(make_label(tr2("BUILDING CATALOGUE","CATALOGUE DES BÂTIMENTS"),15,ACCENT))
	construction_controls.add_child(make_label(tr2("Building costs wood, metal and stone; unemployed adults then work on the site, paid by the Council, plus any workers you lend from their workplace. Free and instant in debug mode.","Construire coûte du bois, du métal et de la pierre ; des chômeurs travaillent ensuite au chantier, payés par le Conseil, ainsi que les ouvriers que tu y prêtes depuis leur poste. Gratuit et immédiat en mode debug."),12,MUTED))
	construction_controls.add_child(make_label(tr2("ENLARGE THE BASTION","AGRANDIR LE BASTION"),15,ACCENT))
	construction_controls.add_child(make_label(tr2("Clear waste ground inside the walls: the work takes time and builders (unemployed, paid by the Council, and workers you lend), yields some wood, stone or metal, then opens 3 to 5 new plots. The zone, its size and its yield are decided by the ground, not by you.","Défricher une friche dans les murs : le travail prend du temps et des ouvriers (chômeurs payés par le Conseil et ouvriers que tu prêtes), rapporte un peu de bois, de pierre ou de métal, puis ouvre 3 à 5 nouvelles parcelles. La zone, sa taille et ce qu'elle rapporte dépendent du terrain, pas de toi."),12,MUTED))
	clearing_label = make_label("",13,TEXT)
	construction_controls.add_child(clearing_label)
	clearing_button = Button.new()
	clearing_button.text = tr2("Clear the next waste zone","Défricher la prochaine friche")
	construction_controls.add_child(clearing_button)
	clearing_button.pressed.connect(start_clearing)
	construction_controls.add_child(make_label(tr2("Workers lent to the clearing","Ouvriers prêtés au défrichage"),12,MUTED))
	clearing_crew = SpinBox.new()
	clearing_crew.max_value = Simulation.Construction.MAX_BUILDERS
	construction_controls.add_child(clearing_crew)
	clearing_crew.value_changed.connect(change_clearing_crew)
	lab_catalog = OptionButton.new()
	lab_catalog.fit_to_longest_item = false
	lab_catalog.clip_text = true
	lab_catalog.custom_minimum_size = Vector2(0,34)
	for id in evolution_art.entries:
		var idx: int = lab_catalog.item_count
		lab_catalog.add_item(str(id)+" · "+evolution_art.name_for(str(id),1,language))
		lab_catalog.set_item_metadata(idx,str(id))
		if str(id) == lab_type:
			lab_catalog.select(idx)
	lab_catalog.item_selected.connect(choose_lab_type)
	construction_controls.add_child(lab_catalog)
	lab_title = make_label("",14,ACCENT)
	construction_controls.add_child(lab_title)
	var level_row := HBoxContainer.new()
	level_row.add_theme_constant_override("separation",4)
	construction_controls.add_child(level_row)
	for level in [1,2,3]:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		level_row.add_child(column)
		var image := TextureRect.new()
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(0,82)
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(image)
		level_images.append(image)
		var button: Button = make_button(column,tr2("Level ","Niveau ")+str(level),choose_visual_level.bind(level),true)
		button.custom_minimum_size = Vector2(0,32)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		level_buttons.append(button)
	lab_status = make_label("",12,MUTED)
	construction_controls.add_child(lab_status)
	place_preview_button = make_button(construction_controls,tr2("Build on free plot","Construire sur parcelle libre"),place_lab_preview)
	remove_preview_button = make_button(buildings,tr2("Remove test building","Retirer le bâtiment test"),remove_lab_preview)
	demolish_button = make_button(buildings,tr2("Demolish","Démolir"),ask_demolish)
	demolish_button.add_theme_color_override("font_color",Color("e5a69a"))
	demolish_dialog = ConfirmationDialog.new()
	demolish_dialog.title = tr2("Demolish building in the lab?","Démolir le bâtiment dans le laboratoire ?")
	demolish_dialog.dialog_text = tr2("This removes the actual building and reallocates its occupants and workers.","Le bâtiment réel sera supprimé et ses occupants et employés réaffectés.")
	demolish_dialog.confirmed.connect(demolish_selected)
	ui_root.add_child(demolish_dialog)
	gate_pose_button = make_button(buildings,tr2("Open gate (visual)","Ouvrir la porte (visuel)"),toggle_gate_pose)
	building_label = make_label("",14,TEXT)
	buildings.add_child(building_label)
	expedition_yard_button = make_button(buildings,tr2("Create a new expedition","Créer une nouvelle expédition"),begin_world_contract)
	expedition_yard_button.hide()
	forge_controls = VBoxContainer.new()
	buildings.add_child(forge_controls)
	forge_controls.add_child(make_label(tr2("FORGE — TIME ALLOCATION","FORGE — RÉPARTITION DU TEMPS"),14,ACCENT))
	forge_controls.add_child(make_label(tr2("Tools %","Outils %"),14,TEXT))
	forge_tools = SpinBox.new()
	forge_tools.max_value = 100
	forge_controls.add_child(forge_tools)
	forge_controls.add_child(make_label(tr2("Weapons %","Armes %"),14,TEXT))
	forge_weapons = SpinBox.new()
	forge_weapons.max_value = 100
	forge_controls.add_child(forge_weapons)
	forge_armor = make_label("",14,TEXT)
	forge_controls.add_child(forge_armor)
	forge_tools.value_changed.connect(change_forge.bind(true))
	site_controls = VBoxContainer.new()
	buildings.add_child(site_controls)
	site_controls.add_child(make_label(tr2("SITE — LENT WORKERS","CHANTIER — OUVRIERS PRÊTÉS"),14,ACCENT))
	site_controls.add_child(make_label(tr2("Workers taken from their workplace (non-vital first). They keep their wage and go back when the site is finished.","Ouvriers retirés de leur poste (non vitaux d'abord). Ils gardent leur salaire et y retournent à la fin du chantier."),13,TEXT))
	site_crew = SpinBox.new()
	site_crew.max_value = Simulation.Construction.MAX_BUILDERS
	site_controls.add_child(site_crew)
	site_crew.value_changed.connect(change_site_crew)
	site_controls.hide()
	transfer_controls = VBoxContainer.new()
	buildings.add_child(transfer_controls)
	transfer_controls.add_child(make_label(tr2("TRANSFER WORKERS HERE","MUTER DES EMPLOYÉS ICI"),14,ACCENT))
	transfer_source = OptionButton.new()
	transfer_controls.add_child(transfer_source)
	transfer_count = SpinBox.new()
	transfer_count.min_value = 1
	transfer_count.max_value = 20
	transfer_controls.add_child(transfer_count)
	transfer_button = Button.new()
	transfer_button.text = tr2("Transfer","Muter")
	transfer_controls.add_child(transfer_button)
	transfer_button.pressed.connect(do_transfer)
	transfer_controls.hide()
	upgrade_controls = VBoxContainer.new()
	buildings.add_child(upgrade_controls)
	upgrade_controls.add_child(make_label(tr2("UPGRADE","AMÉLIORATION"),14,ACCENT))
	upgrade_label = make_label("",13,TEXT)
	upgrade_controls.add_child(upgrade_label)
	upgrade_button = Button.new()
	upgrade_controls.add_child(upgrade_button)
	upgrade_button.pressed.connect(start_upgrade)
	upgrade_controls.hide()
	relay_controls = VBoxContainer.new()
	buildings.add_child(relay_controls)
	relay_controls.add_child(make_label(tr2("IMMIGRATION — ARRIVALS A DAY AT MOST","IMMIGRATION — ARRIVÉES PAR JOUR AU PLUS"),14,ACCENT))
	relay_controls.add_child(make_label(tr2("0 closes immigration. Without the relay, 0 to 3 adults arrive each day.","0 ferme l'immigration. Sans le relais, 0 à 3 adultes arrivent chaque jour."),13,TEXT))
	relay_quota = SpinBox.new()
	relay_quota.max_value = 3
	relay_controls.add_child(relay_quota)
	relay_quota.value_changed.connect(change_immigration_quota)
	relay_emigration = CheckBox.new()
	relay_emigration.text = tr2("Organised emigration: 0 to 2 discontented adults (satisfaction under 50) leave each day","Émigration organisée : 0 à 2 adultes mécontents (satisfaction sous 50) partent chaque jour")
	relay_controls.add_child(relay_emigration)
	relay_emigration.toggled.connect(change_emigration)
	relay_controls.hide()
	forge_weapons.value_changed.connect(change_forge.bind(false))
	forge_controls.hide()
	buildings.move_child(demolish_button, -1)
	var economy := tab_content(tr2("Economy","Économie"))
	economy.add_child(make_label(tr2("PUBLIC INVENTORY","STOCKS PUBLICS"),16,ACCENT))
	economy_label = make_label("",14,TEXT)
	economy.add_child(economy_label)
	var storage_button := Button.new()
	storage_button.text = tr2("Storage management","Gestion du stockage")
	economy.add_child(storage_button)
	economy.move_child(storage_button,1)
	storage_button.pressed.connect(open_storage_policy)
	import_toggle = CheckButton.new()
	import_toggle.text = tr2("Automatic industrial imports","Importations industrielles automatiques")
	import_toggle.toggled.connect(change_industrial_import)
	economy.add_child(import_toggle)
	economy.move_child(import_toggle,1)
	vacancy_label = make_label("",14,TEXT)
	economy.add_child(vacancy_label)
	loan_label = make_label("",14,TEXT)
	economy.add_child(loan_label)
	loan_button = Button.new()
	loan_button.text = tr2("Accept mafia loan","Accepter le prêt mafieux")
	economy.add_child(loan_button)
	loan_button.pressed.connect(accept_mafia_loan)
	var laws := tab_content(tr2("Policies","Politiques"))
	laws.add_child(make_label(tr2("PUBLIC RATIONS","RATIONS PUBLIQUES"),16,ACCENT))
	laws.add_child(make_label(tr2("Two meal windows per day. 100% = one portion per meal. The policy changes actual distribution.","Deux services par jour. 100 % = une portion par repas. La politique modifie réellement la distribution."),14,MUTED))
	ration_choice = OptionButton.new()
	ration_choice.custom_minimum_size.y = 40
	for q in range(6):
		ration_choice.add_item("%d%%" % (q*25),q)
	ration_choice.item_selected.connect(change_ration)
	laws.add_child(ration_choice)
	ration_label = make_label("",14,TEXT)
	laws.add_child(ration_label)
	laws.add_child(make_label(tr2("INCOME TAX","IMPÔT SUR LE REVENU"),16,ACCENT))
	laws.add_child(make_label(tr2("Share of every wage paid to the Council. A high tax makes workers a little less content, a low one a little more (neutral at 20%).","Part de chaque salaire versée au Conseil. Un impôt élevé rend les travailleurs un peu moins contents, un impôt faible un peu plus (neutre à 20 %)."),14,MUTED))
	tax_spin = SpinBox.new()
	tax_spin.min_value = 0
	tax_spin.max_value = 80
	tax_spin.step = 1
	tax_spin.suffix = "%"
	tax_spin.value_changed.connect(change_tax)
	laws.add_child(tax_spin)
	laws.add_child(make_label(tr2("THE COUNCIL","LE CONSEIL"),16,ACCENT))
	laws.add_child(make_label(tr2("Six advisors give their opinion on events; the decision is yours. Following an advisor's advice raises their trust in you, going against it lowers it.","Six conseillers donnent leur avis sur les événements ; la décision t'appartient. Suivre l'avis d'un conseiller augmente sa confiance en toi, passer outre la diminue."),14,MUTED))
	council_label = make_label("",14,TEXT)
	laws.add_child(council_label)
	laws.add_child(make_label(tr2("THE BURNERS","LES BRÛLEURS"),16,ACCENT))
	burner_label = make_label("",14,TEXT)
	laws.add_child(burner_label)
	burner_accept = Button.new()
	burner_accept.text = tr2("Hand over the tribute","Livrer le tribut")
	laws.add_child(burner_accept)
	burner_accept.pressed.connect(answer_burners.bind(true))
	burner_refuse = Button.new()
	burner_refuse.text = tr2("Refuse","Refuser")
	laws.add_child(burner_refuse)
	burner_refuse.pressed.connect(answer_burners.bind(false))
	laws.add_child(make_label(tr2("ORGANIZATIONS","ORGANISATIONS"),16,ACCENT))
	org_policy_controls.clear()
	for org in ["mafia","faith0","faith1","faith2","faith3"]:
		laws.add_child(make_label(org,14,TEXT))
		var control := OptionButton.new()
		for title in [tr2("Unyielding","Intraitable"),tr2("Strict","Dure"),tr2("Neutral","Neutre"),tr2("Tolerant","Tolérante"),tr2("Cooperative","Coopérative")]:
			control.add_item(title)
		laws.add_child(control)
		var levy := SpinBox.new()
		levy.min_value = 0
		levy.max_value = 50
		levy.step = 1
		levy.suffix = "%"
		laws.add_child(levy)
		org_policy_controls[org] = [control,levy]
		control.item_selected.connect(set_org_control.bind(org))
		levy.value_changed.connect(set_org_levy.bind(org))
	project_label = make_label("",14,TEXT)
	laws.add_child(project_label)
	project_accept = Button.new()
	project_accept.text = tr2("Approve project","Autoriser le projet")
	laws.add_child(project_accept)
	project_accept.pressed.connect(resolve_org_project.bind(true))
	project_refuse = Button.new()
	project_refuse.text = tr2("Refuse project","Refuser le projet")
	laws.add_child(project_refuse)
	project_refuse.pressed.connect(resolve_org_project.bind(false))
	# Separate scroll areas keep the tab header visible even with long histories.
	var expedition_log := TabContainer.new()
	expedition_log.name = tr2("Expeditions","Expéditions")
	expedition_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	expedition_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_child(expedition_log)
	for section in [tr2("Active","En cours"),tr2("History","Historique")]:
		var log_scroll := ScrollContainer.new()
		log_scroll.name = section
		log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		expedition_log.add_child(log_scroll)
		var log_column := VBoxContainer.new()
		log_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		log_scroll.add_child(log_column)
		var log_label := make_label("",14,TEXT)
		log_column.add_child(log_label)
		if expedition_log.get_tab_count() == 1:
			expedition_active_label = log_label
		else:
			expedition_history_label = log_label
	expedition_log.current_tab = 0
	side_panel.hide()
	expedition_refresh = Callable()
	expedition_panel = hud_panel("ExpeditionPanel")
	var expedition_column := VBoxContainer.new()
	expedition_panel.add_child(expedition_column)
	expedition_column.add_child(make_label(tr2("EXPEDITION","EXPÉDITION"),16,ACCENT))
	var expedition_scroll := ScrollContainer.new()
	expedition_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	expedition_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	expedition_column.add_child(expedition_scroll)
	expedition_content = VBoxContainer.new()
	expedition_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	expedition_scroll.add_child(expedition_content)
	expedition_panel.hide()

	# Bottom dock: only currently implemented management functions.
	bottom_panel = hud_panel("ManagementDock")
	var dock := HBoxContainer.new()
	dock.add_theme_constant_override("separation",4)
	bottom_panel.add_child(dock)
	var entries: Array = [[0,tr2("Overview","Gestion"),"overview"],[1,tr2("Population","Population"),"people"],[4,tr2("Buildings","Bâtiments"),"buildings"],[7,tr2("Expeditions","Expéditions"),"world"],[5,tr2("Economy","Économie"),"economy"],[6,tr2("Policies","Politiques"),"law"],[2,tr2("Journal","Journal"),"journal"]]
	for entry in entries:
		var idx: int = int(entry[0])
		var button: Button = hud_button(dock,str(entry[1]),str(entry[2]),show_tab.bind(idx),true)
		button.custom_minimum_size.y = 44
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		menu_buttons[idx] = button

	mini_panel = hud_panel("MapNavigationHUD")
	var mc := VBoxContainer.new()
	mc.add_theme_constant_override("separation",3)
	mini_panel.add_child(mc)
	mini_label = make_label("",12,ACCENT,false)
	mini_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mc.add_child(mini_label)
	minimap = NavigationMap.new()
	minimap.town_view = map_view
	minimap.strategic_view = strategic_view
	minimap.region_view = region_view
	minimap.language = language
	minimap.custom_minimum_size = Vector2(222,108)
	minimap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mc.add_child(minimap)
	var views := HBoxContainer.new()
	views.add_theme_constant_override("separation",3)
	mc.add_child(views)
	var mode_names: Array = [tr2("World","Monde"),tr2("High","Haut"),tr2("Inner","Interne")]
	var mode_icons: Array = ["world","high","inner"]
	for i in range(3):
		var button: Button = hud_button(views,str(mode_names[i]),str(mode_icons[i]),set_view_mode.bind(i),true)
		button.add_theme_constant_override("icon_max_width",16)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		view_buttons[i] = button
	var zoom_row := HBoxContainer.new()
	zoom_row.add_theme_constant_override("separation",3)
	mc.add_child(zoom_row)
	for entry in [["−",map_zoom.bind(1.0/1.3)],["+",map_zoom.bind(1.3)],[tr2("Fit","Centrer"),map_fit]]:
		var button: Button = make_button(zoom_row,str(entry[0]),entry[1])
		button.custom_minimum_size.y = 29
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# Utilities/debug are kept off the main canvas behind the gear button.
	settings_panel = hud_panel("SettingsWindow")
	var sc := VBoxContainer.new()
	settings_panel.add_child(sc)
	var sh := HBoxContainer.new()
	sc.add_child(sh)
	sh.add_child(make_label("SOUPIR · "+FRONT_VERSION,15,ACCENT,false))
	make_button(sh,"×",toggle_settings).custom_minimum_size.y = 30
	var sr := HBoxContainer.new()
	sc.add_child(sr)
	make_button(sr,tr2("Save","Sauver"),save_current).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	make_button(sr,tr2("Load","Charger"),ask_load).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_input = LineEdit.new()
	seed_input.max_length = 10
	seed_input.text = str(sim.state.seed)
	seed_input.placeholder_text = tr2("Seed (blank = random)","Graine (vide = aléatoire)")
	sc.add_child(seed_input)
	make_button(sc,tr2("New bastion","Nouveau bastion"),ask_new)
	var step_row := HBoxContainer.new()
	sc.add_child(step_row)
	make_button(step_row,"+1 h",manual_step.bind(1)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	make_button(step_row,tr2("+1 day","+1 jour"),manual_step.bind(24)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var render_row := HBoxContainer.new()
	sc.add_child(render_row)
	lab_button = make_button(render_row,tr2("Lab","Labo"),toggle_lab,true)
	lab_button.set_pressed_no_signal(lab_mode)
	ash_button = make_button(render_row,tr2("Ash","Cendre"),toggle_ash,true)
	ash_button.set_pressed_no_signal(lab_ash)
	labels_button = make_button(render_row,tr2("Names","Noms"),toggle_labels,true)
	labels_button.set_pressed_no_signal(lab_labels)
	var fog_button: Button = make_button(sc,tr2("Perimeter fog","Brume périphérique"),toggle_fog,true)
	fog_button.set_pressed_no_signal(fog_enabled)
	focus_button = make_button(sc,tr2("Close all panels","Fermer les panneaux"),toggle_city_focus)
	make_button(sc,tr2("Encyclopedia","Encyclopédie"),show_encyclopedia)
	make_button(sc,tr2("Diagnostics","Diagnostics"),show_tab.bind(3))
	add_volume_sliders(sc)
	status_label = make_label("",12,MUTED)
	sc.add_child(status_label)
	settings_panel.hide()
	new_dialog = ConfirmationDialog.new()
	new_dialog.title = tr2("Generate another bastion?","Générer un autre bastion ?")
	new_dialog.dialog_text = tr2("Unsaved progress in the current town will be lost. The manual save is not overwritten.","La progression non sauvegardée sera perdue. La sauvegarde manuelle sera conservée.")
	new_dialog.confirmed.connect(return_to_setup)
	add_child(new_dialog)
	load_dialog = ConfirmationDialog.new()
	load_dialog.title = tr2("Load saved town?","Charger la sauvegarde ?")
	load_dialog.dialog_text = tr2("Replace current unsaved progress?","Remplacer la progression non sauvegardée ?")
	load_dialog.confirmed.connect(load_current)
	add_child(load_dialog)
	build_event_panel()
	set_speed(speed)
	set_view_mode(view_mode)
	adapt_layout()

func place_hud(panel: Control, rect: Rect2) -> void:
	panel.position = rect.position
	panel.size = rect.size

func adapt_layout() -> void:
	if not is_instance_valid(mini_panel):
		return
	# Layout in logical viewport units. Project canvas scaling keeps this usable
	# on smaller desktop windows; phone-specific UX remains a later milestone.
	var w: float = size.x
	var h: float = size.y
	var time_w: float = 365.0
	var res_w: float = minf(615.0,maxf(430.0,w-time_w-130.0-48.0))
	var res_x: float = maxf(time_w+24.0,(w-res_w)*0.5)
	place_hud(time_panel,Rect2(12,12,time_w,61))
	place_hud(resources_panel,Rect2(res_x,12,res_w,42))
	place_hud(utility_panel,Rect2(w-101,12,89,42))
	var mini_w: float = 280.0
	var mini_h: float = 218.0
	place_hud(mini_panel,Rect2(w-mini_w-12,h-mini_h-12,mini_w,mini_h))
	var dock_w: float = minf(920.0,w-mini_w-36.0)
	place_hud(bottom_panel,Rect2(12+(maxf(0.0,w-mini_w-36.0-dock_w))*0.5,h-65,dock_w,53))
	var details_w: float = 358.0
	place_hud(side_panel,Rect2(12 if view_mode == 0 else w-details_w-12,80,details_w,maxf(190.0,h-mini_h-104.0)))
	place_hud(expedition_panel,Rect2(w-details_w-12,80,details_w,maxf(190.0,h-mini_h-104.0)))
	place_hud(settings_panel,Rect2(12 if view_mode == 0 else w-300,80 if view_mode == 0 else 61,288,500))

func update_menu_buttons() -> void:
	for key in menu_buttons:
		menu_buttons[key].set_pressed_no_signal(side_panel.visible and tabs.current_tab == int(key))

func open_tab(index: int) -> void:
	if view_mode == 0 and index == 4: return
	if view_mode == 0: expedition_panel.show()
	settings_panel.hide()
	side_panel.show()
	tabs.current_tab = index
	detail_title.text = tabs.get_tab_title(index)
	update_menu_buttons()
	if index == 3:
		update_debug()
	if index == 7:
		update_expedition_log()

func show_tab(index: int) -> void:
	if view_mode == 0 and index == 4: return
	if index == 4:
		selected_building = ""
		lab_parcel = ""
		map_view.selected_building = ""
		strategic_view.set_selection("")
		map_view.queue_redraw()
		open_tab(4)
		update_building()
		tabs.get_child(4).set_deferred("scroll_vertical",0)
		return
	if side_panel.visible and tabs.current_tab == index:
		close_details()
	else:
		open_tab(index)

func close_details() -> void:
	side_panel.hide()
	if is_instance_valid(expedition_panel): expedition_panel.visible = view_mode == 0
	selected_building = ""
	lab_parcel = ""
	map_view.selected_building = ""
	strategic_view.set_selection("")
	map_view.queue_redraw()
	update_building()
	update_menu_buttons()

func toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible
	if settings_panel.visible:
		close_details()

func update_minimap_label() -> void:
	if not is_instance_valid(mini_label):
		return
	var title: String = tr2("KNOWN WORLD","MONDE CONNU") if view_mode == 0 else (tr2("BASTION · OVERVIEW","BASTION · VUE HAUTE") if view_mode == 1 else tr2("BASTION · STREETS","BASTION · INTÉRIEUR"))
	mini_label.text = title

func set_view_mode(mode: int) -> void:
	view_mode = clampi(mode,0,2)
	map_view.visible = view_mode == 2
	strategic_view.visible = view_mode == 1
	region_view.visible = view_mode == 0
	expedition_panel.visible = view_mode == 0
	for key in menu_buttons:
		menu_buttons[key].disabled = view_mode == 0 and int(key) == 4
	if view_mode == 0:
		side_panel.hide()
		update_menu_buttons()
		region_view.prepare_art()
		open_expedition_contract(region_view.selected)
	# Switching views must not overwrite the independent cameras.
	minimap.set_mode(view_mode)
	for key in view_buttons:
		view_buttons[key].set_pressed_no_signal(int(key) == view_mode)
	update_minimap_label()
	adapt_layout()

func toggle_city_focus() -> void:
	close_details()
	settings_panel.hide()

func reveal_selection() -> void:
	if view_mode == 0: return
	settings_panel.hide()
	side_panel.show()

func toggle_compact() -> void:
	if side_panel.visible:
		close_details()
	else:
		open_tab(tabs.current_tab)

func toggle_lab() -> void:
	lab_mode = not lab_mode
	map_view.set_lab_enabled(lab_mode)
	lab_mode = map_view.lab_enabled
	lab_button.set_pressed_no_signal(lab_mode)
	ash_button.disabled = not lab_mode
	labels_button.disabled = not lab_mode
	set_view_mode(view_mode)

func toggle_ash() -> void:
	lab_ash = not lab_ash
	map_view.set_ash_enabled(lab_ash)
	ash_button.set_pressed_no_signal(lab_ash)

func toggle_labels() -> void:
	lab_labels = not lab_labels
	map_view.set_labels_enabled(lab_labels)
	labels_button.set_pressed_no_signal(lab_labels)

func toggle_language() -> void:
	var old_pan: Vector2 = map_view.pan
	var old_zoom: float = map_view.zoom_factor
	var old_plan_pan: Vector2 = strategic_view.pan
	var old_plan_zoom: float = strategic_view.zoom_factor
	var old_region_pan: Vector2 = region_view.pan
	var old_region_zoom: float = region_view.zoom_factor
	var old_region_selection: Vector2i = region_view.selected
	var old_tab: int = tabs.current_tab
	var old_details: bool = side_panel.visible
	language = "fr" if language == "en" else "en"
	remove_child(ui_root)
	ui_root.queue_free()
	new_dialog.queue_free()
	load_dialog.queue_free()
	build_ui()
	refresh(true)
	map_view.pan = old_pan
	map_view.zoom_factor = old_zoom
	map_view.queue_redraw()
	strategic_view.pan = old_plan_pan
	strategic_view.zoom_factor = old_plan_zoom
	strategic_view.queue_redraw()
	region_view.pan = old_region_pan
	region_view.zoom_factor = old_region_zoom
	region_view.selected = old_region_selection
	if view_mode == 0: open_expedition_contract(old_region_selection)
	region_view.queue_redraw()
	if old_details:
		open_tab(old_tab)

func set_speed(value: int) -> void:
	if sim.state.get("status","") != "active":
		value = 0
	# A political event must be answered before time moves again.
	if sim.state.has("events") and not Simulation.Events.pending(sim).is_empty():
		value = 0
	speed = value
	for key in time_buttons:
		time_buttons[key].set_pressed_no_signal(int(key) == speed)
	if is_instance_valid(status_label):
		status_label.text = tr2("Paused · ","Pause · ")+FRONT_VERSION if speed == 0 else tr2("Simulation running","Simulation en cours")+" ×%d" % speed

func _process(delta: float) -> void:
	if is_instance_valid(encyclopedia_overlay) or is_instance_valid(startup_menu) or not boot_error.is_empty() or not is_instance_valid(map_view):
		return
	if speed > 0 and sim.state.status == "active":
		accumulator += delta*float(speed)
		var count: int = 0
		while accumulator >= hour_seconds and count < 8 and sim.state.status == "active":
			accumulator -= hour_seconds
			sim.step()
			count += 1
		if count > 0:
			refresh(false)
		map_view.set_progress(minf(1.0,accumulator/hour_seconds))
		if sim.state.status != "active":
			set_speed(0)
			status_label.text = tr2("GAME OVER — The leader has lost power.","FIN DE PARTIE — Le dirigeant a perdu le pouvoir.")
			city_label.text = tr2("GAME OVER · Power lost","FIN DE PARTIE · Pouvoir perdu")
	fps_elapsed += delta
	if fps_elapsed >= 1.0:
		fps_elapsed = 0.0
		if side_panel.visible and tabs.current_tab == 3:
			update_debug()

func manual_step(count: int) -> void:
	set_speed(0)
	accumulator = 0.0
	for i in range(count):
		if not sim.step():
			break
	refresh(false)
	map_view.set_progress(1.0)

func map_zoom(factor: float) -> void:
	match view_mode:
		0: region_view.zoom_by(factor)
		1: strategic_view.zoom_by(factor)
		2: map_view.zoom_by(factor)

func map_fit() -> void:
	match view_mode:
		0: region_view.fit_map()
		1: strategic_view.fit_map()
		2: map_view.fit_map()

func change_ration(index: int) -> void:
	if sim.command_ration(ration_choice.get_item_id(index)):
		refresh(false)
		status_label.text = tr2("Ration policy updated. It applies at the next meals.","Politique modifiée. Application aux prochains repas.")

func save_current() -> void:
	if sim.is_debug():
		status_label.text = tr2("DEBUG sessions cannot overwrite normal saves.","Les sessions DEBUG ne peuvent pas écraser les sauvegardes normales.")
		return
	if saves.save_game(sim):
		audio.fx("save")
		status_label.text = tr2("Saved (one slot + previous backup).","Sauvegarde enregistrée (un emplacement + copie précédente).")
	else:
		status_label.text = tr2("Save error: ","Erreur de sauvegarde : ")+saves.error

func ask_load() -> void:
	load_dialog.popup_centered()

func ask_new() -> void:
	new_dialog.popup_centered()

func return_to_setup() -> void:
	set_speed(0)
	ui_root.hide()
	if sim.is_debug():
		show_start_menu()
	else:
		show_modes()

func generate_from_input() -> void:
	var raw: String = seed_input.text.strip_edges()
	var value: int = int(Time.get_unix_time_from_system()) if raw.is_empty() else raw.to_int()
	if not raw.is_empty() and not raw.is_valid_int() or value < 0 or value > 2147483647:
		status_label.text = tr2("Seed must be an integer from 0 to 2147483647.","Graine : entier de 0 à 2147483647.")
		return
	var candidate = Simulation.new()
	if not candidate.new_game(value):
		status_label.text = candidate.last_error
		return
	install_sim(candidate)

func load_current() -> void:
	var candidate = saves.load_game()
	if candidate == null:
		status_label.text = tr2("Load error: ","Erreur de chargement : ")+saves.error
		return
	install_sim(candidate)
	status_label.text = tr2("Save loaded.","Sauvegarde chargée.")

func install_sim(candidate) -> void:
	visual_levels.clear()
	lab_previews.clear()
	demolished.clear()
	lab_parcel = ""
	lab_type = "B01"
	lab_level = 1
	gate_open = false
	map_view.gate_open = false
	strategic_view.gate_open = false
	map_view.preview_buildings = []
	strategic_view.preview_buildings = []
	sim = candidate
	set_speed(0)
	accumulator = 0.0
	selected_resident = ""
	selected_building = ""
	seed_input.text = str(sim.state.seed)
	people_filter.text = ""
	refresh(true)

func job_label(id: String) -> String:
	return sim.catalog.label("occupations",id,language)

func building_name(id: String) -> String:
	if id.is_empty():
		return "—"
	var b: Dictionary = sim.agents.building_by_id(id)
	return sim.catalog.label("buildings",str(b.get("definition_id","")),language)

func activity_label(id: String) -> String:
	var en: Dictionary = {"work":"Working","travel":"Travelling","meal":"Eating","rest":"Resting","home":"At home","leisure":"Leisure","deceased":"Deceased","care":"Seeking care","shopping":"Shopping","school":"Studying","spiritual":"Worship","memory":"Remembrance","administration":"Administration","expedition":"Expedition preparations","training":"Training","assembly":"Meeting","adult_leisure":"Leisure","art":"Art","reading":"Reading"}
	var fr: Dictionary = {"work":"Travaille","travel":"Se déplace","meal":"Mange","rest":"Se repose","home":"Au logement","leisure":"Temps libre","deceased":"Décédé","care":"Cherche des soins","shopping":"Achats","school":"Étudie","spiritual":"Culte","memory":"Recueillement","administration":"Démarches","expedition":"Prépare une expédition","training":"Entraînement","assembly":"Réunion","adult_leisure":"Loisirs","art":"Art","reading":"Lecture"}
	return str((fr if language == "fr" else en).get(id,id))

func refresh(reset: bool = false, preserve_progress: bool = false) -> void:
	snapshot = sim.snapshot()
	var summary: Dictionary = sim.overview()
	city_label.text = "%s  ·  %s" % [snapshot.map.name,FRONT_VERSION]
	if sim.is_debug():
		city_label.text = "DEBUG  ·  "+FRONT_VERSION
	city_label.tooltip_text = ("DEBUG · " if sim.is_debug() else tr2("Sandbox · Seed ","Bac à sable · Graine "))+str(snapshot.seed)
	date_label.text = "%s %d · %02d:00" % [tr2("DAY","JOUR"),sim.day(),sim.hour()]
	metrics.people.text = "%d / %d" % [summary.alive,snapshot.residents.size()]
	var supply: Dictionary = sim.supply_report()
	var heard: Dictionary = {} if selected_building == "" else sim.agents.building_by_id(selected_building)
	audio.update_game(sim,supply,str(heard.get("definition_id","")),lab_ash)
	metrics.food.text = "%.1f · %.0f %s" % [float(snapshot.stocks[Simulation.FOOD])/4.0,floorf(float(supply.food_days)),tr2("d","j")]
	metrics.water.text = "%d · %.0f %s" % [int(snapshot.stocks[Simulation.WATER]),floorf(float(supply.water_days)),tr2("d","j")]
	metrics.food.add_theme_color_override("font_color",Color(1.0,0.45,0.35) if float(supply.food_days) < 5.0 else TEXT)
	metrics.water.add_theme_color_override("font_color",Color(1.0,0.45,0.35) if float(supply.water_days) < 5.0 else TEXT)
	metrics.money.text = "%d" % summary.public_money
	metrics.support.text = "%d%%" % summary.support
	ration_choice.select(int(snapshot.ration))
	ration_choice.disabled = snapshot.status != "active"
	ration_label.text = tr2("Expected daily distribution: ","Distribution quotidienne théorique : ")+"%.1f" % (float(summary.alive)*int(snapshot.ration)*2.0/4.0)+tr2(" portions."," portions.")
	var leader: Dictionary = snapshot.get("player",{})
	var traits: Array[String] = []
	for id in leader.get("leader_traits",[]):
		traits.append(profile_text(LeaderProfiles.find_row("traits",str(id))))
	var previous: Dictionary = snapshot.last_daily_flows.get(Simulation.FOOD,{})
	var flow_text: String = "—" if previous.is_empty() else "+%.1f / −%.1f" % [float(previous["in"])/4.0,float(previous["out"])/4.0]
	var lines: Array[String] = [tr2("Leader (you): ","Dirigeant (vous) : ")+str(leader.get("name","—"))+"  ·  "+profile_text(LeaderProfiles.find_row("backgrounds",str(leader.get("background",""))))+("" if traits.is_empty() else "\n"+", ".join(traits)),tr2("Working / travelling: ","Travail / trajet : ")+"%d / %d" % [summary.working,summary.travelling],tr2("Hungry residents: ","Habitants affamés : ")+str(summary.hungry),tr2("Est. satisfaction: ","Satisfaction estimée : ")+"%d%%" % summary.satisfaction,tr2("Food days at normal rations: ","Jours de vivres à ration normale : ")+"%.1f" % summary.food_days,tr2("Insect lots: ","Lots d'insectes : ")+str(int(snapshot.stocks[Simulation.INSECTS])),tr2("Raw water: ","Eau brute : ")+str(int(snapshot.stocks["R06.raw"])),tr2("Food flow last day (portions): ","Flux de vivres hier (portions) : ")+flow_text,tr2("Meals short of requested ration today: ","Repas incomplets aujourd'hui : ")+str(int(snapshot.daily_shortage)),tr2("Recorded deaths: ","Décès enregistrés : ")+str(int(snapshot.deaths))]
	overview_label.text = "\n\n".join(lines)
	map_view.set_data(snapshot,sim.catalog.data.buildings,sim.visual_paths,reset)
	if not sim.state.map.get("towers_registered",false) and not map_view.ash_world.defenses.is_empty():
		sim.register_towers(map_view.ash_world.defenses)
		snapshot = sim.snapshot()
		map_view.set_data(snapshot,sim.catalog.data.buildings,sim.visual_paths,false)
	strategic_view.set_town(snapshot.map,sim.catalog.data.buildings,map_view.ash_world.defenses,reset)
	region_view.set_region(snapshot.get("region",{}),sim.day())
	if reset:
		minimap.set_town(snapshot.map)
		region_view.set_town(snapshot.map,int(snapshot.seed),true)
		set_view_mode(view_mode)

	if reset or strategic_view.selected_building != selected_building:
		strategic_view.set_selection(selected_building)
	if view_mode == 0 and expedition_refresh.is_valid(): expedition_refresh.call()
	if side_panel.visible and tabs.current_tab == 7: update_expedition_log()
	update_economy()
	map_view.selected_id = selected_resident
	map_view.selected_building = selected_building
	if not preserve_progress:
		map_view.set_progress(0.0 if speed > 0 else 1.0)
	if reset or people_list.item_count == 0:
		populate_people()
	else:
		for i in range(people_list.item_count):
			var p: Dictionary = sim.agents.person(str(people_list.get_item_metadata(i)))
			if not p.is_empty():
				people_list.set_item_text(i,person_list_line(p))
	update_person()
	update_building()
	update_journal()
	if tabs.current_tab == 3 or reset:
		update_debug()
	if snapshot.status != "active":
		set_speed(0)
		status_label.text = tr2("GAME OVER — The leader has lost power.","FIN DE PARTIE — Le dirigeant a perdu le pouvoir.")
		city_label.text = tr2("GAME OVER · Power lost","FIN DE PARTIE · Pouvoir perdu")

func _unhandled_key_input(event: InputEvent) -> void:
	if is_instance_valid(encyclopedia_overlay):
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			encyclopedia_overlay.closed.emit()
			get_viewport().set_input_as_handled()
		return
	if is_instance_valid(startup_menu):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
		if view_mode == 0 and is_instance_valid(region_view) and region_view.is_visible_in_tree() and not settings_panel.visible and not side_panel.visible:
			region_view.toggle_debug_reveal()
			minimap.queue_redraw()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if is_instance_valid(settings_panel) and (settings_panel.visible or side_panel.visible):
			toggle_city_focus()
			get_viewport().set_input_as_handled()

func refresh_burners() -> void:
	var b: Dictionary = Simulation.Burners.ensure(sim.state)
	var moods: Dictionary = {"cordial":tr2("cordial","cordiale"),"tense":tr2("tense","tendue"),"hostile":tr2("hostile","hostile"),"chaotic":tr2("chaotic: an assault is coming","chaotique : un assaut se prépare")}
	var lines: Array[String] = [tr2("Relation: %d/100 (%s)","Relation : %d/100 (%s)") % [int(b.relation),moods[Simulation.Burners.mood(int(b.relation))]]]
	lines.append(tr2("Defence of the bastion: %d","Défense du bastion : %d") % Simulation.Burners.defence(sim))
	var d: Dictionary = b.demand
	if d.is_empty():
		lines.append(tr2("Next visit expected around day %d.","Prochaine visite attendue vers le jour %d.") % (int(b.next_visit)+1))
	else:
		var goods: Array[String] = []
		for key in d.goods: goods.append(trade_amount(str(key),int(d.goods[key])))
		var people: Array[String] = [tr2("%d children for the Ronde harvest","%d enfants pour la coupe des Rondes") % int(d.children),tr2("%d young women","%d jeunes femmes") % int(d.get("women",d.get("adults",0)))]
		if int(d.get("men",0)) > 0: people.append(tr2("%d young men","%d jeunes hommes") % int(d.men))
		if int(d.get("escort",0)) > 0: people.append(tr2("%d older adult to escort the children","%d adulte âgé pour accompagner les enfants") % int(d.escort))
		lines.append(tr2("They brought gifts and demand: %s, %s. Answer before day %d; no answer is a refusal.","Ils ont apporté des dons et exigent : %s, %s. Réponse avant le jour %d ; sans réponse, c'est un refus.") % [", ".join(people),", ".join(goods),int(d.deadline)+1])
	for a in b.assaults.slice(maxi(0,b.assaults.size()-2)):
		var outcomes: Dictionary = {"repelled":tr2("repelled","repoussé"),"held":tr2("held at great cost","tenu au prix fort"),"overrun":tr2("overrun","submergé")}
		lines.append(tr2("Assault on day %d: %s (%d dead).","Assaut du jour %d : %s (%d morts).") % [int(a.day)+1,outcomes[a.outcome],int(a.dead)])
	burner_label.text = "\n".join(lines)
	burner_accept.disabled = d.is_empty() or sim.state.status != "active"
	burner_refuse.disabled = burner_accept.disabled

# Decision window for political events: it pauses the game when an event arrives.
func build_event_panel() -> void:
	event_shown = ""
	event_panel = PanelContainer.new()
	event_panel.name = "EventDecision"
	event_panel.visible = false
	event_panel.add_theme_stylebox_override("panel",make_style(MenuStyle.DARK,ACCENT,10))
	ui_root.add_child(event_panel)
	event_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	event_panel.custom_minimum_size = Vector2(620,0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",10)
	event_panel.add_child(box)
	event_title = make_label("",20,ACCENT)
	box.add_child(event_title)
	event_body = make_label("",15,TEXT)
	event_body.custom_minimum_size = Vector2(600,0)
	box.add_child(event_body)
	event_advice = make_label("",13,TEXT)
	box.add_child(event_advice)
	event_choices = VBoxContainer.new()
	box.add_child(event_choices)
	event_deadline = make_label("",12,MUTED)
	box.add_child(event_deadline)

func refresh_event() -> void:
	var d: Dictionary = Simulation.Events.describe(sim,language)
	if d.is_empty() or sim.state.status != "active":
		# After a choice, its result (or a later notice) is shown once.
		var result: String = Simulation.Events.outcome_text(sim,language) if sim.state.status == "active" else ""
		if result == "":
			event_panel.visible = false
			event_shown = ""
			return
		if event_shown != "outcome:"+result:
			event_shown = "outcome:"+result
			event_title.text = ""
			event_body.text = result
			event_advice.text = ""
			event_deadline.text = ""
			for child in event_choices.get_children(): child.queue_free()
			make_button(event_choices,Simulation.Events.say(Simulation.Events.texts().meta.ok,language),close_event_outcome)
		event_panel.visible = true
		event_panel.reset_size()
		event_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		return
	var key: String = str(d.id)+"@"+str(Simulation.Events.pending(sim).day)
	if key != event_shown:
		event_shown = key
		set_speed(0) # a decision waits: the game stops until the leader answers
		audio.fx("root" if str(d.id) == "racine_sabotage" else "event")
		event_title.text = str(d.title)
		event_body.text = str(d.body)
		for child in event_choices.get_children(): child.queue_free()
		for c in d.options:
			make_button(event_choices,str(c.label),choose_event.bind(str(c.id)))
		if bool(d.council):
			var ask := make_button(event_choices,str(d.ask),ask_event_advice)
			ask.name = "AskAdvice"
			make_button(event_choices,str(d.let),let_council_choose)
		event_deadline.text = str(d.deadline)
	var lines: Array = Simulation.Events.advice_lines(sim,language)
	event_advice.text = "" if lines.is_empty() else str(d.advice_title)+"\n"+"\n".join(lines)
	var ask_button: Node = event_choices.get_node_or_null("AskAdvice")
	if ask_button: ask_button.disabled = not lines.is_empty()
	event_panel.visible = true
	event_panel.reset_size()
	event_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

func close_event_outcome() -> void:
	Simulation.Events.clear_outcome(sim)
	refresh_event()

func choose_event(option_id: String) -> void:
	if sim.command_event_choice(option_id):
		audio.fx("choice")
		refresh(false)

func ask_event_advice() -> void:
	sim.command_event_advice()
	refresh_event()

func let_council_choose() -> void:
	if sim.command_event_council(): refresh(false)

func refresh_council() -> void:
	var lines: Array[String] = []
	for a in Simulation.Events.advisors(sim): lines.append("• "+Simulation.Events.advisor_line(a,language))
	var ev: Dictionary = Simulation.Events.ensure(sim)
	if sim.state.has("mascot"):
		lines.append(tr2("Mascot of the bastion: ","Mascotte du bastion : ")+Simulation.Events.say(Simulation.Events.texts().animals.get(str(sim.state.mascot),{}),language))
	for promise in ev.promises:
		if str(promise.kind) == "building":
			lines.append(tr2("The residents expect %s by day %d (%s).","Les habitants attendent %s avant le jour %d (%s).") % [Simulation.Events.say(Simulation.Events.texts().services.get(str(promise.building),{}),language),int(promise.deadline)+1,tr2("promised","promis") if bool(promise.promised) else tr2("not promised","sans promesse")])
		if str(promise.kind) == "assembly":
			lines.append(tr2("Assembly house expected by day %d (%s).","Maison des assemblées attendue avant le jour %d (%s).") % [int(promise.deadline)+1,tr2("promised","promis") if bool(promise.promised) else tr2("not promised","sans promesse")])
	lines.append(tr2("LAWS","LOIS"))
	lines.append(tr2("Ronde harvest: from age %d to 19.","Coupe des Rondes : de %d à 19 ans.") % Simulation.Expeditions.rondes_min_age(sim.state))
	for law in Simulation.Events.law_lines(sim,language): lines.append(str(law))
	# The hidden orientation of the society shows only through the identities reached.
	var identities: Array = Simulation.Events.Society.lines(sim.state,language)
	if not identities.is_empty():
		lines.append(tr2("IDENTITY OF THE BASTION","IDENTITÉ DU BASTION"))
		for line in identities: lines.append("• "+str(line))
	council_label.text = "\n".join(lines)

func answer_burners(accept: bool) -> void:
	if sim.command_burner_tribute(accept): refresh(false)

func change_tax(value: float) -> void:
	if sim.command_tax(int(value)): refresh(false)

func set_org_control(value: int, org: String) -> void:
	if sim.economy.policy(org,value,int(sim.state.economy.policies[org].levy)): refresh(false)

func set_org_levy(value: float, org: String) -> void:
	if sim.economy.policy(org,int(sim.state.economy.policies[org].control),int(value)): refresh(false)

func resolve_org_project(approved: bool) -> void:
	sim.economy.resolve_project(sim,approved)
	refresh(false)

func accept_mafia_loan() -> void:
	sim.economy.accept_loan(sim)
	refresh(false)

func change_industrial_import(enabled: bool) -> void:
	sim.command_industrial_import(enabled)
	refresh()

func update_transfer_controls(b: Dictionary) -> void:
	transfer_controls.hide()
	if b.is_empty() or b.has("site") or sim.economy.owner(str(b.definition_id)) != "public": return
	var open: int = sim.agents.vacant_total(b)
	if open <= 0: return
	transfer_sources.clear()
	transfer_source.clear()
	for other in sim.state.map.buildings:
		if other.id == b.id or sim.economy.owner(str(other.definition_id)) != "public": continue
		var staff: int = 0
		for p in sim.state.residents:
			if p.alive and p.work_id == other.id and p.presence == "resident": staff += 1
		if staff == 0: continue
		transfer_sources.append(str(other.id))
		transfer_source.add_item("%s (%d)" % [building_name(other.id),staff])
	if transfer_sources.is_empty(): return
	transfer_controls.show()
	transfer_count.max_value = open
	transfer_button.disabled = sim.state.status != "active"

func do_transfer() -> void:
	if transfer_source.selected < 0 or transfer_source.selected >= transfer_sources.size(): return
	sim.command_transfer(transfer_sources[transfer_source.selected],selected_building,int(transfer_count.value))
	update_building()

func start_upgrade() -> void:
	sim.command_upgrade(selected_building)
	update_building()

func change_emigration(open: bool) -> void:
	sim.command_emigration(open)
	relay_emigration.set_pressed_no_signal(sim.agents.emigration_open())

func change_immigration_quota(value: float) -> void:
	sim.command_immigration_quota(int(value))
	relay_quota.set_value_no_signal(float(sim.agents.immigration_quota()))

func update_upgrade_controls(b: Dictionary) -> void:
	upgrade_controls.hide()
	relay_controls.hide()
	if b.is_empty(): return
	if b.definition_id == "B41" and not b.has("site"):
		relay_controls.show()
		relay_quota.set_value_no_signal(float(sim.agents.immigration_quota()))
		relay_quota.editable = sim.state.status == "active"
		relay_emigration.set_pressed_no_signal(sim.agents.emigration_open())
		relay_emigration.disabled = sim.state.status != "active"
	if b.has("upgrade"):
		upgrade_controls.show()
		upgrade_label.text = tr2("Works towards level %d: %d / %d person-days (%d builders yesterday). The building keeps working at its current level.","Travaux vers le niveau %d : %d / %d journées de travail (%d ouvriers hier). Le bâtiment continue de tourner à son niveau actuel.") % [int(b.upgrade.to),int(b.upgrade.done),int(b.upgrade.work),int(b.upgrade.get("crew",0))]
		upgrade_button.hide()
		return
	if not Simulation.Construction.can_upgrade(b): return
	var c: Dictionary = Simulation.Construction.upgrade_cost(str(b.definition_id),int(b.level))
	upgrade_controls.show()
	upgrade_button.show()
	upgrade_label.text = tr2("To level %d: %d wood, %d metal, %d stone, %d person-days.","Vers le niveau %d : %d bois, %d métal, %d pierre, %d journées de travail.") % [int(b.level)+1,int(c.R01)/1000,int(c.R02)/1000,int(c.R03)/1000,int(c.work)]
	var enough: bool = sim.ledger.amount("R01") >= int(c.R01) and sim.ledger.amount("R02") >= int(c.R02) and sim.ledger.amount("R03") >= int(c.R03)
	upgrade_button.text = tr2("Upgrade","Améliorer") if enough else tr2("Not enough materials","Matériaux insuffisants")
	upgrade_button.disabled = not enough or sim.state.status != "active"

func change_site_crew(value: float) -> void:
	var lent: int = sim.command_site_crew(selected_building,int(value))
	site_crew.set_value_no_signal(float(lent))
	update_building()

func change_forge(_value: float, changed_tools: bool) -> void:
	var tools: int = int(forge_tools.value)
	var weapons: int = int(forge_weapons.value)
	if tools+weapons > 100:
		if changed_tools: weapons = 100-tools
		else: tools = 100-weapons
	sim.command_forge(selected_building,tools,weapons,100-tools-weapons)
	refresh()

func start_clearing() -> void:
	sim.command_clear_land()
	update_clearing()

func change_clearing_crew(value: float) -> void:
	clearing_crew.set_value_no_signal(float(sim.command_site_crew(Simulation.Construction.Clearing.CLEARING_ID,int(value))))
	update_clearing()

func update_clearing() -> void:
	var Clearing = Simulation.Construction.Clearing
	var works: Dictionary = Clearing.current(sim)
	var left: int = Clearing.remaining(sim)
	clearing_button.disabled = sim.state.status != "active" or not works.is_empty() or left == 0
	clearing_crew.editable = sim.state.status == "active" and not works.is_empty()
	if not works.is_empty():
		clearing_label.text = tr2("Clearing in progress: %d / %d person-days (%d builders yesterday).","Défrichage en cours : %d / %d journées de travail (%d ouvriers hier).") % [int(works.done),int(works.work),int(works.crew)]
		clearing_crew.set_value_no_signal(float(Simulation.Construction.lent(sim.state,Clearing.CLEARING_ID).size()))
	elif left == 0:
		clearing_label.text = tr2("No waste ground left inside the walls.","Plus aucune friche dans les murs.")
		clearing_crew.set_value_no_signal(0)
	else:
		clearing_label.text = tr2("Waste zones left inside the walls: %d.","Friches restantes dans les murs : %d.") % left
		clearing_crew.set_value_no_signal(0)

func update_economy() -> void:
	update_clearing()
	var vac_total: int = 0
	var vac_lines: Array[String] = []
	for b in sim.state.map.buildings:
		var n: int = sim.agents.vacant_total(b)
		if n > 0:
			vac_total += n
			vac_lines.append("%s %d" % [building_name(b.id),n])
	var idle: int = 0
	for p in sim.state.residents:
		if p.alive and int(p.age) >= 18 and p.work_id == "" and p.presence == "resident": idle += 1
	var sup: Dictionary = sim.supply_report()
	vacancy_label.text = tr2("Potable water: %.0f days of reserve · yesterday %d made / %d drunk (need %d a day)","Eau potable : %.0f jours de réserve · hier %d produits / %d bus (besoin %d par jour)") % [floorf(float(sup.water_days)),int(sup.water_made),int(sup.water_used),int(sup.water_need)]
	vacancy_label.text += "\n"+tr2("Food: %.0f days of reserve (raw and cooked) · yesterday %d quarter portions of raw food made / %d eaten (need %d a day)","Vivres : %.0f jours de réserve (brut et cuisiné) · hier %d quarts de portion de nourriture brute produits / %d mangés (besoin %d par jour)") % [floorf(float(sup.food_days)),int(sup.raw_made_quarters),int(sup.meals_eaten_quarters),int(sup.food_need)]
	if float(sup.water_days) < 5.0 or int(sup.water_made) < int(sup.water_need):
		vacancy_label.text += "\n"+tr2("⚠ Water production below needs: build or upgrade water points and filtration before taking in more residents.","⚠ Production d'eau insuffisante : construis ou améliore points d'eau et filtration avant d'accueillir plus d'habitants.")
	if float(sup.food_days) < 5.0 or int(sup.raw_made_quarters) < int(sup.food_need):
		vacancy_label.text += "\n"+tr2("⚠ Food production below needs: build or upgrade insect farms before taking in more residents.","⚠ Production de vivres insuffisante : construis ou améliore les fermes à insectes avant d'accueillir plus d'habitants.")
	vacancy_label.text += "\n"+tr2("Vacant posts: %d · unemployed: %d","Postes vacants : %d · chômeurs : %d") % [vac_total,idle]
	if not vac_lines.is_empty(): vacancy_label.text += "\n"+", ".join(vac_lines)
	var offer: int = sim.economy.loan_offer(sim)
	var debt: Dictionary = sim.state.economy.loan
	loan_button.disabled = offer<=0
	loan_label.text = tr2("Loan unavailable","Prêt indisponible")
	if offer>0: loan_label.text = tr2("Loan offer: ","Offre de prêt : ")+"%d — 35%% / 20 days" % (offer/100.0)
	if not debt.is_empty(): loan_label.text = tr2("Debt: ","Dette : ")+"%d — J%d" % [(int(debt.principal)+int(debt.interest))/100.0,int(debt.due)]
	var request: Dictionary = sim.state.economy.project
	project_accept.disabled = request.is_empty() or request.get("approved",false)
	project_refuse.disabled = project_accept.disabled
	project_label.text = tr2("No pending project","Aucun projet en attente") if request.is_empty() else "%s — %s L%d — %d tokens%s" % [request.org,request.bid,int(request.level),float(request.cost)/100.0,tr2(" (under construction)"," (en construction)") if request.get("approved",false) else ""]
	if not request.is_empty() and not request.get("approved",false):
		if int(request.get("deadline",-1)) >= 0:
			project_label.text += "\n"+tr2("The organization demands an answer before day ","L'organisation exige une réponse avant le jour ")+str(int(request.deadline))
		else:
			project_label.text += "\n"+tr2("We believe this investment could benefit the bastion.","Nous pensons que cet investissement pourrait profiter au bastion.")
	if is_instance_valid(tax_spin): tax_spin.set_value_no_signal(float(sim.economy.tax_percent()))
	if is_instance_valid(burner_label): refresh_burners()
	if is_instance_valid(council_label): refresh_council()
	if is_instance_valid(event_panel): refresh_event()
	for org in org_policy_controls:
		var pol: Dictionary = sim.state.economy.policies[org]
		org_policy_controls[org][0].select(int(pol.control))
		org_policy_controls[org][1].set_value_no_signal(float(pol.levy))
	var lines: Array[String] = [tr2("Public tokens: ","Jetons publics : ")+str(int(sim.overview().public_money)),""]
	for org in ["mafia","faith0","faith1","faith2","faith3"]:
		lines.append("%s: %d | %s %.1f" % [org,sim.economy.balance(org)/100.0,tr2("Relations","Relations"),float(sim.state.economy.relations[org])])
		lines.append("  %s %.1f / %.1f %%" % [tr2("Influence","Influence"),float(sim.state.economy.influence[org]),float(sim.state.economy.ceiling[org])])
	lines.append("")
	var audit: Array = sim.state.economy.get("audit_history",[])
	if not audit.is_empty():
		var a: Dictionary = audit.back()
		lines.append(tr2("DAILY PUBLIC ACCOUNTS","COMPTES PUBLICS DU JOUR"))
		for key in ["opening","receipts","outflow","closing","household_outflow","public_wages_due","public_wages_paid","expedition_reserve","expedition_refund","external_in","external_out","residual"]:
			lines.append("%s: %d" % [key,float(a.get(key,0))/100.0])
		lines.append("")
	for reason in sim.state.economy.last_daily:
		if str(reason).begins_with("root_"): continue
		lines.append("%s: %d" % [reason,float(sim.state.economy.last_daily[reason])/100.0])
	lines.append("")
	# Current stock keys are authoritative; portions are stored in quarter units.
	for id in snapshot.stocks:
		var resource: Dictionary = sim.catalog.data.resources.get(id,{})
		var title: String = tr2("Food (portions)","Vivres (portions)") if id == Simulation.FOOD else str(resource.get(language,id))
		var amount: String = "%.1f" % (float(snapshot.stocks[id])/4.0) if id == Simulation.FOOD else str(int(snapshot.stocks[id]))
		lines.append(title+": "+amount)
	lines.append("")
	lines.append(tr2("CARAVANS","CARAVANES"))
	var supply: Dictionary = sim.state.industrial_supply
	var market: Dictionary = ExternalMarket.ensure(sim.state)
	if market.caravans.is_empty() and supply.pending.is_empty(): lines.append(tr2("No caravan on the way","Aucune caravane en route"))
	for caravan in market.caravans:
		var goods: Array[String] = []
		for key in caravan.items: goods.append(trade_amount(str(key),int(caravan.items[key])))
		var who: String = str(market.partners[int(caravan.partner)].name)
		lines.append(("%s %s — %s — J%d" % [tr2("From","De") if caravan.kind == "buy" else tr2("To","Vers"),who,", ".join(goods),int(caravan.arrival)+1]))
	for shipment in supply.pending:
		lines.append("%s: %.3f — J%d" % [sim.catalog.label("resources",shipment.resource,language),float(shipment.quantity)/1000.0,int(shipment.arrival)])
	import_toggle.set_pressed_no_signal(bool(supply.enabled))
	import_toggle.disabled = sim.state.status != "active"
	economy_label.text = "\n".join(lines)

# A ledger amount of a traded good, in the unit players read (meals, litres, units).
func trade_amount(key: String, amount: int) -> String:
	if key == Simulation.FOOD: return "%d %s" % [int(amount/4),tr2("meals","repas")]
	if key == "R06.potable": return "%d L" % amount
	return "%d %s" % [int(amount/1000),sim.catalog.label("resources",key,language)]

func person_list_line(p: Dictionary) -> String:
	return "%s · %s%s" % [p.name,job_label(p.occupation_id),"" if p.alive else " †"]

func populate_people() -> void:
	people_list.clear()
	var needle: String = people_filter.text.strip_edges().to_lower()
	for p in sim.state.residents:
		var text: String = person_list_line(p)
		if not needle.is_empty() and not text.to_lower().contains(needle):
			continue
		var index: int = people_list.item_count
		people_list.add_item(text)
		people_list.set_item_metadata(index,p.id)
		if p.id == selected_resident:
			people_list.select(index)

func _filter_people(_value: String) -> void:
	populate_people()

func choose_from_list(index: int) -> void:
	select_resident(str(people_list.get_item_metadata(index)))

func select_resident(id: String) -> void:
	reveal_selection()
	selected_resident = id
	selected_building = ""
	map_view.selected_id = id
	map_view.selected_building = ""
	map_view.queue_redraw()
	strategic_view.set_selection("")
	open_tab(1)
	for i in range(people_list.item_count):
		if str(people_list.get_item_metadata(i)) == id:
			people_list.select(i)
			people_list.ensure_current_is_visible()
			break
	update_person()
	update_building()

func select_parcel(id: String) -> void:
	lab_parcel = id
	selected_building = ""
	selected_resident = ""
	map_view.selected_building = ""
	map_view.selected_id = ""
	map_view.queue_redraw()
	people_list.deselect_all()
	open_tab(4)
	update_building()
	update_person()

func select_building(id: String) -> void:
	lab_parcel = ""
	reveal_selection()
	selected_building = id
	selected_resident = ""
	map_view.selected_id = ""
	map_view.selected_building = id
	map_view.queue_redraw()
	strategic_view.set_selection(id)
	open_tab(4)
	tabs.get_child(4).set_deferred("scroll_vertical",0)
	update_building()

func dismiss_selected_worker() -> void:
	if sim.dismiss_worker(selected_resident):
		refresh()

func update_person() -> void:
	var p: Dictionary = sim.agents.person(selected_resident)
	if is_instance_valid(dismiss_button):
		dismiss_button.disabled = p.is_empty() or not p.get("alive",false) or p.get("work_id","")==""
	if p.is_empty():
		person_label.text = tr2("Select a name or a resident on the map.","Choisis un nom ou un habitant sur la carte.")
		return
	var people_in_household: int = 0
	for hh in sim.state.households:
		if hh.id == p.household_id:
			people_in_household = hh.members.size()
			break
	var text_lines: Array[String] = [str(p.name),"%d %s · %s" % [int(p.age),tr2("years","ans"),job_label(p.occupation_id)],tr2("Status: ","État : ")+activity_label(p.activity),tr2("Health: ","Santé : ")+"%d%%" % int(p.health),tr2("Satiety: ","Satiété : ")+"%d%%" % int(p.satiety),tr2("Hydration: ","Hydratation : ")+"%d%%" % int(p.hydration),tr2("Energy: ","Énergie : ")+"%d%%" % int(p.energy),tr2("Est. satisfaction: ","Satisfaction estimée : ")+"%d%%" % int(p.satisfaction),tr2("Est. support: ","Soutien estimé : ")+"%d%%" % int(p.support),tr2("Household tokens: ","Jetons du ménage : ")+ ("%d" % (sim.economy.household_balance(p.household_id)/100.0)),tr2("Personal tokens: ","Jetons personnels : ")+ ("%d" % (sim.economy.balance(p.id)/100.0)),tr2("Household members: ","Membres du ménage : ")+str(people_in_household),tr2("Home: ","Logement : ")+building_name(p.home_id),tr2("Work: ","Travail : ")+building_name(p.work_id),tr2("Destination: ","Destination : ")+building_name(p.target_id),tr2("Last ration: ","Dernière ration : ")+"%d" % (float(p.last_ration)/4.0),str(p.id)]
	text_lines.append("")
	text_lines.append(tr2("ECONOMIC PROFILE","PROFIL ÉCONOMIQUE"))
	text_lines.append(tr2("Daily wage entitlement: ","Salaire journalier théorique : ")+"%d" % (sim.economy.wage(p)/100.0))
	if p.has("aspiration"):
		var a: Dictionary = p.aspiration
		var dream: String = str(a.get("dream",""))
		var dream_names: Dictionary = {"tool":tr2("Tools","Outils"),"clothing":tr2("Clothing","Vêtements"),"furniture":tr2("Furniture","Mobilier"),"premium":tr2("Improved meal","Repas amélioré"),"gift":tr2("Gift","Cadeau"),"culture":tr2("Culture","Culture"),"care":tr2("Care","Soins"),"bar":"Bar","casino":"Casino","leisure":tr2("Leisure","Loisirs"),"relic":tr2("Relic","Relique"),"donation":tr2("Donation","Don"),"reserve":tr2("Savings","Épargne")}
		text_lines.append(tr2("Current dream: ","Rêve actuel : ")+str(dream_names.get(dream,tr2("None","Aucun"))))
		text_lines.append(tr2("Dreams fulfilled / abandoned: ","Rêves réalisés / abandonnés : ")+"%d / %d" % [int(a.get("completed",0)),int(a.get("abandoned",0))])
		text_lines.append(tr2("Unavailable attempts / cash-blocked days: ","Tentatives indisponibles / jours bloqués par le budget : ")+"%d / %d" % [int(a.get("unavailable_attempts",0)),int(a.get("blocked_by_cash_days",0))])
		text_lines.append(tr2("Unmet secondary purchases: ","Achats secondaires non satisfaits : ")+str(a.get("secondary_unmet",0)))
		text_lines.append(tr2("Aspiration opinion: ","Opinion liée aux aspirations : ")+"%.1f" % float(a.get("opinion",50.0)))
		text_lines.append(tr2("Days with unmet vital needs (employed): ","Jours de besoins vitaux non satisfaits (employé) : ")+str(a.get("primary_unmet_days",0)))
	var ranks: Array = [tr2("Beginner","Débutant"),tr2("Apprentice","Apprenti"),tr2("Qualified","Confirmé"),tr2("Expert","Expert"),tr2("Master","Maître")]
	text_lines.append("")
	text_lines.append(tr2("PROFESSIONAL KNOWLEDGE","CONNAISSANCES PROFESSIONNELLES"))
	var roles: Array = p.get("profession_hours",{}).keys()
	roles.sort_custom(func(a,b): return ProfessionalMastery.mastery(p,str(a)) > ProfessionalMastery.mastery(p,str(b)))
	var shown_count: int = 0
	for role in roles:
		var value: float = ProfessionalMastery.mastery(p,str(role))
		if value <= 0.0: continue
		var title: String = job_label(str(role))
		if role == "guard": title = tr2("Guard duty","Garde")
		if role == "medic": title = tr2("Healthcare","Soins")
		if role == "scout": title = tr2("Expeditions","Expéditions")
		text_lines.append("%s: %s · %.1f%%" % [title,ranks[ProfessionalMastery.rank_for(p,str(role))],value])
		shown_count += 1
	if shown_count == 0: text_lines.append(tr2("No professional knowledge yet.","Aucune connaissance professionnelle acquise."))
	text_lines.append(tr2("Unpaid wages recorded: ","Salaires impayés enregistrés : ")+"%d" % (float(sim.state.economy.arrears.get(p.id,0))/100.0))
	var traits: Dictionary = p.get("economic_traits",{})
	var trait_names: Dictionary = {"alcohol":"Alcool","gambling":"Jeu","risk":"Risque","brothel":"Maison de passe","culture":"Culture","thrift":"Épargne","fervor":"Ferveur"}
	for key in traits:
		text_lines.append("%s: %d%%" % [str(trait_names.get(key,key)) if language == "fr" else str(key),roundi(float(traits[key])*100)])
	# Hidden affiliations are deliberately not exposed to the leader.
	var flows: Dictionary = sim.state.economy.get("account_flows",{}).get(p.id,{})
	text_lines.append(tr2("Personal recorded inflows / outflows: ","Entrées / sorties personnelles enregistrées : ")+"%d / %d" % [float(flows.get("in",0))/100.0,float(flows.get("out",0))/100.0])
	person_label.text = "\n".join(text_lines)

func preview_by_id(id: String) -> Dictionary:
	for b in lab_previews.values():
		if str(b.id) == id:
			return b
	return {}

func selected_art_type() -> String:
	var defense: Dictionary = map_view.ash_world.defenses.get(selected_building,{})
	if not defense.is_empty():
		return str({"gate":"B04","wall":"B05","tower":"B22"}.get(str(defense.type),""))
	var b: Dictionary = preview_by_id(selected_building)
	if b.is_empty():
		b = sim.agents.building_by_id(selected_building)
	if not b.is_empty():
		return evolution_art.type_for_building(b)
	return ""

func choose_lab_type(index: int) -> void:
	lab_type = str(lab_catalog.get_item_metadata(index))
	lab_level = 1
	selected_building = ""
	selected_resident = ""
	map_view.selected_building = ""
	map_view.selected_id = ""
	map_view.queue_redraw()
	strategic_view.set_selection("")
	update_building()

func choose_visual_level(level: int) -> void:
	level = clampi(level,1,3)
	lab_level = level
	if not selected_art_type().is_empty():
		if not lab_mode:
			toggle_lab()
		if sim.is_debug() and sim.debug_set_level(selected_building,level):
			refresh(false,true)
		else:
			visual_levels[selected_building] = level
	else:
		lab_level = level
	map_view.queue_redraw()
	strategic_view.queue_redraw()
	minimap.queue_redraw()
	update_building()

func available_construction_plot() -> Dictionary:
	var fallback: Dictionary = {}
	for candidate in snapshot.map.parcels:
		if lab_previews.has(str(candidate.id)) or not sim.can_construct_at(lab_type,str(candidate.id),lab_level,sim.is_debug()):
			continue
		if str(candidate.id) == lab_parcel:
			return candidate
		if fallback.is_empty():
			fallback = candidate
	return fallback

func has_vacant_tower() -> bool:
	for id in sim.state.map.get("tower_slots",{}):
		if sim.can_construct_at("B22",str(id),lab_level):
			return true
	return false

func update_art_controls() -> void:
	if not is_instance_valid(lab_catalog):
		return
	var chosen: String = selected_art_type()
	var actual: bool = not selected_building.is_empty()
	var defense_selected: bool = map_view.ash_world.defenses.has(selected_building) and sim.agents.building_by_id(selected_building).is_empty()
	construction_controls.visible = not actual or defense_selected or sim.is_debug()
	building_label.visible = actual
	remove_preview_button.visible = actual and not preview_by_id(selected_building).is_empty()
	demolish_button.visible = actual and not defense_selected and not demolished.has(selected_building)
	gate_pose_button.visible = selected_building == "gate_main"
	place_preview_button.visible = not actual
	if actual and not defense_selected and not sim.is_debug():
		return
	if actual and not chosen.is_empty():
		lab_type = chosen
	var actual_building: Dictionary = sim.agents.building_by_id(selected_building)
	var level: int = clampi(int(actual_building.get("level",visual_levels.get(selected_building,1))),1,3) if actual else lab_level
	var entry: Dictionary = evolution_art.entries.get(lab_type,{})
	if entry.is_empty():
		return
	var key: String = lab_type+":"+str(level)+":"+selected_building
	if key != lab_render_key:
		lab_render_key = key
		for i in range(lab_catalog.item_count):
			if str(lab_catalog.get_item_metadata(i)) == lab_type:
				lab_catalog.select(i)
				break
		for i in range(3):
			level_images[i].texture = evolution_art.texture_for(lab_type,i+1)
			level_buttons[i].set_pressed_no_signal(i+1 == level)
			level_buttons[i].tooltip_text = evolution_art.name_for(lab_type,i+1,language)
		lab_title.text = evolution_art.name_for(lab_type,level,language)
	var provisional: bool = bool(entry.levels[level-1].get("provisional_name",false))
	lab_status.text = construction_cost_text(lab_type,level)+"\n"+(tr2("Actual building · ","Bâtiment réel · ") if actual and not actual_building.is_empty() and sim.is_debug() else (tr2("On-map visual preview · ","Aperçu sur la carte · ") if actual else tr2("Catalogue preview · ","Aperçu catalogue · ")))+tr2("Level ","Niveau ")+str(level)
	if provisional:
		lab_status.text += tr2(" · proposed art variant"," · variante graphique proposée")
	if lab_type == "B28":
		lab_status.text += "\n"+tr2("Smugglers market.","Marché de contrebande.")
	elif not lab_parcel.is_empty() and not actual:
		lab_status.text += "\n"+tr2("Selected plot: ","Parcelle choisie : ")+lab_parcel
	var def_mode: bool = str(entry.category) == "defense"
	place_preview_button.text = tr2("Rebuild watchtower","Reconstruire une tour") if lab_type == "B22" else (tr2("Select an existing defense","Sélectionner une défense") if def_mode else tr2("Build on free plot","Construire sur parcelle libre"))
	place_preview_button.disabled = false
	if sim.is_debug():
		lab_status.text += "\n"+tr2("DEBUG · instant, free, all buildings unlocked.","DEBUG · immédiat, gratuit, tous les bâtiments débloqués.")
		if def_mode:
			place_preview_button.text = tr2("Apply level to defense","Appliquer le niveau à la défense")
			place_preview_button.disabled = false
		elif sim.unique_building_exists(lab_type):
			place_preview_button.text = tr2("Set level of existing building","Changer le niveau du bâtiment existant")
			place_preview_button.disabled = false
		else:
			place_preview_button.disabled = available_construction_plot().is_empty()
			if place_preview_button.disabled:
				lab_status.text += "\n"+tr2("No free plot. Demolish a building first.","Aucune parcelle libre. Démolis d’abord un bâtiment.")
	elif not sim.player_may_build(lab_type):
		place_preview_button.disabled = true
		lab_status.text += "\n"+(tr2("Unlocked by the faithful's request: not yet.","Débloquée par la demande des fidèles : pas encore.") if lab_type == "B23" else tr2("Only through events: the faiths and the mafia bring these buildings themselves.","Seulement par événement : les cultes et la pègre apportent eux-mêmes ces bâtiments."))
	elif lab_type == "B45":
		place_preview_button.disabled = true
		lab_status.text += "\n"+tr2("Construction reserved for DEBUG until integrated into normal gameplay.","Construction réservée au DEBUG en attendant son intégration au jeu normal.")
	elif lab_type == "B22":
		place_preview_button.disabled = not has_vacant_tower()
		if place_preview_button.disabled:
			lab_status.text += "\n"+tr2("No vacant tower position.","Aucun emplacement de tour libre.")
	elif sim.unique_building_exists(lab_type):
		place_preview_button.disabled = true
		lab_status.text += "\n"+tr2("Only one per bastion.","Un seul exemplaire par bastion.")
	elif not def_mode:
		place_preview_button.disabled = not bool(entry.get("placeable",false)) or available_construction_plot().is_empty()
		if place_preview_button.disabled and bool(entry.get("placeable",false)):
			lab_status.text += "\n"+tr2("No free plot.","Aucune parcelle libre.")
	remove_preview_button.visible = not preview_by_id(selected_building).is_empty()
	demolish_button.visible = actual and not defense_selected and not demolished.has(selected_building)
	gate_pose_button.visible = selected_building == "gate_main"
	gate_pose_button.text = tr2("Close gate (visual)","Fermer la porte (visuel)") if gate_open else tr2("Open gate (visual)","Ouvrir la porte (visuel)")

func apply_lab_previews() -> void:
	map_view.set_preview_buildings(lab_previews.values())
	strategic_view.preview_buildings = lab_previews.values()
	strategic_view.queue_redraw()
	minimap.queue_redraw()


func place_lab_preview() -> void:
	if not lab_mode:
		toggle_lab()
	var entry: Dictionary = evolution_art.entries.get(lab_type,{})
	if entry.is_empty():
		return
	if sim.is_debug() and str(entry.category) == "defense":
		var wanted_debug: String = str({"B04":"gate","B05":"wall","B22":"tower"}.get(lab_type,""))
		for defense_id in map_view.ash_world.defenses:
			if str(map_view.ash_world.defenses[defense_id].type) != wanted_debug:
				continue
			if lab_type == "B22":
				if not sim.debug_set_level(str(defense_id),lab_level):
					if sim.construct("B22",str(defense_id),lab_level,true).is_empty():
						continue
			else:
				visual_levels[str(defense_id)] = lab_level
			refresh(false,true)
			set_view_mode(2)
			select_building(str(defense_id))
			return
		return
	if sim.is_debug() and sim.unique_building_exists(lab_type):
		var existing: Dictionary = sim.agents.building_for(lab_type)
		if sim.debug_set_level(str(existing.id),lab_level):
			refresh(false,true)
			select_building(str(existing.id))
		return
	if lab_type == "B22":
		for id in sim.state.map.get("tower_slots",{}):
			if (sim.construct("B22",str(id),lab_level) if sim.is_debug() else sim.command_build("B22",str(id),lab_level)) != "":
				refresh(false,true)
				minimap.set_town(snapshot.map)
				populate_people()
				set_view_mode(2)
				select_building(str(id))
				return
		lab_status.text = tr2("No vacant tower position.","Aucun emplacement de tour libre.")
		return
	if str(entry.category) == "defense":
		var wanted: String = str({"B04":"gate","B05":"wall","B22":"tower"}.get(lab_type,""))
		for id in map_view.ash_world.defenses:
			if str(map_view.ash_world.defenses[id].type) == wanted:
				if selected_building.is_empty():
					visual_levels[str(id)] = lab_level
				set_view_mode(2)
				select_building(str(id))
				return
		return
	if sim.unique_building_exists(lab_type):
		update_art_controls()
		return
	if not sim.is_debug() and not bool(entry.get("placeable",false)):
		return
	var parcel: Dictionary = available_construction_plot()
	if parcel.is_empty():
		lab_status.text = tr2("No free plot. Remove a test building first.","Aucune parcelle libre. Retire d'abord un bâtiment test.")
		return
	var pid: String = str(parcel.id)
	var bid: String = sim.construct(lab_type,pid,lab_level,true) if sim.is_debug() else sim.command_build(lab_type,pid,lab_level)
	if not bid.is_empty(): audio.fx("build")
	if bid.is_empty():
		if not sim.is_debug() and not Simulation.Construction.affordable(sim.ledger,lab_type,lab_level):
			lab_status.text = tr2("Not enough materials: ","Matériaux insuffisants : ")+construction_cost_text(lab_type,lab_level)
		else:
			lab_status.text = tr2("Plot inaccessible","Parcelle inaccessible")
		return
	refresh(false,true)
	minimap.set_town(snapshot.map)
	populate_people()
	visual_levels[bid] = lab_level
	apply_lab_previews()
	set_view_mode(2)
	select_building(bid)

func construction_cost_text(definition_id: String, level: int) -> String:
	var c: Dictionary = Simulation.Construction.cost(definition_id,level)
	return tr2("Cost: %d wood, %d metal, %d stone, %d person-days","Coût : %d bois, %d métal, %d pierre, %d journées de travail") % [int(c.R01)/1000,int(c.R02)/1000,int(c.R03)/1000,int(c.work)]

func ask_demolish() -> void:
	if not selected_art_type().is_empty() and not sim.agents.building_by_id(selected_building).is_empty():
		demolish_dialog.popup_centered(Vector2i(430,190))

func demolish_selected() -> void:
	if selected_building.is_empty():
		return
	if not preview_by_id(selected_building).is_empty():
		remove_lab_preview()
		return
	var b: Dictionary = sim.agents.building_by_id(selected_building)
	if b.is_empty():
		return
	if not sim.demolish(str(b.id)):
		return
	refresh(false,true)
	minimap.set_town(snapshot.map)
	populate_people()
	visual_levels.erase(str(b.id))
	lab_parcel = str(b.parcel_id)
	selected_building = ""
	map_view.selected_building = ""
	strategic_view.set_selection("")
	strategic_view.selected_parcel = lab_parcel
	apply_lab_previews()
	update_building()

func remove_lab_preview() -> void:
	var b: Dictionary = preview_by_id(selected_building)
	if b.is_empty():
		return
	visual_levels.erase(selected_building)
	lab_previews.erase(str(b.parcel_id))
	selected_building = ""
	map_view.selected_building = ""
	strategic_view.set_selection("")
	apply_lab_previews()
	update_building()

func toggle_gate_pose() -> void:
	gate_open = not gate_open
	map_view.gate_open = gate_open
	strategic_view.gate_open = gate_open
	map_view.queue_redraw()
	strategic_view.queue_redraw()
	update_building()

func toggle_fog() -> void:
	fog_enabled = not fog_enabled
	map_view.fog_enabled = fog_enabled
	map_view.queue_redraw()

func update_building() -> void:
	if is_instance_valid(expedition_yard_button):
		expedition_yard_button.visible = sim.agents.building_by_id(selected_building).get("definition_id","") == "B20"
	forge_controls.hide()
	site_controls.hide()
	update_upgrade_controls(sim.agents.building_by_id(selected_building))
	update_transfer_controls(sim.agents.building_by_id(selected_building))
	update_art_controls()
	var defense: Dictionary = map_view.ash_world.defenses.get(selected_building,{})
	if not defense.is_empty() and sim.agents.building_by_id(selected_building).is_empty():
		var level: int = clampi(int(visual_levels.get(selected_building,1)),1,3)
		var lines: Array[String] = [map_view.ash_world.defense_name(selected_building,language,level),tr2("Visual level ","Niveau visuel ")+str(level)]
		if defense.type == "gate":
			lines.append(tr2("The door pose is visual only; navigation remains unchanged.","La pose des vantaux est visuelle ; les déplacements restent inchangés."))
		elif defense.type == "tower":
			lines.append(tr2("Perimeter lookout (no assigned guards yet).","Poste de surveillance (gardes non affectés pour l'instant)."))
		else:
			lines.append(tr2("Boundary edges:","Tronçons élémentaires :")+" %d" % defense.edges.size())
		building_label.text = "\n".join(lines)
		return
	var test_building: Dictionary = preview_by_id(selected_building)
	if not test_building.is_empty():
		building_label.text = tr2("Graphic prototype only. No workers, stock or income.","Prototype graphique uniquement. Aucun travailleur, stock ou revenu.")+"\n"+tr2("Plot: ","Parcelle : ")+str(test_building.parcel_id)
		return
	var b: Dictionary = sim.agents.building_by_id(selected_building)
	if b.is_empty():
		building_label.text = tr2("Click a building or defense to inspect it, or select a catalogue entry.","Clique sur un bâtiment ou une défense, ou choisis une entrée du catalogue.")
		return
	var residents: int = 0
	var jobs: int = 0
	var active_workers: int = 0
	var occupants: Array[String] = []
	for p in sim.state.residents:
		if not p.alive:
			continue
		if str(p.get("inside_id","")) == b.id:
			occupants.append(str(p.name)+" · "+activity_label(p.activity))
		if p.home_id == b.id:
			residents += 1
		if p.work_id == b.id:
			jobs += 1
			if p.activity == "work" and p.inside_id == b.id:
				active_workers += 1
	building_label.text = "%s\n%s %d · %s\n%s %d / %d\n%s %d / %d\n%s %d\n%s %s" % [building_name(b.id),tr2("Actual level","Niveau réel"),int(b.level),tr2("Account: ","Compte : ")+sim.economy.owner(str(b.definition_id)),tr2("Residents:","Résidents :"),residents,sim.agents.resident_capacity(b),tr2("Working / assigned:","Au travail / affectés :"),active_workers,jobs,tr2("Job capacity:","Capacité emplois :"),sim.agents.total_jobs(b),tr2("Parcel:","Parcelle :"),b.parcel_id]

	var open_posts: int = sim.agents.vacant_total(b)
	if open_posts > 0:
		building_label.text += "\n"+tr2("Vacant posts: %d — nobody unemployed to fill them? Open immigration or transfer workers here.","Postes vacants : %d — pas de chômeur pour les occuper ? Ouvre l'immigration ou mute des employés ici.") % open_posts
	building_label.text += "\n\n"+tr2("Inside now: ","Présents à l’intérieur : ")+str(occupants.size())
	if not occupants.is_empty():
		building_label.text += "\n"+"\n".join(occupants)

	if b.definition_id in ["B08","B38"]:
		building_label.text += "\n"+tr2("Shared storage: ","Stockage commun : ")+"%.1f / %.1f" % [sim.ledger.storage_used()/1000.0,sim.ledger.storage_capacity()/1000.0]
	building_label.text += "\n"+tr2("Condition: ","État du bâtiment : ")+"%.1f%%" % float(b.get("condition",100))
	if b.has("site") or b.has("upgrade"):
		if b.has("upgrade"): building_label.text += "\n"+tr2("Upgrade works: %d / %d person-days","Travaux d'amélioration : %d / %d journées de travail") % [int(b.upgrade.done),int(b.upgrade.work)]
		else: building_label.text += "\n"+tr2("Under construction: %d / %d person-days (%d builders yesterday)","En chantier : %d / %d journées de travail (%d ouvriers hier)") % [int(b.site.done),int(b.site.work),int(b.site.get("crew",0))]
		var lent: Array = Simulation.Construction.lent(sim.state,b.id)
		site_controls.show()
		site_crew.set_value_no_signal(float(lent.size()))
		site_crew.editable = sim.state.status == "active"
		if not lent.is_empty():
			var names: Array[String] = []
			for p in lent: names.append(str(p.name)+" ("+building_name(str(p.work_id))+")")
			building_label.text += "\n"+tr2("Lent workers: ","Ouvriers prêtés : ")+", ".join(names)
	var upkeep: Dictionary = sim.state.maintenance.last.get(b.id,{})
	if not upkeep.is_empty():
		building_label.text += "\n"+tr2("Daily maintenance (parts): ","Entretien quotidien (pièces) : ")+"%.3f / %.3f" % [float(upkeep.used)/1000.0,float(upkeep.required)/1000.0]
	if b.definition_id == "B12":
		var allocation: Dictionary = b.get("forge_allocation",{"outils":100,"armes":0,"armures":0})
		forge_controls.show()
		forge_tools.set_value_no_signal(float(allocation.outils))
		forge_weapons.set_value_no_signal(float(allocation.armes))
		forge_armor.text = tr2("Armor: ","Armures : ")+str(int(allocation.armures))+"%"
		forge_tools.editable = sim.state.status == "active"
		forge_weapons.editable = sim.state.status == "active"
	if b.definition_id == "B32":
		var visit_price: int = sim.production.art_price(b)
		if visit_price > 0:
			building_label.text += "\n\n"+tr2("Quality of the works: ","Qualité des œuvres : ")+"%.2f" % float(b.art_quality)+tr2(" (day %d)"," (jour %d)") % int(b.get("art_day",0))
			building_label.text += "\n"+tr2("Visit price: ","Prix de la visite : ")+"%d j" % (visit_price/100)
		else:
			building_label.text += "\n\n"+tr2("No works yet: the artists have not worked.","Pas encore d'œuvres : les artistes n'ont pas encore travaillé.")
	var spec: Dictionary = sim.production.definition(b)
	if not spec.is_empty():
		building_label.text += "\n\n"+tr2("Catalogue capacity: ","Capacité catalogue : ")+str(spec.capacity)+" "+str(spec.unit)
		var report: Dictionary = sim.state.production.last.get(b.id,{})
		if not report.is_empty():
			building_label.text += "\n"+tr2("Last production: ","Dernière production : ")+"%.0f%%" % (float(report.fraction)*100.0)
			building_label.text += "\n"+tr2("Effective / nominal hours: ","Heures effectives / nominales : ")+"%.1f / %d" % [float(report.hours),int(report.get("nominal_hours",int(spec.staff)*8))]
			for key in report.outputs:
				building_label.text += "\n+ %s: %s" % [sim.catalog.label("resources",key,language),report.outputs[key]]
			for key in report.inputs:
				building_label.text += "\n- %s: %s" % [sim.catalog.label("resources",key,language),report.inputs[key]]
			if not report.blocked.is_empty(): building_label.text += "\n"+tr2("Limited recipes: ","Recettes limitées : ")+str(report.blocked)
	var history: Array = sim.state.economy.get("audit_history",[])
	if not history.is_empty():
		var daily: Dictionary = history.back().get("buildings",{}).get(b.id,{})
		var receipts: int = int(daily.get("in",0))
		var outflow: int = int(daily.get("out",0))
		building_label.text += "\n\n"+tr2("Last day, attributed cash flows only: ","Dernier jour, flux attribués uniquement : ")
		building_label.text += "\n"+tr2("Receipts / outflow / net: ","Recettes / sorties / solde : ")+"%d / %d / %d" % [receipts/100.0,outflow/100.0,(receipts-outflow)/100.0]
	var flows: Dictionary = sim.state.economy.get("building_flows",{}).get(b.id,{})
	building_label.text += "\n\n"+tr2("Recorded transactions (since update)","Transactions enregistrées (depuis la mise à jour)")
	if flows.is_empty(): building_label.text += "\n"+tr2("No recorded transactions","Aucune transaction enregistrée")
	for reason in flows:
		building_label.text += "\n%s: %d" % [reason,float(flows[reason])/100.0]

func update_journal() -> void:
	var lines: Array[String] = []
	var history: Array = sim.state.history
	for i in range(history.size()-1,maxi(-1,history.size()-35),-1):
		var entry: Dictionary = history[i]
		var data: Dictionary = entry.data
		var text: String = ""
		match str(entry.kind):
			"start": text = tr2("A new bastion: %d inhabitants.","Un nouveau bastion : %d habitants.") % int(data.population)
			"ration": text = tr2("Public rations: %d%% → %d%%.","Rations publiques : %d %% → %d %%.") % [int(data.old)*25,int(data.new)*25]
			"death": text = tr2("Resident died: ","Décès : ")+str(data.name)
			"day": text = tr2("Daily balance: %d alive, support %d%%, food %.1f portions.","Bilan : %d vivants, soutien %d %%, vivres %.1f portions.") % [int(data.alive),int(data.support),float(data.food)/4.0]
			"defeat": text = tr2("The leader has lost power. The run is over.","Le dirigeant a perdu le pouvoir. La partie est terminée.")
			_: text = str(entry.kind)
		lines.append("%s %d · %02d:00\n%s" % [tr2("Day","Jour"),int(int(entry.tick)/24)+1,int(entry.tick)%24,text])
	journal_label.text = "\n\n".join(lines)

func check_invariants() -> void:
	var issues: Array[String] = sim.errors()
	status_label.text = tr2("Invariant check: OK.","Invariants : OK.") if issues.is_empty() else "; ".join(issues)
	update_debug()

func update_debug() -> void:
	var lines: Array[String] = ["Graphic Lab: "+str(map_view.lab_enabled),"Ash perimeter: "+str(map_view.ash_world.available),"Environment: %d visible sprites; %d forest stands; %d wall modules" % [map_view.drawn_environment,map_view.ash_world.forest_clusters,map_view.ash_world.wall_modules],"Ground cache: %d build(s), %d decals, %.2f ms last build" % [map_view.ash_world.builds,map_view.ash_world.decal_count,map_view.ash_world.last_build_ms],"Layout: "+str(sim.state.map.get("layout","classic")),"Art paint CPU: %.2f ms (not GPU)" % map_view.last_paint_ms,"Visible residents: %d / %d" % [map_view.drawn_residents,sim.state.residents.size()],"Godot: "+str(Engine.get_version_info().string),"FPS: %d" % Engine.get_frames_per_second(),"Tick: %d | %.3f ms" % [int(sim.state.tick),sim.last_tick_ms],"RAM (static): %.1f MB" % (float(Performance.get_monitor(Performance.MEMORY_STATIC))/1048576.0),tr2("Path cache:","Cache trajets :")+" %d" % sim.town.path_cache.size(),tr2("Transactions:","Transactions :")+" %d" % int(sim.state.transaction_seq),"Seed: "+str(sim.state.seed),"",tr2("Ledger reconciliation:","Rapprochement des stocks :")]
	lines.insert(3,"Defenses: %d gate (%d edges), %d standalone towers, %d wall modules" % [map_view.ash_world.gate_count,map_view.ash_world.gate_span,map_view.ash_world.tower_count,map_view.ash_world.wall_modules])
	for key in sim.catalog.data.resources:
		lines.append("%s: %d + (%d) = %d" % [key,int(sim.state.initial_stocks[key]),int(sim.state.net_flows[key]),int(sim.state.stocks[key])])
	var money: int = 0
	for key in sim.state.money:
		money += int(sim.state.money[key])
	lines.append(tr2("Total money:","Monnaie totale :")+" %d / %d" % [money,int(sim.state.initial_money)])
	lines.append("")
	lines.append(tr2("Recent physical transactions:","Transactions physiques récentes :"))
	var tx: Array = sim.state.transactions
	for i in range(tx.size()-1,maxi(-1,tx.size()-9),-1):
		lines.append("#%d %s %s" % [int(tx[i].id),str(tx[i].reason),str(tx[i].delta)])
	debug_label.text = "\n".join(lines)

func begin_world_contract() -> void:
	close_details()
	set_view_mode(0)

func open_expedition_contract(coord: Vector2i) -> void:
	expedition_panel.show()
	update_menu_buttons()
	expedition_refresh = Callable()
	expedition_coord = coord
	for child in expedition_content.get_children():
		expedition_content.remove_child(child)
		child.queue_free()
	var column := expedition_content
	var cell: Dictionary = sim.state.get("region",{}).get(Simulation.Region.key(coord),{})
	if coord == Vector2i.ZERO or cell.is_empty():
		column.add_child(make_label(tr2("Select a destination on the world map.","Sélectionner une destination sur la carte mondiale.")))
		return
	var known: bool = int(cell.get("visited",-1)) >= 0
	var terrain: String = str(cell.get("terrain","unknown")) if known else "unknown"
	column.add_child(make_label(str((WorldMap.FR if language == "fr" else WorldMap.EN).get(terrain,terrain))+" · %d, %d" % [coord.x,coord.y],15,ACCENT))
	if terrain in Simulation.Region.SETTLEMENTS:
		for foreign in Simulation.Region.new().foreign_bastions(int(sim.state.seed)):
			if foreign.coord != coord: continue
			column.add_child(make_label(region_view.foreign_name(foreign),14,TEXT))
			if foreign.kind == "partner_bastion":
				column.add_child(make_label(tr2("Trade partner: its goods are bought through the trading post (B36).","Partenaire commercial : ses biens s'achètent par le comptoir (B36)."),13,TEXT))
				var market: Dictionary = ExternalMarket.ensure(sim.state)
				var partner: Dictionary = market.partners[int(foreign.index)]
				column.add_child(make_label(tr2("Trust: %d/100 · caravan: %d days · risk on the way: %d%%","Confiance : %d/100 · caravane : %d jours · risque en chemin : %d %%") % [int(partner.trust),ExternalMarket.travel_days(partner),ExternalMarket.risk(partner)],13,TEXT))
				column.add_child(make_label(tr2("Current offer (changes on day %d):","Offre en cours (change le jour %d) :") % (int(partner.next)+1),13,ACCENT))
				for key in partner.goods:
					var offer: Dictionary = partner.offer.get(key,{})
					if offer.is_empty(): continue
					var unit: int = int(ExternalMarket.GOODS[key].unit)
					column.add_child(make_label("%s × %d — %d j" % [trade_amount(key,unit),int(offer.lots),int(offer.price)/100],13,TEXT))
			else:
				column.add_child(make_label(tr2("The Burners do not trade.","Les Brûleurs ne commercent pas."),13,TEXT))
		return
	var report_label := make_label("",13,TEXT)
	column.add_child(report_label)
	var mission := OptionButton.new()
	var mission_ids: Array = Simulation.Expeditions.missions_for(sim,coord)
	for id in mission_ids: mission.add_item(expedition_mission_name(str(id)))
	column.add_child(make_label(tr2("Mission type","Type de mission"),13,ACCENT))
	column.add_child(mission)
	var choices: Dictionary = {}
	if known:
		column.add_child(make_label(tr2("Resource priorities","Ressources prioritaires"),13,ACCENT))
		var flow := hflow(column)
		for k in cell.get("report",{}):
			var b := Button.new()
			b.text = Simulation.Region.resource_name(k,language)
			b.toggle_mode = true
			flow.add_child(b)
			choices[k] = b
	var count := SpinBox.new()
	count.min_value = 1
	count.max_value = 6
	count.value = 2
	column.add_child(make_label(tr2("Team size","Effectif"),13,ACCENT))
	column.add_child(count)
	var rank := OptionButton.new()
	for name in (["Débutant","Apprenti","Confirmé","Expert","Maître","Maître absolu"] if language == "fr" else ["Beginner","Apprentice","Confirmed","Expert","Master","Absolute master"]): rank.add_item(name)
	column.add_child(make_label(tr2("Preferred rank","Niveau privilégié"),13,ACCENT))
	column.add_child(rank)
	var estimate := make_label("",13,TEXT)
	column.add_child(estimate)
	var advice := Button.new()
	advice.clip_text = true
	column.add_child(advice)
	var feedback := make_label("",13,MUTED)
	column.add_child(feedback)
	var launch := Button.new()
	launch.text = tr2("Launch expedition","Lancer une expédition")
	column.add_child(launch)
	var refresh_quote := func():
		var current: Dictionary = sim.state.region.get(Simulation.Region.key(coord),{})
		var age: int = maxi(0,sim.day()-int(current.get("visited",sim.day())))
		var lines: Array[String] = []
		if known:
			for k in current.get("report",{}):
				var amount: String = Simulation.Region.abundance(float(current.report[k]),float(Simulation.Region.catalog().get(terrain,{}).get("stock",{}).get(k,1)) * (5.0 if terrain in ["burned_plains","burned_forest"] else 1.0),language)
				if k == "R21": amount = str(int(current.report[k])) # relics are counted one by one
				lines.append(Simulation.Region.resource_name(k,language)+": "+amount+(" ?" if age>30 else ""))
			lines.append(tr2("Report age: ","Âge du rapport : ")+str(age)+tr2(" days"," jours"))
		else: lines.append(tr2("Unexplored — reconnaissance required","Inexplorée — reconnaissance nécessaire"))
		var labels: Array = ["—","Très faible","Faible","Modérée","Élevée","Très élevée","Extrême"] if language=="fr" else ["—","Very low","Low","Moderate","High","Very high","Extreme"]
		lines.append(tr2("Danger: ","Danger : ")+(str(labels[clampi(int(current.get("reported_danger",0)),0,6)]) if known and age<=60 else tr2("Unknown","Inconnu")))
		lines.append(tr2("Round trip: ","Aller-retour : ")+str(sim.region_model.hex_distance(coord)*6)+" h")
		report_label.text = "\n".join(lines)
		var m: String = str(mission_ids[mission.selected])
		var priorities: Array = []
		for k in choices:
			if choices[k].button_pressed: priorities.append(k)
		var pool: Array = Simulation.Expeditions.candidates(sim,rank.selected,m)
		var available: int = mini(6,pool.size())
		var unemployed: int = 0
		for person in pool:
			if person.work_id == "": unemployed += 1
		count.set_block_signals(true)
		count.max_value = maxi(1,available)
		count.set_block_signals(false)
		var q: Dictionary = Simulation.Expeditions.quote(sim,coord,m,int(count.value),rank.selected,priorities)
		var rec: Dictionary = Simulation.Expeditions.recommend(sim,coord,m,priorities)
		estimate.text = tr2("Available: ","Disponibles : ")+str(pool.size())+"\n"+tr2("Professional explorers: ","Explorateurs professionnels : ")+str(pool.size()-unemployed)+"\n"+tr2("Unemployed: ","Sans emploi : ")+str(unemployed)+"\n"+tr2("Maximum team: ","Équipe maximale : ")+str(available)+"\n"+tr2("Cost / success: ","Coût / réussite : ")+"%d / %d%%" % [q.cost,roundi(q.chance*100)]
		estimate.text += "\n"+tr2("Total duration: ","Durée totale : ")+str(sim.region_model.hex_distance(coord)*6+Simulation.Expeditions.duration_extra(m))+" h"
		if m == "rondes":
			var min_age: int = Simulation.Expeditions.rondes_min_age(sim.state)
			estimate.text += "\n"+tr2("Young cutters aged %d to 19. Fatal accident risk per trip: %.1f %% at %d, %.1f %% at 19 (heavier steps wake the fungus).","Jeunes coupeurs de %d à 19 ans. Risque d'accident mortel par sortie : %.1f %% à %d ans, %.1f %% à 19 ans (les pas plus lourds réveillent le champignon).") % [min_age,Simulation.Expeditions.rondes_risk(min_age)*100,min_age,Simulation.Expeditions.rondes_risk(19)*100]
		estimate.text += "\n"+tr2("Estimated loot (75% load): ","Butin estimé (75 % de charge) : ")+("%.1f" % q.value if known else tr2("Unknown","Inconnu"))
		for key in priorities:
			if key != "R16" and sim.ledger.room(key) < int(q.count*15*(1 if key=="R06.raw" else 1000)):
				estimate.text += "\n"+tr2("Possible storage overflow: ","Risque de stockage saturé : ")+sim.catalog.label("resources",key,language)
		if m!="scout" and q.value<=q.cost: estimate.text += "\n"+tr2("Warning: estimated value does not cover pay.","Attention : butin estimé insuffisant.")
		launch.disabled = available==0 or q.count != int(count.value) or sim.economy.balance("public") < q.cost*100 or sim.state.status != "active"
		advice.disabled = rec.is_empty()
		advice.text = tr2("No profitable 75% recommendation","Aucune recommandation rentable à 75 %") if rec.is_empty() else tr2("Recommended: ","Conseillé : ")+"%d / %s / %d" % [rec.count,rank.get_item_text(rec.preferred),rec.cost]
	for k in choices: choices[k].toggled.connect(func(_v): refresh_quote.call())
	count.value_changed.connect(func(_v): refresh_quote.call())
	rank.item_selected.connect(func(_v): refresh_quote.call())
	mission.item_selected.connect(func(_v): refresh_quote.call())
	advice.pressed.connect(func():
		var priorities: Array = []
		for k in choices:
			if choices[k].button_pressed: priorities.append(k)
		var rec: Dictionary = Simulation.Expeditions.recommend(sim,coord,str(mission_ids[mission.selected]),priorities)
		if not rec.is_empty():
			rank.select(rec.preferred)
			count.value = rec.count
			refresh_quote.call())
	launch.pressed.connect(func():
		var priorities: Array = []
		for k in choices:
			if choices[k].button_pressed: priorities.append(k)
		var ok: bool = Simulation.Expeditions.launch(sim,coord,str(mission_ids[mission.selected]),priorities,int(count.value),rank.selected)
		feedback.text = tr2("Expedition launched","Expédition lancée") if ok else tr2("Contract refused: check funds, team and yard capacity.","Contrat refusé : vérifier les fonds, l'équipe et la capacité du B20.")
		if ok:
			audio.fx("expedition")
			refresh(false,true)
		refresh_quote.call()
		update_expedition_log())
	expedition_refresh = refresh_quote
	refresh_quote.call()


func expedition_mission_name(mission: String) -> String:
	match mission:
		"scout": return tr2("Scout","Reconnaissance")
		"harvest": return tr2("Harvest","Récolte")
		"dig": return tr2("Dig","Fouille")
		"rondes": return tr2("Ronde harvest (young)","Collecte de Rondes (jeunes)")
	return mission

func update_expedition_log() -> void:
	if not is_instance_valid(expedition_active_label): return
	var data: Dictionary = sim.state.get("expeditions",{})
	var active: Array[String] = []
	for job in data.get("active",[]):
		var names: Array[String] = []
		for id in job.get("team",[]):
			names.append(str(sim.agents.person(str(id)).get("name",id)))
		active.append(expedition_mission_name(str(job.mission))+" · "+str(job.key))
		active.append(tr2("Team: ","Équipe : ")+", ".join(names))
		active.append(tr2("Estimated return: ","Retour estimé : ")+str(maxi(0,int(job.due)-int(sim.state.tick)))+" h")
		active.append(tr2("Reserved pay: ","Rémunération réservée : ")+"%d" % (sim.economy.balance(str(job.account))/100.0))
		active.append("")
	expedition_active_label.text = tr2("No active expedition.","Aucune expédition en cours.") if active.is_empty() else "\n".join(active)
	var history: Array[String] = []
	var reports: Array = data.get("completed",[]).duplicate()
	reports.reverse()
	for report in reports:
		history.append(tr2("Day ","Jour ")+str(int(int(report.tick)/24)+1)+" · "+expedition_mission_name(str(report.mission))+" · "+str(report.key))
		if report.has("success"):
			history.append(str(report.get("outcome",tr2("Success","Réussite") if report.success else tr2("Failure","Échec"))))
			history.append(tr2("Injured: ","Blessés : ")+str(report.get("injured",[]).size()))
			history.append(tr2("Survivors / team: ","Survivants / équipe : ")+"%d / %d" % [report.survivors.size(),report.team.size()])
			history.append(tr2("Pay: ","Rémunération : ")+"%d" % (float(report.paid)/100.0))
		if report.has("reserved"):
			history.append(tr2("Reserved: ","Budget réservé : ")+"%d" % (float(report.reserved)/100.0))
			history.append(tr2("Refunded: ","Budget remboursé : ")+"%d" % (float(report.refunded)/100.0))
		for k in report.get("losses",{}):
			history.append(tr2("Overflow: ","Excédent perdu : ")+Simulation.Region.resource_name(str(k),language)+": %.2f" % float(report.losses[k]))
		var loot: Dictionary = report.get("loot",{})
		if loot.is_empty(): history.append(tr2("No loot returned.","Aucun butin rapporté."))
		for k in loot:
			history.append(Simulation.Region.resource_name(str(k),language)+": %.2f" % float(loot[k]))
		history.append("")
	expedition_history_label.text = tr2("No mission reports yet.","Aucun rapport de mission.") if history.is_empty() else "\n".join(history)

func open_storage_policy() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = tr2("Storage management","Gestion du stockage")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(420,420)
	var content := VBoxContainer.new()
	scroll.add_child(content)
	dialog.add_child(scroll)
	var fields: Dictionary = {}
	var status := Label.new()
	for key in sim.ledger.storage_policy():
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = sim.catalog.label("resources",key,language)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var field := SpinBox.new()
		field.min_value = 0
		field.max_value = 100
		field.value = sim.ledger.storage_policy()[key]
		field.suffix = "%"
		row.add_child(field)
		content.add_child(row)
		fields[key] = field
	content.add_child(status)
	var save := Button.new()
	save.text = tr2("Apply allocation","Appliquer la répartition")
	content.add_child(save)
	var update := func():
		var total: int = 0
		for key in fields: total += int(fields[key].value)
		status.text = "%d / 100 %%" % total
		save.disabled = total != 100
	for key in fields: fields[key].value_changed.connect(func(_v): update.call())
	save.pressed.connect(func():
		var policy: Dictionary = {}
		for key in fields: policy[key] = int(fields[key].value)
		if sim.ledger.set_storage_policy(policy):
			dialog.queue_free()
			refresh(false))
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	update.call()
	dialog.popup_centered()
