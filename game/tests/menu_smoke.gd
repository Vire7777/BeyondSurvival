extends "res://tests/test_base.gd"

var problems: int = 0

func run_test() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		problems += 1
		printerr("FAIL ",message)

func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	check(is_instance_valid(main.startup_menu),"title")
	# Every page puts a small "‹ back" in the footer, as on the bastion setup (2026-12-15).
	for page in [main.show_modes,main.show_scenarios,main.show_start_settings,main.show_credits]:
		page.call()
		check(main.menu_footer.find_child("MenuBack",true,false) != null,"small back button in the footer")
		check(main.menu_footer.find_child("FrontVersion",true,false) == null,"no version number on sub-menus")
		var stray := false
		for c in main.menu_column.get_children():
			if c is Button and (c.text.contains("←") or c.text.contains("‹")): stray = true
		check(not stray,"no big back button left in the page")
	main.show_scenario_brief("S01")
	check(main.menu_footer.find_child("MenuBack",true,false) != null,"scenario brief: back in the footer")
	check(main.menu_footer.find_child("FrontVersion",true,false) == null,"scenario brief: no version number")
	main.show_modes()
	main.begin_sandbox()
	main.setup_name.text = "Test Bastion"
	main.setup_seed.text = "not a seed"
	main.advance_setup()
	check(not main.menu_error.text.is_empty(),"seed validation")
	main.setup_seed.text = "1234"
	main.advance_setup()
	main.setup_leader.text = "Test Leader"
	main.setup_age.value = 42
	main.remember_leader()
	main.show_setup()
	check(main.setup_name.text == "Test Bastion" and main.setup_seed.text == "1234","back navigation preserves bastion")
	main.advance_setup()
	check(main.setup_leader.text == "Test Leader" and main.setup_age.value == 42,"back navigation preserves leader")
	main.show_scenarios()
	check(main.SCENARIOS.size() == 15 and main.Simulation.Scenario.all().size() == 15,"scenario catalogue: all fifteen playable")
	var scenario_titles := {"en":"The announced war","fr":"La Guerre annoncée","hu":"A bejelentett háború","es":"La guerra anunciada"}
	for lang in scenario_titles:
		main.language = lang
		main.show_scenarios()
		var intro: Label = main.menu_column.get_child(0)
		var first: Button = main.menu_column.get_child(1)
		check(first.text.contains(scenario_titles[lang]),"scenario title in "+lang)
		if lang == "hu":
			check(intro.text.begins_with("Minden forgatókönyv"),"scenario archive introduction in Hungarian")
		if lang == "es":
			check(intro.text.begins_with("Cada escenario"),"scenario archive introduction in Spanish")
		main.show_scenario_brief("S01")
		if lang in ["hu","es"]:
			var pitch: Label = main.menu_column.get_child(0)
			var source: Dictionary = main.Simulation.Scenario.find("S01").pitch
			check(pitch.text != source.en and pitch.text != source.fr,"scenario pitch in "+lang)
	main.show_scenario_brief("S01")
	main.begin_scenario("S01")
	check(not main.setup_seed.editable and main.setup_population.disabled,"scenario seed and population locked")
	main.setup_seed.text = "5"
	main.advance_setup()
	check(main.setup_draft.seed == "3101","scenario locks authoritative")
	main.show_start_menu()
	for lang in ["hu","es","fr","en"]:
		main.language = lang
		main.show_encyclopedia()
		await process_frame
		var enc = main.encyclopedia_overlay
		for cat in range(1,8):
			enc.select_category(cat)
			await process_frame
			check(enc.shown.size() > 0,"category "+str(cat))
			if cat == 5:
				check(enc.shown.size() == 71,"39 professions and 32 skills")
				for i in range(enc.shown.size()):
					enc.show_entry(i)
					await process_frame
				enc.group_filter.select(2)
				enc.refresh_list()
				check(enc.shown.size() == 32,"skills filter")
			if cat == 6:
				check(enc.shown.size() == 45,"45 building records")
				for i in range(enc.shown.size()):
					enc.show_entry(i)
					await process_frame
					check(enc.detail.size.x <= enc.scroll.size.x+1,"building detail width "+str(enc.shown[i].title)+" "+str(enc.detail.size.x)+"/"+str(enc.scroll.size.x))
				enc.group_filter.select(1)
				enc.refresh_list()
				check(enc.shown.size() == 2,"housing filter")
				enc.query.text = "zzzzzz"
				enc.refresh_list()
				check(enc.shown.is_empty(),"empty query")
		enc.closed.emit()
		await process_frame
	main.begin_sandbox()
	main.setup_seed.text = "1234"
	main.setup_name.text = "Test Bastion"
	main.setup_population.select(main.setup_population.get_item_index(100))
	main.setup_difficulty.select(2)
	main.advance_setup()
	main.setup_back_to_bastion()
	check(main.setup_population.get_selected_id() == 100,"population selection preserved")
	check(main.setup_difficulty.get_selected_metadata() == "hard","difficulty selection preserved")
	main.advance_setup()
	main.setup_leader.text = "Test Leader"
	main.start_configured_game()
	await process_frame
	check(main.sim.state.get("game_setup",{}).get("leader_name") == "Test Leader","start game identity")
	check(main.sim.state.get("game_setup",{}).get("bastion_name") == "Test Bastion","start game bastion")
	check(main.sim.state.residents.size() == 100,"population")
	check(main.sim.state.game_setup.difficulty == "hard","difficulty sent to generation")
	check(int(main.sim.state.initial_stocks["R05.portion"]) == 1800,"difficulty changes initial stocks")
	main.return_to_setup()
	main.begin_scenario("S01")
	main.advance_setup()
	main.start_configured_game()
	await process_frame
	check(main.sim.state.get("game_setup",{}).get("scenario_id") == "S01","scenario metadata")
	check(main.sim.state.seed == "3101","scenario seed")
	check(str(main.sim.Events.pending(main.sim).get("id","")) == "scenario_letter","scenario opens on its briefing")
	main.refresh_event()
	check(main.event_title.text != "" and main.event_body.text.length() > 200,"the briefing letter is shown")
	var original_briefing: String = main.event_body.text
	for language_and_title in [["hu","Üzenet a kapura szegezve"],["es","Un mensaje clavado en la puerta"]]:
		main.set_game_language(language_and_title[0])
		await process_frame
		check(main.event_title.text == language_and_title[1] and main.event_body.text != original_briefing,"the current briefing changes language to "+language_and_title[0])
	main.choose_event("read")
	main.update_map_alerts(main.sim.supply_report())
	check(main.objective_label.visible and main.objective_label.text.contains("90"),"objectives in sight")
	print("MENU SMOKE: ",problems," failures")
	quit(1 if problems else 0)
