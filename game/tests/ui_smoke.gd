extends "res://tests/test_base.gd"
## Run separately with --headless. Confirms scene construction and public controls.
func run_test() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280,800)
	var scene = load("res://presentation/main.tscn")
	if scene == null:
		printerr("FAIL main scene load")
		quit(1)
		return
	var main = scene.instantiate()
	main.language = "en"
	root.add_child(main)
	await process_frame
	# The game now opens on the start menu: enter a seeded game as the menu would.
	var start = preload("res://simulation/simulation.gd").new()
	if not start.new_game(20261207):
		printerr("FAIL new game: ",start.last_error)
		quit(1)
		return
	main.enter_game(start)
	await process_frame
	await process_frame
	if main.sim.state.is_empty() or main.map_view == null:
		printerr("FAIL startup")
		quit(1)
		return
	if not main.map_view.art_ready or not main.map_view.lab_enabled or main.map_view.building_art.size()!=8:
		printerr("FAIL Graphic Lab asset load")
		quit(1)
		return
	var env = main.map_view.ash_world
	# Building edits must not regenerate the landscape or reset movement.
	var ground_before = env.ground_texture
	var key_before: int = main.map_view.geometry_key
	var defenses_before: Dictionary = env.defenses.duplicate(true)
	var constructed: String = ""
	for parcel in main.sim.state.map.parcels:
		if parcel.building_id == "":
			constructed = main.sim.construct("B19",parcel.id)
			if not constructed.is_empty():
				break
	if constructed.is_empty():
		printerr("FAIL incremental construction setup")
		quit(1)
		return
	main.refresh(false,true)
	var found: bool = false
	for item in main.map_view.static_items:
		if item.kind == "building_art" and item.data.id == constructed:
			found = true
	if not found or env.ground_texture != ground_before or main.map_view.geometry_key != key_before or env.defenses != defenses_before:
		printerr("FAIL incremental construction landscape")
		quit(1)
		return
	main.sim.demolish(constructed)
	main.refresh(false,true)
	for item in main.map_view.static_items:
		if item.kind == "building_art" and item.data.id == constructed:
			printerr("FAIL incremental demolition sprite")
			quit(1)
			return
	if env.ground_texture != ground_before or main.map_view.geometry_key != key_before:
		printerr("FAIL incremental demolition landscape")
		quit(1)
		return
	for variant in main.map_view.person_art:
		if variant.size() != 4:
			printerr("FAIL resident directions")
			quit(1)
			return
		for frames in variant:
			if frames.size() != 5 or frames.has(null):
				printerr("FAIL resident animation frames")
				quit(1)
				return
	# Street scenery (0.0.150): salvage, generators, a wreck and tents, all textured.
	var scenery_ok: bool = main.map_view.scenery.fixtures.size() > 0
	for asset in main.map_view.SCENERY_ART:
		if main.map_view.SCENERY_ART[asset].texture == null: scenery_ok = false
	if not scenery_ok:
		printerr("FAIL textured scenery")
		quit(1)
		return
	if not env.available or env.ground_texture == null or env.wall_edges <= 0 or env.wall_modules <= 0 or env.burnt_objects <= 0 or env.forest_clusters <= 0 or env.decal_count <= 0:
		printerr("FAIL Ash Pass art and derived geometry")
		quit(1)
		return
	if env.gate_count != 1 or env.gate_span != 3 or env.tower_count != 4 or not env.defenses.has("gate_main") or env.defenses.size() != env.wall_modules+5:
		printerr("FAIL defense layout counts")
		quit(1)
		return
	for id in env.defenses:
		var entry: Dictionary = env.defenses[id]
		var base: String = str(entry.asset)
		if entry.type in ["wall","gate"]:
			var visual_cells: Dictionary = env.build_visual_cells(main.sim.state.map)
			for edge in entry.edges:
				var low: int = floori(float(edge[1])*0.5)
				var high: int = low+1
				var low_cell: Vector2i = Vector2i(int(edge[2]),low) if int(edge[0]) == 0 else Vector2i(low,int(edge[2]))
				var high_cell: Vector2i = Vector2i(int(edge[2]),high) if int(edge[0]) == 0 else Vector2i(high,int(edge[2]))
				var exterior: bool = visual_cells.has(low_cell) and not visual_cells.has(high_cell)
				if base.ends_with("_ext") != exterior:
					printerr("FAIL perimeter face ",base," edge ",edge)
					quit(1)
					return
		for level in [2,3]:
			var key: String = env.variant_key(base,level,false)
			if key == base or env.textures.get(key) == null or env.masks.get(key) == null:
				printerr("FAIL revised defense texture ",key)
				quit(1)
				return
			# Towers L2/L3 are deliberately wider sprites (TDD: the old L2 width check is obsolete);
			# walls and gates keep their span.
			if base != "tower" and not is_equal_approx(float(env.definitions[base].width),float(env.definitions[key].width)):
				printerr("FAIL defense span changed ",key)
				quit(1)
				return
			if entry.type == "gate" and env.variant_key(base,level,true) != key+"_open":
				printerr("FAIL revised open gate texture ",key)
				quit(1)
				return
	# Regression for v0.0.5: a Container stretched each floating HUD panel.
	# Check actual viewport rectangles after layout, not merely source strings.
	await process_frame
	var frame: Rect2 = main.get_global_rect()
	var map_rect: Rect2 = main.map_view.get_global_rect()
	if not main.map_view.visible or main.region_view.visible or main.strategic_view.visible or main.side_panel.visible or main.settings_panel.visible or not map_rect.size.is_equal_approx(frame.size):
		printerr("FAIL full-screen city startup / default overlay visibility")
		quit(1)
		return
	var hud: Array = [main.time_panel,main.resources_panel,main.utility_panel,main.bottom_panel,main.map_navigation]
	for i in range(hud.size()):
		var r: Rect2 = hud[i].get_global_rect()
		if not frame.grow(1.0).encloses(r) or r.get_area() >= frame.get_area()*0.22:
			printerr("FAIL HUD outside bounds or oversized: ",hud[i].name," ",r)
			quit(1)
			return
		for j in range(i):
			if r.intersects(hud[j].get_global_rect()):
				printerr("FAIL HUD overlap: ",hud[i].name," / ",hud[j].name)
				quit(1)
				return
	if main.mini_panel.is_visible_in_tree() or not main.map_navigation.is_visible_in_tree():
		printerr("FAIL Bastion view should show navigation without a minimap")
		quit(1)
		return
	var initial_state: String = JSON.stringify(main.sim.snapshot(),"",true,true)
	main.set_view_mode(0)
	await process_frame
	if main.map_view.visible or main.strategic_view.visible or not main.region_view.visible or not main.minimap.regional or main.region_view.textures.size() != 19 or main.region_view.cells.size() != 217:
		printerr("FAIL distinct world view, original Haven textures or generated region")
		quit(1)
		return
	if not main.mini_panel.is_visible_in_tree():
		printerr("FAIL regional minimap is hidden")
		quit(1)
		return
	for coord in main.region_view.ordered:
		if main.region_view.coord_at(main.region_view.world_point(coord)) != coord:
			printerr("FAIL axial projection inverse")
			quit(1)
			return
		if main.region_view.hex_distance(coord) == 1 and str(main.region_view.cells[coord]) not in ["burned_plains","burned_forest"]:
			printerr("FAIL Haven burned ring")
			quit(1)
			return
	# v0.0.16: terrain information beyond the initial ring is hidden.
	var known_count: int = 0
	for coord in main.region_view.ordered:
		var visible_id: String = main.region_view.visible_terrain(coord)
		if main.region_view.hex_distance(coord) <= 1:
			if visible_id == "unknown" or visible_id != str(main.region_view.cells[coord]):
				printerr("FAIL initial known ring ",coord)
				quit(1)
				return
			known_count += 1
		elif visible_id != "unknown" and not str(main.region_view.cells[coord]) in ["partner_bastion","burner_bastion"]: # foreign bastions are known
			printerr("FAIL fog leaks underlying terrain ",coord)
			quit(1)
			return
	if known_count != 7:
		printerr("FAIL exactly seven known hexes")
		quit(1)
		return
	print("PASS initial fog: 7 known hexes, 210 unknown")
	var reveal_key := InputEventKey.new()
	reveal_key.keycode = KEY_V
	reveal_key.pressed = true
	main._unhandled_key_input(reveal_key)
	for coord in main.region_view.ordered:
		if main.region_view.visible_terrain(coord) != str(main.region_view.cells[coord]):
			printerr("FAIL debug reveal ",coord)
			quit(1)
			return
	main._unhandled_key_input(reveal_key)
	if main.region_view.debug_reveal_all or main.region_view.visible_terrain(Vector2i(2,0)) != "unknown":
		printerr("FAIL debug fog restoration")
		quit(1)
		return
	print("PASS V debug reveal and fog restoration")
	# Regression: the selected contour must follow the actual terrain face,
	# including the vertical offset and the two different image aspect ratios.
	for coord in main.region_view.ordered:
		var face: PackedVector2Array = main.region_view.surface_outline(coord)
		if face.size() != 6 or not Geometry2D.is_point_in_polygon(main.region_view.world_point(coord),face):
			printerr("FAIL calibrated terrain face: ",coord)
			quit(1)
			return
		if main.region_view.surface_coord_at(main.region_view.world_point(coord)) != coord:
			printerr("FAIL terrain face click: ",coord)
			quit(1)
			return
	main.map_zoom(100.0)
	if not is_equal_approx(main.region_view.zoom_factor,4.4):
		printerr("FAIL maximum world zoom")
		quit(1)
		return
	main.map_zoom(0.001)
	if not is_equal_approx(main.region_view.zoom_factor,1.8):
		printerr("FAIL minimum world zoom")
		quit(1)
		return
	
	var region_copy: Dictionary = main.region_view.cells.duplicate(true)
	main.region_view.generate_region()
	if region_copy != main.region_view.cells:
		printerr("FAIL deterministic regional preview")
		quit(1)
		return
	main.set_view_mode(2)
	main.map_zoom(100.0)
	if not is_equal_approx(main.map_view.zoom_factor,5.7):
		printerr("FAIL maximum interior zoom")
		quit(1)
		return
	main.map_zoom(0.001)
	if not is_equal_approx(main.map_view.zoom_factor,0.96):
		printerr("FAIL minimum interior zoom")
		quit(1)
		return
	if not main.map_view.visible or main.region_view.visible or main.strategic_view.visible or main.mini_panel.is_visible_in_tree():
		printerr("FAIL interior camera")
		quit(1)
		return
	main.map_zoom(1.3)
	var independent_zoom: float = main.map_view.zoom_factor
	main.set_view_mode(1)
	await process_frame
	if main.map_view.visible or main.region_view.visible or not main.strategic_view.visible or main.minimap.regional or main.strategic_view.town != main.sim.state.map:
		printerr("FAIL real overhead map view")
		quit(1)
		return
	if not main.mini_panel.is_visible_in_tree() or main.minimap.town.is_empty() or main.minimap.size.x < 100.0 or main.minimap.size.y < 60.0:
		printerr("FAIL plan minimap is hidden or empty")
		quit(1)
		return
	# v0.0.15: one overhead map, no obsolete paper/atlas toggle.
	if main.strategic_view.symbol_textures.size() != 45 or main.has_method("toggle_plan_style"):
		printerr("FAIL single plan or map icons")
		quit(1)
		return
	for cell in [Vector2(0,0),Vector2(7.5,12.25),Vector2(10,20)]:
		if not main.strategic_view.from_screen(main.strategic_view.to_screen(cell)).is_equal_approx(cell):
			printerr("FAIL vertical projection inverse")
			quit(1)
			return
	var zero: Vector2 = main.strategic_view.to_screen(Vector2.ZERO)
	var dx: Vector2 = main.strategic_view.to_screen(Vector2.RIGHT)-zero
	var dy: Vector2 = main.strategic_view.to_screen(Vector2.DOWN)-zero
	if not is_zero_approx(dx.y) or not is_zero_approx(dy.x) or not is_equal_approx(dx.x,dy.y):
		printerr("FAIL classic plan geometry")
		quit(1)
		return
	print("PASS selectable calibrated terrain faces and single true overhead map")
	var b: Dictionary = main.sim.state.map.buildings[0]
	var center := Vector2(float(b.pos[0])+0.5,float(b.pos[1])+0.5)
	var plan_point: Vector2 = main.strategic_view.to_screen(center)
	main.strategic_view.select_at(plan_point)
	# A click shows the building's sheet on the right, not the Buildings screen (2026-12-15).
	if main.selected_building != str(b.id) or main.side_panel.visible or not main.building_inspector.visible or main.inspector_title.text == "":
		printerr("FAIL plan building click shows the building sheet")
		quit(1)
		return
	main.strategic_view.select_at(plan_point)
	if main.building_inspector.visible or main.selected_building != "":
		printerr("FAIL a second click closes the building sheet")
		quit(1)
		return
	main.strategic_view.select_at(plan_point)
	main.show_tab(1)
	if main.building_inspector.visible:
		printerr("FAIL a bottom button closes the building sheet")
		quit(1)
		return
	main.close_details()
	main.show_tab(4)
	main.show_tab(4)
	if main.side_panel.visible:
		printerr("FAIL a second press on Buildings closes the screen")
		quit(1)
		return
	print("PASS building sheet and Buildings toggle")
	main.select_building(str(b.id))
	if main.construction_controls.visible or main.place_preview_button.visible or not main.demolish_button.visible or not main.building_label.visible:
		printerr("FAIL building inspection controls")
		quit(1)
		return
	main.close_details()
	main.show_tab(4)
	if not main.selected_building.is_empty() or not main.construction_controls.visible or not main.place_preview_button.visible or main.demolish_button.visible or main.building_label.visible:
		printerr("FAIL construction catalogue controls")
		quit(1)
		return
	main.select_building(str(b.id))
	if main.demolish_button.get_index() <= main.building_detail_pages.get_index():
		printerr("FAIL demolish button must follow building details")
		quit(1)
		return
	main.close_details()
	main.show_tab(4)
	if not main.side_panel.visible or not main.selected_building.is_empty() or not main.construction_controls.visible or not main.place_preview_button.visible or main.demolish_button.visible or main.building_label.visible:
		printerr("FAIL catalogue after closing building inspection")
		quit(1)
		return
	main.close_details()
	await process_frame
	main.set_view_mode(2)
	if main.mini_panel.is_visible_in_tree() or not is_equal_approx(main.map_view.zoom_factor,independent_zoom) or initial_state != JSON.stringify(main.sim.snapshot(),"",true,true):
		printerr("FAIL view switch changed state or camera")
		quit(1)
		return
	print("PASS real overhead plan, Haven region, inverse coordinates, deterministic preview, bounded independent zoom")
	main.open_tab(5)
	if not main.side_panel.visible or main.economy_label.text.is_empty():
		printerr("FAIL on-demand economy panel")
		quit(1)
		return
	main.close_details()
	print("PASS real HUD rectangles, full-screen map, minimap, view switches and contextual details")
	var builds: int = env.builds
	var before: String = JSON.stringify(main.sim.snapshot(),"",true,true)
	main.select_building("gate_main")
	if main.selected_building != "gate_main" or not main.building_quick_label.is_visible_in_tree() or not main.building_quick_label.text.contains("Main gate"):
		printerr("FAIL gate selection")
		quit(1)
		return
	# Live art tests must never mutate the authoritative simulation or rebuild terrain.
	main.choose_visual_level(3)
	if int(main.visual_levels.get("gate_main",0)) != 3 or not env.load_evolution_asset("gate_a_l3"):
		printerr("FAIL gate level art")
		quit(1)
		return
	main.toggle_gate_pose()
	if not main.map_view.gate_open or not main.strategic_view.gate_open or env.variant_key("gate_a",3,true) != "gate_a_l3_open":
		printerr("FAIL gate poses")
		quit(1)
		return
	var sample: Dictionary = main.sim.state.map.buildings[0]
	main.select_building(str(sample.id))
	main.choose_visual_level(2)
	# A real building always shows its simulated level outside debug mode (the art
	# preview no longer overrides it); the preview must not change the simulation.
	if main.map_view.visual_level(str(sample.id)) != int(sample.level) or main.map_view.current_building_texture(sample) == null or int(sample.level) != 1:
		printerr("FAIL live building level")
		quit(1)
		return
	var wall_id: String = ""
	for id in env.defenses:
		if env.defenses[id].type == "wall":
			wall_id = str(id)
			break
	main.select_building(wall_id)
	main.choose_visual_level(3)
	if main.map_view.visual_level(wall_id) != 3:
		printerr("FAIL live wall level")
		quit(1)
		return
	if main.evolution_art.entries.size() != 45 or main.lab_catalog.item_count != 45 or env.fog_texture == null:
		printerr("FAIL complete catalogue or fog asset")
		quit(1)
		return
	for id in main.evolution_art.entries:
		for level in [1,2,3]:
			if main.evolution_art.texture_for(str(id),level) == null:
				printerr("FAIL missing level texture: ",id," ",level)
				quit(1)
				return
	# Since construction became real (sandbox), placing from the catalogue builds an actual
	# building. Art checks therefore use a detached probe that never enters the simulation.
	# v0.0.17d: each redesigned placeable family has three actual assets; the same nominal
	# projected width and base remain fixed across visual tiers.
	for family in ["B01","B02","B03","B06","B07","B08","B09","B10","B11","B12","B13","B14","B15","B16","B17","B18","B19","B20","B21","B23","B24","B27","B32","B39"]:
		var preview: Dictionary = {"id":"art_probe_"+family,"definition_id":family,"level":1}
		main.map_view.visual_levels[preview.id] = 1
		var width: float = main.map_view.width_for(preview)
		var bottom: Vector2 = main.map_view.building_rect(Vector2.ZERO,preview).end
		for level in [1,2,3]:
			main.map_view.visual_levels[preview.id] = level
			var tex: Texture2D = main.map_view.current_building_texture(preview)
			var actual_rect: Rect2 = main.map_view.building_rect(Vector2.ZERO,preview)
			var calibrated: Array = main.map_view.tier_art_data(preview).get("ground_anchor_px",[])
			var anchor_ok: bool = bottom.is_equal_approx(actual_rect.end)
			if tex != null and calibrated.size() == 2:
				anchor_ok = (actual_rect.position+Vector2(float(calibrated[0]),float(calibrated[1]))*width/float(tex.get_width())).is_equal_approx(Vector2.ZERO)
			# Calibrated art (ground_anchor_px) may use a narrower canvas, e.g. B21 L1/L2 (435/455 px).
			if tex == null or (tex.get_width() != 500 and calibrated.size() != 2) or not is_equal_approx(width,main.map_view.width_for(preview)) or not anchor_ok:
				printerr("FAIL fixed anchor or revised art ",family," level ",level)
				quit(1)
				return
		main.map_view.visual_levels.erase(preview.id)
	if before != JSON.stringify(main.sim.snapshot(),"",true,true):
		printerr("FAIL art checks altered simulation")
		quit(1)
		return
	print("PASS redesigned placeable families, all three levels, fixed plot anchor and unchanged simulation")
	# Resolve the tower through the same map item used by the renderer.
	for item in main.map_view.static_items:
		if str(item.get("asset","")) != "tower":
			continue
		var tower_id: String = str(item.defense_id)
		main.select_building(tower_id)
		# Towers are real B22 buildings: the map shows their simulated level, so the
		# art of each level is resolved directly.
		for level in [1,2,3]:
			var live: Dictionary = env.resolved_item(item,level)
			var expected: String = "tower" if level == 1 else "tower_l%d" % level
			var rect: Rect2 = live.rect
			var default_rect: Rect2 = item.rect
			if live.asset != expected or live.pos != item.pos or live.defense_id != tower_id or env.textures.get(expected) == null:
				printerr("FAIL tower art, anchor or width ",tower_id," level ",level)
				quit(1)
				return
	print("PASS three visual levels on all four perimeter towers")
	# v0.0.12: the level cannot increase projected footprint, all icons resolve.
	var w1: float = main.map_view.width_for(sample)
	main.select_building(str(sample.id))
	main.choose_visual_level(3)
	if not is_equal_approx(w1,main.map_view.width_for(sample)) or w1 > 116.0:
		printerr("FAIL visual footprint grew")
		quit(1)
		return
	# Demolition is now a real simulation command (covered by run_tests), no longer a visual toggle.
	for id in main.evolution_art.entries:
		if main.strategic_view.symbol_textures.get(id) == null:
			printerr("FAIL map symbol: ",id)
			quit(1)
			return
	print("PASS visual catalog and live building/defense levels")
	main.toggle_lab()
	if main.map_view.lab_enabled:
		printerr("FAIL classic renderer switch")
		quit(1)
		return
	main.toggle_lab()
	main.toggle_ash()
	main.toggle_labels()
	main.toggle_city_focus()
	main.toggle_city_focus()
	if not main.map_view.lab_enabled or before != JSON.stringify(main.sim.snapshot(),"",true,true):
		printerr("FAIL visual controls changed simulation")
		quit(1)
		return
	main.set_view_mode(2)
	main.map_zoom(1.3)
	var zoom_before: float = main.map_view.zoom_factor
	main.map_view.pan = Vector2(17,9)
	var pan_before: Vector2 = main.map_view.pan
	main.manual_step(24)
	if not is_equal_approx(main.map_view.zoom_factor,zoom_before) or main.map_view.pan != pan_before:
		printerr("FAIL camera reset during hourly refresh")
		quit(1)
		return
	if env.builds != builds:
		printerr("FAIL ground cache rebuilt during normal simulation")
		quit(1)
		return
	print("PASS gate, four towers, selectable defenses, Ash Pass assets, perimeter, forest, path cache")
	main.select_resident(str(main.sim.state.residents[0].id))
	main.select_building(str(main.sim.state.map.buildings[0].id))
	main.ration_choice.select(2)
	main.change_ration(2)
	for locale in ["hu","es","fr","en"]:
		main.set_game_language(locale)
		await process_frame
		if main.language != locale or main.map_view.language != locale or main.region_view.language != locale:
			printerr("FAIL language switch ",locale)
			quit(1)
			return
		if locale in ["hu","es"] and (main.menu_buttons[2].text == "Journal" or main.sim.catalog.label("buildings","B06",locale) == "Water collection"):
			printerr("FAIL localized interface or catalogue ",locale)
			quit(1)
			return
	if int(main.sim.state.tick)!=30 or int(main.sim.state.ration)!=2 or not main.sim.errors().is_empty():
		printerr("FAIL UI action smoke")
		quit(1)
		return
	print("PASS UI startup, Graphic Lab assets and toggles, time, selection, ration and language smoke")
	var traffic_game := preload("res://simulation/simulation.gd").new()
	if not traffic_game.new_game(2026,{"mode":"sandbox","population":50}):
		printerr("FAIL truck route sandbox")
		quit(1)
		return
	traffic_game.command_event_choice("walk")
	main.enter_game(traffic_game)
	var route: Node2D = main.map_view.truck_route
	if route.curve == null or route.strip.mesh == null or route.travelling:
		printerr("FAIL established tracks from the expedition yard to the gate")
		quit(1)
		return
	var curve: Curve2D = route.curve
	if not traffic_game.Expeditions.launch(traffic_game,Vector2i(1,0),"scout",[],1,0):
		printerr("FAIL truck departure setup")
		quit(1)
		return
	main.refresh(false)
	main.set_process(false)
	main._process(0.1)
	if route.travelling:
		printerr("FAIL truck moves while the game is paused")
		quit(1)
		return
	main.set_speed(1)
	main._process(0.1)
	var slow: float = route.distance
	main.set_speed(2)
	main._process(0.1)
	var medium: float = route.distance-slow
	main.set_speed(4)
	main._process(0.1)
	var fast: float = route.distance-slow-medium
	main.set_speed(0)
	var dust = main.map_view.footprints
	var frozen_age: float = dust.ash_age
	main._process(2.0)
	if slow <= 0.0 or not is_equal_approx(medium,4.0*slow) or not is_equal_approx(fast,16.0*slow) or not is_equal_approx(route.distance,slow+medium+fast) or dust.ash_age != frozen_age:
		printerr("FAIL trucks or footprints do not follow the game clock")
		quit(1)
		return
	var fresh: Vector2 = route.surface.get_shader_parameter("fresh_range")
	if route.curve != curve or not route.travelling or fresh.x != 0.0 or fresh.y <= 0.0 or fresh.y >= route.distance:
		printerr("FAIL expedition departure marks the track behind its truck")
		quit(1)
		return
	route.advance(curve.get_baked_length())
	if route.travelling or route.passes != 1:
		printerr("FAIL truck departure leaves an established track after exiting")
		quit(1)
		return
	print("PASS expedition truck leaves two ruts along its route")
	main.manual_step(3)
	var count: int = dust.slots.size()
	if count == 0:
		printerr("FAIL residents walk without leaving footprints")
		quit(1)
		return
	main.map_view.walks.clear()
	main.set_speed(1)
	main._process(main.hour_seconds*0.80/main.NORMAL_RATE)
	if dust.slots.is_empty() or dust.slots.size() > count:
		printerr("FAIL calm ash should preserve most existing footprints")
		quit(1)
		return
	var storm_id := "ash_storm"
	traffic_game.Events.open(traffic_game,storm_id,traffic_game.day(),traffic_game.Events.rng_for(traffic_game,storm_id))
	main.refresh(false)
	main.choose_event("cover")
	main.accumulator = 0.0
	main.set_speed(1)
	main._process(main.hour_seconds*0.80/main.NORMAL_RATE)
	if not traffic_game.Events.ash_storm_active(traffic_game.state) or not dust.slots.is_empty():
		printerr("FAIL ash storm should quickly bury existing footprints")
		quit(1)
		return
	print("PASS walking footprints accumulate and ash storms bury them")
	quit(0)
