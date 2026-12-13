extends RefCounted
const SIZE: int = 21
const STREET_LINES = [1, 5, 10, 15, 19]
const DIRS = [Vector2i(1,0), Vector2i(0,1), Vector2i(-1,0), Vector2i(0,-1)]
var roads: Dictionary = {}
var path_cache: Dictionary = {}

func generate(rng: RandomNumberGenerator) -> Dictionary:
	# The logical grid remains square. The twelve checked layouts give irregular
	# enclosures, connected access and varied clustering. Old saves keep their map.
	var raw = JSON.parse_string(FileAccess.get_file_as_string("res://content/organic_layouts.json"))
	if not raw is Dictionary or not raw.get("layouts",[]) is Array or raw.layouts.is_empty():
		return generate_classic(rng)
	var index: int = rng.randi_range(0,raw.layouts.size()-1)
	var template: Dictionary = raw.layouts[index]
	var kinds: Array = raw.kinds
	var tiles: Array = template.tiles.duplicate(true)
	var buildings: Array = []
	var parcels: Array = []
	for i in range(kinds.size()):
		var p: Array = template.occupied[i].duplicate()
		var bid: String = "building_%02d" % (i+1)
		var pid: String = "parcel_%02d" % (i+1)
		buildings.append({"id":bid,"definition_id":kinds[i],"parcel_id":pid,"pos":p,"entry":[int(p[0])-1,int(p[1])],"level":1,"owner":"public"})
		parcels.append({"id":pid,"pos":p,"building_id":bid,"sector_id":"sector_%d_%d" % [int(p[0])/10,int(p[1])/10]})
		for y in range(int(p[1]),int(p[1])+2):
			for x in range(int(p[0]),int(p[0])+2):
				tiles[y][x] = "building"
	for pos in template.vacant:
		var p: Array = pos.duplicate()
		parcels.append({"id":"parcel_%02d" % (parcels.size()+1),"pos":p,"building_id":"","sector_id":"sector_%d_%d" % [int(p[0])/10,int(p[1])/10]})
	var names: Array = ["Cendrebrune", "Gris-Fer", "La Veille", "Roche-Cendre", "Fer-Froid", "Les Braises", "Gris-Roc", "Le Rempart", "Cendrevieille", "La Traverse"]
	var map: Dictionary = {"name":names[rng.randi_range(0,names.size()-1)],"size":SIZE,"tiles":tiles,"buildings":buildings,"parcels":parcels,"gate":template.gate.duplicate(),"layout":"organic_%02d" % index}
	rebuild(map)
	if not errors(map).is_empty():
		return generate_classic(rng)
	return map

func generate_classic(rng: RandomNumberGenerator) -> Dictionary:
	var tiles: Array = []
	for y in range(SIZE):
		var row: Array = []
		for x in range(SIZE):
			var cell: String = "ground"
			if x == 0 or y == 0 or x == SIZE - 1 or y == SIZE - 1:
				cell = "wall"
			elif x in STREET_LINES or y in STREET_LINES:
				cell = "road"
			if x == 10 and y == 20:
				cell = "gate"
			row.append(cell)
		tiles.append(row)
	var slots: Array = []
	for y in [2, 6, 11, 16]:
		for x in [2, 6, 11, 16]:
			slots.append([x, y])
	# Seeded Fisher-Yates, never Array.shuffle() (global RNG).
	for i in range(slots.size()-1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp = slots[i]
		slots[i] = slots[j]
		slots[j] = tmp
	var kinds = ["B01", "B02", "B02", "B03", "B04", "B06", "B08", "B09", "B10"]
	var buildings: Array = []
	var parcels: Array = []
	# Anchor gate service near the gate, retaining the rest of the random layout.
	var gate_slot: Array = [11,16]
	slots.erase(gate_slot)
	for i in range(kinds.size()):
		var p: Array = gate_slot if kinds[i] == "B04" else slots.pop_back()
		var bid: String = "building_%02d" % (i+1)
		var parcel_id: String = "parcel_%02d" % (parcels.size()+1)
		var entry: Array = [int(p[0])-1,int(p[1])]
		buildings.append({"id":bid,"definition_id":kinds[i],"parcel_id":parcel_id,"pos":p,"entry":entry,"level":1,"owner":"public"})
		parcels.append({"id":parcel_id,"pos":p,"building_id":bid,"sector_id":"sector_%d_%d" % [int(p[0])/10,int(p[1])/10]})
		for y in range(int(p[1]),int(p[1])+2):
			for x in range(int(p[0]),int(p[0])+2):
				tiles[y][x] = "building"
	for p in slots:
		parcels.append({"id":"parcel_%02d" % (parcels.size()+1),"pos":p,"building_id":"","sector_id":"sector_%d_%d" % [int(p[0])/10,int(p[1])/10]})
	var names = ["Cendrebrune", "Gris-Fer", "La Veille", "Roche-Cendre", "Fer-Froid", "Les Braises", "Gris-Roc", "Le Rempart", "Cendrevieille", "La Traverse"]
	var map: Dictionary = {"name":names[rng.randi_range(0,names.size()-1)],"size":SIZE,"tiles":tiles,"buildings":buildings,"parcels":parcels,"gate":[10,20]}
	rebuild(map)
	return map

# Surrounds the generated town with a ring of burned forest (outside tiles) where the
# bastion can later grow beyond its walls (decision 2026-12-13). Shifts every cell.
func pad(map: Dictionary, ring: int) -> void:
	var n: int = int(map.size)
	var size: int = n+2*ring
	var tiles: Array = []
	for y in range(size):
		var row: Array = []
		for x in range(size):
			var inside: bool = x >= ring and y >= ring and x < n+ring and y < n+ring
			row.append(map.tiles[y-ring][x-ring] if inside else "outside")
		tiles.append(row)
	map.tiles = tiles
	map.size = size
	map.gate = [int(map.gate[0])+ring,int(map.gate[1])+ring]
	for b in map.buildings:
		b.pos = [int(b.pos[0])+ring,int(b.pos[1])+ring]
		if b.has("entry"): b.entry = [int(b.entry[0])+ring,int(b.entry[1])+ring]
	for parcel in map.parcels:
		parcel.pos = [int(parcel.pos[0])+ring,int(parcel.pos[1])+ring]
	rebuild(map)

func place_opening(map: Dictionary, opening: Array) -> void:
	# Keep the template's accessible parcels and perimeter. Its occupied
	# footprints are starting positions, not mandatory services.
	for parcel in map.parcels:
		if parcel.building_id != "":
			set_footprint(map,parcel.pos,"ground")
		parcel.building_id = ""
	map.buildings.clear()
	for i in range(opening.size()):
		var parcel: Dictionary = map.parcels[i]
		var definition: Dictionary = opening[i]
		var id := "building_%02d" % (i+1)
		var pos: Array = parcel.pos.duplicate()
		parcel.building_id = id
		map.buildings.append({
			"id":id,"definition_id":definition.id,"parcel_id":parcel.id,
			"pos":pos,"entry":[int(pos[0])-1,int(pos[1])],
			"level":definition.level,"owner":"public",
		})
		set_footprint(map,pos,"building")

func set_footprint(map: Dictionary, pos: Array, tile: String) -> void:
	for y in range(int(pos[1]),int(pos[1])+2):
		for x in range(int(pos[0]),int(pos[0])+2):
			map.tiles[y][x] = tile

func rebuild(map: Dictionary) -> void:
	roads.clear()
	path_cache.clear()
	for y in range(int(map["size"])):
		for x in range(int(map["size"])):
			if map.tiles[y][x] in ["road","gate"]:
				roads[Vector2i(x,y)] = true

func vec(cell: Array) -> Vector2i:
	return Vector2i(int(cell[0]),int(cell[1]))

func path(origin: Vector2i, destination: Vector2i) -> Array:
	if origin == destination:
		return []
	var key: String = "%d,%d:%d,%d" % [origin.x,origin.y,destination.x,destination.y]
	if path_cache.has(key):
		return path_cache[key]
	if not roads.has(origin) or not roads.has(destination):
		return []
	var queue: Array = [origin]
	var seen: Dictionary = {origin:origin}
	var cursor: int = 0
	while cursor < queue.size():
		var current: Vector2i = queue[cursor]
		cursor += 1
		if current == destination:
			var result: Array = []
			while current != origin:
				result.push_front([current.x,current.y])
				current = seen[current]
			if path_cache.size() >= 4096:
				path_cache.clear()
			path_cache[key] = result
			return result
		for direction in DIRS:
			var next: Vector2i = current + direction
			if roads.has(next) and not seen.has(next):
				seen[next] = current
				queue.append(next)
	return []

func errors(map: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	var occupied: Dictionary = {}
	var gate: Vector2i = vec(map.gate)
	for b in map.buildings:
		var entry: Vector2i = vec(b.entry)
		if not roads.has(entry) or path(entry,gate).is_empty():
			issues.append("Inaccessible building " + str(b.id))
		if b.get("perimeter_tower",false):
			continue
		var pos: Vector2i = vec(b.pos)
		for dy in range(2):
			for dx in range(2):
				var p: Vector2i = pos + Vector2i(dx,dy)
				if occupied.has(p) or p.x <= 0 or p.y <= 0 or p.x >= int(map.size)-1 or p.y >= int(map.size)-1 or roads.has(p):
					issues.append("Invalid footprint " + str(b.id))
				occupied[p] = b.id
	return issues
