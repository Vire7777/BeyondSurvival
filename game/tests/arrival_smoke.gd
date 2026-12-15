extends "res://tests/test_base.gd"
# Interface and arrival changes of 2026-12-15:
# - newcomers walk up the outer path to the gate, which opens as they pass, dressed in
#   rags until their first hour of work (children until they enter a home);
# - the tax and the organizations' levies are chosen on a coloured scale with the
#   expected effect; the tax tops at 50 %;
# - a councillor gives his general view of the bastion, which follows his leaning.
const Agents = preload("res://simulation/agents.gd")
const Outfits = preload("res://presentation/resident_outfits.gd")
const Counsel = preload("res://presentation/advisor_counsel.gd")
const UI = preload("res://presentation/bastion_ui.gd")

func run_test() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	var main = load("res://presentation/main.tscn").instantiate()
	main.language = "fr"
	root.add_child(main)
	await process_frame
	var sim = preload("res://simulation/simulation.gd").new()
	sim.new_game(20261216,{"mode":"sandbox","population":50,"difficulty":"normal"})
	main.enter_game(sim)
	main.set_view_mode(2)
	await process_frame
	var view = main.map_view
	check(sim.state.residents.filter(func(p): return p.has("newcomer")).is_empty(),"the first residents are not newcomers")

	# --- Arrivals --------------------------------------------------------------------------
	var before: Dictionary = {}
	for p in sim.state.residents: before[p.id] = true
	var day: int = int(sim.state.tick)/24+1
	var came := 0
	while came == 0 and day < 40:
		sim.state.last_immigration_day = day-1
		came = sim.agents.immigrate(sim.economy,day)
		day += 1
	var fresh: Array = sim.state.residents.filter(func(p): return not before.has(p.id))
	check(came > 0 and fresh.size() == came,"newcomers arrive (%d)" % came)
	check(fresh.all(func(p): return bool(p.get("newcomer",false)) and int(p.arrived_tick) == int(sim.state.tick)),"each is marked as a newcomer of this hour")
	var outfits := Outfits.new()
	outfits.set_buildings(sim.state.map.buildings)
	var adult: Dictionary = fresh[0]
	check(outfits.outfit_for(adult) == "homeless","a newcomer wears the rags of the road")
	view.begin_walking_hour(sim.state,{})
	check(view.walking(str(adult.id)),"the newcomer is seen walking")
	var route: Array = view.walks[str(adult.id)].route
	var gate := Vector2(float(sim.state.map.gate[0]),float(sim.state.map.gate[1]))
	check((route.back() as Vector2).is_equal_approx(gate),"his walk ends at the gate")
	check((route[0] as Vector2).distance_to(gate) >= 10.0,"and starts far out on the outer path (%.1f cells)" % (route[0] as Vector2).distance_to(gate))
	var tiles: Array = sim.state.map.tiles
	var c0 := Vector2i((route[0] as Vector2).round())
	var outside: bool = c0.x < 0 or c0.y < 0 or c0.y >= tiles.size() or c0.x >= tiles.size() or str(tiles[c0.y][c0.x]) == "outside"
	check(outside,"the outer path lies outside the walls")
	check(not view.arrivals_at_gate(),"the gate is shut while he is still far")
	var opened := false
	for i in range(40):
		view.walk(0.1)
		if view.arrivals_at_gate(): opened = true
	check(opened,"the gate opens as he passes")
	view.walk(5.0)
	check(not view.arrivals_at_gate(),"and shuts behind him")
	view.begin_walking_hour(sim.state,{})
	check(not view.walking(str(adult.id)),"an arrival is played once only")
	# He gets out of his rags at his first hour of work.
	adult.work_id = str(sim.state.map.buildings[0].id)
	adult.activity = "work"
	adult.inside_id = adult.work_id
	adult.home_id = "a home"
	check(outfits.outfit_for(adult) == "homeless","housed and hired, he keeps his rags until he has worked")
	Agents.settle_newcomer(adult)
	check(not adult.has("newcomer") and outfits.outfit_for(adult) != "homeless","after his first hour of work he dresses for his trade")
	var child: Dictionary = {"age":8,"home_id":"h","inside_id":"street","newcomer":true,"activity":"home","work_id":""}
	check(outfits.outfit_for(child) == "child","a newcomer child looks like a child")
	child.inside_id = "h"
	Agents.settle_newcomer(child)
	check(not child.has("newcomer"),"a child settles once in a home")

	# --- Tax and levies ----------------------------------------------------------------------
	check(not sim.command_tax(51) and sim.command_tax(50),"the tax tops at 50 %")
	sim.command_tax(20)
	main.refresh()
	main.management.open_politics(0)
	main.tax_spin.change(45)
	check(main.tax_effect.text.contains("perd"),"a high tax warns of lost opinion: "+main.tax_effect.text.get_slice("\n",0))
	check(main.tax_effect.text.contains("20 %"),"and recalls the rate in force")
	main.tax_spin.change(5)
	check(main.tax_effect.text.contains("gagne"),"a low tax promises goodwill")
	check(sim.economy.tax_percent() == 20,"moving the marker applies nothing")
	main.change_tax(main.tax_spin.value)
	check(sim.economy.tax_percent() == 5,"Apply sets the rate")
	var levy = main.org_policy_controls["mafia"][1]
	levy.change(40)
	check(int(sim.state.economy.policies.mafia.levy) == 40,"the levy gauge sets the levy")
	check(str(main.org_policy_controls["mafia"][3].text).contains("dégrader"),"and says the relation will sour")
	check(not str(main.org_policy_controls["mafia"][2].text).contains("/ 100"),"relations read as words")

	# --- Burners ------------------------------------------------------------------------------
	main.refresh_burners()
	check(not main.burner_label.text.contains("/100") and not main.burner_label.text.contains("/ 100"),"the Burners' relation is a word, not a figure")

	# --- Councillor's view --------------------------------------------------------------------
	var advisors: Array = sim.state.council.advisors
	var texts: Dictionary = {}
	for a in advisors: texts[Counsel.text(main,a)] = true
	check(texts.size() >= 2,"councillors do not all say the same (%d views)" % texts.size())
	var military: Dictionary = advisors[0].duplicate(true)
	military.leaning = "military"
	military.traits = []
	var merchant: Dictionary = military.duplicate(true)
	merchant.leaning = "merchant"
	check(Counsel.ranked(main,military)[0][2] in ["safety","order","food"],"a military councillor puts safety or order first")
	check(Counsel.text(main,military) != Counsel.text(main,merchant),"a merchant would not say the same")
	main.show_councillor_advice(advisors[0])
	check(main.action_panel.visible and main.action_title.text.contains(str(advisors[0].name)),"the view opens in a letter")
	check(main.action_panel.size.y < 600.0 and main.action_panel.size.y >= 250.0,"the letter is as tall as its text (%d px)" % int(main.action_panel.size.y))
	main.close_action()
	var faith: Dictionary = military.duplicate(true)
	faith.leaning = "faith"
	var stances: Array = []
	for adv in [military,merchant,faith]:
		for w in Counsel.ranked(main,adv): stances.append(str(w[0]))
	check(Counsel.weight(merchant,"tax_low") > 0 and Counsel.weight(merchant,"tax_high") < 0 and Counsel.weight(military,"tax_high") > 0,"merchant and soldier disagree on the tax")
	check(Counsel.weight(faith,"fate") > 0 and Counsel.weight({"leaning":"pragmatist","traits":[]},"fate") < 0,"the faithful would let the Bourdon carry us, the pragmatist would not")

	# --- Building sheet with its own operations ---------------------------------------------
	var house: Dictionary = {}
	for b in sim.state.map.buildings:
		if str(b.definition_id) == "B07": house = b
	main.close_details()
	main.event_panel.hide()
	main.defeat_panel.hide()
	main.settings_panel.hide()
	main.inspect_building(str(house.id))
	await process_frame
	check(main.building_inspector.visible and not main.side_panel.visible,"a building opens its sheet, not the Buildings screen")
	check(main.building_detail_pages.get_parent() == main.inspector_host and main.demolish_button.get_parent() == main.inspector_host,"the sheet carries the operations, report and demolition")
	check(main.building_card.get_parent() == main.inspector_host,"the sheet carries the locate button and the picture")
	main.inspect_building(str(house.id))
	check(not main.building_inspector.visible and main.building_detail_pages.get_parent() != main.inspector_host,"closing the sheet gives the controls back to the Buildings screen")
	main.select_building(str(house.id))
	check(main.side_panel.visible and main.building_detail_pages.is_visible_in_tree(),"the Buildings screen still shows the same details")
	main.close_details()

	# --- Rations explained ----------------------------------------------------------------
	check(main.ration_effect(5).contains("opinion") and main.ration_effect(1).contains("opinion"),"each ration says what it does to opinion")
	var exact := false
	for q in range(6):
		if main.ration_effect(q).contains("points"): exact = true
	check(not exact,"the ration texts give no exact opinion values")

	# --- Organizations, intelligence, expeditions -------------------------------------------
	main.refresh(false)
	var orgs_shown := 0
	for org in main.org_policy_controls:
		if main.org_policy_controls[org][4].visible != sim.economy.active(org): orgs_shown = -99
		elif sim.economy.active(org): orgs_shown += 1
	check(orgs_shown >= 0,"only the organizations settled in the bastion can be taxed")
	check(main.org_none_label.visible == (orgs_shown == 0),"an empty bastion says there is no one to tax")
	var m = main.management
	m.update_intel()
	check(UI.selection(m.tables.intel) != "root" and not m.actions.root_arrest.visible,"the arrest order is hidden until the Root is selected")
	UI.select(m.tables.intel,"root")
	m.refresh_intel_report()
	check(m.actions.root_arrest.visible,"selecting the Root shows the arrest order")
	check(m.actions.root_arrest.get_parent().get_parent() == m.summaries.intel_report.get_parent(),"the arrest order sits under the Root's report")
	m.tables.active.deselect_all()
	m.refresh_expedition_detail("active")
	check(not m.actions.locate_active.visible,"locating a destination waits for a selected mission")
	check(m.actions.create_expedition.text.contains("expédition") or m.actions.create_expedition.text.contains("expedition"),"the order is called Create expedition")
	var side: Node = m.actions.create_expedition.get_parent()
	check(side.is_ancestor_of(m.summaries.active) and m.actions.create_expedition.get_index() == side.get_child_count()-1,"Create expedition sits under the selected mission")
	check(not side.is_ancestor_of(m.summaries.reports),"no Create expedition in the history")
	check(not main.ration_label.text.contains("Distribution quotidienne"),"the ration text explains, it does not repeat the figure")
	var fed: Dictionary = sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 18)[0]
	var support_before: float = float(fed.support)
	fed.demography_quarters = 8
	fed.food_received_today = 10
	sim.agents.close_day(fed)
	check(float(fed.support) - support_before >= 1.5,"a generous ration earns two points a day")
	finish()
