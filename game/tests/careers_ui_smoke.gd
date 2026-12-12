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
	var citizen: Dictionary = {}
	for p in sim.state.residents:
		if p.work_id != "":
			citizen = p
			break
	if citizen.is_empty():
		quit(1)
		return
	citizen.profession_hours = {"scout":800,"medic":200,"guard":80,"cook":0}
	main.language = "en"
	main.select_resident(citizen.id)
	var content: String = main.person_career.text
	if not content.contains("Expeditions: Master · 100.0%") or not content.contains("Healthcare: Qualified · 40.0%") or not content.contains("Guard duty: Apprentice · 20.0%") or content.contains("Beginner · 0.0%") or main.dismiss_button.disabled:
		printerr("FAIL career panel ",content)
		quit(1)
		return
	main.dismiss_button.pressed.emit()
	if not main.action_panel.visible or citizen.work_id == "":
		printerr("FAIL dismissal must wait for confirmation")
		quit(1)
		return
	main.action_commit.pressed.emit()
	if citizen.work_id != "" or citizen.profession_hours.scout != 800 or not main.dismiss_button.disabled:
		printerr("FAIL dismissal UI")
		quit(1)
		return
	print("PASS citizen knowledge panel and manual dismissal")
	quit()
