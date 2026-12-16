extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# Catalogue maintenance costs in milli-parts; all changes go through Ledger.
const ESSENTIAL = ["B06","B07","B09","B10","B11","B14","B15","B17","B18","B29","B39","B01","B02","B03","B04","B22"]
const PARTS = "R15"
# Provisional: one equivalent service hour installs 0.25 parts.
const PARTS_PER_HOUR = 250
var state: Dictionary

func _init(shared: Dictionary) -> void:
	state = shared
	if not state.has("maintenance"): state.maintenance = {"last":{},"capacity":0,"used":0}
	for b in state.map.buildings:
		b.condition = clampf(float(b.get("condition",100.0)),0.0,100.0)

func priority(b: Dictionary) -> int:
	var i: int = ESSENTIAL.find(b.definition_id)
	return i if i >= 0 else ESSENTIAL.size()

func close_day(production, ledger, economy, day: int) -> void:
	var capacity: int = 0
	for b in state.map.buildings:
		if b.definition_id == "B15" and int(b.get("closed_until",0)) <= day:
			capacity += floori(float(state.production.hours.get(b.id,0.0))*0.5*clampf(float(b.get("condition",100))/100.0,0.25,1.0)*PARTS_PER_HOUR)
	var remaining: int = capacity
	var buildings: Array = state.map.buildings.duplicate()
	buildings.sort_custom(func(a,b):
		if priority(a) != priority(b): return priority(a) < priority(b)
		if float(a.get("condition",100)) != float(b.get("condition",100)): return float(a.get("condition",100)) < float(b.get("condition",100))
		return str(a.id) < str(b.id))
	var reports: Dictionary = {}
	for b in buildings:
		var required: int = int(round(int(production.definition(b).get("maintenance_parts",0))*LeaderEffects.parts(state)))
		var before: float = float(b.get("condition",100))
		var owner: String = economy.owner(b.definition_id)
		var used: int = 0
		if required > 0:
			used = mini(required,mini(remaining,ledger.amount(PARTS)))
			# Private institutions reimburse the public stock at Lab price (12 tokens/part).
			# The assembly (B23) has no account of its own: its four public faiths pay.
			if owner != "public":
				used = mini(used,floori(float(economy.owner_funds(owner))*1000.0/1200.0))
			if used > 0 and ledger.apply({PARTS:-used},"maintenance",b.id):
				remaining -= used
				if owner != "public": economy.charge_owner(owner,"public",ceili(used*1.2),"maintenance",b.id)
			else:
				used = 0
			# Full daily maintenance restores 1 point, none loses 1 point.
			b.condition = clampf(before-1.0+2.0*float(used)/required,0.0,100.0)
		else:
			b.condition = before
		reports[b.id] = {"required":required,"used":used,"before":before,"after":b.condition}
	state.maintenance = {"last":reports,"capacity":capacity,"used":capacity-remaining}
