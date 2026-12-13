extends RefCounted
const Locale = preload("res://presentation/localization.gd")
const SOURCE = "res://content/regional_resources.json"
static var cached_catalog: Dictionary = {}
# Read once; callers only read the specification.
static func catalog() -> Dictionary:
	if cached_catalog.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
		cached_catalog = parsed if parsed is Dictionary else {}
	return cached_catalog
static func resource_name(key: String, language: String) -> String:
	var fr = {"R01":"Bois","R02":"Métal","R03":"Pierre","R04":"Carburant","R05.raw":"Nourriture","R06.raw":"Eau brute","R09":"Vêtements","R10":"Médicaments","R11":"Outils","R15":"Pièces mécaniques","R16":"Jetons","R17":"Rondes","R18":"Cuir","R20":"Meubles","R21":"Reliques"}
	var en = {"R01":"Wood","R02":"Metal","R03":"Stone","R04":"Fuel","R05.raw":"Food","R06.raw":"Raw water","R09":"Clothing","R10":"Medicine","R11":"Tools","R15":"Mechanical parts","R16":"Tokens","R17":"Rondes","R18":"Leather","R20":"Furniture","R21":"Relics"}
	return Locale.text(language,str(en.get(key,key)),str(fr.get(key,key)))

const RADIUS = 8
const SPECIAL_CHANCE: float = 0.12
const SPECIAL_BY_BIOME: Dictionary = {
	"plains": ["old_world_ruins", "abandoned_industrial_site", "lake"],
	"forest": ["old_world_ruins", "ruined_building"],
	"dense_forest": ["old_world_ruins", "ruined_building"],
	"marsh": ["ruined_building", "lake"],
	"hill": ["abandoned_industrial_site", "abandoned_mine", "volcanic_fissures"],
	"mountain": ["volcanic_fissures"]
}

func hex_distance(coord: Vector2i) -> int:
	return maxi(absi(coord.x),maxi(absi(coord.y),absi(coord.x+coord.y)))

func make_noise(value: int,freq: float) -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = int(posmod(value,2147483647))
	noise.frequency = freq
	return noise

func natural_terrain(coord: Vector2i,elevation_noise: FastNoiseLite,moisture_noise: FastNoiseLite,detail: FastNoiseLite) -> String:
	# Adapted from Haven v0.0.160 world.gd:_generate_natural_terrain.
	# Same relative frequencies, noise mixture and thresholds; seeded per game.
	var x: float = float(coord.x)+float(coord.y)*0.5
	var y: float = float(coord.y)*0.8660254
	var elevation: float = elevation_noise.get_noise_2d(x,y)*0.86+detail.get_noise_2d(x+311.0,y-227.0)*0.14
	var moisture: float = moisture_noise.get_noise_2d(x+100.0,y-100.0)*0.88+detail.get_noise_2d(x-419.0,y+173.0)*0.12
	if elevation < -0.40:
		return "water"
	if elevation < -0.11 and moisture > 0.02:
		return "marsh"
	if elevation > 0.42:
		return "mountain"
	if elevation > 0.20:
		return "hill"
	if moisture > 0.30:
		return "dense_forest"
	if moisture > -0.05:
		return "forest"
	return "plains"

func special_terrain(terrain: String, rng: RandomNumberGenerator) -> String:
	if not SPECIAL_BY_BIOME.has(terrain):
		return terrain
	if rng.randf() >= SPECIAL_CHANCE:
		return terrain
	var options: Array = SPECIAL_BY_BIOME[terrain]
	return str(options[rng.randi_range(0, options.size()-1)])

# Foreign bastions (decision 2026-12-10): three trade partners and the Burners'
# bastion stand on the regional map, 4 to 7 hexes from home and at least 4 hexes
# from one another, each in a ring of burned land like the home bastion. Only their
# own hex is known at the start; the Burners do not trade.
const SETTLEMENTS = ["partner_bastion","burner_bastion"]
const FOREIGN_KINDS = ["partner_bastion","partner_bastion","partner_bastion","burner_bastion"]

func foreign_bastions(seed_value: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 55219
	var candidates: Array = []
	for r in range(-RADIUS,RADIUS+1):
		for q in range(-RADIUS,RADIUS+1):
			var coord := Vector2i(q,r)
			var distance: int = hex_distance(coord)
			if distance >= 4 and distance <= RADIUS-1: candidates.append(coord)
	var chosen: Array = []
	var guard: int = 0
	while chosen.size() < FOREIGN_KINDS.size() and not candidates.is_empty() and guard < 1000:
		guard += 1
		var coord: Vector2i = candidates.pop_at(rng.randi_range(0,candidates.size()-1))
		var apart: bool = true
		for other in chosen:
			if hex_distance(coord-other.coord) < 4: apart = false
		if apart: chosen.append({"coord":coord,"kind":FOREIGN_KINDS[chosen.size()],"index":chosen.size()})
	return chosen

func generate_region(seed_value: int) -> Dictionary:
	var cells: Dictionary = {}
	var elevation: FastNoiseLite = make_noise(seed_value+18472,0.085)
	var moisture: FastNoiseLite = make_noise(seed_value+73491,0.095)
	var detail: FastNoiseLite = make_noise(seed_value+45821,0.18)
	var special_rng := RandomNumberGenerator.new()
	special_rng.seed = seed_value + 91537
	# Draw northern rows first, as Haven does via z_index. Radius 8 = 217 tiles.
	for r in range(-RADIUS,RADIUS+1):
		for q in range(-RADIUS,RADIUS+1):
			var coord := Vector2i(q,r)
			var distance: int = hex_distance(coord)
			if distance > RADIUS:
				continue
			var terrain: String = natural_terrain(coord,elevation,moisture,detail)
			if distance == 0:
				terrain = "bastion"
			elif distance == 1:
				terrain = "burned_forest" if terrain in ["forest","dense_forest"] else "burned_plains"
			elif distance <= 3 and terrain in ["plains","hill"]:
				# Coherent with the dense ash woods around the local city.
				terrain = "forest"
			if distance > 1:
				terrain = special_terrain(terrain, special_rng)
			cells[coord] = terrain
	for foreign in foreign_bastions(seed_value):
		for coord in cells.keys():
			var d: int = hex_distance(coord-foreign.coord)
			if d == 0: cells[coord] = foreign.kind
			elif d == 1 and not cells[coord] in SETTLEMENTS and hex_distance(coord) > 1:
				var natural: String = natural_terrain(coord,elevation,moisture,detail)
				cells[coord] = "burned_forest" if natural in ["forest","dense_forest"] else "burned_plains"
	return cells


# Relics (decision 2026-12-10): only ruins may hold some, and rarely. Each ruin
# rolls once, from the seed and its position: chance of holding relics, and how many.
const RELICS = {"old_world_ruins":{"chance":0.35,"max":3},"ruined_building":{"chance":0.15,"max":1}}

static func relic_count(seed_value: int, coord: Vector2i, terrain: String) -> int:
	if not RELICS.has(terrain): return 0
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value*1000003 + coord.x*7919 + coord.y*104729 + 4242
	if rng.randf() >= float(RELICS[terrain].chance): return 0
	return rng.randi_range(1,int(RELICS[terrain].max))

const REGEN = {"R01":0.0005,"R17":0.002,"R05.raw":0.002,"R18":0.001,"R06.raw":0.01}
static func key(coord: Vector2i) -> String:
	return "%d,%d" % [coord.x,coord.y]
func initialize(state: Dictionary) -> void:
	if state.has("region"):
		if not state.has("burned_balance_v049k"):
			var revised: Dictionary = catalog()
			for cell in state.region.values():
				if cell.terrain not in ["burned_plains","burned_forest"]: continue
				var caps: Dictionary = revised[cell.terrain].stock
				for k in caps:
					cell.stock[k] = minf(float(cell.stock.get(k,0)),float(caps[k]))
					if cell.report.has(k): cell.report[k] = minf(float(cell.report[k]),float(caps[k]))
			state.burned_balance_v049k = true
		if not state.has("foreign_bastions_v061"): add_foreign_bastions(state)
		if not state.has("relics_v063"): add_relics(state)
		return
	var specs: Dictionary = catalog()
	var cells: Dictionary = {}
	var generated: Dictionary = generate_region(int(state.seed))
	for coord in generated:
		var terrain: String = generated[coord]
		var spec: Dictionary = specs.get(terrain,{})
		var stock: Dictionary = spec.get("stock",{}).duplicate(true)
		var relics: int = relic_count(int(state.seed),coord,terrain)
		if relics > 0: stock["R21"] = relics
		var known: bool = hex_distance(coord) <= 1 or terrain in SETTLEMENTS
		cells[key(coord)] = {"terrain":terrain,"stock":stock,"report":stock.duplicate(true) if known else {},"visited":1 if known else -1,"danger":int(spec.get("danger",0)),"reported_danger":int(spec.get("danger",0)) if known else -1}
	state.region = cells
	state.burned_balance_v049k = true
	state.foreign_bastions_v061 = true
	state.relics_v063 = true

# Saves made before relics: roll the relics of ruins not dug yet.
func add_relics(state: Dictionary) -> void:
	for k in state.region:
		var cell: Dictionary = state.region[k]
		var parts: PackedStringArray = str(k).split(",")
		var coord := Vector2i(int(parts[0]),int(parts[1]))
		var relics: int = relic_count(int(state.seed),coord,str(cell.terrain))
		if relics > 0 and not cell.stock.has("R21"): cell.stock["R21"] = relics
	state.relics_v063 = true

# Saves made before the foreign bastions: put them and their burned rings on the map.
func add_foreign_bastions(state: Dictionary) -> void:
	var specs: Dictionary = catalog()
	var generated: Dictionary = generate_region(int(state.seed))
	for foreign in foreign_bastions(int(state.seed)):
		for coord in generated:
			if hex_distance(coord-foreign.coord) > 1: continue
			var cell: Dictionary = state.region.get(key(coord),{})
			var terrain: String = generated[coord]
			if cell.is_empty() or cell.terrain == terrain: continue
			var spec: Dictionary = specs.get(terrain,{})
			var stock: Dictionary = spec.get("stock",{}).duplicate(true)
			var known: bool = terrain in SETTLEMENTS
			state.region[key(coord)] = {"terrain":terrain,"stock":stock,"report":stock.duplicate(true) if known else {},"visited":1 if known else -1,"danger":int(spec.get("danger",0)),"reported_danger":int(spec.get("danger",0)) if known else -1}
	state.foreign_bastions_v061 = true
func regenerate(state: Dictionary) -> void:
	var specs: Dictionary = catalog()
	for cell in state.region.values():
		var spec: Dictionary = specs.get(cell.terrain,{})
		if spec.get("kind", "") != "normal" and cell.terrain != "lake": continue
		for k in cell.stock:
			var cap: float = float(spec.stock[k])
			cell.stock[k] = minf(cap,float(cell.stock[k])+cap*float(REGEN.get(k,0))*float(spec.get("regen_multiplier",1)))
static func abundance(amount: float, cap: float, language: String) -> String:
	var rank: int = 0 if amount <= 0 else clampi(ceili(amount/maxf(cap,0.001)*5),1,5)
	var labels_en := ["Depleted","Very little","Little","Moderate","Much","Abundant"]
	var labels_fr := ["Épuisée","Très peu","Peu","Quantité moyenne","Beaucoup","Énormément"]
	var labels := []
	for i in labels_en.size():
		labels.append(Locale.text(language,labels_en[i],labels_fr[i]))
	return labels[rank]
static func exhausted(cell: Dictionary, day: int) -> bool:
	if int(cell.get("visited",-1)) < 0 or cell.get("report",{}).is_empty(): return false
	for amount in cell.report.values():
		if float(amount)>0: return false
	return day-int(cell.visited)<=30 or cell.terrain not in ["plains","hill","forest","dense_forest","marsh","burned_plains","burned_forest","water","lake"]
