extends "res://tests/test_base.gd"
# A building is heard only after the player clicks it (user report 2026-12-14): no
# sound when a building is ordered, none while it is a site, and silence again when
# the details close or another building is opened.
func run_test() -> void:
	call_deferred("run")

func heard(main) -> bool:
	if main.audio.ambience_name != "" or main.audio.ambience.playing: return true
	for c in main.audio.get_children():
		if c is AudioStreamPlayer and c.playing and c.bus == "Effects": return true
	return false

func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	await process_frame
	var start = preload("res://simulation/simulation.gd").new()
	start.new_game(20261207,{"mode":"sandbox","population":50,"difficulty":"normal"})
	start.ledger.apply({"R01":500000,"R02":500000,"R03":500000},"fixture","public")
	main.enter_game(start)
	await process_frame
	for i in range(main.lab_catalog.item_count):
		if str(main.lab_catalog.get_item_metadata(i)) == "B20": main.choose_lab_type(i)
	# The welcome letter's gavel is not a building sound: silence it first.
	for c in main.audio.get_children():
		if c is AudioStreamPlayer and c.bus == "Effects": c.stop()
	main.place_lab_preview()
	for f in range(3): await process_frame
	var site: String = main.selected_building
	check(site != "" and main.sim.agents.building_by_id(site).has("site"),"the ordered building opens as a site")
	var what: Array = []
	for c in main.audio.get_children():
		if c is AudioStreamPlayer and c.playing and c.bus == "Effects": what.append(c.stream.resource_path.get_file())
	check(not heard(main),"ordering a building plays no sound (%s %s)" % [main.audio.ambience_name,str(what)])
	main.select_building(site)
	for f in range(3): await process_frame
	check(main.audio.ambience_name == "","a site has no building sound, even when clicked")
	var restaurant: String = ""
	for b in main.sim.state.map.buildings:
		if str(b.definition_id) == "B10" and not b.has("site"): restaurant = str(b.id)
	main.select_building(restaurant)
	for f in range(3): await process_frame
	check(main.audio.ambience_name != "" and main.audio.ambience.playing,"clicking a working building plays its sound")
	main.select_building(site)
	for f in range(3): await process_frame
	check(main.audio.ambience_name == "","opening another building stops the first one's sound")
	main.select_building(restaurant)
	for f in range(3): await process_frame
	main.close_details()
	for f in range(3): await process_frame
	check(main.audio.ambience_name == "" and not main.audio.ambience.playing,"closing the details stops the sound")
	# A refresh that rebuilds the register (here: the restaurant's condition changes) must
	# not reopen the Buildings screen on the row last selected (user report 2026-12-14).
	main.sim.agents.building_by_id(restaurant).condition = 0.5
	main.refresh(false)
	for f in range(3): await process_frame
	main.refresh(false)
	check(not main.side_panel.visible,"a register refresh does not reopen the Buildings screen")
	# The art studio has its own chisel and carving sounds (2026-12-14),
	# and stop with its details like every building's one-off sounds.
	check(not main.audio.table.fx.has("build"),"ordering a building has no sound of its own")
	main.audio.set_ambience("B32")
	var tools = main.audio.play_once("spot-art-chisel",1.0,"ambience")
	main.audio.spot_players.append(tools)
	check("spot-art-chisel" in main.audio.spots and not "spot-junk-tools" in main.audio.spots and tools.playing,"the art studio plays its own chisel, not the workshop tools")
	main.audio.set_ambience("")
	check(not is_instance_valid(tools) or not tools.playing,"closing the art studio stops its tools at once")
	finish()
