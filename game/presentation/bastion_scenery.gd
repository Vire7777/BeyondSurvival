extends RefCounted
## Street props and makeshift shelters are derived from the town and its households.
const TruckRoute = preload("res://presentation/bastion_truck_route.gd")
const EDGE_DIRS := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const FAMILIES_PER_TENT := 2
const PROP_SPACING := 2

var layout_key: int
var layout_ready := false
var requested_tents: int = -1
var fixtures: Array[Dictionary] = []
var camp_sites: Array[Vector2i] = []
var items: Array[Dictionary] = []
# Which tent each family without a home sleeps in: household id -> cell.
var household_tents: Dictionary = {}

# Families present in the bastion without a home, in a stable order.
static func unhoused_households(state: Dictionary) -> Array:
	var active_households: Dictionary = {}
	for resident in state.get("residents",[]):
		if resident.get("alive",false) and resident.get("presence","resident") in ["resident","expedition"]:
			active_households[resident.get("household_id","")] = true
	var unhoused: Array = []
	for household in state.get("households",[]):
		if str(household.get("home_id","")).is_empty() and active_households.has(household.id):
			unhoused.append(str(household.id))
	unhoused.sort()
	return unhoused

static func tents_needed(state: Dictionary) -> int:
	return ceili(float(unhoused_households(state).size())/FAMILIES_PER_TENT)

static func reserve_plot(reserved: Dictionary, pos: Array) -> void:
	var corner := Vector2i(int(pos[0]),int(pos[1]))
	for dy in range(2):
		for dx in range(2):
			reserved[corner+Vector2i(dx,dy)] = true

static func reserved_cells(map: Dictionary) -> Dictionary:
	var reserved: Dictionary = {}
	for parcel in map.parcels:
		reserve_plot(reserved,parcel.pos)
	for zone in map.get("wilds",[]):
		for pos in zone.get("plots",[]):
			reserve_plot(reserved,pos)
	for pos in map.get("outer",{}).get("plots",[]):
		reserve_plot(reserved,pos)
	return reserved

func sync(state: Dictionary, geometry: int, truck_route: TruckRoute, reset: bool) -> bool:
	var map: Dictionary = state.map
	var reserved := reserved_cells(map)
	var next_layout := hash([geometry,truck_route.route_key,reserved])
	var changed := reset or not layout_ready or next_layout != layout_key
	if changed:
		layout_key = next_layout
		layout_ready = true
		place_scenery(map,reserved,hash(state.seed),truck_route)
	var families := unhoused_households(state)
	var tents := ceili(float(families.size())/FAMILIES_PER_TENT)
	# Two families share each tent, the first ones in the first tents.
	household_tents.clear()
	for k in families.size():
		var site := k/FAMILIES_PER_TENT
		if site < camp_sites.size():
			household_tents[families[k]] = camp_sites[site]
	if not changed and tents == requested_tents:
		return false
	requested_tents = tents
	items.clear()
	var occupied: Dictionary = {}
	for i in mini(tents,camp_sites.size()):
		var cell := camp_sites[i]
		occupied[cell] = true
		items.append({"cell":cell,"asset":"shelter"})
	for fixture in fixtures:
		if not occupied.has(fixture.cell):
			items.append(fixture)
	return true

func place_scenery(map: Dictionary, reserved: Dictionary, seed_value: int, truck_route: TruckRoute) -> void:
	fixtures.clear()
	camp_sites.clear()
	var cells: Array[Vector2i] = []
	var priorities: Dictionary = {}
	var n := int(map["size"])
	# All footprints fit inside one cell. Preserve the road and the truck's turns.
	for y in range(1,n-1):
		for x in range(1,n-1):
			var cell := Vector2i(x,y)
			if map.tiles[y][x] != "ground" or reserved.has(cell):
				continue
			if truck_route.crosses_prop(TruckRoute.project(Vector2(cell)),0.24):
				continue
			var street := false
			for offset: Vector2i in EDGE_DIRS:
				if map.tiles[y+offset.y][x+offset.x] == "road":
					street = true
					break
			cells.append(cell)
			priorities[cell] = posmod(hash([seed_value,x,y]),10000)+(0 if street else 10000)
	if cells.is_empty():
		return
	cells.sort_custom(func(a,b): return priorities[a] < priorities[b])
	var prop_count := ceili(float(cells.size())/12.0)
	var used: Dictionary = {}
	for cell in cells:
		if fixtures.size() == prop_count:
			break
		if fixtures.any(func(item): return (cell-item.cell).length_squared() < PROP_SPACING*PROP_SPACING):
			continue
		var asset := "generator" if posmod(fixtures.size(),3) == 1 else "salvage"
		if fixtures.is_empty() and cells.size() >= 8:
			asset = "wreck"
		fixtures.append({"cell":cell,"asset":asset})
		used[cell] = true
	# Start the camp in the same pocket of clear ground and add tents outwards.
	# At high demand the camp can reuse the few cells occupied by decorative props.
	var anchor: Vector2i = cells.front()
	for cell in cells:
		if not used.has(cell):
			anchor = cell
			break
	camp_sites.assign(cells)
	camp_sites.sort_custom(func(a,b):
		if used.has(a) != used.has(b):
			return not used.has(a)
		var da: int = anchor.distance_squared_to(a)
		var db: int = anchor.distance_squared_to(b)
		return da < db or (da == db and priorities[a] < priorities[b]))
