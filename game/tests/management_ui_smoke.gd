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
	check(sim.economy.balance("public") == funds,"selecting a choice does not apply its effects")
	main.event_confirm.pressed.emit()
	check(Sim.Events.pending(sim).is_empty() and sim.economy.balance("public") == funds-1000,"confirmation applies the real decision")
	check(main.event_panel.visible and main.event_body.is_visible_in_tree(),"decision result appears")
	main.close_event_outcome()
	check(not main.event_panel.visible,"result can be dismissed")
	sim.lose_power("burners")
	main.refresh(false)
	check(main.defeat_panel.visible and main.speed == 0,"defeat report pauses the game")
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
	main.choose_event("reports")
	await process_frame
	check(not main.event_panel.visible and main.side_panel.visible and main.tabs.current_tab == 0,"the welcome leads to the reports")
	main.queue_free()
	await process_frame
	finish()
