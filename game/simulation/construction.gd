extends RefCounted
# Construction (decision 2026-12-11): a building costs wood, metal and stone, taken
# from the public stores when the site opens, plus person-days of work. Each day the
# site takes up to MAX_BUILDERS unemployed, healthy adults; the Council pays each one a
# builder's day wage. The building stands on its plot but stays closed until the work
# is done; then it opens and hires like any other building.
#
# Pilot costs come from GDD 03 §6 (B02, B06, B09, B12, B17, B27, B30); the other
# buildings use the cost of their family. Level 2 costs twice level 1 and level 3
# three and a half times (whole site, from bare ground).

const SOURCE = "res://content/construction.json"
const MAX_BUILDERS := 6
const LEVEL_FACTOR = {1:1.0,2:2.0,3:3.5}
const OPEN := 0 # closed_until value of a finished building
const SITE_CLOSED := 1000000000

static var cached: Dictionary = {}

static func table() -> Dictionary:
	if cached.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
		cached = parsed if parsed is Dictionary else {}
	return cached

# {"R01":milli,"R02":milli,"R03":milli,"work":person_days} for a building and level.
static func cost(definition_id: String, level: int) -> Dictionary:
	var data: Dictionary = table()
	var base: Dictionary = data.get("buildings",{}).get(definition_id,{})
	if base.is_empty(): base = data.get("families",{}).get(str(data.get("family",{}).get(definition_id,"workshop")),{})
	var factor: float = float(LEVEL_FACTOR.get(level,1.0))
	return {"R01":int(round(float(base.get("wood",0))*factor))*1000,"R02":int(round(float(base.get("metal",0))*factor))*1000,"R03":int(round(float(base.get("stone",0))*factor))*1000,"work":int(ceil(float(base.get("work",0))*factor))}

static func affordable(ledger, definition_id: String, level: int) -> bool:
	var c: Dictionary = cost(definition_id,level)
	for key in ["R01","R02","R03"]:
		if ledger.amount(key) < int(c[key]): return false
	return true

static func builder_wage(economy) -> int:
	var grid: Array = economy.config.wages.get("builder",[7])
	return int(grid[0])*100

static func is_site(building: Dictionary) -> bool:
	return building.has("site")

# Called once a day, after wages: builders work and sites finish.
static func daily(sim, day: int) -> void:
	var state: Dictionary = sim.state
	var used: Dictionary = {}
	var released: bool = false
	for building in state.map.buildings:
		if not is_site(building): continue
		# Saves made before v0.0.69 may hold staff hired on a site: they go back to building.
		for p in state.residents:
			if p.alive and p.work_id == building.id:
				p.work_id = ""
				p.occupation_id = "unemployed"
				released = true
		var site: Dictionary = building.site
		var crew: int = 0
		for p in state.residents:
			if crew >= MAX_BUILDERS or int(site.done) + crew >= int(site.work): break
			if not p.alive or used.has(p.id) or int(p.age) < 18 or p.work_id != "" or p.presence != "resident" or int(p.health) < 60: continue
			var wage: int = builder_wage(sim.economy)
			if sim.economy.transfer("public",p.id,wage,"construction_wages",building.id) != wage: break
			sim.economy.transfer(p.id,"public",sim.economy.whole_round(wage*sim.economy.tax_rate()),"income_tax")
			used[p.id] = true
			crew += 1
		site.done = int(site.done)+crew
		site.crew = crew
		if int(site.done) >= int(site.work):
			building.erase("site")
			building.closed_until = OPEN
			sim.log_fact("construction_done",{"id":building.id,"definition_id":building.definition_id,"level":int(building.level),"day":day})
	if released or not used.is_empty(): sim.agents.reconcile()

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	for building in state.get("map",{}).get("buildings",[]):
		if not is_site(building): continue
		if int(building.site.done) < 0 or int(building.site.work) <= 0 or int(building.get("closed_until",0)) <= 0:
			issues.append("Invalid construction site "+str(building.id))
	return issues
