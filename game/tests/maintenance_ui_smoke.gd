extends "res://tests/test_base.gd"
const Simulation = preload("res://simulation/simulation.gd")
func run_test() -> void:
	call_deferred("run")
func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var sim = Simulation.new()
	if not sim.new_game(711):
		quit(1)
		return
	main.enter_game(sim)
	await process_frame
	var forge: Dictionary = sim.agents.building_for("B12")
	if forge.is_empty():
		for parcel in sim.state.map.parcels:
			if sim.can_construct_at("B12",parcel.id):
				forge = sim.agents.building_by_id(sim.construct("B12",parcel.id))
				break
	if forge.is_empty():
		printerr("No forge fixture")
		quit(1)
		return
	main.refresh()
	main.language = "en"
	main.select_building(forge.id)
	if not main.forge_controls.visible or not main.building_label.text.contains("Condition:"):
		printerr("No forge controls or condition")
		quit(1)
		return
	main.forge_tools.value = 50
	main.forge_weapons.value = 25
	if forge.forge_allocation != {"outils":50,"armes":25,"armures":25}:
		printerr("Forge UI did not apply allocation")
		quit(1)
		return
	main.import_toggle.button_pressed = false
	if sim.state.industrial_supply.enabled:
		printerr("Industrial switch did not apply")
		quit(1)
		return
	print("PASS condition, forge allocation and import toggle UI")
	quit()
