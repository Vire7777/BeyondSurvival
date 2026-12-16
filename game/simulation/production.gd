extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# Native production from the Economic Lab catalogue. Physical stocks have one writer: Ledger.
var state: Dictionary
var definitions: Dictionary
const ORDER = ["B06","B07","B09","B11","B13","B14","B39","B12","B15","B16","B18","B10","B29"]

func _init(shared: Dictionary) -> void:
	state = shared
	definitions = JSON.parse_string(FileAccess.get_file_as_string("res://content/production.json"))
	if not state.has("production"):
		state.production = {"hours":{},"last":{}}
	normalize_carry_keys()

static func make_carry_key(b: Dictionary, recipe: Dictionary) -> String:
	# Levels become floats after a JSON load: always key on the integer level.
	return str(b.id)+":"+str(int(b.level))+":"+str(recipe.name)

# Saves written before the fix may hold keys such as "building_08:1.0:élevage".
func normalize_carry_keys() -> void:
	var carry: Dictionary = state.production.get("carry",{})
	for key in carry.keys():
		var parts: PackedStringArray = str(key).split(":")
		if parts.size() < 3 or not parts[1].ends_with(".0"): continue
		parts[1] = str(int(float(parts[1])))
		var fixed: String = ":".join(parts)
		carry[fixed] = float(carry.get(fixed,0.0))+float(carry[key])
		carry.erase(key)

func definition(b: Dictionary) -> Dictionary:
	return definitions.get(b.definition_id,{}).get(str(int(b.level)),{})

const Mastery = preload("res://simulation/mastery.gd")

static func mastery(p: Dictionary, role: String) -> float:
	return Mastery.percent(p,role)

static func rank_for(p: Dictionary, role: String) -> int:
	return Mastery.rank_for(p,role)

static func multiplier(p: Dictionary, role: String) -> float:
	return Mastery.multiplier(p,role)

func recipe_share(b: Dictionary, recipe: Dictionary) -> float:
	if b.definition_id != "B12": return 1.0
	var weights: Dictionary = b.get("forge_allocation",{"outils":100,"armes":0,"armures":0})
	return float(weights.get(recipe.name,0))/100.0

# Health below 60 excludes work; skilled workers may exceed nominal output.
static func effective_fraction(hours: float, staff: int, condition: float) -> float:
	return maxf(0.0,hours / maxf(1.0, float(staff)*8.0))*clampf(condition/75.0,0.0,1.0)

# Exact integer recipe batches preserve every input/output ratio.
static func gcd_units(a: int, b: int) -> int:
	while b != 0:
		var remainder: int = a % b
		a = b
		b = remainder
	return a

func record(live: Array, agents, day: int) -> Dictionary:
	var hourly: Dictionary = {}
	var present: Dictionary = {}
	for p in live:
		if not p.alive or p.activity != "work" or p.work_id == "" or p.inside_id != p.work_id: continue
		var b: Dictionary = agents.building_by_id(p.work_id)
		if b.is_empty() or int(b.get("closed_until",0)) > day: continue
		var role: String = Mastery.domain(str(p.occupation_id))
		var limit: int = agents.total_jobs(b)
		if int(present.get(b.id,0)) >= limit: continue
		if float(p.get("health",100)) < 60.0: continue
		present[b.id] = int(present.get(b.id,0))+1
		var efficiency: float = multiplier(p,role)*LeaderEffects.work(state,str(b.definition_id))
		Mastery.learn(p,role)
		if b.definition_id in ORDER or b.definition_id in ["B17","B32","B30","B31","B43","B23","B24","B25","B26","B27","B36","B28","B33","B34","B35","B01"]:
			state.production.hours[b.id] = float(state.production.hours.get(b.id,0.0))+efficiency
			hourly[b.id] = float(hourly.get(b.id,0.0))+efficiency
		# Art studio: each artist hour adds the artist's quality to the day's works.
		if b.definition_id == "B32":
			if not state.production.has("art_work"): state.production.art_work = {}
			var work: Dictionary = state.production.art_work.get(b.id,{"sum":0.0,"hours":0})
			work.sum = float(work.sum)+efficiency*clampf(float(b.get("condition",100))/75.0,0.0,1.0)
			work.hours = int(work.hours)+1
			state.production.art_work[b.id] = work
	return hourly

func close_day(ledger, day: int, clear_hours: bool = true, hourly: Dictionary = {}, incremental: bool = false) -> void:
	state.production.last = {}
	# Service places accumulate while the staff works and close when it leaves
	# (per-trade timetables, content/schedules.json). Cleared at midnight;
	# a non-incremental close is a whole day.
	if not incremental or not state.production.has("service_slots"): state.production.service_slots = {}
	if not state.production.has("service_carry"): state.production.service_carry = {}
	if not state.production.has("service_day"): state.production.service_day = {}
	for b in state.map.buildings:
		# The art studio sells visits to its works, not places (see publish_art).
		if b.definition_id not in ["B17","B30","B31","B43","B23","B24","B25","B26","B27","B36","B28"]: continue
		var spec: Dictionary = definition(b)
		var fraction: float = effective_fraction(float((hourly if incremental else state.production.hours).get(b.id,0.0)),int(spec.staff),float(b.get("condition",100)))
		if int(b.get("closed_until",0)) > day: fraction = 0.0
		var amount: float = float(spec.capacity)*fraction
		if fraction > 0.0: state.production.service_day[b.id] = day
		if b.definition_id in ["B23","B24","B25","B26","B27"]:
			# A shrine serves while its clerk attends: one place an hour.
			state.production.service_slots[b.id] = 1 if fraction > 0.0 else 0
		elif incremental and fraction <= 0.0:
			# Timetables (2026-12-11): a venue serves only while its staff is at work.
			state.production.service_slots[b.id] = 0
			state.production.service_carry[b.id] = 0.0
		else:
			var total: float = amount + float(state.production.service_carry.get(b.id,0.0))
			var count: int = floori(total) if amount > 0.0 else 0
			state.production.service_slots[b.id] = int(state.production.service_slots.get(b.id,0))+count
			state.production.service_carry[b.id] = total-count
	for kind in ORDER:
		for b in state.map.buildings:
			if b.definition_id != kind: continue
			var spec: Dictionary = definition(b)
			var hours: float = float((hourly if incremental else state.production.hours).get(b.id,0.0))
			if kind == "B15": hours *= 0.5 # Remaining time allocated to maintenance.
			var fraction: float = effective_fraction(hours,int(spec.staff),float(b.get("condition",100)))
			if int(b.get("closed_until",0)) > day: fraction = 0.0
			var report: Dictionary = {"hours":hours,"nominal_hours":int(spec.staff)*8,"fraction":fraction,"inputs":{},"outputs":{},"blocked":[]}
			for recipe in spec.recipes:
				var planned: float = fraction*recipe_share(b,recipe)
				if not state.production.has("carry"): state.production.carry = {}
				var carry_key: String = make_carry_key(b,recipe)
				if incremental: planned += float(state.production.carry.get(carry_key,0.0))
				if planned <= 0.0: continue
				var feasible: float = planned
				for key in recipe.inputs:
					feasible = minf(feasible,float(ledger.amount(key))/maxf(1.0,float(recipe.inputs[key])))
				for key in recipe.outputs:
					feasible = minf(feasible,float(ledger.room(key))/maxf(1.0,float(recipe.outputs[key])))
				# Lab kitchen: retain two drinking rations per living resident.
				if kind == "B10":
					var population: int = 0
					for person in state.residents:
						if person.alive and person.get("presence", "resident") != "expedition": population += 1
					var drinking_reserve: int = population*2
					feasible = minf(feasible,float(maxi(0,ledger.amount("R06.potable")-drinking_reserve))/maxf(1.0,float(recipe.inputs["R06.potable"])))
					# Four quarter-portions per meal; Lab target is 2 meals/person + 100.
					var meal_room: int = maxi(0,(population*2+100)*4-ledger.amount("R05.portion"))
					feasible = minf(feasible,float(meal_room)/maxf(1.0,float(recipe.outputs["R05.portion"])))
				# Blocked means limited by inputs or storage room, measured before whole-quantum
				# rounding: carrying a fraction of a batch to the next hour is not a blockage.
				var limited: bool = feasible < planned-0.000001
				var delta: Dictionary = {}
				# Batch only whole recipe quanta; retain fractional progress, not blocked output.
				if incremental:
					var divisor: int = 0
					for quantities in [recipe.inputs,recipe.outputs]:
						for key in quantities:
							divisor = gcd_units(divisor,absi(int(quantities[key])))
					var quantum: float = 1.0/float(maxi(1,divisor))
					if quantum > 0.0:
						var whole: float = floorf(feasible/quantum+0.00000001)*quantum
						state.production.carry[carry_key] = maxf(0.0,feasible-whole)
						feasible = whole
				var has_output: bool = false
				for key in recipe.outputs:
					var qty: int = roundi(float(recipe.outputs[key])*feasible) if incremental else floori(float(recipe.outputs[key])*feasible)
					if qty > 0:
						delta[key] = qty
						has_output = true
				if not has_output:
					report.blocked.append(recipe.name)
					continue
				for key in recipe.inputs:
					delta[key] = int(delta.get(key,0))-(roundi(float(recipe.inputs[key])*feasible) if incremental else ceili(float(recipe.inputs[key])*feasible))
				if ledger.apply(delta,"production:"+str(recipe.name),b.id):
					for key in delta:
						var bucket: Dictionary = report.outputs if int(delta[key]) > 0 else report.inputs
						bucket[key] = int(bucket.get(key,0))+absi(int(delta[key]))
				else:
					report.blocked.append(recipe.name)
				if limited and not recipe.name in report.blocked: report.blocked.append(recipe.name)
			state.production.last[b.id] = report
	if clear_hours: state.production.hours.clear()

# Art studio (decision 2026-12-11): the artists' hours give the average quality of the
# day's works. At the end of their shift it replaces the quality shown until then, so
# visitors before 17 h see the previous day's works and after 17 h the new ones.
const ART_TIERS = [0.7,0.9,1.1,1.3] # quality thresholds of the 1 to 5 j visit prices

func publish_art(day: int) -> void:
	var work_by_studio: Dictionary = state.production.get("art_work",{})
	for b in state.map.buildings:
		if b.definition_id != "B32" or not work_by_studio.has(b.id): continue
		var work: Dictionary = work_by_studio[b.id]
		if int(work.hours) <= 0: continue
		b.art_quality = snappedf(float(work.sum)/int(work.hours),0.01)
		b.art_day = day
	state.production.art_work = {}

static func art_price(b: Dictionary) -> int:
	var quality: float = float(b.get("art_quality",0.0))
	if quality <= 0.0: return 0
	var tokens: int = 1
	for threshold in ART_TIERS:
		if quality >= threshold: tokens += 1
	return tokens*100
