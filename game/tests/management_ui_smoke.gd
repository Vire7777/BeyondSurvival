extends "res://tests/test_base.gd"

const Sim = preload("res://simulation/simulation.gd")
const UI = preload("res://presentation/bastion_ui.gd")

func run_test() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	await process_frame
	var sim := Sim.new()
	var started := sim.new_game(2026,{"mode":"sandbox","population":50,"difficulty":"normal"})
	sim.command_event_choice("walk") # the first morning's welcome letter is read
	check(started,"new sandbox")
	if not started:
		finish()
		return
	main.enter_game(sim)
	await process_frame
	check(main.metrics.size() == 10 and main.metrics["R01"].text.ends_with(" u"),"material stocks shown in useful units")
	check(main.metrics.water.text.ends_with("jours") and main.resource_details.water.text.ends_with(" L"),"reserve days and actual litres visible together")
	check(main.city_label.text == sim.state.map.name,"masthead retains bastion name")
	check(main.alerts_panel.size.y <= 170,"compact alerts")
	main.management.open_economy(0)
	check(main.side_panel.visible and main.tabs.current_tab == 5,"stocks shortcut opens economy")
	check(UI.selection(main.management.tables.stocks) == Sim.WATER,"water selected first")
	await process_frame
	var detail := main.side_panel.get_global_rect() as Rect2
	var resources := main.resources_panel.get_global_rect() as Rect2
	var dock := main.bottom_panel.get_global_rect() as Rect2
	check(is_equal_approx(detail.position.x,resources.position.x) and is_equal_approx(detail.end.x,resources.end.x),"management spans the same width as the resource HUD")
	check(detail.position.y >= resources.end.y and detail.end.y <= dock.position.y,"management fits between the resource HUD and dock")
	check(not main.map_navigation.is_visible_in_tree(),"management leaves only the HUD and dock above the map")
	main.open_storage_policy()
	await process_frame
	check(main.action_panel.visible and main.action_commit.is_visible_in_tree(),"storage confirmation stays visible")
	check(main.get_global_rect().encloses(main.action_commit.get_global_rect()),"storage confirmation fits viewport")
	var inputs: Array[Node] = main.action_body.find_children("*","SpinBox",true,false)
	check(inputs.size() == sim.ledger.storage_policy().size(),"every allocation is editable")
	if inputs.size() < 2:
		finish()
		return
	var first: int = int(inputs[0].value)
	inputs[0].value += 1
	check(main.action_commit.disabled,"allocation above 100 cannot be committed")
	inputs[1].value -= 1
	check(not main.action_commit.disabled,"valid allocation can be committed")
	main.action_commit.pressed.emit()
	check(not main.action_panel.visible and int(sim.ledger.storage_policy().values()[0]) == first+1,"allocation flows through the ledger")
	main.open_destination(Vector2i(1,0))
	await process_frame
	check(main.expedition_panel.visible and not main.expedition_panel.get_global_rect().intersects(main.map_navigation.get_global_rect()),"regional controls leave expedition actions clear")
	var free_plot := ""
	for parcel in sim.state.map.parcels:
		if sim.can_construct_at("B06",str(parcel.id)):
			free_plot = str(parcel.id)
			break
	check(free_plot != "","construction fixture has an accessible parcel")
	if free_plot != "":
		main.set_view_mode(1)
		main.select_parcel(free_plot)
		check(main.parcel_panel.visible and not main.side_panel.visible,"plan shows a contextual parcel card")
		main.open_tab(4)
		main.choose_blueprint("B06")
		main.place_preview_button.pressed.emit()
		var built: Dictionary = sim.agents.building_by_id(main.selected_building)
		check(not built.is_empty() and str(built.parcel_id) == free_plot and built.has("site"),"catalogue opens a real site on the selected parcel")
		if not built.is_empty():
			check_construction_art(main.map_view,built)
			main.open_tab(0)
			UI.activate(main.management.overview_pages,1)
			UI.select(main.management.tables.promises,"site:"+str(built.id))
			main.management.refresh_promise_detail()
			check(main.management.actions.promise.is_visible_in_tree(),"construction site has a contextual commitment link")
			main.management.actions.promise.pressed.emit()
			check(main.tabs.current_tab == 4 and main.selected_building == built.id,"commitment link reopens the exact building")
			main.open_tab(2)
			for key in main.management.journal_facts:
				var fact: Dictionary = main.management.journal_facts[key]
				if fact.kind == "construction_started" and fact.data.id == built.id:
					UI.select(main.management.tables.journal,str(key))
					break
			main.management.refresh_journal_detail()
			check(main.management.actions.journal.is_visible_in_tree(),"construction journal has a contextual link")
			main.management.actions.journal.pressed.emit()
			check(main.tabs.current_tab == 4 and main.selected_building == built.id,"journal link reopens the exact construction site")
			check(main.site_crew.is_visible_in_tree() and not main.building_label.is_visible_in_tree(),"construction controls appear on the default building page")
			UI.activate(main.building_detail_pages,1)
			check(main.building_label.is_visible_in_tree() and main.building_label.text.contains("En chantier"),"building report exposes the construction progress")
			main.select_building(str(built.id))
			check(main.site_crew.is_visible_in_tree(),"selecting a building returns to its operations")
	main.open_tab(3)
	main.check_invariants()
	check(main.management.summaries.debug_check.is_visible_in_tree() and main.management.summaries.debug_check.text.contains("respecte les invariants"),"diagnostic result appears on its own screen")
	check(main.management.tables.debug_stocks.get_root().get_child_count() == sim.state.stocks.size(),"diagnostics expose one reconciliation row per stock")
	var funds: int = sim.economy.balance("public")
	Sim.Events.open(sim,"hum_fast",sim.day()-1,Sim.Events.rng_for(sim,"management_ui_smoke"))
	Sim.Events.pending(sim).data.roll = 1.0
	main.refresh(false)
	check(main.event_panel.visible and main.event_confirm.disabled,"event requires a selected choice")
	var tick: int = int(sim.state.tick)
	main.manual_step(3)
	check(int(sim.state.tick) == tick,"time cannot step through a pending decision")
	main.ask_event_advice()
	check(main.event_advice_table.visible and main.event_advice_table.get_root().get_child_count() == 6,"six councillors shown in advice")
	check(main.event_majority.visible and main.event_majority.text.contains("sur 6"),"council advice includes the vote tally")
	var opinion: TreeItem = main.event_advice_table.get_selected()
	check(opinion != null and main.event_advice.text.contains(opinion.get_text(2)),"default council opinion shows its full reason")
	main.event_advice_shown = false
	main.select_event_choice("walls")
	var decision_height: float = main.event_panel.size.y
	check(sim.economy.balance("public") == funds,"selecting a choice does not apply its effects")
	main.event_confirm.pressed.emit()
	check(Sim.Events.pending(sim).is_empty() and sim.economy.balance("public") == funds-1000,"confirmation applies the real decision")
	check(main.event_panel.visible and main.event_body.is_visible_in_tree(),"decision result appears")
	check(not main.event_options.is_visible_in_tree(),"result hides the decision section")
	await process_frame
	await process_frame
	check(main.event_panel.size.y < decision_height,"a short result uses a compact report")
	main.close_event_outcome()
	check(not main.event_panel.visible,"result can be dismissed")
	# Intelligence page: every target listed, advisor trust hidden without informants.
	main.management.open_politics(6)
	main.management.update_intel()
	check(main.management.tables.intel.get_root().get_child_count() == main.sim.Intel.targets(main.sim.state).size(),"the intelligence page lists every target")
	check(main.management.advisor_trust_text(main.sim.state.council.advisors[0]) in ["unknown","inconnue"],"advisor trust is hidden without informants")
	main.sim.state.intel.knowledge.council = 80.0
	check(main.management.advisor_trust_text(main.sim.state.council.advisors[0]).ends_with("/ 100"),"informants reveal the advisors' trust")
	main.sim.state.intel.knowledge.council = 0.0
	sim.lose_power("burners")
	main.refresh(false)
	check(main.defeat_panel.visible and main.speed == 0,"defeat report pauses the game")
	check(main.defeat_title.text == "Les Brûleurs ont pris le bastion" or main.defeat_title.text == "The Burners took the bastion","the end screen names who took the bastion")
	check(main.defeat_story.text.length() > 120 and not "{" in main.defeat_story.text,"the end screen tells the fall")
	check(("Règne de" in main.defeat_report.text or "Reign of" in main.defeat_report.text) and main.defeat_report.text.count("\n") >= 6,"the end screen sums up the reign")
	# A new bastion opens on the town with every screen closed.
	main.defeat_dismissed = true
	main.defeat_panel.hide()
	main.show_tab(4)
	UI.activate(main.management.building_pages,2)
	main.management.open_politics(4)
	main.set_view_mode(1)
	check(main.side_panel.visible,"a management screen is open before the new game")
	var next := Sim.new()
	next.new_game(2027,{"mode":"sandbox","population":50,"difficulty":"normal"})
	main.enter_game(next)
	await process_frame
	check(not main.side_panel.visible and not main.settings_panel.visible and not main.action_panel.visible,"a new game opens with every panel closed")
	check(main.view_mode == 2 and main.tabs.current_tab == 0 and main.selected_building == "","a new game opens on the town view")
	check(int(main.management.building_pages.get_meta("page")) == 0 and int(main.management.politics_pages.get_meta("page")) == 0,"management screens return to their first section")
	# The first morning: the welcome letter is shown, and "the reports" opens the overview.
	main.refresh(false)
	await process_frame
	check(main.event_panel.visible and str(Sim.Events.pending(next).get("id","")) == "welcome","a new game opens on the welcome letter")
	var letter: ScrollContainer = main.event_letter_scroll
	check(letter.scroll_vertical == 0,"the welcome letter opens at the top")
	var original_letter: String = main.event_body.text
	main.event_body.text = (original_letter + "\n\n").repeat(3)
	await process_frame
	await process_frame
	var letter_top: float = main.event_body.global_position.y
	var choices_rect: Rect2 = main.event_choices.get_global_rect()
	var confirm_rect: Rect2 = main.event_confirm.get_global_rect()
	check(choices_rect.position.y >= letter.get_global_rect().end.y and main.get_global_rect().encloses(confirm_rect),"choices and confirmation are visible below the letter")
	letter.scroll_vertical = int(letter.get_v_scroll_bar().max_value)
	await process_frame
	check(letter.scroll_vertical > 0 and main.event_body.global_position.y < letter_top,"a long letter can scroll")
	check(choices_rect.is_equal_approx(main.event_choices.get_global_rect()) and confirm_rect.is_equal_approx(main.event_confirm.get_global_rect()),"scrolling moves only the letter, leaving decisions in place")
	main.choose_event("reports")
	await process_frame
	check(not main.event_panel.visible and main.side_panel.visible and main.tabs.current_tab == 0,"the welcome leads to the reports")
	main.queue_free()
	await process_frame
	finish()

func check_construction_art(view, building: Dictionary) -> void:
	var sample := building.duplicate(true)
	var forge := {"id":"forge_reference","definition_id":"B12","level":1}
	var forge_rect: Rect2 = view.building_rect(Vector2.ZERO,forge)
	var forge_ground: Dictionary = view.tier_art_data(forge)
	var forge_width: float = float(forge_ground.ground_width_px)*forge_rect.size.x/view.current_building_texture(forge).get_width()
	sample.site.work = 30
	for phase in [[0,1],[9,1],[10,2],[19,2],[20,3],[29,3]]:
		sample.site.done = phase[0]
		var texture: Texture2D = view.current_building_texture(sample)
		check(texture.resource_path.ends_with("/site_%d.png" % phase[1]),"construction art changes at the third (%d / 30)" % phase[0])
		var ground: Dictionary = view.tier_art_data(sample)
		var rect: Rect2 = view.building_rect(Vector2.ZERO,sample)
		var scale := rect.size.x/texture.get_width()
		var anchor := rect.position+Vector2(ground.ground_anchor_px[0],ground.ground_anchor_px[1])*scale
		check(anchor.is_zero_approx() and is_equal_approx(float(ground.ground_width_px)*scale,forge_width),"construction stays on the Forge footprint")
	sample.erase("site")
	var finished: Texture2D = view.current_building_texture(sample)
	check(finished.resource_path.ends_with("/b06_l1.png"),"finishing construction displays the completed building")
	sample.upgrade = {"to":2,"work":30,"done":15}
	var scaffold: Rect2 = view.upgrade_rect(Vector2.ZERO,sample)
	check(scaffold.has_area() and view.current_building_texture(sample) == finished,"improvements keep the current building under the scaffold")
	check(view.upgrade_mask.get_pixel(250,40).a == 0.0,"the scaffold has transparent openings")
