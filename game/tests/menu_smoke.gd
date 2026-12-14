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
	check(main.SCENARIOS.size() == 15 and main.Simulation.Scenario.all().size() == 12,"scenario catalogue")
	main.show_scenario_brief("S01")
	main.begin_scenario("S01")
	check(not main.setup_seed.editable and main.setup_population.disabled,"scenario seed and population locked")
	main.setup_seed.text = "5"
	main.advance_setup()
	check(main.setup_draft.seed == "3101","scenario locks authoritative")
	main.show_start_menu()
	for lang in ["fr","en"]:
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
	main.choose_event("read")
	main.update_map_alerts(main.sim.supply_report())
	check(main.objective_label.visible and main.objective_label.text.contains("90"),"objectives in sight")
	print("MENU SMOKE: ",problems," failures")
	quit(1 if problems else 0)
