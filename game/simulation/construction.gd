extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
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
const Clearing = preload("res://simulation/clearing.gd")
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

# Upgrade (decision 2026-12-11): the next level costs the difference between the two
# levels' whole-site costs (level 2: once level 1, level 3: one and a half times).
# The building keeps working at its current level during the works, then switches.
static func upgrade_cost(definition_id: String, level: int) -> Dictionary:
	var now: Dictionary = cost(definition_id,level)
	var next: Dictionary = cost(definition_id,level+1)
	return {"R01":int(next.R01)-int(now.R01),"R02":int(next.R02)-int(now.R02),"R03":int(next.R03)-int(now.R03),"work":maxi(1,int(next.work)-int(now.work))}

static func can_upgrade(building: Dictionary) -> bool:
	return not building.is_empty() and not is_site(building) and not building.has("upgrade") and int(building.get("level",1)) < 3 and str(building.definition_id) != "B22"

# Works in progress on a building: a new site or an upgrade.
static func works(building: Dictionary) -> Dictionary:
	if building.has("site"): return building.site
	return building.get("upgrade",{})

# Called once a day, after wages: builders work and sites finish.
static func daily(sim, day: int) -> void:
	var state: Dictionary = sim.state
	var used: Dictionary = {}
	var released: bool = false
	# Clearing waste ground works like a site: lent workers first, then paid unemployed.
	if not Clearing.current(sim).is_empty():
		staff_site(sim,Clearing.current(sim),Clearing.CLEARING_ID,used)
		if int(Clearing.current(sim).done) >= int(Clearing.current(sim).work):
			Clearing.finish(sim,day)
			released = true
	for building in state.map.buildings:
		if works(building).is_empty(): continue
		# Saves made before v0.0.69 may hold staff hired on a site: they go back to building.
		if is_site(building):
			for p in state.residents:
				if p.alive and p.work_id == building.id:
					p.work_id = ""
					p.occupation_id = "unemployed"
					released = true
		var site: Dictionary = works(building)
		staff_site(sim,site,building.id,used)
		if int(site.done) >= int(site.work):
			release(state,building.id)
			if building.has("upgrade"):
				building.level = int(building.upgrade.to)
				building.erase("upgrade")
				released = true # more jobs: hiring runs again
				sim.log_fact("upgrade_done",{"id":building.id,"definition_id":building.definition_id,"level":int(building.level),"day":day})
				continue
			building.erase("site")
			building.closed_until = OPEN
			sim.log_fact("construction_done",{"id":building.id,"definition_id":building.definition_id,"level":int(building.level),"day":day})
	if released or not used.is_empty(): sim.agents.reconcile()

# One day of work on a site: workers the player lent come first (they keep their job and
# its wage, so the Council pays them nothing more), then paid unemployed builders.
static func staff_site(sim, site: Dictionary, site_id: String, used: Dictionary) -> void:
	var crew: int = 0
	for p in sim.state.residents:
		if crew >= MAX_BUILDERS or int(site.done) + crew >= int(site.work): break
		if not p.alive or used.has(p.id) or str(p.get("site_id","")) != site_id or p.presence != "resident" or int(p.health) < 60: continue
		used[p.id] = true
		crew += 1
	for p in sim.state.residents:
		if crew >= MAX_BUILDERS or int(site.done) + crew >= int(site.work): break
		if not p.alive or used.has(p.id) or int(p.age) < 18 or p.work_id != "" or str(p.get("site_id","")) != "" or p.presence != "resident" or int(p.health) < 60: continue
		var wage: int = builder_wage(sim.economy)
		if sim.economy.transfer("public",p.id,wage,"construction_wages",site_id) != wage: break
		sim.economy.transfer(p.id,"public",sim.economy.whole_round(wage*sim.economy.tax_rate()),"income_tax")
		used[p.id] = true
		crew += 1
	# A leader who knows sites (worker past, pragmatic) gets more out of each day.
	var extra: float = float(site.get("extra",0.0))+crew*(LeaderEffects.site_speed(sim.state)-1.0)
	site.extra = extra-floorf(extra)
	site.done = mini(int(site.work),int(site.done)+crew+int(floorf(extra)))
	site.crew = crew

# Lent workers (decision 2026-12-11): the player takes workers from their workplace to
# build. They keep their job and wage, spend their working hours on the site (their
# workshop produces less meanwhile) and go back when the site is finished.
static func lent(state: Dictionary, site_id: String) -> Array:
	var result: Array = []
	for p in state.residents:
		if p.alive and str(p.get("site_id","")) == site_id: result.append(p)
	return result

static func release(state: Dictionary, site_id: String) -> void:
	for p in lent(state,site_id): p.site_id = ""

static func lendable(sim, p: Dictionary) -> bool:
	if not p.alive or int(p.age) < 18 or p.presence != "resident" or p.work_id == "" or int(p.health) < 60: return false
	if p.occupation_id == "guard": return false # soldiers stay at their post
	if str(p.get("site_id","")) != "" or int(p.get("religious_employer",-1)) >= 0: return false
	var job: Dictionary = sim.agents.building_by_id(p.work_id)
	return not job.is_empty() and not is_site(job) and str(job.get("owner","public")) == "public"

# Sets the number of workers lent to a site (0 to MAX_BUILDERS) and returns it. The
# workers are taken from non-vital workplaces first, then from the most staffed ones.
static func lend(sim, site_id: String, count: int) -> int:
	if site_id == Clearing.CLEARING_ID:
		if Clearing.current(sim).is_empty(): return 0
	else:
		var building: Dictionary = sim.agents.building_by_id(site_id)
		if building.is_empty() or works(building).is_empty(): return 0
	count = clampi(count,0,MAX_BUILDERS)
	var current: Array = lent(sim.state,site_id)
	while current.size() > count:
		current.pop_back().site_id = ""
	if current.size() == count: return count
	var staff: Dictionary = {}
	for p in sim.state.residents:
		if p.alive and p.work_id != "": staff[p.work_id] = int(staff.get(p.work_id,0))+1
	var pool: Array = []
	for p in sim.state.residents:
		if lendable(sim,p): pool.append(p)
	var vital: Array = sim.agents.VITAL_JOBS
	pool.sort_custom(func(a,b):
		var va: bool = sim.agents.building_by_id(a.work_id).definition_id in vital
		var vb: bool = sim.agents.building_by_id(b.work_id).definition_id in vital
		if va != vb: return not va
		if int(staff[a.work_id]) != int(staff[b.work_id]): return int(staff[a.work_id]) > int(staff[b.work_id])
		return str(a.id) < str(b.id))
	for p in pool:
		if current.size() >= count: break
		p.site_id = site_id
		staff[p.work_id] = int(staff[p.work_id])-1
		current.append(p)
	return current.size()

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = Clearing.errors(state)
	for building in state.get("map",{}).get("buildings",[]):
		if not is_site(building): continue
		if int(building.site.done) < 0 or int(building.site.work) <= 0 or int(building.get("closed_until",0)) <= 0:
			issues.append("Invalid construction site "+str(building.id))
	for building in state.get("map",{}).get("buildings",[]):
		if not building.has("upgrade"): continue
		if int(building.upgrade.done) < 0 or int(building.upgrade.work) <= 0 or int(building.upgrade.to) != int(building.level)+1:
			issues.append("Invalid upgrade works "+str(building.id))
	return issues
