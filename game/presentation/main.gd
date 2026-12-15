extends Control
const LeaderProfiles = preload("res://simulation/leader_profiles.gd")
const MenuStyle = preload("res://presentation/menu_style.gd")
const FrontStyle = preload("res://presentation/front_menu_style.gd")
const BastionUI = preload("res://presentation/bastion_ui.gd")
const ImpactGauge = preload("res://presentation/impact_gauge.gd")
const AdvisorCounsel = preload("res://presentation/advisor_counsel.gd")
const Locale = preload("res://presentation/localization.gd")
const Management = preload("res://presentation/bastion_management.gd")
const ProfessionalMastery = preload("res://simulation/production.gd")
const FRONT_VERSION: String = "v"+preload("res://version.gd").GAME
const BastionSetup = preload("res://simulation/bastion_setup.gd")
const Encyclopedia = preload("res://presentation/encyclopedia.gd")
const Bestiary = preload("res://simulation/events_bestiary.gd")
const EncyclopediaCatalog = preload("res://encyclopedia/catalog.gd")
const Discoveries = preload("res://presentation/discoveries.gd")
# Creatures revealed in the encyclopedia, across all games.
var known_creatures: Array = Discoveries.load_known()
const Achievements = preload("res://presentation/achievements.gd")
# Achievements earned across all games (decision 2026-12-15).
var achievement_profile: Dictionary = Achievements.load_profile()
var achievement_banner: PanelContainer
var achievement_label: Label
var achievement_queue: Array = []
var achievement_tick: int = -1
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
# The three speed buttons (decision 2026-12-14): normal is twice as slow as the old ×1,
# fast keeps the old ×2, very fast is twice the old ×4. Rates are relative to normal.
const SPEED_RATES: Dictionary = {1:1.0,2:4.0,4:16.0}
const NORMAL_RATE: float = 0.5 # game hours per hour_seconds at normal speed
var accumulator: float = 0.0
var hour_seconds: float = 3.75
var language: String = ""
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
var building_quick_label: Label
var building_detail_pages: VBoxContainer
var expedition_yard_button: Button
var expedition_panel: PanelContainer
var expedition_content: VBoxContainer
var expedition_footer: HFlowContainer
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
var clearing_label: Label
var clearing_button: Button
var clearing_crew: SpinBox
var relay_emigration: CheckBox
var import_toggle: CheckButton
var ration_label: Label
var people_list: Tree
var people_filter: LineEdit
var person_label: Label
var person_aspirations: Label
var person_career: Label
var dismiss_button: Button
var seed_input: LineEdit
var ration_choice: OptionButton
var tax_spin: ImpactGauge
var tax_effect: Label
var burner_label: Label
var event_panel: PanelContainer
var event_title: Label
var event_body: Label
var event_advice: Label
var event_majority: Label
var event_choices: VBoxContainer
var event_deadline: Label
var event_shown: String = ""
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
var fps_elapsed: float = 0.0
var boot_error: String = ""
var view_mode: int = 2
var view_buttons: Dictionary = {}
var mini_label: Label
var time_panel: PanelContainer
var resources_panel: PanelContainer
var utility_panel: PanelContainer
var debug_storm_button: Button
var bottom_panel: PanelContainer
var mini_panel: PanelContainer
var map_navigation: PanelContainer
var alerts_panel: PanelContainer
var supply_alert: Button
var watch_alerts: Array[Button] = [] # early warnings (readability, 2026-12-14)
var watch_actions: Array[Callable] = []
var tribute_alert: Button
var objective_heading: Label
var objective_label: Label
var watch_heading: Label
# The building sheet on the right of the map (2026-12-15): a click on a building shows its
# characteristics there, under the watch list, without opening the Buildings screen.
var building_inspector: PanelContainer
var inspector_title: Label
var inspector_text: Label
var inspected_building: String = ""
# The Buildings screen's detail controls (card, Operations/Report pages, Demolish)
# move into the sheet while it is open, then go back: one set of controls, two hosts.
var building_card: Control
var inspector_host: VBoxContainer
var borrowed_controls: Array = []
var defeat_continue: Button
var parcel_panel: PanelContainer
var parcel_title: Label
var parcel_summary: Label
var overlay_shade: ColorRect
var defeat_panel: PanelContainer
var defeat_report: Label
var defeat_title: Label
var defeat_story: Label
var action_panel: PanelContainer
var action_body: VBoxContainer
var action_title: Label
var action_commit: Button
var action_callback: Callable
var action_is_wide := false
# A dialog that sizes itself on its text (the councillors' views), 0 when unused.
var action_fit_height: float = 0.0
var action_previous_speed := 0
var tax_draft_edited := false
var defeat_dismissed := false
var settings_previous_speed := 0
var management
var resource_grid: GridContainer
var resource_details: Dictionary = {}
var event_actions: HFlowContainer
var event_primary_actions: VBoxContainer
var event_reading: VBoxContainer
var event_letter_scroll: ScrollContainer
var event_options: VBoxContainer
var event_reading_heading: Label
var event_options_heading: Label
var event_advice_table: Tree
var event_impact: Label
var building_art: TextureRect
var locate_building_button: Button
var building_preview_button: Button
var tribute_request: Label
var tribute_gifts: Label
var event_selection := ""
var event_confirm: Button
var event_advice_shown := false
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
var org_none_label: Label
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
var gate_pose_button: Button
var lab_render_key: String = ""


func tr2(en: String,fr: String) -> String:
	return Locale.text(language,en,fr)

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
	if language not in Locale.LANGUAGES:
		language = Locale.saved("en")
	audio = AudioDirector.new()
	audio.name = "Audio"
	add_child(audio)
	# Touch screens: long press for tooltips (2026-12-15).
	var touch_tips = preload("res://presentation/touch_tooltip.gd").new()
	touch_tips.name = "TouchTooltip"
	add_child(touch_tips)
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
			eyebrow = tr2("NEW GAME  /  SCENARIO","NOUVELLE PARTIE  /  SCÉNARIO")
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
		var version_line := FrontStyle.label("BEYOND SURVIVAL   ·   "+FRONT_VERSION,13,FrontStyle.MUTED)
		version_line.name = "FrontVersion"
		menu_footer.add_child(version_line)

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
	menu_action(tr2("ACHIEVEMENTS","SUCCÈS"),show_achievements,false,"high")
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
	menu_back(show_start_menu)

func begin_debug() -> void:
	var candidate = Simulation.new()
	if not candidate.new_game(2026,{"mode":"debug","population":60,"difficulty":"normal","bastion_name":"DEBUG","leader_name":"Debug","age":35,"gender":"male","background":"gatherer"}):
		menu_error.text = Locale.error_message(language,candidate.last_error)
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
	menu_column.add_child(make_label(tr2("Each scenario sets the start, its own rules and an objective. Win, then keep playing freely if you wish.","Chaque scénario fixe le départ, ses propres règles et un objectif. Gagnez, puis continuez librement si vous le souhaitez."),15,MenuStyle.MUTED))
	var made: Array = []
	for spec in Simulation.Scenario.all():
		made.append(str(spec.code))
		menu_action(str(spec.code)+"  /  "+Simulation.Scenario.say(spec.title,language)+"  →",show_scenario_brief.bind(str(spec.id)))
	for row in SCENARIOS:
		if str(row[0]) in made: continue
		menu_action(str(row[0])+"  /  "+tr2(str(row[1]),str(row[2]))+"  —  "+tr2("planned","prévu"),show_scenario_details.bind(row))
	menu_back(show_modes)

func show_scenario_brief(id: String) -> void:
	var spec: Dictionary = Simulation.Scenario.find(id)
	menu_page(str(spec.code)+"  /  "+Simulation.Scenario.say(spec.title,language))
	menu_column.add_child(make_label(Simulation.Scenario.say(spec.pitch,language),18,MenuStyle.IVORY))
	menu_column.add_child(HSeparator.new())
	menu_column.add_child(make_label(tr2("OBJECTIVE","OBJECTIF"),14,MenuStyle.GOLD))
	var main_text: String = Simulation.Scenario.objective_text(spec.main,language)
	if spec.main.has("deadline"): main_text += "  ·  "+tr2("by day %d","avant le jour %d") % (int(spec.main.deadline)+1)
	menu_column.add_child(make_label(main_text,17,MenuStyle.IVORY))
	menu_column.add_child(make_label(tr2("FOR MORE STARS","POUR PLUS D'ÉTOILES"),14,MenuStyle.GOLD))
	for o in spec.get("secondary",[]):
		menu_column.add_child(make_label("☆  "+Simulation.Scenario.say(o.text,language),16,MenuStyle.MUTED))
	var start: Dictionary = spec.get("start",{})
	menu_column.add_child(make_label(tr2("%d residents · difficulty %s","%d habitants · difficulté %s") % [int(start.get("population",50)),difficulty_name(str(start.get("difficulty","normal"))).to_lower()],15,MenuStyle.MUTED))
	var actions := menu_back(show_scenarios)
	menu_control(actions,tr2("BEGIN THIS SCENARIO  ›","COMMENCER CE SCÉNARIO  ›"),begin_scenario.bind(id),true)

func begin_scenario(id: String) -> void:
	var options: Dictionary = Simulation.Scenario.start_options(id)
	setup_draft = {"mode":"scenario","scenario_id":id,"population":int(options.population),"difficulty":str(options.difficulty),"bastion_name":"","seed":str(options.seed),"leader_name":"","age":35,"gender":"male","background":"gatherer"}
	setup_locks = {"seed":str(options.seed),"population":int(options.population),"difficulty":str(options.difficulty)}
	show_setup()

func show_scenario_details(row: Array) -> void:
	menu_page(str(row[0])+"  /  "+tr2(str(row[1]),str(row[2])))
	menu_column.add_child(make_label(tr2("PROPOSED OBJECTIVE","OBJECTIF PROPOSÉ"),14,MenuStyle.GOLD))
	menu_column.add_child(make_label(tr2(str(row[3]),str(row[4])),20,MenuStyle.IVORY))
	menu_column.add_child(HSeparator.new())
	menu_column.add_child(make_label(tr2("Scenario rules and victory conditions are not implemented yet.","Les règles et conditions de victoire de ce scénario ne sont pas encore implémentées."),16,MenuStyle.MUTED))
	var unavailable := menu_action(tr2("Scenario unavailable","Scénario indisponible"),func(): pass)
	unavailable.disabled = true
	menu_back(show_scenarios)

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
		populations.append(tr2("%d residents","%d habitants") % count if int(count) == 50 else tr2("%d residents · harder start","%d habitants · départ plus difficile") % count)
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
	var spec: Dictionary = Simulation.Scenario.find(str(setup_draft.get("scenario_id",""))) if scenario else {}
	var paper := paper_column(menu_body,Simulation.Scenario.say(spec.get("title",""),language).to_upper() if scenario else tr2("SANDBOX","BAC À SABLE"),280)
	var intro := tr2("Take charge of an inhabited bastion. Develop its districts and govern through shortages, faction demands and pressure from outside the walls.","Prenez la tête d’un bastion peuplé. Développez ses quartiers et gouvernez malgré les pénuries, les demandes des factions et les pressions au-delà des murs.")
	if scenario:
		intro = Simulation.Scenario.say(spec.get("pitch",""),language)+"\n"+tr2("The scenario fixes the world seed, the population and the difficulty.","Le scénario fixe la graine du monde, la population et la difficulté.")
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
	summary += "\n"+population_hint(population)
	setup_start_summary.text = summary

# What each starting size means (decision 2026-12-14): bigger bastions start with
# better vital buildings, but not quite enough for everyone.
func population_hint(population: int) -> String:
	match population:
		75: return tr2("Better water and kitchens at the start, but the food will not last without a new insect farm or restaurant within the first two weeks.","Eau et cuisines plus développées au départ, mais les vivres ne tiendront pas sans un nouvel élevage d’insectes ou un restaurant dans les deux premières semaines.")
		100: return tr2("Higher-level vital buildings, but the water slowly runs out: the filtration must grow within about forty days.","Bâtiments vitaux de niveau plus élevé, mais l’eau s’épuise lentement : la filtration devra grandir d’ici une quarantaine de jours.")
	return tr2("The recommended start: modest buildings, time to learn.","Le départ conseillé : des bâtiments modestes, le temps d’apprendre.")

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

# Every front-menu page puts a small "‹ BACK" at the bottom left, as on the
# bastion setup; a page may add its main action on the right of the returned bar.
func menu_back(action: Callable) -> HBoxContainer:
	var actions := setup_action_bar()
	# Sub-menus show no version line: only the home screen carries it.
	var version_line := menu_footer.get_node_or_null("FrontVersion")
	if version_line != null:
		menu_footer.remove_child(version_line)
		version_line.queue_free()
	menu_footer.move_child(menu_error,0)
	menu_footer.move_child(actions,1)
	var back := menu_control(actions,tr2("‹  BACK","‹  RETOUR"),action)
	back.name = "MenuBack"
	menu_spacer(actions)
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
	return Locale.text(language,str(row.get(key+"en","")),str(row.get(key+"fr","")))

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
		menu_error.text = Locale.error_message(language,candidate.last_error)
		return
	enter_game(candidate)

func menu_load() -> void:
	var candidate = saves.load_game()
	if candidate == null:
		menu_error.text = Locale.error_message(language,saves.error)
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
	add_language_picker(menu_column,func(locale: String):
		language = locale
		show_start_settings())
	add_volume_sliders(menu_column)
	menu_action(tr2("Credits","Crédits"),show_credits)
	menu_back(show_start_menu)

func add_language_picker(parent: Control, on_selected: Callable) -> void:
	var line := BastionUI.row(parent)
	line.add_child(make_label(tr2("Language","Langue"),15,TEXT))
	var picker := OptionButton.new()
	picker.name = "LanguagePicker"
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for label in Locale.LABELS:
		picker.add_item(label)
	picker.select(Locale.LANGUAGES.find(language))
	picker.item_selected.connect(func(index: int):
		var locale: String = Locale.LANGUAGES[index]
		Locale.save(locale)
		on_selected.call(locale))
	line.add_child(picker)

# Music, ambiences and effects, saved between sessions.
func add_volume_sliders(parent: Control) -> void:
	for row in [["music",tr2("Music","Musique")],["ambience",tr2("Ambient sounds","Sons d'ambiance")],["effects",tr2("Effects","Effets")]]:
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
	var full := CheckButton.new()
	full.name = "Fullscreen"
	full.text = tr2("Full screen (F11)","Plein écran (F11)")
	full.button_pressed = WindowMode.is_fullscreen()
	full.toggled.connect(func(on: bool): WindowMode.set_fullscreen(on))
	parent.add_child(full)
	var icons := CheckButton.new()
	icons.name = "StatusIcons"
	icons.text = tr2("Residents' status icons (hunger, thirst, illness, no home, anger)","Icônes d’état des habitants (faim, soif, maladie, sans logement, colère)")
	icons.button_pressed = WindowMode.status_icons
	icons.toggled.connect(func(on: bool):
		WindowMode.set_status_icons(on)
		if is_instance_valid(map_view):
			map_view.status_icons_enabled = on
			map_view.queue_redraw())
	parent.add_child(icons)

# Achievements, across all games: earned ones with their date, the others locked; the
# hidden ones show as "???" until earned.
func show_achievements() -> void:
	menu_page(tr2("Achievements","Succès"))
	var earned: Dictionary = achievement_profile.unlocked
	menu_column.add_child(FrontStyle.label(tr2("%d of %d earned, across all your games. DEBUG games earn none.","%d sur %d obtenus, toutes parties confondues. Les parties DEBUG n’en donnent aucun.") % [earned.size(),Achievements.ids().size()],15,FrontStyle.MUTED))
	for id in Achievements.ids():
		var got: bool = earned.has(id)
		var words: Array = Achievements.text(id,language)
		var secret: bool = Achievements.hidden(id) and not got
		var line := FrontStyle.label(("✓  " if got else "·  ")+("???" if secret else str(words[0])),17,FrontStyle.GOLD if got else FrontStyle.MUTED)
		line.name = "Achievement_"+id
		menu_column.add_child(line)
		var detail := FrontStyle.label(tr2("A hidden achievement.","Un succès caché.") if secret else str(words[1])+((" — "+tr2("earned on %s","obtenu le %s") % achievement_date(str(earned[id]))) if got else ""),13,FrontStyle.MUTED)
		menu_column.add_child(detail)
	menu_back(show_start_menu)

func achievement_date(iso: String) -> String:
	var parts: PackedStringArray = iso.split("-")
	if parts.size() != 3: return iso
	return "%s/%s/%s" % ([parts[1],parts[2],parts[0]] if language == "en" else [parts[2],parts[1],parts[0]])

# Unlocks what the current game has earned; a banner tells each new one.
func sync_achievements() -> void:
	if sim == null or sim.state.is_empty() or int(sim.state.get("tick",0)) == achievement_tick: return
	# The automated tests run headless and must never write into the player's achievements.
	if DisplayServer.get_name() == "headless": return
	achievement_tick = int(sim.state.get("tick",0))
	var fresh: Array = Achievements.check(sim,achievement_profile,known_creatures)
	if fresh.is_empty(): return
	Achievements.save_profile(achievement_profile)
	achievement_queue.append_array(fresh)
	if not is_instance_valid(achievement_banner) or not achievement_banner.visible: show_next_achievement()

func show_next_achievement() -> void:
	if achievement_queue.is_empty() or not is_instance_valid(ui_root): return
	if not is_instance_valid(achievement_banner):
		achievement_banner = PanelContainer.new()
		achievement_banner.name = "AchievementBanner"
		achievement_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		achievement_banner.add_theme_stylebox_override("panel",MenuStyle.frame(Color("2a211af2"),MenuStyle.GOLD,8))
		achievement_label = make_label("",16,MenuStyle.GOLD,false)
		achievement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		achievement_banner.add_child(achievement_label)
		ui_root.add_child(achievement_banner)
	var id: String = str(achievement_queue.pop_front())
	var words: Array = Achievements.text(id,language)
	achievement_label.text = tr2("Achievement earned · %s","Succès obtenu · %s") % str(words[0])+"\n"+str(words[1])
	achievement_banner.reset_size()
	var width: float = maxf(360.0,achievement_banner.get_combined_minimum_size().x)
	achievement_banner.size = Vector2(width,achievement_banner.get_combined_minimum_size().y)
	achievement_banner.position = Vector2((size.x-width)/2.0,150)
	achievement_banner.modulate.a = 1.0
	achievement_banner.show()
	var tween := create_tween()
	tween.tween_interval(4.0)
	tween.tween_property(achievement_banner,"modulate:a",0.0,0.8)
	tween.tween_callback(func():
		achievement_banner.hide()
		show_next_achievement())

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
	menu_back(show_start_settings)

func show_encyclopedia() -> void:
	if is_instance_valid(encyclopedia_overlay):
		return
	encyclopedia_overlay = Encyclopedia.new()
	add_child(encyclopedia_overlay)
	encyclopedia_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Creatures met in any game so far are revealed; the others show as "???".
	sync_discoveries()
	encyclopedia_overlay.setup(language, sim.catalog.data, evolution_art, known_creatures.duplicate())
	if is_instance_valid(ui_root) and not is_instance_valid(startup_menu):
		encyclopedia_overlay.theme = theme
		encyclopedia_overlay.add_theme_stylebox_override("panel",MenuStyle.frame(Color("1d1714"),MenuStyle.LINE,17))
	encyclopedia_overlay.closed.connect(func():
		encyclopedia_overlay.queue_free()
		encyclopedia_overlay = null)


func make_theme() -> void:
	theme = BastionUI.theme()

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

func tab_content(title: String) -> VBoxContainer:
	return BastionUI.section(tabs,title)

func hud_panel(node_name: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	var style := MenuStyle.frame(Color("1d1714f7"),MenuStyle.LINE,10)
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel",style)
	# Direct child of plain Control, never of a Container managing its rectangle.
	ui_root.add_child(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.minimum_size_changed.connect(fit_hud_to_layout.bind(panel),CONNECT_DEFERRED)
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

func add_hud_metric(parent: Node,key: String,label_text: String,icon_id: String = "") -> void:
	var cell := PanelContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.add_theme_stylebox_override("panel",MenuStyle.style(MenuStyle.PANEL,MenuStyle.DISABLED_LINE,5))
	parent.add_child(cell)
	var row := BastionUI.row(cell)
	row.add_theme_constant_override("separation",5)
	if icon_id != "":
		var icon := TextureRect.new()
		icon.texture = hud_icon(icon_id)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(18,23)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	var box := BastionUI.column(row)
	box.add_theme_constant_override("separation",0)
	box.tooltip_text = label_text
	box.add_child(make_label(label_text,12,MUTED,false))
	var value := make_label("—",17,TEXT,false)
	box.add_child(value)
	metrics[key] = value
	if key in ["food","water","people","money","support"]:
		var detail := make_label("",11,MUTED,false)
		box.add_child(detail)
		resource_details[key] = detail

func build_ui() -> void:
	metrics.clear()
	resource_details.clear()
	tax_draft_edited = false
	management = Management.new(self)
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
	map_view.status_icons_enabled = WindowMode.status_icons
	map_view.resident_selected.connect(select_resident)
	map_view.building_selected.connect(inspect_building)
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
	strategic_view.building_selected.connect(inspect_building)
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
	var clock := HBoxContainer.new()
	clock.add_theme_constant_override("separation",5)
	time_panel.add_child(clock)
	city_label = BastionUI.heading(clock,"",22)
	city_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	city_label.custom_minimum_size.x = 130
	city_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	city_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	date_label = make_label("",14,TEXT,false)
	date_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	date_label.custom_minimum_size.x = 130
	clock.add_child(date_label)
	for value in [0,1,2,4]:
		var button: Button = hud_button(clock,"" if value == 0 else speed_label(value),"pause" if value == 0 else ("play" if value == 1 else "fast"),set_speed.bind(value),true)
		button.custom_minimum_size.x = 32
		button.tooltip_text = tr2("Pause","Pause") if value == 0 else [tr2("Normal","Normale"),tr2("Fast","Rapide"),"",tr2("Very fast","Très rapide")][value-1]
		time_buttons[value] = button

	resources_panel = hud_panel("ResourcesHUD")
	resource_grid = GridContainer.new()
	resource_grid.columns = 10
	resource_grid.add_theme_constant_override("h_separation",4)
	resource_grid.add_theme_constant_override("v_separation",3)
	resources_panel.add_child(resource_grid)
	add_hud_metric(resource_grid,"food",tr2("Food","Vivres"),"food")
	add_hud_metric(resource_grid,"water",tr2("Potable water","Eau potable"),"water")
	add_hud_metric(resource_grid,"money",tr2("Treasury","Trésor"),"money")
	add_hud_metric(resource_grid,"people",tr2("Residents","Habitants"),"people")
	add_hud_metric(resource_grid,"support",tr2("Support","Soutien"),"support")
	add_hud_metric(resource_grid,"R01",tr2("Wood","Bois"))
	add_hud_metric(resource_grid,"R02",tr2("Metal","Métal"))
	add_hud_metric(resource_grid,"R03",tr2("Stone","Pierre"))
	add_hud_metric(resource_grid,"R04",tr2("Fuel","Combustible"))
	add_hud_metric(resource_grid,"R15",tr2("Mech. parts","Pièces méca."))

	utility_panel = hud_panel("UtilityHUD")
	var utility := BastionUI.row(utility_panel)
	debug_storm_button = hud_button(utility,tr2("Ash storm","Tempête de cendre"),"high",toggle_debug_storm)
	debug_storm_button.hide()
	hud_button(utility,tr2("Encyclopedia","Encyclopédie"),"journal",show_encyclopedia).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_button(utility,tr2("Options","Options"),"settings",toggle_settings)

	# All detailed content is on demand, not a permanent opaque sidebar.
	side_panel = hud_panel("DetailWindow")
	side_panel.add_theme_stylebox_override("panel",MenuStyle.frame(Color("1e1814fb"),MenuStyle.LINE,15))
	var detail := VBoxContainer.new()
	side_panel.add_child(detail)
	var detail_header := HBoxContainer.new()
	detail.add_child(detail_header)
	detail_title = BastionUI.heading(detail_header,"",33)
	compact_button = make_button(detail_header,"×",close_details)
	compact_button.custom_minimum_size = Vector2(30,30)
	compact_button.tooltip_text = tr2("Close details","Fermer la fiche")
	tabs = TabContainer.new()
	tabs.tabs_visible = false
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(tabs)
	management.build_overview(tab_content(tr2("Overview","Gestion")))
	management.build_people(tab_content(tr2("Population","Population")))
	management.build_journal(tab_content(tr2("Journal","Journal")))
	management.build_diagnostics(tab_content(tr2("Diagnostics","Diagnostics")))
	var building_sections: Array = management.build_buildings(tab_content(tr2("Buildings","Bâtiments")))
	var buildings: VBoxContainer = building_sections[1]
	var clearing: VBoxContainer = building_sections[2]
	construction_controls = BastionUI.column(building_sections[0])
	clearing_label = make_label("",13,TEXT)
	clearing.add_child(clearing_label)
	clearing_button = Button.new()
	clearing_button.text = tr2("Clear the next waste zone","Défricher la prochaine friche")
	clearing.add_child(clearing_button)
	clearing_button.pressed.connect(start_clearing)
	clearing.add_child(make_label(tr2("Workers lent to the clearing","Ouvriers prêtés au défrichage"),13,MUTED))
	clearing_crew = SpinBox.new()
	clearing_crew.max_value = Simulation.Construction.MAX_BUILDERS
	clearing.add_child(clearing_crew)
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
	lab_catalog.hide() # The illustrated catalogue drives this existing selector.
	lab_title = BastionUI.heading(construction_controls,"",24)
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
	place_preview_button = BastionUI.button(construction_controls,tr2("Build on free plot","Construire sur parcelle libre"),place_lab_preview,true)
	BastionUI.button(construction_controls,tr2("Choose a parcel on the plan","Choisir une parcelle sur le plan"),func():
		close_details()
		set_view_mode(1))
	remove_preview_button = make_button(buildings,tr2("Remove test building","Retirer le bâtiment test"),remove_lab_preview)
	demolish_button = make_button(buildings,tr2("Demolish","Démolir"),ask_demolish)
	demolish_button.add_theme_color_override("font_color",Color("e5a69a"))
	gate_pose_button = make_button(buildings,tr2("Open gate (visual)","Ouvrir la porte (visuel)"),toggle_gate_pose)
	building_card = BastionUI.card(buildings,tr2("Building details","Fiche du bâtiment"))
	var building_top := BastionUI.row(building_card)
	building_art = TextureRect.new()
	building_art.custom_minimum_size = Vector2(150,108)
	building_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	building_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	building_top.add_child(building_art)
	building_quick_label = BastionUI.label(BastionUI.column(building_top),"")
	var building_links := BastionUI.flow(building_card)
	locate_building_button = BastionUI.button(building_links,tr2("Locate building","Localiser le bâtiment"),locate_building)
	building_preview_button = BastionUI.button(building_links,tr2("Graphic Lab controls","Réglages du labo graphique"),func(): BastionUI.activate(management.building_pages,0))
	building_detail_pages = BastionUI.pages(buildings,[tr2("Operations","Fonctionnement"),tr2("Report","Rapport")])
	var building_operations := BastionUI.view(building_detail_pages,0)
	var building_report := BastionUI.card(BastionUI.view(building_detail_pages,1),tr2("Activity, production and accounts","Activité, production et comptes"))
	building_label = BastionUI.label(building_report,"")
	expedition_yard_button = make_button(building_operations,tr2("Create a new expedition","Créer une nouvelle expédition"),begin_world_contract)
	expedition_yard_button.hide()
	forge_controls = BastionUI.card(building_operations,tr2("Forge allocation","Répartition du temps de forge"))
	var forge_inputs := BastionUI.row(forge_controls)
	var tool_input := BastionUI.column(forge_inputs)
	tool_input.add_child(make_label(tr2("Tools %","Outils %"),14,TEXT))
	forge_tools = SpinBox.new()
	forge_tools.max_value = 100
	tool_input.add_child(forge_tools)
	var weapon_input := BastionUI.column(forge_inputs)
	weapon_input.add_child(make_label(tr2("Weapons %","Armes %"),14,TEXT))
	forge_weapons = SpinBox.new()
	forge_weapons.max_value = 100
	weapon_input.add_child(forge_weapons)
	forge_armor = make_label("",14,TEXT)
	forge_controls.add_child(forge_armor)
	forge_tools.value_changed.connect(change_forge.bind(true))
	site_controls = BastionUI.card(building_operations,tr2("Lend workers to the site","Prêter des ouvriers au chantier"))
	site_controls.add_child(make_label(tr2("Workers taken from their workplace (non-vital first). They keep their wage and go back when the site is finished.","Ouvriers retirés de leur poste (non vitaux d'abord). Ils gardent leur salaire et y retournent à la fin du chantier."),13,TEXT))
	site_crew = SpinBox.new()
	site_crew.max_value = Simulation.Construction.MAX_BUILDERS
	site_controls.add_child(site_crew)
	site_crew.value_changed.connect(change_site_crew)
	BastionUI.show_card(site_controls,false)
	transfer_controls = BastionUI.card(building_operations,tr2("Transfer workers here","Muter des employés ici"))
	transfer_source = OptionButton.new()
	transfer_source.fit_to_longest_item = false
	transfer_source.clip_text = true
	transfer_controls.add_child(transfer_source)
	transfer_count = SpinBox.new()
	transfer_count.min_value = 1
	transfer_count.max_value = 20
	transfer_controls.add_child(transfer_count)
	transfer_button = Button.new()
	transfer_button.text = tr2("Transfer","Muter")
	transfer_controls.add_child(transfer_button)
	transfer_button.pressed.connect(do_transfer)
	BastionUI.show_card(transfer_controls,false)
	upgrade_controls = BastionUI.card(building_operations,tr2("Upgrade","Amélioration"))
	upgrade_label = make_label("",13,TEXT)
	upgrade_controls.add_child(upgrade_label)
	upgrade_button = Button.new()
	upgrade_controls.add_child(upgrade_button)
	upgrade_button.pressed.connect(start_upgrade)
	BastionUI.show_card(upgrade_controls,false)
	relay_controls = BastionUI.card(building_operations,tr2("Maximum arrivals per day","Arrivées par jour au plus"))
	relay_controls.add_child(make_label(tr2("0 closes immigration. Without the relay, 0 to 3 adults arrive each day.","0 ferme l'immigration. Sans le relais, 0 à 3 adultes arrivent chaque jour."),13,TEXT))
	relay_quota = SpinBox.new()
	relay_quota.max_value = 3
	relay_controls.add_child(relay_quota)
	relay_quota.value_changed.connect(change_immigration_quota)
	relay_emigration = CheckBox.new()
	relay_emigration.text = tr2("Organised emigration: 0 to 2 discontented adults (satisfaction under 50) leave each day","Émigration organisée : 0 à 2 adultes mécontents (satisfaction sous 50) partent chaque jour")
	relay_controls.add_child(relay_emigration)
	relay_emigration.toggled.connect(change_emigration)
	BastionUI.show_card(relay_controls,false)
	forge_weapons.value_changed.connect(change_forge.bind(false))
	BastionUI.show_card(forge_controls,false)
	buildings.move_child(demolish_button, -1)
	var economy_sections: Array = management.build_economy(tab_content(tr2("Economy","Économie")))
	economy_label = BastionUI.label(economy_sections[0],"",13,MUTED)
	import_toggle = CheckButton.new()
	import_toggle.text = tr2("Automatic industrial imports","Importations industrielles automatiques")
	import_toggle.toggled.connect(change_industrial_import)
	economy_sections[2].add_child(import_toggle)
	loan_label = BastionUI.label(economy_sections[1],"")
	loan_button = BastionUI.button(economy_sections[1],tr2("Accept mafia loan","Accepter le prêt de la pègre"),accept_mafia_loan)
	var politics: Array = management.build_politics(tab_content(tr2("Policies","Politiques")))
	BastionUI.label(politics[0],tr2("Two meals per day. 100% provides one portion per meal.","Deux repas par jour. À 100 %, chaque repas correspond à une portion."))
	ration_choice = OptionButton.new()
	ration_choice.custom_minimum_size.y = 40
	for q in range(6):
		ration_choice.add_item("%d %%" % (q*25),q)
		ration_choice.set_item_tooltip(q,ration_effect(q))
	ration_choice.item_selected.connect(change_ration)
	politics[0].add_child(ration_choice)
	ration_label = BastionUI.label(politics[0],"",14,MUTED)
	var note1 := BastionUI.label(politics[1],tr2("Share of each wage paid to the Council, from 0 to 50 %. Move the marker, read the expected effect, then apply. The white notch is the rate in force.","Part de chaque salaire versée au Conseil, de 0 à 50 %. Déplace le curseur, lis l’effet attendu, puis applique. Le trait blanc est le taux en vigueur."),14,MUTED)
	note1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tax_spin = ImpactGauge.new()
	tax_spin.max_value = Simulation.Economy.TAX_MAX
	tax_spin.value_changed.connect(func(_value):
		tax_draft_edited = true
		update_tax_effect())
	politics[1].add_child(tax_spin)
	tax_effect = BastionUI.label(politics[1],"",14)
	tax_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	BastionUI.button(politics[1],tr2("Apply tax rate","Appliquer le taux"),func(): change_tax(tax_spin.value),true)
	org_policy_controls.clear()
	var note2 := BastionUI.label(politics[2],tr2("The Council’s stance and the share of their weekly profit it takes. Each choice moves how the organization regards the Council.","L’attitude du Conseil et la part de leur bénéfice hebdomadaire qu’il prélève. Chaque choix change le regard que l’organisation porte sur le Conseil."),14,MUTED)
	note2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	org_none_label = BastionUI.label(politics[2],tr2("No organization has settled in the bastion yet: there is no one to tax.","Aucune organisation ne s’est encore implantée dans le bastion : il n’y a personne à taxer."),14)
	org_none_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for org in Management.ORGS:
		var box := BastionUI.card(politics[2])
		var organization := BastionUI.heading(box,management.org_name(org),19)
		var line := BastionUI.row(box)
		BastionUI.label(line,tr2("Stance","Attitude"),14,MUTED)
		var control := OptionButton.new()
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for title in [tr2("Unyielding","Intraitable"),tr2("Strict","Stricte"),tr2("Neutral","Neutre"),tr2("Tolerant","Tolérante"),tr2("Cooperative","Coopérative")]:
			control.add_item(title)
		line.add_child(control)
		BastionUI.label(box,tr2("Levy on their profit","Prélèvement sur leur bénéfice"),14,MUTED)
		var levy := ImpactGauge.new()
		levy.max_value = 50
		box.add_child(levy)
		var effect := BastionUI.label(box,"",14)
		effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		org_policy_controls[org] = [control,levy,organization,effect,box.get_parent()]
		control.item_selected.connect(set_org_control.bind(org))
		levy.value_changed.connect(func(v: int): set_org_levy(float(v),org))
	project_label = BastionUI.label(politics[3],"")
	var decisions := BastionUI.flow(politics[3])
	project_accept = BastionUI.button(decisions,tr2("Approve project","Autoriser le projet"),resolve_org_project.bind(true),true)
	project_refuse = BastionUI.button(decisions,tr2("Refuse project","Refuser le projet"),resolve_org_project.bind(false))
	burner_label = BastionUI.label(politics[4],"")
	tribute_request = BastionUI.label(BastionUI.card(politics[4],tr2("What they demand","Ce qu’ils exigent")),"")
	tribute_gifts = BastionUI.label(BastionUI.card(politics[4],tr2("Gifts already received","Dons déjà reçus")),"")
	var tribute_buttons := BastionUI.flow(politics[5])
	burner_accept = BastionUI.button(tribute_buttons,tr2("Review delivery","Examiner la livraison"),ask_tribute.bind(true))
	burner_refuse = BastionUI.button(tribute_buttons,tr2("Review refusal","Examiner le refus"),ask_tribute.bind(false))
	burner_refuse.modulate = BastionUI.DANGER
	management.build_expeditions(tab_content(tr2("Expeditions","Expéditions")))
	side_panel.hide()
	expedition_refresh = Callable()
	expedition_panel = hud_panel("ExpeditionPanel")
	var expedition_column := VBoxContainer.new()
	expedition_panel.add_child(expedition_column)
	var expedition_header := BastionUI.row(expedition_column)
	BastionUI.heading(expedition_header,tr2("Regional map","Région"),23)
	BastionUI.button(expedition_header,"×",func(): expedition_panel.hide())
	var expedition_scroll := ScrollContainer.new()
	expedition_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	expedition_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	expedition_column.add_child(expedition_scroll)
	expedition_content = VBoxContainer.new()
	expedition_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	expedition_scroll.add_child(expedition_content)
	FrontStyle.rule(expedition_column)
	expedition_footer = BastionUI.flow(expedition_column)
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
	map_navigation = hud_panel("MapViews")
	var views := BastionUI.row(map_navigation)
	views.add_theme_constant_override("separation",4)
	var mode_names: Array = [tr2("Region","Région"),tr2("Plan","Plan"),tr2("Bastion","Bastion")]
	var mode_icons: Array = ["world","high","inner"]
	for i in [2,1,0]:
		var button: Button = hud_button(views,str(mode_names[i]),str(mode_icons[i]),set_view_mode.bind(i),true)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		view_buttons[i] = button
	for entry in [["−",map_zoom.bind(1.0/1.3)],["+",map_zoom.bind(1.3)],[tr2("Fit","Centrer"),map_fit]]:
		make_button(views,str(entry[0]),entry[1])
	build_map_cards()
	overlay_shade = ColorRect.new()
	overlay_shade.color = Color("100c09c7")
	overlay_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_root.add_child(overlay_shade)
	overlay_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_shade.hide()

	settings_panel = hud_panel("SettingsWindow")
	var sc := BastionUI.column(BastionUI.scroll(settings_panel))
	var sh := BastionUI.row(sc)
	BastionUI.heading(sh,tr2("Game paused","Partie en pause"),34)
	make_button(sh,"×",toggle_settings)
	var controls := BastionUI.row(sc)
	var session := BastionUI.card(BastionUI.column(controls),tr2("Session","Partie"))
	BastionUI.button(session,tr2("Resume the game","Reprendre la partie"),resume_from_settings,true)
	BastionUI.button(session,tr2("Save","Sauvegarder"),save_current)
	BastionUI.button(session,tr2("Load saved game","Charger la sauvegarde"),ask_load)
	seed_input = LineEdit.new()
	seed_input.max_length = 10
	seed_input.text = str(sim.state.seed)
	seed_input.placeholder_text = tr2("Seed (blank = random)","Graine (vide = aléatoire)")
	seed_input.hide()
	session.add_child(seed_input)
	BastionUI.button(session,tr2("New bastion","Nouveau bastion"),ask_new)
	var display := BastionUI.card(BastionUI.column(controls),tr2("Display and sound","Affichage et son"))
	add_language_picker(display,set_game_language)
	var display_row := BastionUI.flow(display)
	ash_button = make_button(display_row,tr2("Ash","Cendre"),toggle_ash,true)
	ash_button.set_pressed_no_signal(lab_ash)
	labels_button = make_button(display_row,tr2("Names","Noms"),toggle_labels,true)
	labels_button.set_pressed_no_signal(lab_labels)
	var fog_button := make_button(display_row,tr2("Perimeter fog","Brume périphérique"),toggle_fog,true)
	fog_button.set_pressed_no_signal(fog_enabled)
	add_volume_sliders(display)
	var utilities := BastionUI.card(sc,tr2("Development tools","Outils de développement"))
	var tool_row := BastionUI.flow(utilities)
	lab_button = make_button(tool_row,tr2("Graphic Lab","Labo graphique"),toggle_lab,true)
	lab_button.set_pressed_no_signal(lab_mode)
	make_button(tool_row,"+1 h",manual_step.bind(1))
	make_button(tool_row,tr2("+1 day","+1 jour"),manual_step.bind(24))
	make_button(tool_row,tr2("Diagnostics","Diagnostics"),show_tab.bind(3))
	var footer := BastionUI.row(sc)
	focus_button = make_button(footer,tr2("Back to the map","Revenir à la carte"),toggle_city_focus)
	make_button(footer,tr2("Encyclopedia","Encyclopédie"),show_encyclopedia)
	status_label = BastionUI.label(footer,"",13,MUTED)
	settings_panel.hide()
	build_event_panel()
	build_defeat_panel()
	build_action_panel()
	management.refresh_catalogue()
	set_speed(speed)
	set_view_mode(view_mode)
	adapt_layout()

func place_hud(panel: Control, rect: Rect2) -> void:
	panel.position = rect.position
	panel.set_meta("layout_size",rect.size)
	fit_hud_to_layout(panel)

func fit_hud_to_layout(panel: Control) -> void:
	# A wrapping label can temporarily need extra height before its column is laid out.
	# Reapply the wanted size once the minimum has been calculated at the real width.
	if not is_instance_valid(panel) or not panel.has_meta("layout_size"):
		return
	var wanted: Vector2 = panel.get_meta("layout_size")
	var fitted: Vector2 = wanted.max(panel.get_combined_minimum_size())
	if not panel.size.is_equal_approx(fitted):
		panel.size = fitted

func adapt_layout() -> void:
	if not is_instance_valid(action_panel) or not is_instance_valid(defeat_panel):
		return
	var w: float = size.x
	var h: float = size.y
	var wide := w >= 1040.0
	resource_grid.columns = 10 if wide else 5
	var stocks_height := 76.0 if wide else 127.0
	var detail_top := 73.0+stocks_height
	var utility_width: float = maxf(260.0,utility_panel.get_combined_minimum_size().x)
	place_hud(time_panel,Rect2(16,10,w-utility_width-48,48))
	place_hud(utility_panel,Rect2(w-utility_width-16,10,utility_width,48))
	place_hud(resources_panel,Rect2(16,63,w-32,stocks_height))
	place_hud(bottom_panel,Rect2(16,h-62,w-32,52))
	place_hud(mini_panel,Rect2(16,h-223,230,151))
	var contextual_w := minf(455.0,w*0.49)
	var nav_w: float = minf(408.0,w-32.0)
	var nav_x: float = (w-nav_w)*0.5
	if view_mode == 0:
		nav_x = maxf(16.0,minf(nav_x,w-contextual_w-nav_w-30.0))
	elif view_mode == 1 and w >= 690.0:
		nav_x = maxf(258.0,nav_x)
	place_hud(map_navigation,Rect2(nav_x,h-122,nav_w,45))
	place_hud(side_panel,Rect2(16,detail_top,w-32,maxf(180.0,h-detail_top-73.0)))
	place_hud(expedition_panel,Rect2(w-contextual_w-16,detail_top,contextual_w,maxf(160.0,h-detail_top-75.0)))
	var alert_w: float = minf(310.0,w*0.45)
	var alert_height := (59.0 if watch_heading.visible else 0.0)+(53.0 if supply_alert.visible else 0.0)+(40.0 if tribute_alert.visible else 0.0)
	for b in watch_alerts:
		if b.visible: alert_height += 40.0
	if objective_label.visible: alert_height += 40.0+18.0*float(objective_label.text.count("\n")+1)
	place_hud(alerts_panel,Rect2(w-alert_w-16,detail_top,alert_w,alert_height))
	var alerts_shown: bool = view_mode != 0 and not parcel_panel.visible and alert_height > 0.0
	var sheet_w: float = minf(420.0,w*0.48)
	var sheet_top: float = detail_top+(alert_height+10.0 if alerts_shown else 0.0)
	place_hud(building_inspector,Rect2(w-sheet_w-16,sheet_top,sheet_w,maxf(200.0,h-sheet_top-75.0)))
	place_hud(parcel_panel,Rect2(w-contextual_w-16,detail_top,contextual_w,0))
	var settings_w: float = minf(790.0,w-32.0)
	var settings_h := minf(520.0,h-40.0)
	place_hud(settings_panel,Rect2((w-settings_w)*0.5,(h-settings_h)*0.5,settings_w,settings_h))
	var decision_w: float = minf(900.0,w-32.0)
	var decision_h: float = minf(h*0.82,760.0)
	if event_shown.begins_with("outcome:"):
		decision_h = minf(decision_h,maxf(260.0,event_body.get_combined_minimum_size().y+180.0))
	place_hud(event_panel,Rect2((w-decision_w)*0.5,(h-decision_h)*0.5,decision_w,decision_h))
	var defeat_w: float = minf(700.0,w-32.0)
	var defeat_h: float = minf(h*0.86,700.0)
	place_hud(defeat_panel,Rect2((w-defeat_w)*0.5,(h-defeat_h)*0.5,defeat_w,defeat_h))
	var action_w := minf(850.0 if action_is_wide else 670.0,w-32.0)
	var action_h := minf(630.0 if action_is_wide else 265.0,h-40.0)
	if action_fit_height > 0.0:
		action_w = minf(640.0,w-32.0)
		action_h = minf(action_fit_height,h-40.0)
	place_hud(action_panel,Rect2((w-action_w)*0.5,(h-action_h)*0.5,action_w,action_h))
	update_overlay_visibility()

func build_map_cards() -> void:
	alerts_panel = hud_panel("Alerts")
	var alerts := BastionUI.column(alerts_panel)
	objective_heading = BastionUI.heading(alerts,tr2("Scenario objectives","Objectifs du scénario"),22)
	objective_label = BastionUI.label(alerts,"",13,MUTED)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	watch_heading = BastionUI.heading(alerts,tr2("Watch list","À surveiller"),22)
	supply_alert = alert_button(alerts,management.open_economy.bind(0))
	tribute_alert = alert_button(alerts,management.open_politics.bind(4))
	watch_alerts.clear()
	watch_actions.clear()
	for i in range(4):
		watch_actions.append(Callable())
		watch_alerts.append(alert_button(alerts,func():
			if watch_actions[i].is_valid(): watch_actions[i].call()))
		watch_alerts[i].hide()
	alerts_panel.hide()
	building_inspector = hud_panel("BuildingInspector")
	var sheet := BastionUI.column(building_inspector)
	var sheet_head := BastionUI.row(sheet)
	inspector_title = BastionUI.heading(sheet_head,"",21)
	inspector_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspector_title.clip_text = true
	inspector_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	BastionUI.button(sheet_head,"×",close_inspector)
	inspector_host = BastionUI.column(BastionUI.scroll(sheet))
	inspector_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspector_text = BastionUI.label(inspector_host,"",14)
	inspector_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	building_inspector.hide()
	parcel_panel = hud_panel("ParcelInspector")
	var box := BastionUI.column(parcel_panel)
	var heading := BastionUI.row(box)
	parcel_title = BastionUI.heading(heading,"",25)
	BastionUI.button(heading,"×",func():
		parcel_panel.hide()
		strategic_view.selected_parcel = ""
		strategic_view.queue_redraw()
		update_overlay_visibility())
	parcel_summary = BastionUI.label(box,"")
	BastionUI.button(box,tr2("Choose a building","Choisir un bâtiment"),func():
		parcel_panel.hide()
		BastionUI.activate(management.building_pages,0)
		open_tab(4)
		update_building(),true)
	BastionUI.button(box,tr2("Open construction sites","Voir les chantiers"),func():
		open_tab(4)
		BastionUI.activate(management.building_pages,2))
	parcel_panel.hide()

func alert_button(parent: Node, action: Callable) -> Button:
	var button := BastionUI.button(parent,"",action)
	button.clip_text = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.modulate = BastionUI.WARN
	return button

func update_map_alerts(report: Dictionary) -> void:
	var supply: Array[String] = []
	if float(report.water_days) < 5.0:
		supply.append(tr2("Potable water: %s days","Eau potable : %s jours") % management.number(report.water_days))
	if float(report.food_days) < 5.0:
		supply.append(tr2("Food: %s days","Vivres : %s jours") % management.number(report.food_days))
	supply_alert.text = "\n".join(supply)
	supply_alert.visible = not supply.is_empty()
	var demand: Dictionary = Simulation.Burners.ensure(sim.state).demand
	tribute_alert.visible = not demand.is_empty()
	if tribute_alert.visible:
		tribute_alert.text = tr2("Burner tribute · respond by day %d","Tribut des Brûleurs · réponse avant le jour %d") % (int(demand.deadline)+1)
	# A scenario's objectives stay in sight, with the progress of the main one.
	var objectives: Array = Simulation.Scenario.objective_lines(sim,language)
	objective_label.text = "\n".join(objectives)
	objective_label.visible = not objectives.is_empty()
	objective_heading.visible = objective_label.visible
	var early: Array = early_warnings()
	for i in watch_alerts.size():
		watch_alerts[i].visible = i < early.size()
		if i < early.size():
			watch_alerts[i].text = str(early[i][0])
			watch_alerts[i].tooltip_text = str(early[i][0])
			watch_actions[i] = early[i][1]
	watch_heading.visible = supply_alert.visible or tribute_alert.visible or not early.is_empty()
	adapt_layout()

# Warnings before a crisis (readability, 2026-12-14): each line opens the screen where
# the player can act. At most four, the most urgent first.
func early_warnings() -> Array:
	var out: Array = []
	var r: Dictionary = sim.state.get("revolution",{})
	if int(r.get("anger",0)) >= 25:
		out.append([tr2("Anger is rising: %d / 100","La colère monte : %d / 100") % int(r.anger),management.open_politics.bind(2)])
	var trend: Array = Simulation.Support.trend(sim.state)
	if not trend.is_empty() and float(trend[1])-float(trend[0]) <= -3.0:
		var causes: Array = Simulation.Support.bastion_causes(sim.state,7).filter(func(c): return float(c[1]) < 0.0)
		var why: String = "" if causes.is_empty() else " · "+support_cause_label(str(causes[0][0]))
		out.append([tr2("Support falling: %s this week","Soutien en baisse : %s cette semaine") % signed(float(trend[1])-float(trend[0]))+why,open_tab.bind(0)])
	var worn: Array = []
	for b in sim.state.map.buildings:
		if not b.has("site") and float(b.get("condition",100.0)) < 40.0: worn.append(b)
	if not worn.is_empty():
		worn.sort_custom(func(a,b): return float(a.condition) < float(b.condition))
		out.append([tr2("%d building(s) falling apart · %s %d %%","%d bâtiment(s) en ruine · %s %d %%") % [worn.size(),building_name(str(worn[0].id)),int(float(worn[0].condition))],select_building.bind(str(worn[0].id))])
	var homeless: int = int(sim.overview().homeless)
	if homeless >= 5:
		out.append([tr2("%d residents without a home","%d habitants sans logement") % homeless,func():
			open_tab(1)
			BastionUI.activate(management.people_pages,1)])
	return out.slice(0,4)

func update_overlay_visibility() -> void:
	if not is_instance_valid(overlay_shade) or not is_instance_valid(defeat_panel) or not is_instance_valid(action_panel):
		return
	var modal: bool = settings_panel.visible or event_panel.visible or defeat_panel.visible or action_panel.visible
	overlay_shade.visible = modal
	var canvas_visible: bool = not side_panel.visible and not modal
	mini_panel.visible = canvas_visible and view_mode != 2 and size.x >= (960.0 if view_mode == 0 else 690.0)
	map_navigation.visible = canvas_visible
	alerts_panel.visible = canvas_visible and view_mode != 0 and not parcel_panel.visible and (supply_alert.visible or tribute_alert.visible or objective_label.visible or watch_heading.visible)
	if is_instance_valid(building_inspector):
		building_inspector.visible = canvas_visible and view_mode != 0 and inspected_building != ""
	if not canvas_visible:
		parcel_panel.hide()

func update_menu_buttons() -> void:
	for key in menu_buttons:
		menu_buttons[key].set_pressed_no_signal(side_panel.visible and tabs.current_tab == int(key))

func open_tab(index: int) -> void:
	inspected_building = ""
	return_building_controls()
	settings_panel.hide()
	parcel_panel.hide()
	expedition_panel.hide()
	side_panel.show()
	tabs.current_tab = index
	detail_title.text = tabs.get_tab_title(index)
	update_menu_buttons()
	update_overlay_visibility()
	if index == 3:
		update_debug()
	if index == 7:
		update_expedition_log()

func show_tab(index: int) -> void:
	if index == 4 and side_panel.visible and tabs.current_tab == 4:
		close_details()
		return
	if index == 4:
		if view_mode == 0: set_view_mode(1)
		selected_building = ""
		lab_parcel = ""
		map_view.selected_building = ""
		strategic_view.set_selection("")
		map_view.queue_redraw()
		open_tab(4)
		BastionUI.activate(management.building_pages,0)
		update_building()
		tabs.get_child(4).set_deferred("scroll_vertical",0)
		return
	if side_panel.visible and tabs.current_tab == index:
		close_details()
	else:
		open_tab(index)

func close_details() -> void:
	inspected_building = ""
	return_building_controls()
	side_panel.hide()
	parcel_panel.hide()
	if is_instance_valid(expedition_panel):
		expedition_panel.visible = view_mode == 0
	selected_building = ""
	lab_parcel = ""
	map_view.selected_building = ""
	strategic_view.set_selection("")
	map_view.queue_redraw()
	update_building()
	update_menu_buttons()
	update_overlay_visibility()

func toggle_settings() -> void:
	if settings_panel.visible:
		resume_from_settings()
	elif not event_panel.visible and not defeat_panel.visible:
		settings_previous_speed = speed
		set_speed(0)
		close_details()
		settings_panel.show()
		update_overlay_visibility()

func resume_from_settings() -> void:
	settings_panel.hide()
	set_speed(settings_previous_speed)
	update_overlay_visibility()

func update_minimap_label() -> void:
	if not is_instance_valid(mini_label):
		return
	var title: String = tr2("KNOWN WORLD","MONDE CONNU") if view_mode == 0 else tr2("BASTION · OVERVIEW","BASTION · VUE HAUTE")
	mini_label.text = title

func set_view_mode(mode: int) -> void:
	view_mode = clampi(mode,0,2)
	map_view.visible = view_mode == 2
	strategic_view.visible = view_mode == 1
	region_view.visible = view_mode == 0
	parcel_panel.hide()
	expedition_panel.visible = view_mode == 0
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
	settings_panel.hide()
	close_details()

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

func set_game_language(locale: String) -> void:
	if locale == language or locale not in Locale.LANGUAGES:
		return
	var old_pan: Vector2 = map_view.pan
	var old_zoom: float = map_view.zoom_factor
	var old_plan_pan: Vector2 = strategic_view.pan
	var old_plan_zoom: float = strategic_view.zoom_factor
	var old_region_pan: Vector2 = region_view.pan
	var old_region_zoom: float = region_view.zoom_factor
	var old_region_selection: Vector2i = region_view.selected
	var old_tab: int = tabs.current_tab
	var old_details: bool = side_panel.visible
	var old_settings: bool = settings_panel.visible
	var pages := [management.overview_pages,management.people_pages,management.building_pages,management.economy_pages,management.politics_pages,management.expedition_pages]
	var old_pages: Array = pages.map(func(page): return int(page.get_meta("page",0)))
	language = locale
	remove_child(ui_root)
	ui_root.queue_free()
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
	pages = [management.overview_pages,management.people_pages,management.building_pages,management.economy_pages,management.politics_pages,management.expedition_pages]
	for i in pages.size(): BastionUI.activate(pages[i],int(old_pages[i]))
	settings_panel.visible = old_settings and not event_panel.visible
	update_overlay_visibility()

func set_speed(value: int) -> void:
	if sim.state.get("status","") != "active":
		value = 0
	# A political event must be answered before time moves again.
	if sim.state.has("events") and (not Simulation.Events.pending(sim).is_empty() or Simulation.Events.outcome_text(sim,language) != ""):
		value = 0
	speed = value
	if is_instance_valid(map_view) and "time_scale" in map_view:
		map_view.time_scale = float(SPEED_RATES.get(speed,0.0))
	for key in time_buttons:
		time_buttons[key].set_pressed_no_signal(int(key) == speed)
	if is_instance_valid(status_label):
		status_label.text = tr2("Paused · ","Pause · ")+FRONT_VERSION if speed == 0 else tr2("Simulation running","Simulation en cours")+" "+speed_label(speed)

func speed_label(value: int) -> String:
	return "×%d" % int(SPEED_RATES.get(value,1.0))

# Game time that passes for these real seconds at the current speed.
func speed_rate() -> float:
	return NORMAL_RATE*float(SPEED_RATES.get(speed,0.0))

# Shares discoveries between this game and the encyclopedia kept across games.
func sync_discoveries() -> void:
	if sim == null or sim.state.is_empty() or is_instance_valid(startup_menu): return
	if Discoveries.merge(sim.state,known_creatures): Discoveries.save_known(known_creatures)

func _process(delta: float) -> void:
	sync_discoveries()
	if is_instance_valid(encyclopedia_overlay) or is_instance_valid(startup_menu) or not boot_error.is_empty() or not is_instance_valid(map_view):
		return
	update_building_sound()
	if speed > 0 and sim.state.status == "active":
		var before := minf(accumulator,hour_seconds)
		accumulator += delta*speed_rate()
		var count: int = 0
		while accumulator >= hour_seconds and count < 8 and sim.state.status == "active" and Simulation.Events.pending(sim).is_empty():
			map_view.advance_clock(1.0-before/hour_seconds,1.0,Simulation.Events.ash_storm_active(sim.state))
			before = 0.0
			accumulator -= hour_seconds
			sim.step()
			map_view.begin_walking_hour(sim.state,sim.visual_paths)
			count += 1
		if count > 0:
			refresh(false)
		if speed > 0 and sim.state.status == "active" and Simulation.Events.pending(sim).is_empty():
			var after := minf(accumulator,hour_seconds)
			map_view.advance_clock((after-before)/hour_seconds,after/hour_seconds,Simulation.Events.ash_storm_active(sim.state))
			map_view.set_progress(after/hour_seconds)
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
		var storm := Simulation.Events.ash_storm_active(sim.state)
		if not Simulation.Events.pending(sim).is_empty() or not sim.step():
			break
		map_view.begin_walking_hour(sim.state,sim.visual_paths)
		map_view.advance_clock(1.0,1.0,storm)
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

# What each public ration means for opinion, health and the food stock.
func ration_effect(quarters: int, alive: int = -1) -> String:
	var text: String = ""
	match quarters:
		0: text = tr2("No meals served. Hunger kills within days and opinion collapses.","Aucun repas servi. La faim tue en quelques jours et l’opinion s’effondre.")
		1: text = tr2("A mouthful per meal. Hunger sets in fast, health suffers and opinion falls sharply.","Une bouchée par repas. La faim s’installe vite, la santé souffre et l’opinion chute fortement.")
		2: text = tr2("Half rations. People go hungry; their health and opinion drop clearly.","Demi-ration. Les gens ont faim ; leur santé et leur opinion baissent nettement.")
		3: text = tr2("Reduced rations. Saves a quarter of the food, but opinion slips every day.","Ration réduite. Économise un quart des vivres, mais l’opinion s’effrite chaque jour.")
		4: text = tr2("Full rations. Everyone eats their fill and opinion rises slowly.","Ration complète. Chacun mange à sa faim et l’opinion monte doucement.")
		5: text = tr2("Generous rations. Residents appreciate it and opinion rises faster, but the food goes 25 % faster.","Ration généreuse. Les habitants l’apprécient et l’opinion monte plus vite, mais les vivres partent 25 % plus vite.")
	if alive > 0 and quarters > 0:
		# Same reserve as the header (raw and cooked food), at this ration's pace.
		var days: float = float(sim.supply_report().food_days)*4.0/float(quarters)
		text += "\n"+tr2("At this ration, the food in stock lasts about %s days.","À cette ration, les vivres en stock durent environ %s jours.") % management.number(days)
	return text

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
		status_label.text = tr2("Save error: ","Erreur de sauvegarde : ")+Locale.error_message(language,saves.error)

func ask_load() -> void:
	confirm_action(tr2("Load the saved game?","Charger la sauvegarde ?"),tr2("The current unsaved progress will be replaced.","La progression actuelle non sauvegardée sera remplacée."),tr2("Load","Charger"),load_current)

func ask_new() -> void:
	confirm_action(tr2("Create a new bastion?","Créer un nouveau bastion ?"),tr2("Unsaved progress in the current town will be lost. The manual save is kept.","La progression non sauvegardée sera perdue. La sauvegarde manuelle sera conservée."),tr2("Create a new bastion","Créer un nouveau bastion"),return_to_setup)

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
		status_label.text = Locale.error_message(language,candidate.last_error)
		return
	install_sim(candidate)

func load_current() -> void:
	var candidate = saves.load_game()
	if candidate == null:
		status_label.text = tr2("Load error: ","Erreur de chargement : ")+Locale.error_message(language,saves.error)
		return
	install_sim(candidate)
	status_label.text = tr2("Save loaded.","Sauvegarde chargée.")

func install_sim(candidate) -> void:
	defeat_dismissed = false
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
	reset_screens()
	refresh(true)

# A new or loaded bastion opens on the town, with every panel closed and every
# management page back on its first section.
func reset_screens() -> void:
	settings_panel.hide()
	action_panel.hide()
	defeat_panel.hide()
	if view_mode != 2: set_view_mode(2)
	tabs.current_tab = 0
	for group in [management.overview_pages,management.people_pages,management.building_pages,management.economy_pages,management.politics_pages,management.expedition_pages]:
		if is_instance_valid(group) and group.has_meta("views"): BastionUI.activate(group,0)
	close_details()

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
	return tr2(str(en.get(id,id)),str(fr.get(id,id)))

func refresh(reset: bool = false, preserve_progress: bool = false) -> void:
	# Include the planned building plots in the first scenery update.
	Simulation.Construction.Clearing.ensure(sim)
	snapshot = sim.snapshot()
	var summary: Dictionary = sim.overview()
	city_label.text = str(snapshot.map.name) if not sim.is_debug() else "DEBUG · "+str(snapshot.map.name)
	update_debug_storm_button()
	city_label.tooltip_text = FRONT_VERSION+" · "+tr2("Seed ","Graine ")+str(snapshot.seed)
	date_label.text = "%s %d · %02d:00" % [tr2("Day","Jour"),sim.day(),sim.hour()]
	var supply: Dictionary = sim.supply_report()
	audio.update_game(sim,supply,"",lab_ash)
	update_building_sound()
	for metric in ["food","water"]:
		var days: float = float(supply[metric+"_days"])
		metrics[metric].text = management.number(days)+" "+tr2("days","jours")
		metrics[metric].add_theme_color_override("font_color",BastionUI.WARN if days < 5.0 else TEXT)
	resource_details.food.text = "%s %s" % [management.number(float(sim.ledger.amount(Simulation.FOOD))/4.0),tr2("ready portions","portions prêtes")]
	resource_details.water.text = "%d L" % sim.ledger.amount(Simulation.WATER)
	metrics.people.text = str(summary.alive)
	resource_details.people.text = tr2("%d unhoused","%d sans logement") % int(summary.homeless)
	metrics.money.text = str(summary.public_money)
	resource_details.money.text = tr2("Public tokens","Jetons publics")
	metrics.support.text = "%d %%" % int(summary.support)
	var trend: Array = Simulation.Support.trend(sim.state)
	if trend.is_empty():
		resource_details.support.text = tr2("Estimated","Estimation")
	else:
		var moved: float = float(trend[1])-float(trend[0])
		resource_details.support.text = ("▲ " if moved >= 0.5 else ("▼ " if moved <= -0.5 else "= "))+tr2("%s in a week","%s en une semaine") % signed(moved)
		resource_details.support.add_theme_color_override("font_color",BastionUI.WARN if moved <= -3.0 else MUTED)
	metrics.support.get_parent().tooltip_text = support_tooltip()
	for id in Management.MATERIALS:
		metrics[id].text = management.quantity(id,sim.ledger.amount(id))
	management.update_overview(summary,supply)
	update_map_alerts(supply)
	update_inspector()
	ration_choice.select(int(snapshot.ration))
	ration_choice.disabled = snapshot.status != "active"
	ration_label.text = ration_effect(int(snapshot.ration),int(summary.alive))
	var leader: Dictionary = snapshot.get("player",{})
	var traits: Array[String] = []
	for id in leader.get("leader_traits",[]):
		traits.append(profile_text(LeaderProfiles.find_row("traits",str(id))))
	overview_label.text = "%s\n%s%s\n\n%s" % [str(leader.get("name","—")),profile_text(LeaderProfiles.find_row("backgrounds",str(leader.get("background","")))),("" if traits.is_empty() else "\n"+", ".join(traits)),tr2("Satisfaction %d %% · %d hungry residents","Satisfaction %d %% · %d habitants affamés") % [int(summary.satisfaction),int(summary.hungry)]]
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
	if reset:
		map_view.set_progress(1.0)
	elif not preserve_progress and speed > 0:
		map_view.set_progress(minf(1.0,accumulator/hour_seconds))
	populate_people()
	management.update_buildings()
	update_person()
	update_building()
	update_journal()
	update_defeat_panel()
	sync_achievements()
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
		if is_instance_valid(action_panel) and action_panel.visible:
			close_action()
			get_viewport().set_input_as_handled()
		elif is_instance_valid(event_panel) and event_panel.visible:
			get_viewport().set_input_as_handled()
		elif is_instance_valid(settings_panel):
			if settings_panel.visible: resume_from_settings()
			elif side_panel.visible or parcel_panel.visible: close_details()
			else: toggle_settings()
			get_viewport().set_input_as_handled()

func refresh_burners() -> void:
	var b: Dictionary = Simulation.Burners.ensure(sim.state)
	var moods: Dictionary = {"cordial":tr2("cordial","cordiale"),"tense":tr2("tense","tendue"),"hostile":tr2("hostile","hostile"),"chaotic":tr2("chaotic: an assault is coming","chaotique : un assaut se prépare")}
	BastionUI.show_card(tribute_request.get_parent(),not b.demand.is_empty())
	BastionUI.show_card(tribute_gifts.get_parent(),not b.demand.is_empty())
	# Only a word: the leader does not know the Burners' mind to the point (2026-12-15).
	var lines: Array[String] = [tr2("Relation: %s","Relation : %s") % moods[Simulation.Burners.mood(int(b.relation))]]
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
		tribute_request.text = "\n".join(people+goods)
		var gifts: Array[String] = []
		for item in d.get("gifts",{}): gifts.append(trade_amount(str(item),int(d.gifts[item])))
		tribute_gifts.text = tr2("Nothing was stored.","Aucun don stocké.") if gifts.is_empty() else "\n".join(gifts)
		lines.append(tr2("Reply by day %d. Silence counts as refusal.","Réponse avant le jour %d. Le silence vaut refus.") % (int(d.deadline)+1))
	for a in b.assaults.slice(maxi(0,b.assaults.size()-2)):
		var outcomes: Dictionary = {"repelled":tr2("repelled","repoussé"),"held":tr2("held at great cost","tenu au prix fort"),"overrun":tr2("overrun","submergé")}
		lines.append(tr2("Assault on day %d: %s (%d dead).","Assaut du jour %d : %s (%d morts).") % [int(a.day)+1,outcomes[a.outcome],int(a.dead)])
	burner_label.text = "\n".join(lines)
	burner_accept.disabled = d.is_empty() or sim.state.status != "active"
	burner_refuse.disabled = burner_accept.disabled

# A decision and its report use the same modal over the current map.
func build_event_panel() -> void:
	event_shown = ""
	event_selection = ""
	event_advice_shown = false
	event_panel = hud_panel("EventDecision")
	event_panel.hide()
	var box := BastionUI.column(event_panel)
	event_title = BastionUI.heading(box,"",35)
	event_deadline = BastionUI.label(box,"",14,MUTED)
	FrontStyle.rule(box)
	event_reading = BastionUI.card(box,"",true)
	var paper := event_reading.get_parent() as PanelContainer
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	event_reading_heading = BastionUI.heading(event_reading,"",22,FrontStyle.INK)
	FrontStyle.rule(event_reading)
	event_letter_scroll = BastionUI.scroll(event_reading)
	event_letter_scroll.custom_minimum_size.y = 76
	var letter := BastionUI.column(event_letter_scroll)
	event_body = BastionUI.label(letter,"",17,FrontStyle.INK)
	event_impact = BastionUI.label(letter,"",15,FrontStyle.INK)
	event_majority = BastionUI.label(letter,"",15,FrontStyle.INK)
	event_advice = BastionUI.label(letter,"",14,FrontStyle.INK)
	event_options = BastionUI.card(box)
	event_options_heading = BastionUI.heading(event_options,"",22)
	FrontStyle.rule(event_options)
	event_choices = BastionUI.column(event_options)
	event_advice_table = BastionUI.table(event_options,[tr2("Councillor","Conseiller"),tr2("Choice","Choix"),tr2("Reason","Motif")],246)
	event_advice_table.set_column_expand_ratio(0,2)
	event_advice_table.set_column_expand_ratio(1,3)
	event_advice_table.set_column_expand_ratio(2,3)
	event_advice_table.item_selected.connect(show_council_opinion)
	FrontStyle.rule(box)
	var footer := BastionUI.row(box)
	event_actions = BastionUI.flow(footer)
	event_primary_actions = VBoxContainer.new()
	footer.add_child(event_primary_actions)

func show_council_opinion() -> void:
	var item := event_advice_table.get_selected()
	if item:
		event_advice.text = "%s\n%s\n%s" % [item.get_text(0),item.get_text(1),item.get_text(2)]
	else:
		event_advice.text = ""

func clear_controls(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func refresh_event() -> void:
	var d: Dictionary = Simulation.Events.describe(sim,language)
	if d.is_empty() or sim.state.status != "active":
		var result: String = Simulation.Events.outcome_text(sim,language) if sim.state.status == "active" else ""
		event_panel.visible = result != ""
		if result == "":
			event_shown = ""
			audio.stop_letter_sounds() # a closed letter falls silent
		elif event_shown != "outcome:"+result:
			set_speed(0)
			event_shown = "outcome:"+result
			var state: Dictionary = Simulation.Events.ensure(sim)
			var report: Dictionary = state.outcome if not state.outcome.is_empty() else state.get("notice",{})
			event_title.text = event_name(str(report.get("event","")))
			if event_title.text == "":
				event_title.text = tr2("Outcome of the decision","Résultat de la décision")
			event_majority.hide()
			event_reading_heading.text = tr2("Report","Rapport")
			event_body.show()
			event_body.text = weekly_text() if str(report.get("event","")) == "weekly" else (discovery_text(str(report.get("values",{}).get("id",""))) if str(report.get("event","")) == "research" else result)
			if str(report.get("event","")) == "weekly": event_reading_heading.text = tr2("Letter from the Council","Lettre du Conseil")
			event_letter_scroll.scroll_vertical = 0
			event_advice.hide()
			event_impact.hide()
			BastionUI.show_card(event_options,false)
			event_deadline.text = tr2("Bastion report · Day %d","Rapport du bastion · Jour %d") % sim.day()
			clear_controls(event_actions)
			clear_controls(event_primary_actions)
			BastionUI.button(event_actions,tr2("Open the journal","Voir le journal"),func():
				close_event_outcome()
				open_tab(2))
			BastionUI.button(event_primary_actions,tr2("Close the report","Fermer le rapport"),close_event_outcome,true)
			adapt_layout.call_deferred()
		update_overlay_visibility()
		return
	var pending: Dictionary = Simulation.Events.pending(sim)
	var key: String = str(d.id)+"@"+str(pending.day)
	if key != event_shown:
		event_shown = key
		event_selection = ""
		event_advice_shown = false
		set_speed(0)
		settings_panel.hide()
		audio.letter_fx("root" if str(d.id).begins_with("root_") else "event")
		event_title.text = str(d.title)
		event_body.text = str(d.body)
		event_letter_scroll.scroll_vertical = 0
		event_deadline.text = tr2("Day %d · time is paused until a decision","Jour %d · le temps reste en pause jusqu’à la décision") % (int(pending.day)+1)
		event_impact.text = event_common_impact(str(d.id))
		adapt_layout.call_deferred()
	event_panel.show()
	rebuild_event_options(d,pending)
	update_overlay_visibility()

func rebuild_event_options(event: Dictionary, pending: Dictionary) -> void:
	var letter_title := tr2("Council letter","Lettre du Conseil") if str(event.id) == "welcome" else tr2("Report","Signalement")
	event_reading_heading.text = tr2("Council recommendation","Recommandation du Conseil") if event_advice_shown else letter_title
	event_options_heading.text = tr2("Councillors’ votes","Votes des conseillers") if event_advice_shown else tr2("Your decision","Votre décision")
	event_body.visible = not event_advice_shown
	event_impact.visible = not event_advice_shown and event_impact.text != ""
	event_advice.visible = event_advice_shown
	event_majority.visible = event_advice_shown
	BastionUI.show_card(event_options,true)
	event_advice_table.visible = event_advice_shown
	event_choices.visible = not event_advice_shown
	clear_controls(event_choices)
	clear_controls(event_actions)
	clear_controls(event_primary_actions)
	if event_advice_shown:
		var advisor_rows: Array = []
		var choices: Dictionary = {}
		for option in event.options: choices[option.id] = str(option.label)
		for a in Simulation.Events.advisors(sim):
			for opinion in pending.advice:
				if opinion.advisor == a.id:
					var reason: String = Simulation.Events.say(Simulation.Events.texts().reasons.get(str(opinion.reason),{}),language)
					advisor_rows.append([a.id,a.name,choices.get(opinion.option,opinion.option),reason])
		BastionUI.fill(event_advice_table,advisor_rows)
		if not advisor_rows.is_empty() and not event_advice_table.get_selected():
			BastionUI.select(event_advice_table,str(advisor_rows[0][0]))
		show_council_opinion()
		var winner: String = Simulation.Events.council_choice(sim)
		var counted := 0
		for opinion in pending.advice:
			if str(opinion.option) == winner: counted += 1
		event_majority.text = tr2("Council choice · %d of %d votes\n%s","Choix du Conseil · %d voix sur %d\n%s") % [counted,pending.advice.size(),str(choices.get(winner,""))]
		BastionUI.button(event_actions,tr2("Return to choices","Revenir aux choix"),func():
			event_advice_shown = false
			event_letter_scroll.scroll_vertical = 0
			refresh_event())
		BastionUI.button(event_primary_actions,tr2("Apply the majority decision","Appliquer la décision du Conseil"),let_council_choose,true)
		return
	for option in event.options:
		var id := str(option.id)
		var description := event_choice_impact(str(event.id),id)
		var choice := BastionUI.button(event_choices,str(option.label)+("\n"+description if description != "" else ""),select_event_choice.bind(id))
		choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice.toggle_mode = true
		choice.set_pressed_no_signal(event_selection == id)
	if bool(event.council):
		var ask := BastionUI.button(event_actions,tr2("Consult the councillors","Consulter les conseillers"),ask_event_advice)
		ask.name = "AskAdvice"
		BastionUI.button(event_actions,tr2("Let the Council decide","Laisser le Conseil choisir"),ask_council_decision)
	event_confirm = BastionUI.button(event_primary_actions,tr2("Confirm the selected decision","Confirmer la décision choisie"),func(): choose_event(event_selection),true)
	event_confirm.disabled = event_selection == ""

func select_event_choice(id: String) -> void:
	event_selection = id
	refresh_event()
	if is_instance_valid(event_confirm):
		event_confirm.grab_focus()

func event_common_impact(id: String) -> String:
	match id:
		"hum_fast": return tr2("The risk of death while cutting Rondes doubles for ten days. There is a 40% chance of attack.","Le risque mortel de la coupe des Rondes double pendant dix jours. Les Crocheuses ont 40 % de chances d’attaquer.")
		"hum_slow": return tr2("The risk of death while cutting Rondes is halved for ten days.","Le risque mortel de la coupe des Rondes est divisé par deux pendant dix jours.")
		_: return ""

func event_choice_impact(id: String, choice: String) -> String:
	if id != "hum_fast":
		return ""
	match choice:
		"walls": return tr2("+20 defence if an attack occurs.","+20 en défense en cas d’attaque.")
		"chant": return tr2("+10 defence if attacked. Relations with the Listeners improve.","+10 en défense en cas d’attaque. Les relations avec les Auditeurs s’améliorent.")
		_: return ""

func ask_council_decision() -> void:
	confirm_action(tr2("Let the Council decide?","Laisser le Conseil décider ?"),tr2("The majority choice will be applied immediately.","Le choix majoritaire sera appliqué immédiatement."),tr2("Apply the majority choice","Appliquer le choix majoritaire"),let_council_choose)

func close_event_outcome() -> void:
	Simulation.Events.clear_outcome(sim)
	refresh_event()
	update_defeat_panel()

func choose_event(option_id: String) -> void:
	var event_id: String = str(Simulation.Events.pending(sim).get("id",""))
	if sim.command_event_choice(option_id):
		audio.stop_letter_sounds()
		audio.letter_fx("choice")
		refresh(false)
		# The first morning's welcome leads to the screen the leader asked for.
		if event_id == "welcome":
			if option_id == "reports": open_tab(0)
			elif option_id == "council": management.open_politics(2)

func ask_event_advice() -> void:
	sim.command_event_advice()
	event_advice_shown = true
	event_letter_scroll.scroll_vertical = 0
	refresh_event()

func let_council_choose() -> void:
	if sim.command_event_council(): refresh(false)

func refresh_council() -> void:
	management.update_politics()

func answer_burners(accept: bool) -> void:
	if sim.command_burner_tribute(accept): refresh(false)

# What the drafted tax will do (2026-12-15): opinion of each wage earner per day and
# per week, and the yield estimated from yesterday's wages.
func update_tax_effect() -> void:
	if tax_effect == null or sim == null: return
	var p: int = tax_spin.value
	var per_day: float = float((Simulation.Economy.TAX_NEUTRAL-p)*3)/100.0
	var lines: Array[String] = []
	if per_day > 0.0:
		lines.append(tr2("Opinion: each wage earner gains about %s point(s) a week. The coffers fill slowly.","Opinion : chaque salarié gagne environ %s point(s) par semaine. Les caisses se remplissent lentement.") % management.number(per_day*7.0))
	elif per_day == 0.0:
		lines.append(tr2("Opinion: neutral, nobody complains about this rate.","Opinion : neutre, personne ne se plaint de ce taux."))
	else:
		var weekly: float = -per_day*7.0
		var mood: String = tr2("grumbling","quelques grognements") if p <= 30 else (tr2("open discontent","un mécontentement franc") if p <= 40 else tr2("anger, and the risk of unrest","de la colère, et un risque de troubles"))
		lines.append(tr2("Opinion: each wage earner loses about %s point(s) a week: %s.","Opinion : chaque salarié perd environ %s point(s) par semaine : %s.") % [management.number(weekly),mood])
	var history: Array = sim.state.economy.get("audit_history",[])
	if not history.is_empty():
		var wages: float = float(history.back().get("wages_paid",0))
		lines.append(tr2("Expected yield: about %s a day (from yesterday’s wages).","Recette attendue : environ %s par jour (d’après les salaires d’hier).") % management.money(int(wages*p/100.0)))
	var now: int = sim.economy.tax_percent()
	if p != now:
		lines.append(tr2("Not applied yet: the rate in force is %d %%.","Pas encore appliqué : le taux en vigueur est de %d %%.") % now)
	tax_effect.text = "\n".join(lines)
	tax_effect.modulate = BastionUI.GOOD if per_day >= 0.0 else (BastionUI.WARN if p <= 35 else BastionUI.DANGER)

func relation_word(r: float) -> String:
	if r >= 75.0: return tr2("cordial","cordiale")
	if r >= 55.0: return tr2("good","bonne")
	if r >= 40.0: return tr2("fair","correcte")
	if r >= 25.0: return tr2("strained","tendue")
	return tr2("hostile","hostile")

# Where the relation of an organization drifts with this stance and levy (economy.gd:
# 50 + (stance-2)*18 - levy/4, half a point a day).
func org_levy_effect(org: String, control: int, levy: int) -> String:
	var target: float = clampf(50.0+(control-2)*18.0-levy*0.25,0.0,100.0)
	var now: float = float(sim.state.economy.relations[org])
	var lines: Array[String] = []
	var w_now: String = relation_word(now)
	var w_target: String = relation_word(target)
	if absf(target-now) < 1.0: lines.append(tr2("Their relation stays %s.","Leur relation reste %s.") % w_now)
	elif w_now == w_target and target > now: lines.append(tr2("Their relation will warm a little, while staying %s.","Leur relation va se réchauffer un peu, tout en restant %s.") % w_now)
	elif w_now == w_target: lines.append(tr2("Their relation will cool a little, while staying %s.","Leur relation va se dégrader un peu, tout en restant %s.") % w_now)
	elif target > now: lines.append(tr2("Their relation will slowly improve: %s, towards %s.","Leur relation va lentement s’améliorer : %s, vers %s.") % [w_now,w_target])
	else: lines.append(tr2("Their relation will slowly sour: %s, towards %s.","Leur relation va lentement se dégrader : %s, vers %s.") % [w_now,w_target])
	return "\n".join(lines)

func change_tax(value: float) -> void:
	tax_draft_edited = false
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
	BastionUI.show_card(transfer_controls,false)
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
	BastionUI.show_card(transfer_controls,true)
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
	BastionUI.show_card(upgrade_controls,false)
	BastionUI.show_card(relay_controls,false)
	if b.is_empty(): return
	if b.definition_id == "B41" and not b.has("site"):
		BastionUI.show_card(relay_controls,true)
		relay_quota.set_value_no_signal(float(sim.agents.immigration_quota()))
		relay_quota.editable = sim.state.status == "active"
		relay_emigration.set_pressed_no_signal(sim.agents.emigration_open())
		relay_emigration.disabled = sim.state.status != "active"
	if b.has("upgrade"):
		BastionUI.show_card(upgrade_controls,true)
		upgrade_label.text = tr2("Works towards level %d: %d / %d person-days (%d builders yesterday). The building keeps working at its current level.","Travaux vers le niveau %d : %d / %d journées de travail (%d ouvriers hier). Le bâtiment continue de tourner à son niveau actuel.") % [int(b.upgrade.to),int(b.upgrade.done),int(b.upgrade.work),int(b.upgrade.get("crew",0))]
		upgrade_button.hide()
		return
	if not Simulation.Construction.can_upgrade(b): return
	var c: Dictionary = Simulation.Construction.upgrade_cost(str(b.definition_id),int(b.level))
	BastionUI.show_card(upgrade_controls,true)
	upgrade_button.show()
	upgrade_label.text = tr2("To level %d: %d wood, %d metal, %d stone, %d person-days.","Vers le niveau %d : %d bois, %d métal, %d pierre, %d journées de travail.") % [int(b.level)+1,int(c.R01)/1000,int(c.R02)/1000,int(c.R03)/1000,int(c.work)]
	var enough: bool = sim.ledger.amount("R01") >= int(c.R01) and sim.ledger.amount("R02") >= int(c.R02) and sim.ledger.amount("R03") >= int(c.R03)
	upgrade_button.text = tr2("Upgrade","Améliorer") if enough else tr2("Not enough materials","Matériaux insuffisants")
	upgrade_button.disabled = not enough or sim.state.status != "active"
	if not Simulation.Research.allows(sim.state,str(b.definition_id),int(b.level)+1):
		upgrade_button.disabled = true
		upgrade_button.text = tr2("Research needed: ","Recherche nécessaire : ")+management.research_name(Simulation.Research.needed_for(str(b.definition_id),int(b.level)+1))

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
	var inner: int = Clearing.inner_left(sim)
	var zone: Dictionary = Clearing.next_zone(sim) if works.is_empty() else Clearing.zone_by_id(sim,str(works.zone))
	var outer: bool = str(zone.get("kind","")) == "outer"
	var walling: bool = outer and str(zone.get("status","")) in ["cleared_outer","walling"]
	clearing_crew.editable = sim.state.status == "active" and not works.is_empty()
	clearing_button.text = tr2("Clear the next waste zone","Défricher la prochaine friche") if not outer else (tr2("Build the new wall","Bâtir la nouvelle enceinte") if walling else tr2("Clear a strip beyond the walls","Défricher une bande hors les murs"))
	clearing_button.disabled = sim.state.status != "active" or not works.is_empty() or zone.is_empty() or (walling and not Clearing.Expansion.can_wall(sim,zone))
	if not works.is_empty():
		var what: String = tr2("Building the new wall","Construction de la nouvelle enceinte") if str(works.get("phase","")) == "wall" else (tr2("Clearing beyond the walls","Défrichage hors les murs") if outer else tr2("Clearing in progress","Défrichage en cours"))
		clearing_label.text = what+tr2(": %d / %d person-days (%d builders yesterday)."," : %d / %d journées de travail (%d ouvriers hier).") % [int(works.done),int(works.work),int(works.crew)]
		clearing_crew.set_value_no_signal(float(Simulation.Construction.lent(sim.state,Clearing.CLEARING_ID).size()))
		return
	clearing_crew.set_value_no_signal(0)
	if zone.is_empty():
		clearing_label.text = tr2("No room left to grow: the bastion fills its land.","Plus de place pour s’agrandir : le bastion occupe toutes ses terres.")
	elif walling:
		var c: Dictionary = zone.wall_cost
		clearing_label.text = tr2("The strip is cleared. The new wall costs %d stone, %d wood and %d metal, then %d person-days; it opens %d plots.","La bande est défrichée. La nouvelle enceinte coûte %d pierre, %d bois et %d métal, puis %d journées de travail ; elle ouvre %d parcelles.") % [int(c.get("R03",0)/1000),int(c.get("R01",0)/1000),int(c.get("R02",0)/1000),int(zone.wall_work),zone.plots.size()]
	elif outer:
		clearing_label.text = tr2("No waste ground left inside the walls. Next: a strip of burned forest against the wall (%d person-days, mostly wood), then a new wall around it.","Plus de friche dans les murs. Ensuite : une bande de forêt brûlée contre le mur (%d journées de travail, surtout du bois), puis une nouvelle enceinte autour.") % int(zone.work)
	else:
		clearing_label.text = tr2("Waste zones left inside the walls: %d.","Friches restantes dans les murs : %d.") % inner

func update_economy() -> void:
	update_clearing()
	management.update_economy()
	economy_label.text = tr2("Public treasury: ","Trésor public : ")+management.money(sim.economy.balance("public"))
	var offer: int = sim.economy.loan_offer(sim)
	var debt: Dictionary = sim.state.economy.loan
	loan_button.disabled = offer<=0
	loan_label.text = tr2("Loan unavailable","Prêt indisponible")
	if offer>0: loan_label.text = tr2("Loan offer: ","Offre de prêt : ")+"%d — 35%% / 20 days" % (offer/100.0)
	if not debt.is_empty(): loan_label.text = tr2("Debt: ","Dette : ")+"%d — J%d" % [(int(debt.principal)+int(debt.interest))/100.0,int(debt.due)]
	var request: Dictionary = sim.state.economy.project
	project_accept.disabled = request.is_empty() or request.get("approved",false)
	project_refuse.disabled = project_accept.disabled
	project_label.text = tr2("No pending project","Aucun projet en attente") if request.is_empty() else "%s · %s · %s%s" % [management.org_name(str(request.org)),evolution_art.name_for(str(request.bid),int(request.level),language),management.money(int(request.cost)),tr2(" (under construction)"," (en construction)") if request.get("approved",false) else ""]
	if not request.is_empty() and not request.get("approved",false):
		if int(request.get("deadline",-1)) >= 0:
			project_label.text += "\n"+tr2("The organization demands an answer before day ","L'organisation exige une réponse avant le jour ")+str(int(request.deadline))
		else:
			project_label.text += "\n"+tr2("We believe this investment could benefit the bastion.","Nous pensons que cet investissement pourrait profiter au bastion.")
	if not tax_draft_edited and not tax_spin.dragging:
		tax_spin.set_value_no_signal(sim.economy.tax_percent())
	tax_spin.set_applied(sim.economy.tax_percent())
	tax_spin.editable = sim.state.status == "active"
	update_tax_effect()
	refresh_burners()
	refresh_council()
	refresh_event()
	var orgs_here := 0
	for org in org_policy_controls:
		# Only an organization already settled in the bastion can be taxed.
		var here: bool = sim.economy.active(org)
		org_policy_controls[org][4].visible = here
		if here: orgs_here += 1
		var pol: Dictionary = sim.state.economy.policies[org]
		org_policy_controls[org][0].select(int(pol.control))
		if not org_policy_controls[org][1].dragging: org_policy_controls[org][1].set_value_no_signal(int(pol.levy))
		org_policy_controls[org][1].editable = sim.state.status == "active"
		org_policy_controls[org][2].text = management.org_name(org)+" · "+relation_word(float(sim.state.economy.relations[org]))
		org_policy_controls[org][3].text = org_levy_effect(org,int(pol.control),int(pol.levy))
	org_none_label.visible = orgs_here == 0
	import_toggle.set_pressed_no_signal(bool(sim.state.industrial_supply.enabled))
	import_toggle.disabled = sim.state.status != "active"

# A ledger amount of a traded good, in the unit players read (meals, litres, units).
func trade_amount(key: String, amount: int) -> String:
	return management.resource_name(key)+" · "+management.quantity(key,amount)

func populate_people() -> void:
	management.update_people()

func _filter_people(_value: String) -> void:
	populate_people()

func choose_from_list() -> void:
	var id := BastionUI.selection(people_list)
	if id != "":
		select_resident(id)

func select_resident(id: String) -> void:
	reveal_selection()
	selected_resident = id
	selected_building = ""
	map_view.selected_id = id
	map_view.selected_building = ""
	map_view.queue_redraw()
	strategic_view.set_selection("")
	open_tab(1)
	BastionUI.select(people_list,id)
	BastionUI.activate(management.people_pages,0)
	update_person()
	update_building()

func select_parcel(id: String) -> void:
	lab_parcel = id
	selected_building = ""
	selected_resident = ""
	map_view.selected_building = ""
	map_view.selected_id = ""
	map_view.queue_redraw()
	side_panel.hide()
	expedition_panel.hide()
	var free := 0
	for parcel in sim.state.map.parcels:
		if str(parcel.building_id) == "": free += 1
	parcel_title.text = tr2("Parcel %s","Parcelle %s") % id
	parcel_summary.text = tr2("Free building site. %d vacant parcels inside the walls.","Emplacement libre. %d parcelles libres dans l’enceinte.") % free
	parcel_panel.show()
	parcel_panel.reset_size()
	update_menu_buttons()
	update_overlay_visibility()
	update_building()
	update_person()

# A click on a building of the map: its sheet on the right; a second click closes it.
func inspect_building(id: String) -> void:
	if id == "" or (inspected_building == id and building_inspector.visible):
		close_inspector()
		return
	if side_panel.visible:
		select_building(id)
		return
	silent_building = ""
	lab_parcel = ""
	parcel_panel.hide()
	inspected_building = id
	selected_building = id
	selected_resident = ""
	borrow_building_controls()
	map_view.selected_id = ""
	map_view.selected_building = id
	map_view.queue_redraw()
	strategic_view.set_selection(id)
	update_building()
	update_inspector()
	update_overlay_visibility()
	update_building_sound()
	adapt_layout()

# Moves the Buildings screen's detail controls into the sheet (and back), so the
# sheet offers the same operations, report, upgrade and demolition.
func borrow_building_controls() -> void:
	if not borrowed_controls.is_empty(): return
	for node in [building_card,building_detail_pages,demolish_button]:
		if not is_instance_valid(node): continue
		borrowed_controls.append([node,node.get_parent(),node.get_index()])
		node.reparent(inspector_host,false)
	if is_instance_valid(building_preview_button): building_preview_button.hide()

func return_building_controls() -> void:
	for i in range(borrowed_controls.size()-1,-1,-1):
		var row: Array = borrowed_controls[i]
		if not is_instance_valid(row[0]) or not is_instance_valid(row[1]): continue
		row[0].reparent(row[1],false)
		row[1].move_child(row[0],mini(int(row[2]),row[1].get_child_count()-1))
	borrowed_controls.clear()

func close_inspector() -> void:
	inspected_building = ""
	return_building_controls()
	selected_building = ""
	map_view.selected_building = ""
	map_view.queue_redraw()
	strategic_view.set_selection("")
	update_overlay_visibility()
	update_building_sound()

func update_inspector() -> void:
	if inspected_building == "" or not is_instance_valid(building_inspector): return
	var id: String = inspected_building
	var b: Dictionary = sim.agents.building_by_id(id)
	if b.is_empty():
		var defense: Dictionary = map_view.ash_world.defenses.get(id,{})
		if defense.is_empty():
			close_inspector()
			return
		var level: int = clampi(int(visual_levels.get(id,1)),1,3)
		inspector_title.text = map_view.ash_world.defense_name(id,language,level)
		inspector_text.text = tr2("Part of the bastion’s defences.","Élément des défenses du bastion.")
		return
	inspector_title.text = building_name(id)
	var lines: Array[String] = []
	if b.has("site"):
		lines.append(tr2("Under construction: %d / %d person-days (%d builders yesterday)","En chantier : %d / %d journées de travail (%d ouvriers hier)") % [int(b.site.done),int(b.site.work),int(b.site.get("crew",0))])
	elif b.has("upgrade"):
		lines.append(tr2("Upgrade works: %d / %d person-days","Travaux d’amélioration : %d / %d journées de travail") % [int(b.upgrade.done),int(b.upgrade.work)])
	var jobs: int = 0
	var working: int = 0
	for p in sim.state.residents:
		if not p.alive: continue
		if p.work_id == b.id:
			jobs += 1
			if p.activity == "work" and str(p.get("inside_id","")) == b.id: working += 1
	var capacity: int = sim.agents.total_jobs(b)
	if capacity > 0:
		lines.append(tr2("Staff: %d / %d posts · %d at work now","Personnel : %d / %d postes · %d au travail") % [jobs,capacity,working])
		var vacant: int = sim.agents.vacant_total(b)
		if vacant > 0: lines.append(tr2("Vacant posts: %d","Postes vacants : %d") % vacant)
	var owner: String = sim.economy.owner(str(b.definition_id))
	lines.append(tr2("Run by the Council","Géré par le Conseil") if owner == "public" else tr2("Run privately","Géré par le privé"))
	var upkeep: Dictionary = sim.state.maintenance.last.get(b.id,{})
	if not upkeep.is_empty() and int(upkeep.required) > 0 and int(upkeep.used) < int(upkeep.required):
		lines.append(tr2("Maintenance short of parts yesterday","Entretien incomplet hier, faute de pièces"))
	inspector_text.text = "\n".join(lines)

func select_building(id: String) -> void:
	inspected_building = ""
	return_building_controls()
	silent_building = ""
	lab_parcel = ""
	reveal_selection()
	selected_building = id
	selected_resident = ""
	map_view.selected_id = ""
	map_view.selected_building = id
	map_view.queue_redraw()
	strategic_view.set_selection(id)
	open_tab(4)
	BastionUI.activate(management.building_pages,1)
	BastionUI.select(management.tables.buildings,id)
	BastionUI.activate(building_detail_pages,0)
	tabs.get_child(4).set_deferred("scroll_vertical",0)
	update_building()

func dismiss_selected_worker() -> void:
	if sim.dismiss_worker(selected_resident):
		refresh()

func locate_resident() -> void:
	var person: Dictionary = sim.agents.person(selected_resident)
	if person.is_empty() or not person.alive or person.presence != "resident":
		return
	side_panel.hide()
	set_view_mode(2)
	map_view.pan += size*0.5-(map_view.draw_origin+map_view.cell_pos(person.pos)*map_view.draw_scale)
	map_view.queue_redraw()
	update_menu_buttons()

func open_resident_work() -> void:
	var person: Dictionary = sim.agents.person(selected_resident)
	if not person.is_empty() and not str(person.work_id).is_empty():
		select_building(str(person.work_id))

func open_filtration() -> void:
	var station: Dictionary = sim.agents.building_for("B07")
	if not station.is_empty():
		select_building(str(station.id))

func open_relay() -> void:
	var relay: Dictionary = sim.agents.building_for("B41")
	if not relay.is_empty():
		select_building(str(relay.id))

func locate_building() -> void:
	var building: Dictionary = sim.agents.building_by_id(selected_building)
	if building.is_empty():
		return
	side_panel.hide()
	set_view_mode(1)
	strategic_view.set_selection(selected_building)
	strategic_view.center_on(Vector2(int(building.entry[0])+0.5,int(building.entry[1])+0.5))
	update_menu_buttons()

func choose_blueprint(id: String) -> void:
	for i in lab_catalog.item_count:
		if str(lab_catalog.get_item_metadata(i)) == id:
			lab_catalog.select(i)
			choose_lab_type(i)
			management.select_blueprint()
			return

func build_action_panel() -> void:
	action_panel = hud_panel("ActionDialog")
	var box := BastionUI.column(action_panel)
	action_title = BastionUI.heading(box,"",33)
	FrontStyle.rule(box)
	action_body = BastionUI.column(BastionUI.scroll(box))
	FrontStyle.rule(box)
	var buttons := BastionUI.row(box)
	BastionUI.button(buttons,tr2("Go back","Revenir"),close_action)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(spacer)
	action_commit = BastionUI.button(buttons,"",func():
		if not action_callback.is_valid() or action_commit.disabled:
			return
		var callback := action_callback
		close_action()
		callback.call(),true)
	action_panel.hide()

func open_action(title: String, button_title: String, wide: bool = false) -> VBoxContainer:
	if not action_panel.visible:
		action_previous_speed = speed
		set_speed(0)
	clear_controls(action_body)
	action_title.text = title
	action_commit.text = button_title
	action_commit.disabled = false
	action_commit.modulate = Color.WHITE
	action_callback = Callable()
	action_is_wide = wide
	action_fit_height = 0.0
	action_panel.show()
	adapt_layout()
	return action_body

func close_action() -> void:
	action_panel.hide()
	action_callback = Callable()
	set_speed(action_previous_speed)
	# Keep the fields alive until a just-confirmed callback has read them.
	update_overlay_visibility()

func show_councillor_advice(advisor: Dictionary) -> void:
	var name: String = str(advisor.name)
	var title: String = (tr2("%s’s view","L’avis d’%s") if language == "fr" and name.left(1).to_lower() in ["a","e","i","o","u","y","é","è"] else tr2("%s’s view","L’avis de %s")) % name
	var body := open_action(title,tr2("Thank you","Merci"))
	var advice: String = AdvisorCounsel.text(self,advisor)
	var note := BastionUI.label(BastionUI.card(body,"",true),advice,15,Color("3a2a1e"))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# The letter is as tall as its text: title, rules and buttons take about 190 px.
	var font: Font = note.get_theme_font("font")
	var text_h: float = font.get_multiline_string_size(advice,HORIZONTAL_ALIGNMENT_LEFT,640.0-110.0,15).y
	action_fit_height = text_h+200.0
	adapt_layout()
	action_callback = func(): pass

func confirm_action(title: String,message: String,button_title: String,action: Callable,destructive: bool = false) -> void:
	var body := open_action(title,button_title)
	BastionUI.label(BastionUI.card(body),message)
	action_callback = action
	if destructive:
		action_commit.modulate = BastionUI.DANGER

func ask_dismiss_worker() -> void:
	var person: Dictionary = sim.agents.person(selected_resident)
	if not person.is_empty() and str(person.work_id) != "":
		var id: String = str(person.id)
		confirm_action(tr2("Dismiss this worker?","Licencier cet employé ?"),tr2("%s will lose their current assignment.","%s perdra son poste actuel.") % str(person.name),tr2("Dismiss","Licencier"),func():
			if sim.dismiss_worker(id): refresh(),true)

func ask_tribute(accept: bool) -> void:
	var b: Dictionary = Simulation.Burners.ensure(sim.state)
	if b.demand.is_empty():
		return
	if accept:
		confirm_action(tr2("Confirm the tribute","Confirmer la livraison"),tr2("The Burners will take the eligible residents and goods available. The households affected will lose support.","Les Brûleurs emporteront les habitants et les biens disponibles. Le soutien des foyers touchés baissera."),tr2("Deliver the tribute","Livrer le tribut"),answer_burners.bind(true))
	else:
		var relation := maxi(0,int(b.relation)-30)
		var message := tr2("Relation with the Burners: %s → %s.","Relation avec les Brûleurs : %s → %s.") % [management.burner_word(int(b.relation)),management.burner_word(relation)]
		if relation < Simulation.Burners.CHAOTIC:
			message += " "+tr2("Their next visit will be an assault.","Leur prochaine visite sera un assaut.")
		confirm_action(tr2("Confirm refusal","Confirmer le refus"),message,tr2("Refuse the tribute","Refuser le tribut"),answer_burners.bind(false),true)

func open_partner() -> void:
	var id := BastionUI.selection(management.tables.trade)
	if id == "":
		return
	var market: Dictionary = ExternalMarket.ensure(sim.state)
	var partner: Dictionary = market.partners[int(id)]
	open_destination(Vector2i(int(partner.coord[0]),int(partner.coord[1])))

func open_destination(coord: Vector2i) -> void:
	set_view_mode(0)
	region_view.selected = coord
	region_view.center_on_coord(coord)
	region_view.queue_redraw()
	open_expedition_contract(coord)

func build_defeat_panel() -> void:
	defeat_panel = hud_panel("DefeatReport")
	var body := BastionUI.column(defeat_panel)
	defeat_title = BastionUI.heading(body,tr2("The bastion has fallen","Le bastion est tombé"),30)
	defeat_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var scroll := BastionUI.scroll(body)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var pages := BastionUI.column(scroll)
	defeat_story = BastionUI.label(BastionUI.card(pages,"",true),"",17,FrontStyle.INK)
	defeat_report = BastionUI.label(BastionUI.card(pages,tr2("Your reign","Votre règne"),true),"",15,FrontStyle.INK)
	var buttons := BastionUI.flow(body)
	defeat_continue = BastionUI.button(buttons,tr2("Keep playing freely","Continuer librement"),func():
		if sim.command_scenario_continue():
			defeat_dismissed = false
			refresh(false)
			update_defeat_panel(),true)
	BastionUI.button(buttons,tr2("Statistics","Statistiques"),func():
		defeat_dismissed = true
		update_defeat_panel()
		management.open_stats())
	BastionUI.button(buttons,tr2("Read the journal","Consulter le journal"),func():
		defeat_dismissed = true
		update_defeat_panel()
		open_tab(2))
	BastionUI.button(buttons,tr2("Return to menu","Revenir au menu"),func():
		defeat_dismissed = true
		defeat_panel.hide()
		ui_root.hide()
		show_start_menu(),true)
	defeat_panel.hide()

func update_defeat_panel() -> void:
	defeat_panel.visible = sim.state.status != "active" and not defeat_dismissed
	if defeat_panel.visible:
		settings_panel.hide()
		var s: Dictionary = sim.reign_summary()
		var reason := str(s.reason)
		var endings: Dictionary = Simulation.Events.texts().get("endings",{})
		var ending: Dictionary = endings.get(reason,endings.get("default",{}))
		var won: bool = sim.state.status == "victory"
		var spec: Dictionary = Simulation.Scenario.current(sim.state)
		# A scenario tells its own victory, or its own failure when its objective was missed.
		if won: ending = spec.get("victory",ending)
		elif reason == "scenario_failed": ending = spec.get("failure",ending)
		defeat_title.text = Simulation.Events.say(ending.get("title",{}),language)
		defeat_story.text = Simulation.Events.say(ending.get("text",{}),language)
		defeat_continue.visible = won
		var lines: Array = []
		if not spec.is_empty() and sim.state.get("scenario",{}).get("result","") != "":
			var sc: Dictionary = sim.state.scenario
			if won:
				lines.append(tr2("Scenario won on day %d · %s","Scénario gagné le jour %d · %s") % [int(sc.get("won_day",s.days))+1,"★".repeat(int(sc.stars))+"☆".repeat(maxi(0,3-int(sc.stars)))])
			else:
				lines.append(tr2("Scenario failed: %s","Scénario perdu : %s") % Simulation.Scenario.objective_text(spec.main,language))
			var met: Array = sc.get("secondary",[])
			var list: Array = spec.get("secondary",[])
			for i in range(list.size()):
				var ok: bool = bool(met[i]) if i < met.size() else false
				lines.append(("✓ " if ok else "✗ ")+Simulation.Scenario.say(list[i].text,language))
			lines.append("")
		lines.append(tr2("Reign of %d days.","Règne de %d jours.") % int(s.days))
		lines.append(tr2("Residents: %d at the start, %d at most, %d at the end.","Habitants : %d au départ, %d au plus fort, %d à la fin.") % [int(s.start_population),int(s.peak),int(s.alive)])
		lines.append(tr2("Births %d · Arrivals %d · Departures %d · Deaths %d.","Naissances %d · Arrivées %d · Départs %d · Morts %d.") % [int(s.births),int(s.arrivals),int(s.departures),int(s.deaths)])
		lines.append(tr2("Buildings completed %d · Expeditions returned %d.","Bâtiments achevés %d · Expéditions revenues %d.") % [int(s.built),int(s.expeditions)])
		lines.append(tr2("Uprisings put down %d · Burner assaults held %d.","Soulèvements matés %d · Assauts des Brûleurs repoussés %d.") % [int(s.revolts_held),int(s.assaults_held)])
		lines.append(tr2("Public treasury left: %s.","Trésor public laissé : %s.") % management.money(int(s.treasury)))
		# The identity the bastion took, hidden during the reign, is told at the end.
		var regimes: Array = []
		var names: Dictionary = Simulation.Society.data().get("regimes",{})
		for regime in s.regimes: regimes.append(Simulation.Events.say(names.get(str(regime),{}).get("name",{}),language))
		lines.append(tr2("What the bastion became: %s.","Ce que le bastion est devenu : %s.") % (", ".join(regimes) if not regimes.is_empty() else tr2("nothing settled yet","rien d'établi encore")))
		var fights: Array = Simulation.Revolution.ensure(sim.state).fights
		if reason.begins_with("revolution_") and not fights.is_empty():
			lines.append(tr2("Last fight · loyal defence %d against insurgents %d.","Dernier combat · défense loyaliste %d contre insurgés %d.") % [int(fights.back().defence),int(fights.back().attack)])
		var attacks: Array = Simulation.Burners.ensure(sim.state).assaults
		if reason == "burners" and not attacks.is_empty():
			lines.append(tr2("Last assault · defence %d against %d.","Dernier assaut · défense %d contre %d.") % [int(attacks.back().defence),int(attacks.back().attack)])
		defeat_report.text = "\n".join(lines)
	update_overlay_visibility()

func update_person() -> void:
	var p: Dictionary = sim.agents.person(selected_resident)
	management.update_person(p)
	if is_instance_valid(dismiss_button):
		dismiss_button.disabled = p.is_empty() or not p.get("alive",false) or p.get("work_id","")==""
	if p.is_empty():
		person_label.text = tr2("Select a name or a resident on the map.","Choisis un nom ou un habitant sur la carte.")
		person_aspirations.text = "—"
		person_career.text = "—"
		return
	var people_in_household: int = 0
	for hh in sim.state.households:
		if hh.id == p.household_id:
			people_in_household = hh.members.size()
			break
	var text_lines: Array[String] = [tr2("Est. satisfaction: ","Satisfaction estimée : ")+"%d%%" % int(p.satisfaction),tr2("Est. support: ","Soutien estimé : ")+"%d%%" % int(p.support),tr2("Household tokens: ","Jetons du ménage : ")+ ("%d" % (sim.economy.household_balance(p.household_id)/100.0)),tr2("Personal tokens: ","Jetons personnels : ")+ ("%d" % (sim.economy.balance(p.id)/100.0)),tr2("Household members: ","Membres du ménage : ")+str(people_in_household),tr2("Home: ","Logement : ")+building_name(p.home_id),tr2("Work: ","Travail : ")+building_name(p.work_id),tr2("Destination: ","Destination : ")+building_name(p.target_id),tr2("Last ration: ","Dernière ration : ")+"%d" % (float(p.last_ration)/4.0),str(p.id)]
	var worries: Array[String] = person_worries(p)
	text_lines.insert(2,tr2("What weighs on them: ","Ce qui lui pèse : ")+(", ".join(worries) if not worries.is_empty() else tr2("nothing in particular","rien de particulier")))
	var moved: Array[String] = []
	for row in Simulation.Support.person_causes(p).slice(0,4):
		moved.append("%s %+d" % [support_cause_label(str(row[0])),int(row[1])])
	if not moved.is_empty():
		text_lines.insert(3,tr2("Support this week: ","Soutien cette semaine : ")+", ".join(moved))
	person_label.text = "\n".join(text_lines)
	text_lines.clear()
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
	text_lines.append(tr2("Unpaid wages recorded: ","Salaires impayés enregistrés : ")+management.money(int(sim.state.economy.arrears.get(p.id,0))))
	person_aspirations.text = "\n".join(text_lines)
	text_lines.clear()
	var ranks: Array = [tr2("Beginner","Débutant"),tr2("Apprentice","Apprenti"),tr2("Qualified","Confirmé"),tr2("Expert","Expert"),tr2("Master","Maître")]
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
	person_career.text = "\n".join(text_lines)
	text_lines.clear()
	var traits: Dictionary = p.get("economic_traits",{})
	var trait_names: Dictionary = {
		"alcohol": tr2("Alcohol","Alcool"),
		"gambling": tr2("Gambling","Jeu"),
		"risk": tr2("Risk","Risque"),
		"brothel": tr2("Brothel","Maison de passe"),
		"culture": tr2("Culture","Culture"),
		"thrift": tr2("Thrift","Épargne"),
		"fervor": tr2("Fervor","Ferveur"),
	}
	for key in traits:
		text_lines.append("%s: %d%%" % [str(trait_names.get(key,key)),roundi(float(traits[key])*100)])
	# Hidden affiliations are deliberately not exposed to the leader.
	var flows: Dictionary = sim.state.economy.get("account_flows",{}).get(p.id,{})
	text_lines.append(tr2("Personal recorded inflows / outflows: ","Entrées / sorties personnelles enregistrées : ")+"%d / %d" % [float(flows.get("in",0))/100.0,float(flows.get("out",0))/100.0])
	person_aspirations.text += "\n\n"+"\n".join(text_lines)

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
	return fallback if lab_parcel == "" else {}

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
	var operating_building: bool = actual and not sim.agents.building_by_id(selected_building).is_empty()
	building_label.visible = operating_building
	building_detail_pages.visible = operating_building
	building_art.visible = actual
	locate_building_button.visible = actual and not sim.agents.building_by_id(selected_building).is_empty()
	building_preview_button.visible = actual and (defense_selected or sim.is_debug())
	building_art.texture = evolution_art.texture_for(selected_art_type(),lab_level) if actual else null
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
	if not def_mode and lab_parcel != "":
		place_preview_button.text = tr2("Build on %s","Construire sur %s") % lab_parcel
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
	elif not Simulation.Research.allows(sim.state,lab_type):
		place_preview_button.disabled = true
		lab_status.text += "\n"+tr2("Research needed: ","Recherche nécessaire : ")+management.research_name(Simulation.Research.needed_for(lab_type))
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
			lab_status.text += "\n"+(tr2("Choose another parcel.","Choisissez une autre parcelle.") if lab_parcel != "" else tr2("No free plot.","Aucune parcelle libre."))
	remove_preview_button.visible = not preview_by_id(selected_building).is_empty()
	demolish_button.visible = actual and not defense_selected and not demolished.has(selected_building)
	gate_pose_button.visible = selected_building == "gate_main"
	gate_pose_button.text = tr2("Close gate (visual)","Fermer la porte (visuel)") if gate_open else tr2("Open gate (visual)","Ouvrir la porte (visuel)")
	if not sim.is_debug() and (not def_mode or lab_type == "B22") and not place_preview_button.disabled and not actual and not Simulation.Construction.affordable(sim.ledger,lab_type,level):
		place_preview_button.disabled = true
		lab_status.text += "\n"+tr2("Not enough construction materials.","Matériaux de construction insuffisants.")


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
	# The details open on the new building, but its sound waits for a real click.
	silent_building = bid

func construction_cost_text(definition_id: String, level: int) -> String:
	var c: Dictionary = Simulation.Construction.cost(definition_id,level)
	var items: Array[String] = []
	for id in ["R01","R02","R03"]:
		items.append("%s · %s / %s" % [management.resource_name(id),management.quantity(id,int(c[id])),management.quantity(id,sim.ledger.amount(id))])
	return tr2("Required / in stock","Requis / en stock")+"\n"+"\n".join(items)+"\n"+tr2("%d person-days of work","%d journées de travail") % int(c.work)

func ask_demolish() -> void:
	if not selected_building.is_empty():
		confirm_action(tr2("Demolish the building?","Démolir le bâtiment ?"),tr2("The building will be removed and its occupants and workers reassigned.","Le bâtiment sera supprimé et ses occupants et employés réaffectés."),tr2("Demolish","Démolir"),demolish_selected,true)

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

# A building is heard only while its screen is open: closing the panel, going to
# another tab or opening another building changes or silences it at once, even
# when the game is paused.
var heard_key: String = "-"
var silent_building: String = "" # opened by an order, not by a click: no sound
# A building is heard only while the player has it open after clicking it: not when
# its details open by themselves after an order, nor while it is still a site.
func update_building_sound() -> void:
	var key: String = selected_building if side_panel.visible and tabs.current_tab == 4 and selected_building != silent_building else ""
	if key == "" and inspected_building != "" and is_instance_valid(building_inspector) and building_inspector.visible: key = inspected_building
	var b: Dictionary = {} if key == "" else sim.agents.building_by_id(key)
	if b.has("site"): key = ""
	if key == heard_key: return
	heard_key = key
	audio.set_ambience("" if key == "" else str(b.get("definition_id","")))

func update_building() -> void:
	update_building_sound()
	if is_instance_valid(expedition_yard_button):
		expedition_yard_button.visible = sim.agents.building_by_id(selected_building).get("definition_id","") == "B20"
	BastionUI.show_card(forge_controls,false)
	BastionUI.show_card(site_controls,false)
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
		building_quick_label.text = "\n".join(lines)
		return
	var test_building: Dictionary = preview_by_id(selected_building)
	if not test_building.is_empty():
		building_quick_label.text = tr2("Graphic prototype only. No workers, stock or income.","Prototype graphique uniquement. Aucun travailleur, stock ou revenu.")+"\n"+tr2("Plot: ","Parcelle : ")+str(test_building.parcel_id)
		return
	var b: Dictionary = sim.agents.building_by_id(selected_building)
	if b.is_empty():
		building_quick_label.text = tr2("Click a building or defense to inspect it, or select a catalogue entry.","Clique sur un bâtiment ou une défense, ou choisis une entrée du catalogue.")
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
	building_quick_label.text = "\n".join([
		building_name(b.id),
		tr2("Level %d · Condition %.1f%%","Niveau %d · État %.1f %%") % [int(b.level),float(b.get("condition",100))],
		tr2("Jobs filled: %d / %d","Postes pourvus : %d / %d") % [jobs,sim.agents.total_jobs(b)],
		tr2("Housing: %d / %d","Logement : %d / %d") % [residents,sim.agents.resident_capacity(b)]])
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
		BastionUI.show_card(site_controls,true)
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
		BastionUI.show_card(forge_controls,true)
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
	management.update_journal()

func signed(value: float) -> String:
	var text: String = "%+.1f" % value
	return text if language == "en" else text.replace(".",",")

# The letter announcing a discovery (research, 2026-12-14).
func discovery_text(id: String) -> String:
	var tech: Dictionary = Simulation.Research.techs().get(id,{})
	if tech.is_empty(): return ""
	var opens: Array[String] = []
	for u in tech.unlocks:
		var parts: PackedStringArray = str(u).split(":")
		var title: String = sim.catalog.label("buildings",parts[0],language)
		opens.append(title if parts.size() == 1 else tr2("%s level %s","%s niveau %s") % [title,parts[1]])
	var lines: Array[String] = [tr2("Our researchers have succeeded: %s.","Nos chercheurs ont abouti : %s.") % management.research_name(id),Locale.localized(tech.get("text",{}),language,""),tr2("We can now build: %s. It will still take materials and hands.","Nous pouvons désormais construire : %s. Il faudra encore des matériaux et des bras.") % join_words(opens),tr2("Remember to give our researchers their next subject.","Pensez à donner à nos chercheurs leur prochain sujet.")]
	return "\n\n".join(lines)

# The weekly letter of the Council's young aide (readability, 2026-12-14).
func weekly_text() -> String:
	var w: Dictionary = sim.state.get("weekly_report",{})
	if w.is_empty(): return ""
	var a: Dictionary = w.from
	var b: Dictionary = w.to
	var female: bool = str(sim.state.get("player",{}).get("gender","male")) == "female"
	var lines: Array[String] = [tr2("Leader, here is how the week went.",("Chère dirigeante" if female else "Cher dirigeant")+", voici comment s’est passée la semaine.")]
	# People: the mood of the sentence follows the population. Whole clauses only, so
	# that every language can translate them.
	var grew: int = int(b.alive)-int(a.alive)
	var came: int = int(b.arrivals)-int(a.arrivals)
	var born: int = int(b.births)-int(a.births)
	var left: int = int(b.departures)-int(a.departures)
	var people: String
	if grew > 0: people = tr2("Hurrah, our population has grown, proof that people like us.","Hourra, notre population a augmenté, ce qui prouve que les gens nous aiment.")
	elif grew < 0: people = tr2("Alas, our population has shrunk.","Hélas, notre population a diminué.")
	else: people = tr2("Our population has held steady.","Notre population est restée stable.")
	var good: Array[String] = []
	if came == 1: good.append(tr2("we welcomed one newcomer","nous avons accueilli un nouvel arrivant"))
	elif came > 1: good.append(tr2("we welcomed %d newcomers","nous avons accueilli %d nouveaux arrivants") % came)
	if born == 1: good.append(tr2("we celebrated one birth","nous avons célébré une naissance"))
	elif born > 1: good.append(tr2("we celebrated %d births","nous avons célébré %d naissances") % born)
	var bad: Array[String] = []
	var dead: String = death_phrase(a.get("death_causes",{}),b.get("death_causes",{}),int(b.deaths)-int(a.deaths))
	if dead != "": bad.append(dead)
	if left == 1: bad.append(tr2("one resident left us","un habitant nous a quittés"))
	elif left > 1: bad.append(tr2("%d residents left us","%d habitants nous ont quittés") % left)
	var told: String = join_words(good)
	if not bad.is_empty():
		told = (tr2("%s, but %s","%s, mais %s") % [told,join_words(bad)]) if told != "" else join_words(bad)
	if told != "": people += " "+told.left(1).to_upper()+told.substr(1)+"."
	lines.append(people)
	# Treasury.
	var m0: int = int(a.money)
	var m1: int = int(b.money)
	var rate: float = float(m1-m0)/maxf(1.0,absf(float(m0)))
	if rate > 0.10: lines.append(tr2("The treasury is doing very well, clearly up from %d to %d tokens.","Le trésor se porte à merveille, en nette hausse, passant de %d à %d jetons.") % [m0,m1])
	elif rate > 0.02: lines.append(tr2("The treasury is doing well, up from %d to %d tokens.","Le trésor se porte bien, en hausse, passant de %d à %d jetons.") % [m0,m1])
	elif m1 > m0: lines.append(tr2("The treasury is doing well, very slightly up from %d to %d tokens.","Le trésor se porte bien, en très légère hausse, passant de %d à %d jetons.") % [m0,m1])
	elif m1 == m0: lines.append(tr2("The treasury has not moved: %d tokens.","Le trésor n’a pas bougé : %d jetons.") % m1)
	elif rate > -0.02: lines.append(tr2("The treasury is very slightly down, from %d to %d tokens.","Le trésor est en très légère baisse, passant de %d à %d jetons.") % [m0,m1])
	elif rate > -0.10: lines.append(tr2("The treasury is running down, from %d to %d tokens.","Le trésor s’essouffle, passant de %d à %d jetons.") % [m0,m1])
	else: lines.append(tr2("The treasury is melting away, from %d to %d tokens.","Le trésor fond à vue d’œil, passant de %d à %d jetons.") % [m0,m1])
	# Support, told as a share of the adults who like the leader.
	var s0: int = int(a.support)
	var s1: int = int(b.support)
	var fans: float = float(b.get("fans",0.0))
	var trend: String = tr2("Our support is rising.","Notre soutien est en hausse.") if s1 > s0 else (tr2("Our support is falling.","Notre soutien est en baisse.") if s1 < s0 else tr2("Our support is unchanged.","Notre soutien n’a pas changé."))
	if fans >= 0.25:
		var liked: String = tr2("%s like you as much as I do.","%s vous aiment autant que je le fais moi-même.") % share_words(fans)
		trend += " "+liked.left(1).to_upper()+liked.substr(1)
	else: trend += " "+tr2("Few still like you as I do.","Bien peu vous aiment encore comme je le fais.")
	lines.append(trend)
	# What moved opinion.
	var pleased: Array[String] = []
	var watch: Array[String] = []
	for row in w.get("causes",[]):
		if float(row[1]) >= 0.0: pleased.append(cause_words(str(row[0])))
		else: watch.append(cause_words(str(row[0])))
	if not pleased.is_empty(): lines.append(tr2("What pleased our citizens most: %s.","Ce qui a le plus réjoui nos concitoyens : %s.") % join_words(pleased))
	if not watch.is_empty(): lines.append(tr2("What I noticed, and you should look into: %s.","Ce que j’ai relevé, et sur quoi vous devriez jeter un œil : %s.") % join_words(watch))
	# Reserves.
	var supply: Dictionary = sim.supply_report()
	var water: float = float(supply.get("water_days",0.0))
	var food: float = float(supply.get("food_days",0.0))
	var wl: int = reserve_level(water)
	var fl: int = reserve_level(food)
	if wl == fl:
		lines.append(tr2("Our reserves are %s, for water (%s) as for food (%s).","Nos réserves sont %s, pour l’eau (%s) comme pour la nourriture (%s).") % [reserve_words(wl),days_words(water),days_words(food)])
	elif fl < wl:
		lines.append(tr2("Reserves are %s for water (%s) but %s for food (%s).","Les réserves sont %s pour l’eau (%s) mais %s pour la nourriture (%s).") % [reserve_words(wl),days_words(water),reserve_words(fl),days_words(food)])
	else:
		lines.append(tr2("Reserves are %s for food (%s) but %s for water (%s).","Les réserves sont %s pour la nourriture (%s) mais %s pour l’eau (%s).") % [reserve_words(fl),days_words(food),reserve_words(wl),days_words(water)])
	var worries: Array = early_warnings()
	if minf(water,food) < 5.0:
		lines.append(tr2("Above all, watch our reserves: below five days, the slightest setback becomes a famine.","Surveillez avant tout nos réserves : sous cinq jours, le moindre accroc devient une disette."))
	elif not worries.is_empty():
		lines.append(tr2("I would also keep an eye on this: %s.","Je garderais aussi un œil sur ceci : %s.") % str(worries[0][0]).to_lower())
	lines.append(tr2("I remain at your service, Leader.","Je reste à votre disposition, "+("ma dirigeante." if female else "mon dirigeant.")))
	return "\n\n".join(lines)

func death_phrase(before: Dictionary, after: Dictionary, total: int) -> String:
	if total <= 0: return ""
	var parts: Array = []
	for cause in after:
		var n: int = int(after[cause])-int(before.get(cause,0))
		if n > 0: parts.append([n,str(cause)])
	parts.sort_custom(func(x,y): return int(x[0]) > int(y[0]))
	if total == 1:
		if parts.is_empty(): return tr2("we mourn one death","nous avons à déplorer un mort")
		return tr2("we mourn one death, a sad victim %s","nous avons à déplorer un mort, une triste victime %s") % death_cause_words(str(parts[0][1]))
	var detail: Array[String] = []
	for x in parts: detail.append(tr2("%d %s","%d %s") % [int(x[0]),death_cause_words(str(x[1]))])
	if detail.is_empty(): return tr2("we mourn %d deaths","nous avons à déplorer %d morts") % total
	return tr2("we mourn %d deaths (%s)","nous avons à déplorer %d morts (%s)") % [total,join_words(detail)]


func death_cause_words(cause: String) -> String:
	match cause:
		"hunger": return tr2("of hunger","de la faim")
		"thirst": return tr2("of thirst","de la soif")
		"mixed": return tr2("of hunger and thirst","de la faim et de la soif")
		"old_age": return tr2("of old age","de la vieillesse")
		"untreated": return tr2("of an untreated illness","d’une maladie mal soignée")
		"burner_assault": return tr2("of the Burners","des Brûleurs")
		"crocheuses": return tr2("of the Crocheuses","des Crocheuses")
		"revolution": return tr2("of the unrest","des troubles")
		"execution": return tr2("of an execution","d’une exécution")
		"rondes", "ronde": return tr2("of the Rondes","des Rondes")
		"root_attack", "root_operation", "root_raid": return tr2("of the Patient Root","de la Racine patiente")
	return tr2("of misfortune","du malheur")

func cause_words(key: String) -> String:
	if key.begins_with("event:"):
		return tr2("your decision on “%s”","votre décision sur « %s »") % event_name(key.substr(6))
	match key:
		"food": return tr2("meals","les repas")
		"health": return tr2("poor health","la mauvaise santé")
		"aspiration": return tr2("our citizens' wishes","les envies de nos concitoyens")
		"tax": return tr2("the tax","l’impôt")
		"militia": return tr2("the militia orders","l’ordre de milice")
		"drugs": return tr2("mycelium water","l’eau de mycélium")
		"tribute": return tr2("the tribute to the Burners","le tribut aux Brûleurs")
		"regime": return tr2("the bastion's identity","l’identité du bastion")
		"revolt": return tr2("the uprising","le soulèvement")
	return tr2("various small things","divers petits riens")

func share_words(f: float) -> String:
	if f >= 0.9: return tr2("almost all our citizens","presque tous nos concitoyens")
	if f >= 0.72: return tr2("nearly three in four","près de trois personnes sur quatre")
	if f >= 0.6: return tr2("nearly two in three","près de deux personnes sur trois")
	if f >= 0.52: return tr2("more than half of them","plus de la moitié d’entre eux")
	if f >= 0.45: return tr2("about half of them","environ la moitié d’entre eux")
	if f >= 0.3: return tr2("one person in three","une personne sur trois")
	return tr2("one person in four","une personne sur quatre")

func reserve_level(days: float) -> int:
	if days >= 10.0: return 3
	if days >= 5.0: return 2
	if days >= 2.0: return 1
	return 0

func reserve_words(level: int) -> String:
	match level:
		3: return tr2("comfortable","largement suffisantes")
		2: return tr2("still high enough","toujours assez hautes")
		1: return tr2("low","faibles")
	return tr2("critical","critiques")

func days_words(days: float) -> String:
	var n: String = management.number(days)
	if days < 5.0: return tr2("only %s days","%s jours seulement") % n
	return tr2("nearly %s days","près de %s jours") % n

func join_words(items: Array) -> String:
	if items.is_empty(): return ""
	if items.size() == 1: return str(items[0])
	var head: Array = items.slice(0,items.size()-1)
	return ", ".join(head.map(func(x): return str(x)))+tr2(" and "," et ")+str(items[-1])


# What a resident lacks right now (readability, 2026-12-14).
func person_worries(p: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not p.get("alive",false) or str(p.get("presence","resident")) != "resident": return out
	if str(p.get("home_id","")) == "": out.append(tr2("no home","sans logement"))
	if int(p.get("satiety",100)) < 30: out.append(tr2("hungry","faim"))
	if int(p.get("hydration",100)) < 30: out.append(tr2("thirsty","soif"))
	if int(p.get("health",100)) < 50: out.append(tr2("poor health","mauvaise santé"))
	if int(p.get("energy",100)) < 15: out.append(tr2("exhausted","épuisement"))
	if int(p.get("age",0)) >= 18 and str(p.get("work_id","")) == "" and str(p.get("occupation_id","")) == "unemployed": out.append(tr2("no work","sans travail"))
	var a: Dictionary = p.get("aspiration",{})
	match str(a.get("last_status","")):
		"unavailable": out.append(tr2("cannot find what they want in the bastion","ne trouve pas ce qu’il désire dans le bastion"))
		"cash": out.append(tr2("saving up for a wish","économise pour une envie"))
	if int(p.get("support",50)) < 30: out.append(tr2("hostile to the leader","hostile au dirigeant"))
	return out

# Why support moved over the last week (readability, 2026-12-14): the causes recorded
# by simulation/support.gd, in points per adult, largest first.
func support_tooltip() -> String:
	var causes: Array = Simulation.Support.bastion_causes(sim.state,7)
	var lines: Array[String] = [tr2("Support: the last 7 days, in points per adult","Soutien : les 7 derniers jours, en points par adulte")]
	if causes.is_empty():
		lines.append(tr2("Nothing has moved it yet.","Rien ne l’a encore fait bouger."))
	for row in causes.slice(0,8):
		lines.append("%s  %s" % [signed(float(row[1])),support_cause_label(str(row[0]))])
	return "\n".join(lines)

func support_cause_label(key: String) -> String:
	if key.begins_with("event:"):
		return tr2("Decision: ","Décision : ")+event_name(key.substr(6))
	match key:
		"food": return tr2("Meals (full or missing)","Repas (complets ou manqués)")
		"health": return tr2("Poor health","Mauvaise santé")
		"aspiration": return tr2("Wishes fulfilled or thwarted","Envies satisfaites ou contrariées")
		"tax": return tr2("Income tax","Impôt sur le revenu")
		"militia": return tr2("Militia orders","Ordre de milice")
		"drugs": return tr2("Mycelium water","Eau de mycélium")
		"tribute": return tr2("Tribute to the Burners","Tribut aux Brûleurs")
		"regime": return tr2("The bastion's identity","Identité du bastion")
		"revolt": return tr2("Uprising","Soulèvement")
	return tr2("Other","Autre")

func event_name(id: String) -> String:
	return Simulation.Events.say(Simulation.Events.texts().events.get(id,{}).get("title",{}),language)

func journal_entry(entry: Dictionary) -> String:
	var data: Dictionary = entry.data
	match str(entry.kind):
		"start": return tr2("A new bastion: %d inhabitants.","Un nouveau bastion : %d habitants.") % int(data.population)
		"ration": return tr2("Public rations: %d %% → %d %%.","Rations publiques : %d %% → %d %%.") % [int(data.old)*25,int(data.new)*25]
		"death": return tr2("Death: ","Décès : ")+str(data.get("name",data.get("id","")))
		"birth": return tr2("Birth: ","Naissance : ")+str(data.get("name",data.get("id","")))
		"immigration": return tr2("%d new arrivals at the gate.","%d arrivées à la Porte.") % int(data.get("count",0))
		"day": return tr2("Daily balance: %d alive, support %d %%, food %.1f portions.","Bilan : %d vivants, soutien %d %%, vivres %.1f portions.") % [int(data.alive),int(data.support),float(data.food)/4.0]
		"event": return event_name(str(data.get("id","")))
		"event_decision":
			return tr2("Decision made · %s","Décision prise · %s") % event_name(str(data.get("event","")))
		"creature_discovered":
			return tr2("New encyclopedia entry · %s","Nouvelle fiche dans l’encyclopédie · %s") % EncyclopediaCatalog.local(EncyclopediaCatalog.creature(str(data.get("creature",""))).get("names",{}),language)
		"event_outcome":
			return tr2("Outcome reported · %s","Résultat consigné · %s") % event_name(str(data.get("event","")))
		"research_done":
			return tr2("Discovery · %s","Découverte · %s") % management.research_name(str(data.get("id","")))
		"research_chosen":
			return tr2("Research started · %s","Recherche lancée · %s") % management.research_name(str(data.get("id",""))) if str(data.get("id","")) != "" else tr2("Research paused","Recherche en pause")
		"research_plans":
			return tr2("Plans brought back by an expedition · +%d research points","Plans rapportés par une expédition · +%d points de recherche") % int(data.get("points",0))
		"construction_started", "upgrade_started":
			return tr2("Work started · %s","Travaux commencés · %s") % evolution_art.name_for(str(data.get("definition_id","")),int(data.get("level",1)),language)
		"expedition_return":
			return tr2("Expedition returned · %s · %s","Retour d’expédition · %s · %s") % [expedition_mission_name(str(data.get("mission",""))),expedition_result(data)]
		"promise_kept":
			return tr2("Commitment fulfilled","Engagement tenu")
		"promise_broken":
			return tr2("Commitment expired","Engagement arrivé à échéance")
		"defeat": return tr2("The leader has lost power. The run is over.","Le dirigeant a perdu le pouvoir. La partie est terminée.")
		"burner_visit": return tr2("Visit from the Burners.","Visite des Brûleurs.")
		"burner_refused": return tr2("The Council refuses the tribute.","Le Conseil refuse le tribut.")
		"burner_tribute": return tr2("The Burners collect the tribute.","Les Brûleurs emportent le tribut.")
		"burner_assault": return tr2("The Burners attack.","Les Brûleurs donnent l’assaut.")
		_: return management.transaction_name(str(entry.kind))

func check_invariants() -> void:
	var issues: Array[String] = sim.errors()
	management.summary("debug_check",tr2("The current state passed the invariant check.","L’état actuel respecte les invariants.") if issues.is_empty() else "\n".join(issues))
	update_debug()

# DEBUG only: a button beside the Encyclopedia starts or ends an ash storm.
func update_debug_storm_button() -> void:
	if not is_instance_valid(debug_storm_button): return
	var shown: bool = sim != null and sim.is_debug()
	if debug_storm_button.visible != shown:
		debug_storm_button.visible = shown
		adapt_layout()
	if not shown: return
	var active: bool = Simulation.Events.ash_storm_active(sim.state)
	debug_storm_button.text = tr2("End the storm","Arrêter la tempête") if active else tr2("Ash storm","Tempête de cendre")
	debug_storm_button.tooltip_text = tr2("DEBUG · starts an ash storm for %d hours, or ends the one under way.","DEBUG · lance une tempête de cendre de %d heures, ou arrête celle en cours.") % Simulation.Events.ASH_STORM_HOURS

func toggle_debug_storm() -> void:
	if sim == null or not sim.is_debug(): return
	sim.debug_toggle_ash_storm()
	refresh()

func update_debug() -> void:
	management.update_diagnostics()

func begin_world_contract() -> void:
	close_details()
	set_view_mode(0)

func open_expedition_contract(coord: Vector2i) -> void:
	expedition_panel.show()
	update_menu_buttons()
	expedition_refresh = Callable()
	expedition_coord = coord
	clear_controls(expedition_content)
	clear_controls(expedition_footer)
	var column := expedition_content
	var cell: Dictionary = sim.state.get("region",{}).get(Simulation.Region.key(coord),{})
	if coord == Vector2i.ZERO or cell.is_empty():
		column.add_child(make_label(tr2("Select a destination on the world map.","Sélectionner une destination sur la carte mondiale.")))
		return
	var known: bool = int(cell.get("visited",-1)) >= 0
	var terrain: String = str(cell.get("terrain","unknown")) if known else "unknown"
	if terrain in Simulation.Region.SETTLEMENTS:
		var market: Dictionary = ExternalMarket.ensure(sim.state)
		for index in market.partners.size():
			var partner: Dictionary = market.partners[index]
			if coord == Vector2i(int(partner.coord[0]),int(partner.coord[1])):
				build_partner_offer(column,index)
				return
		BastionUI.heading(column,tr2("Burner bastion","Bastion des Brûleurs"),23)
		BastionUI.label(column,tr2("The Burners do not trade.","Les Brûleurs ne commercent pas."))
		return
	BastionUI.heading(column,WorldMap.terrain_name(terrain,language),23)
	var report_label := BastionUI.label(column,"",14,MUTED)
	var contract := BastionUI.card(column,tr2("Prepare an expedition","Préparer une expédition"))
	var mission := OptionButton.new()
	var mission_ids: Array = Simulation.Expeditions.missions_for(sim,coord)
	for id in mission_ids: mission.add_item(expedition_mission_name(str(id)))
	BastionUI.label(contract,tr2("Mission type","Type de mission"),13,ACCENT)
	contract.add_child(mission)
	var choices: Dictionary = {}
	if known:
		BastionUI.label(contract,tr2("Resource priorities","Ressources prioritaires"),13,ACCENT)
		var flow := hflow(contract)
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
	var staffing := BastionUI.row(contract)
	var team := BastionUI.column(staffing)
	BastionUI.label(team,tr2("Team size","Effectif"),13,ACCENT)
	team.add_child(count)
	var rank := OptionButton.new()
	rank.fit_to_longest_item = false
	rank.clip_text = true
	var ranks_en := ["Beginner","Apprentice","Confirmed","Expert","Master","Absolute master"]
	var ranks_fr := ["Débutant","Apprenti","Confirmé","Expert","Maître","Maître absolu"]
	for i in ranks_en.size():
		rank.add_item(tr2(ranks_en[i],ranks_fr[i]))
	var qualification := BastionUI.column(staffing,1.3)
	BastionUI.label(qualification,tr2("Preferred rank","Niveau privilégié"),13,ACCENT)
	qualification.add_child(rank)
	var totals := BastionUI.row(contract)
	var budget_label := BastionUI.metric(totals,tr2("Budget","Budget"))
	var chance_label := BastionUI.metric(totals,tr2("Success","Réussite"))
	var capacity_label := BastionUI.metric(totals,tr2("Available","Disponibles"))
	var estimate := BastionUI.label(contract,"",14,MUTED)
	var advice := Button.new()
	advice.clip_text = true
	contract.add_child(advice)
	var feedback := BastionUI.label(contract,"",14,BastionUI.WARN)
	var buttons := expedition_footer
	var launch := Button.new()
	launch.text = tr2("Launch expedition","Lancer l’expédition")
	buttons.add_child(launch)
	FrontStyle.primary(launch)
	BastionUI.button(buttons,tr2("Open register","Ouvrir le registre"),open_tab.bind(7))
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
		var risk_en := ["—","Very low","Low","Moderate","High","Very high","Extreme"]
		var risk_fr := ["—","Très faible","Faible","Modérée","Élevée","Très élevée","Extrême"]
		var labels := []
		for i in risk_en.size():
			labels.append(tr2(risk_en[i],risk_fr[i]))
		lines.append(tr2("Danger: ","Danger : ")+(str(labels[clampi(int(current.get("reported_danger",0)),0,6)]) if known and age<=60 else tr2("Unknown","Inconnu")))
		lines.append(tr2("Round trip: ","Aller-retour : ")+str(sim.region_model.hex_distance(coord)*6)+" h")
		report_label.tooltip_text = "\n".join(lines)
		report_label.text = " · ".join(lines.slice(maxi(0,lines.size()-3)))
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
		budget_label.text = "%d %s" % [q.cost,tr2("tokens","jetons")]
		chance_label.text = "%d %%" % roundi(q.chance*100)
		capacity_label.text = str(available)
		estimate.text = tr2("%d explorers · %d unemployed candidates.","%d explorateurs · %d candidats sans emploi.") % [pool.size()-unemployed,unemployed]
		estimate.text += "\n"+tr2("Total duration: ","Durée totale : ")+str(sim.region_model.hex_distance(coord)*6+Simulation.Expeditions.duration_extra(m))+" h"
		if m == "rondes":
			var min_age: int = Simulation.Expeditions.rondes_min_age(sim.state)
			estimate.text += "\n"+tr2("Young cutters aged %d to 19. Fatal accident risk per trip: %.1f %% at %d, %.1f %% at 19 (heavier steps wake the fungus).","Jeunes coupeurs de %d à 19 ans. Risque d'accident mortel par sortie : %.1f %% à %d ans, %.1f %% à 19 ans (les pas plus lourds réveillent le champignon).") % [min_age,Simulation.Expeditions.rondes_risk(min_age)*100,min_age,Simulation.Expeditions.rondes_risk(19)*100]
		estimate.text += "\n"+tr2("Estimated loot (75% load): ","Butin estimé (75 % de charge) : ")+("%.1f" % q.value if known else tr2("Unknown","Inconnu"))
		for key in priorities:
			if key != "R16" and sim.ledger.room(key) < int(q.count*15*(1 if key=="R06.raw" else 1000)):
				estimate.text += "\n"+tr2("Possible storage overflow: ","Risque de stockage saturé : ")+sim.catalog.label("resources",key,language)
		if m!="scout" and q.value<=q.cost: estimate.text += "\n"+tr2("Warning: estimated value does not cover pay.","Attention : butin estimé insuffisant.")
		var yard: Dictionary = sim.agents.building_for("B20")
		var dispatch: Dictionary = sim.state.expeditions
		var limit: bool = not yard.is_empty() and int(dispatch.get("day",-1)) == sim.day() and int(dispatch.get("launched",0)) >= int(yard.level)
		var unavailable: bool = yard.is_empty() or int(yard.get("closed_until",0)) > sim.day()
		launch.disabled = unavailable or limit or available == 0 or q.count != int(count.value) or sim.economy.balance("public") < q.cost*100 or sim.state.status != "active"
		if unavailable: estimate.text += "\n"+tr2("An open expedition yard is required.","Il faut une cour des expéditions en service.")
		if limit: estimate.text += "\n"+tr2("Daily departures reached.","Nombre de départs du jour atteint.")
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


func build_partner_offer(parent: Node, index: int) -> void:
	var market: Dictionary = ExternalMarket.ensure(sim.state)
	var partner: Dictionary = market.partners[index]
	BastionUI.heading(parent,str(partner.name),25)
	var facts := BastionUI.row(parent)
	var trust := BastionUI.metric(facts,tr2("Trust","Confiance"))
	var journey := BastionUI.metric(facts,tr2("Journey","Trajet"))
	var risk := BastionUI.metric(facts,tr2("Risk","Risque"))
	var situation := BastionUI.label(parent,"",14)
	var data := BastionUI.card(parent,tr2("Current offers","Offres en cours"))
	var renewal := BastionUI.label(data,"",13,MUTED)
	var table := BastionUI.table(data,[tr2("Goods per lot","Biens par lot"),tr2("Lots","Lots"),tr2("Price","Prix")],220)
	BastionUI.label(parent,tr2("The Council orders through the trading post.","Le Conseil passe ses commandes par le comptoir."),14,MUTED)
	BastionUI.button(expedition_footer,tr2("Open caravans","Voir les caravanes"),management.open_economy.bind(2),true)
	expedition_refresh = func():
		var current: Dictionary = ExternalMarket.ensure(sim.state).partners[index]
		trust.text = "%d / 100" % int(current.trust)
		journey.text = "%d %s" % [ExternalMarket.travel_days(current),tr2("days","jours")]
		risk.text = "%d %%" % ExternalMarket.risk(current)
		situation.text = tr2("Situation: %s · pacts: %s","Situation : %s · pactes : %s") % [Simulation.PartnerLife.situation(sim.state,index,Simulation.Intel.knowledge(sim.state,"partner%d" % index),language),Simulation.PartnerLife.pact_names(current,language)]
		renewal.text = tr2("No trade with this bastion for now.","Pas de commerce avec ce bastion pour l’instant.") if ExternalMarket.closed(current) else tr2("Offer renewal: day %d","Renouvellement des offres : jour %d") % (int(current.next)+1)
		var goods: Array = []
		for key in current.goods:
			var offer: Dictionary = current.offer.get(key,{})
			if offer.is_empty(): continue
			goods.append([key,trade_amount(str(key),int(ExternalMarket.GOODS[key].unit)),int(offer.lots),management.money(int(offer.price))])
		BastionUI.fill(table,goods)
	expedition_refresh.call()

func expedition_mission_name(mission: String) -> String:
	match mission:
		"scout": return tr2("Scout","Reconnaissance")
		"harvest": return tr2("Harvest","Récolte")
		"dig": return tr2("Dig","Fouille")
		"rondes": return tr2("Ronde harvest (young)","Collecte de Rondes (jeunes)")
	return mission

func update_expedition_log() -> void:
	management.update_expeditions()

func expedition_result(report: Dictionary) -> String:
	var outcome: String = str(report.get("outcome",""))
	match outcome:
		"success": return tr2("Success","Réussite")
		"exceptional": return tr2("Exceptional result","Résultat exceptionnel")
		"partial": return tr2("Partial success","Réussite partielle")
		"poor": return tr2("Poor result","Résultat médiocre")
		"catastrophe": return tr2("Disaster","Catastrophe")
		"failure": return tr2("Failure","Échec")
		_: return tr2("Success","Réussite") if report.get("success",false) else tr2("Failure","Échec")

func open_storage_policy() -> void:
	if sim.state.status != "active":
		return
	var body := open_action(tr2("Storage allocation","Répartition de l’entrepôt"),tr2("Apply allocation","Appliquer la répartition"),true)
	BastionUI.label(body,tr2("Assign the shared capacity. Water and ready meals use separate stores.","Répartissez la capacité commune. L’eau et les repas prêts ont leurs propres réserves."))
	var columns := BastionUI.row(body)
	var groups := [BastionUI.card(BastionUI.column(columns)),BastionUI.card(BastionUI.column(columns))]
	for group in groups:
		group.add_theme_constant_override("separation",3)
	var allocation: Dictionary = sim.ledger.storage_policy()
	var fields: Dictionary = {}
	var index := 0
	for key in allocation:
		var group: int = 0 if index < ceili(float(allocation.size())/2.0) else 1
		var row := BastionUI.row(groups[group])
		BastionUI.label(row,management.resource_name(str(key)),14)
		var field := SpinBox.new()
		field.max_value = 100
		field.value = int(allocation[key])
		field.suffix = "%"
		row.add_child(field)
		fields[key] = field
		index += 1
	var status := BastionUI.label(body,"",14)
	var update := func():
		var total := 0
		for key in fields: total += int(fields[key].value)
		status.text = tr2("%d / 100 %% allocated","%d / 100 %% répartis") % total
		status.modulate = BastionUI.GOOD if total == 100 else BastionUI.WARN
		action_commit.disabled = total != 100
	for key in fields:
		fields[key].value_changed.connect(func(_value): update.call())
	action_callback = func():
		var policy: Dictionary = {}
		for key in fields: policy[key] = int(fields[key].value)
		if sim.ledger.set_storage_policy(policy): refresh(false)
	update.call()
