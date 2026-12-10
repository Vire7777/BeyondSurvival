extends "res://tests/test_base.gd"
var failures: int = 0

func run_test() -> void:
	call_deferred("run")

func check(ok: bool, msg: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ",msg)

func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var debug_button: Button
	for control in main.menu_column.get_children():
		if control is Button and control.text == "DEBUG":
			debug_button = control
	check(is_instance_valid(debug_button),"DEBUG button")
	if debug_button == null:
		quit(1)
		return
	debug_button.pressed.emit()
	await process_frame
	check(main.sim.is_debug(),"debug state")
	check(main.side_panel.visible and main.tabs.current_tab == 4,"construction opened immediately")
	check(main.lab_catalog.item_count == 45,"45 catalogue entries")
	var tested: int = 0
	var funds: Dictionary = main.sim.state.economy.balances.duplicate(true)
	var stocks: Dictionary = main.sim.state.stocks.duplicate(true)
	for i in range(main.lab_catalog.item_count):
		var id: String = str(main.lab_catalog.get_item_metadata(i))
		var first: Dictionary = main.sim.agents.building_for(id)
		for level in [1,2,3]:
			main.choose_lab_type(i)
			main.choose_visual_level(level)
			check(not main.place_preview_button.disabled,id+" enabled at "+str(level))
			main.place_lab_preview()
			var selected: String = main.selected_building
			check(not selected.is_empty(),id+" selected at "+str(level))
			if id in ["B04","B05"]:
				check(int(main.visual_levels.get(selected,0)) == level,id+" defense visual level")
			else:
				var b: Dictionary = main.sim.agents.building_by_id(selected)
				check(not b.is_empty() and b.definition_id == id and int(b.level) == level,id+" real level "+str(level))
				if not b.is_empty() and str(b.id) != str(first.get("id","")) and id != "B22":
					check(main.sim.demolish(selected),id+" reusable plot")
					main.refresh(false,true)
			tested += 1
		check(main.evolution_art.texture_for(id,3) != null,id+" sprite")
	check(main.sim.state.economy.balances == funds,"free construction")
	check(main.sim.state.stocks == stocks,"no material cost")
	check(not main.saves.save_game(main.sim),"debug save blocked")
	check(main.sim.errors().is_empty(),"simulation invariants")
	main.return_to_setup()
	check(is_instance_valid(main.startup_menu),"back to main")
	main.begin_sandbox()
	main.setup_seed.text = "1234"
	main.advance_setup()
	main.start_configured_game()
	await process_frame
	check(not main.sim.is_debug(),"sandbox mode restored")
	var free: Dictionary = {}
	for parcel in main.sim.state.map.parcels:
		if parcel.building_id == "":
			free = parcel
			break
	check(not free.is_empty() and not main.sim.can_construct_at("B45",str(free.id),3,true),"debug override denied outside DEBUG")
	print("DEBUG_SMOKE: ",tested," level tests, ",failures," failures")
	quit(0 if failures == 0 else 1)
