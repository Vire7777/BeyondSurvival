extends RefCounted
## Graphic Lab 0.0.4. Presentation only: derive the environment from the real map.
## Build a single painted ground texture once per map, not on every frame/tick.
const Locale = preload("res://presentation/localization.gd")
const Perimeter = preload("res://presentation/perimeter.gd")
const EVO_ART: String = "res://art/defenses/evolutions/"
const ART: String = "res://art/environment/ash/"
const DEFENSE_ART: String = "res://art/defenses/base/"
const TOWER_SCALE: float = 1.77
const DIRS: Array = [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]
const HW: float = 32.0
const HH: float = 16.0
const PAD: int = 17
const EXIT_LENGTH: int = 13
const GROUND_POS := Vector2(-1536,-640)
const GROUND_SIZE := Vector2(3072,2048)
var available: bool = false
var textures: Dictionary = {}
var masks: Dictionary = {}
var definitions: Dictionary = {}
var evolution_definitions: Dictionary = {}
var gate_open: bool = false
var fog_texture: Texture2D
var decals: Dictionary = {}
var ground_source: Image
var ground_texture: Texture2D
var last_build_ms: float = 0.0
var defenses: Dictionary = {}
var defense_catalog: Dictionary = {}
var gate_count: int = 0
var gate_span: int = 0
var tower_count: int = 0
var wall_edges: int = 0
var wall_modules: int = 0
var burnt_objects: int = 0
var forest_clusters: int = 0
var fires: int = 0
var decal_count: int = 0
var builds: int = 0

func readable_image(tex: Texture2D) -> Image:
	if tex == null:
		return null
	var image: Image = tex.get_image()
	if image == null or image.is_empty():
		return null
	if image.is_compressed() and image.decompress() != OK:
		return null
	image.convert(Image.FORMAT_RGBA8)
	return image

func load_assets() -> bool:
	var raw = JSON.parse_string(FileAccess.get_file_as_string(ART+"environment_manifest.json"))
	if not raw is Dictionary or int(raw.get("version",0)) != 1:
		return false
	definitions = raw.get("sprites",{})
	if definitions.size() != 24:
		return false
	var terrain: Texture2D = load(ART+str(raw.get("ground","ash_field.jpg"))) as Texture2D
	ground_source = readable_image(terrain)
	if ground_source == null or ground_source.get_size() != Vector2i(3072,2048):
		return false
	for key in definitions:
		var tex: Texture2D = load(ART+str(definitions[key].file)) as Texture2D
		if tex == null:
			return false
		textures[key] = tex
		if bool(definitions[key].get("occluder",false)):
			var mask: Image = readable_image(tex)
			if mask == null:
				return false
			masks[key] = mask
	# Separate art/definition catalog; upgrades are deliberately not gameplay yet.
	var extra = JSON.parse_string(FileAccess.get_file_as_string(DEFENSE_ART+"defense_art.json"))
	var catalog = JSON.parse_string(FileAccess.get_file_as_string("res://content/defense_levels.json"))
	if not extra is Dictionary or int(extra.get("version",0)) != 1 or not catalog is Dictionary or int(catalog.get("schema_version",0)) != 1:
		return false
	defense_catalog = catalog.get("types",{})
	if defense_catalog.size() != 3:
		return false
	for key in ["gate_a","gate_b","gate_a_compact","gate_b_compact"]:
		if not extra.get("sprites",{}).has(key):
			return false
		var def: Dictionary = extra.sprites[key]
		var tex: Texture2D = load(DEFENSE_ART+str(def.file)) as Texture2D
		if tex == null:
			return false
		var mask: Image = readable_image(tex)
		if mask == null:
			return false
		definitions[key] = def
		textures[key] = tex
		masks[key] = mask
	var variants = JSON.parse_string(FileAccess.get_file_as_string(EVO_ART+"defense_variants.json"))
	if variants is Dictionary:
		evolution_definitions = variants
		for key in evolution_definitions:
			if not str(key).contains("_l2") and not str(key).contains("_l3") and not str(key).ends_with("_open"):
				load_evolution_asset(str(key))
	fog_texture = load("res://art/environment/edge_fog.png") as Texture2D
	for v in range(4):
		for prefix in ["path_a","path_b","path_point"]:
			var key: String = str(prefix)+str(v)
			var tex: Texture2D = load(ART+key+".png") as Texture2D
			var image: Image = readable_image(tex)
			if image == null:
				return false
			decals[key] = image
	for v in range(3):
		var key: String = "char_"+str(v)
		var tex: Texture2D = load(ART+key+".png") as Texture2D
		var image: Image = readable_image(tex)
		if image == null:
			return false
		decals[key] = image
	available = true
	return true

func iso(x: float,y: float) -> Vector2:
	return Vector2((x-y)*HW,(x+y)*HH)

func rough(x: int,y: int) -> Vector2:
	return iso(x,y)+Vector2(float(posmod(x*31+y*11,9)-4),float(posmod(x*7+y*13,5)-2))

func tile_at(map: Dictionary,p: Vector2i) -> String:
	var n: int = int(map["size"])
	if p.x < 0 or p.y < 0 or p.x >= n or p.y >= n:
		return "outside"
	return str(map.tiles[p.y][p.x])

func build_visual_cells(map: Dictionary) -> Dictionary:
	return Perimeter.cells(map)

func visual_has(cells: Dictionary,p: Vector2i) -> bool:
	return cells.has(p)

# Stable visual mixing, independent from the game's RNG and the time of day.
func variation(x: int,y: int,salt: int,seed: int,limit: int) -> int:
	var v: int = posmod(x*73856093+y*19349663+salt*83492791+seed,2147483647)
	v = (v ^ (v >> 13))*1274126177
	return posmod(v ^ (v >> 16),limit)

func make_item(asset: String,position: Vector2,depth: float,scale: float = 1.0) -> Dictionary:
	var def: Dictionary = definitions[asset]
	var dimensions := Vector2(float(def.width),float(def.height))*scale
	var rect := Rect2(position-Vector2(dimensions.x*0.5,dimensions.y*float(def.anchor)),dimensions)
	return {"kind":"environment","asset":asset,"pos":position,"depth":depth,"rect":rect}

# Stable IDs and immutable level-1 placements are independent of the sprite.
# Future authoritative levels must be stored in simulation state, not this cache.
func add_defense(result: Array,id: String,kind: String,asset: String,position: Vector2,depth: float,scale: float,edges: Array) -> void:
	var item: Dictionary = make_item(asset,position,depth,scale)
	item["defense_id"] = id
	item["visual_scale"] = scale
	result.append(item)
	defenses[id] = {"id":id,"type":kind,"level":1,"edges":edges,"pos":position,"asset":asset}

func load_evolution_asset(key: String) -> bool:
	if not evolution_definitions.has(key):
		return false
	var def: Dictionary = evolution_definitions[key]
	# Gate base keys intentionally replace the old portal artwork.
	if definitions.get(key,{}) == def and textures.has(key):
		return true
	var tex: Texture2D = load(EVO_ART+str(def.file)) as Texture2D
	if tex == null:
		return false
	var mask: Image = readable_image(tex)
	if mask == null:
		return false
	definitions[key] = def
	textures[key] = tex
	masks[key] = mask
	return true

func variant_key(base: String,level: int,opened: bool = false) -> String:
	var key: String = base+("_l%d" % level if level > 1 else "")
	if base.begins_with("gate_") and opened:
		key += "_open"
	return key if load_evolution_asset(key) else base

func resolved_item(item: Dictionary,level: int,opened: bool = false) -> Dictionary:
	var base: String = str(item.asset)
	var key: String = variant_key(base,level,opened)
	if key == base:
		return item
	var result: Dictionary = make_item(key,item.pos,float(item.depth),float(item.get("visual_scale",1.0)))
	result["defense_id"] = item.defense_id
	result["stable_order"] = item.get("stable_order",0)
	return result

func defense_name(id: String,language: String,level: int = 1) -> String:
	var entry: Dictionary = defenses.get(id,{})
	var def: Dictionary = defense_catalog.get(str(entry.get("type","")),{})
	var levels: Array = def.get("levels",[])
	if level < 1 or level > levels.size():
		return id
	return Locale.localized(levels[level-1],language,id)

func place_towers(result: Array,candidates: Array,gate: Vector2i,n: int,corridor: Dictionary) -> void:
	var chosen: Array = []
	# One lookout per outward direction, but visually seated just inside the wall.
	# The tower still watches the exterior edge; only its footprint moves inward.
	for d in DIRS:
		var best: Dictionary = {}
		var best_score: float = -100000.0
		for edge in candidates:
			if edge.normal != d:
				continue
			var cell: Vector2i = edge.cell
			if absi(cell.x-gate.x)+absi(cell.y-gate.y) < 5:
				continue
			var separated: bool = true
			for previous in chosen:
				if absi(cell.x-previous.x)+absi(cell.y-previous.y) < 6:
					separated = false
					break
			if not separated:
				continue
			var tangent: int = cell.x if d.x == 0 else cell.y
			var target: float = float(n-1)*(0.28 if d.x+d.y < 0 else 0.72)
			var score: float = float(cell.x*d.x+cell.y*d.y)*3.0-absf(float(tangent)-target)*2.0
			if score > best_score:
				best_score = score
				best = edge
		if best.is_empty():
			continue
		var cell: Vector2i = best.cell
		chosen.append(cell)
		var inward: Vector2i = -d
		var p: Vector2 = iso(float(cell.x)+float(inward.x)*0.62,float(cell.y)+float(inward.y)*0.62)
		var id: String = "tower_%d_%d_%d_%d" % [cell.x,cell.y,d.x,d.y]
		var edge_key: Array = [0,cell.y*2+d.y,cell.x] if d.x == 0 else [1,cell.x*2+d.x,cell.y]
		add_defense(result,id,"tower","tower",p,p.y/HH+0.12,TOWER_SCALE,[edge_key])
		tower_count += 1
		# Keep clutter away both inside the tower footprint and just outside its watch edge.
		var perpendicular := Vector2i(-d.y,d.x)
		for step in range(0,3):
			for offset in range(-1,2):
				corridor[cell+inward*step+perpendicular*offset] = true
		for step in range(1,3):
			for offset in range(-1,2):
				corridor[cell+d*step+perpendicular*offset] = true

func stamp(canvas: Image,asset: String,position: Vector2) -> void:
	var image: Image = decals.get(asset)
	if image == null:
		return
	var dims: Vector2i = image.get_size()
	var pos := Vector2i(roundi(position.x-GROUND_POS.x-float(dims.x)*0.5),roundi(position.y-GROUND_POS.y-float(dims.y)*0.5))
	# Skip stamps beyond the prepared world surface. No per-frame image writes.
	if pos.x < 0 or pos.y < 0 or pos.x+dims.x > canvas.get_width() or pos.y+dims.y > canvas.get_height():
		return
	canvas.blend_rect(image,Rect2i(Vector2i.ZERO,dims),pos)
	decal_count += 1

func rebuild(map: Dictionary,interior_edges: Array,interior_points: Array,seed: int) -> Array:
	var result: Array = []
	if not available or map.is_empty():
		return result
	var started: int = Time.get_ticks_usec()
	var n: int = int(map["size"])
	var runs: Dictionary = {}
	var exterior_edges: Dictionary = {}
	var corridor: Dictionary = {}
	var edges: Array = interior_edges.duplicate()
	var points: Array = interior_points.duplicate()
	var distances: Dictionary = {}
	var queue: Array = []
	defenses.clear()
	gate_count = 0
	gate_span = 0
	tower_count = 0
	wall_edges = 0
	wall_modules = 0
	burnt_objects = 0
	forest_clusters = 0
	fires = 0
	decal_count = 0
	var gate := Vector2i(int(map.gate[0]),int(map.gate[1]))
	var gate_normal := Vector2i.ZERO
	for d in DIRS:
		if tile_at(map,gate+d) == "outside":
			gate_normal = d
			break
	var gate_tangent := Vector2i(-gate_normal.y,gate_normal.x)
	var flanks: bool = gate_normal != Vector2i.ZERO
	for sign_value in [-1,1]:
		var flank: Vector2i = gate+gate_tangent*sign_value
		if tile_at(map,flank) != "wall" or tile_at(map,flank+gate_normal) != "outside":
			flanks = false
	var tower_candidates: Array = []
	var visual_cells: Dictionary = build_visual_cells(map)
	# Gather visual exterior edges from a lightly smoothed silhouette. This keeps
	# the organic bastion while removing small U-shaped crenel recesses on side walls.
	for cell in visual_cells.keys():
		distances[cell] = 0
		queue.append(cell)
	for y in range(n):
		for x in range(n):
			var cell := Vector2i(x,y)
			var actual_kind: String = tile_at(map,cell)
			var kind: String = actual_kind if actual_kind != "outside" else ("wall" if visual_has(visual_cells,cell) else "outside")
			if kind == "outside":
				continue
			for d in DIRS:
				if visual_has(visual_cells,cell+d):
					continue
				var mx: float = float(x)+float(d.x)*0.5
				var my: float = float(y)+float(d.y)*0.5
				var side: int = 0 if d.x == 0 else 1
				if kind == "gate" and d == gate_normal:
					# The portal replaces exactly the opening and its two flanking edges.
					# The aperture is transparent, not a blocking wall or closed door.
					var line: int = y*2+d.y if side == 0 else x*2+d.x
					var covered: Array = [[side,line,x if side == 0 else y]]
					if flanks:
						for sign_value in [-1,1]:
							var flank: Vector2i = gate+gate_tangent*sign_value
							covered.append([side,line,flank.x if side == 0 else flank.y])
					gate_span = covered.size()
					var gate_asset: String = ("gate_a" if side == 0 else "gate_b")+("" if flanks else "_compact")
					if d.x+d.y > 0:
						gate_asset += "_ext"
					add_defense(result,"gate_main","gate",gate_asset,iso(mx,my),mx+my+0.15,1.0,covered)
					gate_count = 1
					# Extend the visible approach out into the ash forest. This is
					# scenery only and cannot be mistaken for an expedition route.
					var last: Vector2 = rough(x,y)
					var perpendicular := Vector2i(-d.y,d.x)
					for step in range(1,EXIT_LENGTH+1):
						var next: Vector2i = cell+d*step
						if tile_at(map,next) != "outside":
							break
						var rp: Vector2 = rough(next.x,next.y)
						edges.append([last,rp])
						points.append(rp)
						last = rp
						for offset in range(-2,3):
							corridor[next+perpendicular*offset] = true
					continue
				if kind == "gate":
					continue
				wall_edges += 1
				if flanks and d == gate_normal and (cell == gate+gate_tangent or cell == gate-gate_tangent):
					# Accounted for by the portal's flanking sections.
					continue
				tower_candidates.append({"cell":cell,"normal":d})
				var line2: int = y*2+d.y if side == 0 else x*2+d.x
				var key := Vector2i(side,line2)
				var coords: Array = runs.get(key,[])
				var coord: int = x if side == 0 else y
				coords.append(coord)
				exterior_edges[Vector3i(side,line2,coord)] = d.x+d.y > 0
				runs[key] = coords
	# Join straight runs into 1-3 cell spans: metal sheets, container walls and
	# occasional lookout sections. Each span covers only existing boundary edges.
	for key in runs:
		var coords: Array = runs[key]
		coords.sort()
		var i: int = 0
		while i < coords.size():
			var finish: int = i+1
			while finish < coords.size() and int(coords[finish]) == int(coords[finish-1])+1 and bool(exterior_edges[Vector3i(key.x,key.y,int(coords[finish]))]) == bool(exterior_edges[Vector3i(key.x,key.y,int(coords[i]))]):
				finish += 1
			while i < finish:
				var remaining: int = finish-i
				var length: int = 2 if remaining == 4 else mini(3,remaining)
				var start: int = int(coords[i])
				var middle: float = float(start)+float(length-1)*0.5
				var fixed: float = float(key.y)*0.5
				var mx: float = middle if key.x == 0 else fixed
				var my: float = fixed if key.x == 0 else middle
				var roll: int = variation(start,key.y,4,seed,100)
				var v: int = 0 if roll < 46 else (1 if roll < 86 else 2)
				# Full containers/lookouts are best on wider spans.
				if length == 1:
					v = 0 if roll < 70 else 1
				var asset: String = "wall_%s%d_%d" % ["a" if key.x == 0 else "b",v,length]
				if bool(exterior_edges[Vector3i(key.x,key.y,start)]):
					asset += "_ext"
				var covered: Array = []
				for offset in range(length):
					# Store exact edge in doubled grid coordinates; no visual footprint logic.
					covered.append([key.x,key.y,start+offset])
				var id: String = "wall_%d_%d_%d_%d" % [key.x,key.y,start,length]
				add_defense(result,id,"wall",asset,iso(mx,my),mx+my+0.15+float(start)*0.0001+float(key.x)*0.00001,1.0,covered)
				wall_modules += 1
				i += length
	place_towers(result,tower_candidates,gate,n,corridor)
	# Bounded multi-source distance field: measure the distance to the true
	# enclosure, so the burned buffer follows its irregular silhouette.
	var cursor: int = 0
	while cursor < queue.size():
		var cell: Vector2i = queue[cursor]
		cursor += 1
		for d in DIRS:
			var next: Vector2i = cell+d
			if next.x < -PAD or next.y < -PAD or next.x >= n+PAD or next.y >= n+PAD or distances.has(next):
				continue
			distances[next] = int(distances[cell])+1
			queue.append(next)
	var stains: Array = []
	for y in range(-PAD,n+PAD):
		for x in range(-PAD,n+PAD):
			var cell := Vector2i(x,y)
			var distance: int = int(distances.get(cell,0))
			if distance <= 0 or corridor.has(cell):
				continue
			var roll: int = variation(x,y,11,seed,100)
			var position: Vector2 = iso(x,y)+Vector2(float(variation(x,y,12,seed,15)-7),float(variation(x,y,13,seed,9)-4))
			var asset: String = ""
			if distance <= 4:
				# The nearest strip is kept clear for visual access to the walls.
				# More charred trunks, broken wood and a few small surviving fires.
				if distance >= 2 and roll < 18:
					asset = "dead_tree"
				elif roll >= 18 and roll < 40:
					asset = "stump"
				elif distance >= 2 and distance <= 3 and roll >= 40 and roll < 44 and fires < 9:
					asset = "fire"
					fires += 1
				if asset != "":
					var scale: float = 0.78+float(variation(x,y,14,seed,46))/100.0
					result.append(make_item(asset,position,position.y/HH,scale))
					stains.append({"pos":position,"v":variation(x,y,15,seed,3)})
					burnt_objects += 1
			else:
				# Overlapping stands in the far band, with stable jitter and two
				# silhouettes. Some gaps are left at the transitional forest edge.
				if posmod(x,2) != 0 or posmod(y,2) != 0 or roll >= (70 if distance == 5 else 94):
					continue
				asset = "forest_"+str(variation(x,y,16,seed,2))
				var scale: float = (0.8 if distance == 5 else 0.91)+float(variation(x,y,17,seed,29))/100.0
				result.append(make_item(asset,position,position.y/HH,scale))
				forest_clusters += 1
	# One ground composite, regenerated only when the city map changes. Decals
	# are raster images, not hundreds of polygons sent again at every ash frame.
	ground_texture = null
	var canvas: Image = Image.create_from_data(ground_source.get_width(),ground_source.get_height(),ground_source.has_mipmaps(),Image.FORMAT_RGBA8,ground_source.get_data())
	if canvas == null:
		return []
	for stain in stains:
		stamp(canvas,"char_"+str(stain.v),stain.pos)
	for i in range(points.size()):
		stamp(canvas,"path_point"+str(variation(i,0,21,seed,4)),points[i])
	for i in range(edges.size()):
		var a: Vector2 = edges[i][0]
		var b: Vector2 = edges[i][1]
		var delta: Vector2 = b-a
		var side: String = "a" if delta.x*delta.y >= 0.0 else "b"
		stamp(canvas,"path_"+side+str(variation(i,0,22,seed,4)),(a+b)*0.5)
	ground_texture = ImageTexture.create_from_image(canvas)
	builds += 1
	last_build_ms = float(Time.get_ticks_usec()-started)/1000.0
	return result
