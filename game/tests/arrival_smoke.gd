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
	main.close_action()
	finish()
