extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
## Persistent residents, households and exclusive hourly activities.
const Support = preload("res://simulation/support.gd")
const Beliefs = preload("res://simulation/beliefs.gd")
const Mastery = preload("res://simulation/mastery.gd")
const BastionSetup = preload("res://simulation/bastion_setup.gd")
const FIRST_NAMES = ["Marek","Lina","Nika","Tomas","Ana","Ivo","Sara","Luka","Mila","Jan","Eva","Oskar","Tara","Ruben","Vera","Niko","Ada","Emil","Mira","Leon","Klara","Pavel","Nora","Sava","Iris","Elian","Lena","Dario","Mara","Tibor","Alina","Boris"]
const FAMILY_NAMES = ["Vidan","Kovac","Novak","Miren","Sorel","Varga","Brezan","Rusan","Petrov","Kral","Dalen","Javor","Vesel","Maret","Boran","Silva","Korven","Savin","Vran","Zoric","Lorin","Taren","Belan","Radev"]
var state: Dictionary
var catalog: Dictionary
var town

func _init(shared_state: Dictionary, definitions: Dictionary, topology) -> void:
	state = shared_state
	catalog = definitions
	town = topology

func building_for(definition_id: String) -> Dictionary:
	for b in state.map.buildings:
		if b.definition_id == definition_id:
			return b
	return {}

func building_by_id(id: String) -> Dictionary:
	for b in state.map.buildings:
		if b.id == id:
			return b
	return {}

func person(id: String) -> Dictionary:
	for p in state.residents:
		if p.id == id:
			return p
	return {}

func _shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size()-1,0,-1):
		var j: int = rng.randi_range(0,i)
		var tmp = items[i]
		items[i] = items[j]
		items[j] = tmp

func initialize(rng: RandomNumberGenerator, population: int = 0, starting_scale: float = 1.0) -> void:
	state.residents = []
	state.households = []
	# v0.0.51: 1000 tokens at 50 residents in normal difficulty; difficulty still scales it
	# (starting_scale = population/60 x difficulty factor, so the factor is recovered here).
	var difficulty_factor: float = starting_scale*float(BastionSetup.BASE_POPULATION)/50.0
	state.money = {"public":roundi(1000.0*difficulty_factor) if population == 50 else roundi(float(catalog.parameters.starting_public_jetons)*starting_scale)}
	if population > 0:
		initialize_bastion_population(rng,population)
		return
	var popular: Array = []
	for b in state.map.buildings:
		if b.definition_id == "B02":
			popular.append(b)
	var wealthy: Dictionary = building_for("B03")
	var adults: Array = []
	for h in range(20):
		var family: String = FAMILY_NAMES[h]
		var home: Dictionary = wealthy if h < 4 else popular[(h-4)%popular.size()]
		var household: Dictionary = {"id":"household_%02d" % (h+1),"name":family,"home_id":home.id,"class":"upper" if h < 4 else "popular","members":[]}
		state.households.append(household)
		for a in range(2):
			adults.append(_add_person(household, home, rng.randi_range(22,65), rng))
	for i in range(3):
		var h: Dictionary = state.households[rng.randi_range(0,19)]
		adults.append(_add_person(h,building_by_id(h.home_id),rng.randi_range(19,68),rng))
	for i in range(17):
		var h: Dictionary = state.households[rng.randi_range(0,19)]
		var age: int = rng.randi_range(1,11) if i < 10 else rng.randi_range(12,17)
		_add_person(h,building_by_id(h.home_id),age,rng)
	assign_initial_jobs(adults,rng,false)

func initialize_bastion_population(rng: RandomNumberGenerator, population: int) -> void:
	var adults: Array = []
	state.opening_population = population
	var workers_left := population-BastionSetup.UPPER_RESIDENTS
	for home in state.map.buildings:
		match home.definition_id:
			"B03":
				create_households(home,"upper",BastionSetup.UPPER_RESIDENTS,adults,rng)
			"B02":
				var residents := mini(workers_left,resident_capacity(home))
				create_households(home,"popular",residents,adults,rng)
				workers_left -= residents
	assign_initial_jobs(adults,rng,true)

func create_households(home: Dictionary, district: String, residents: int, adults: Array, rng: RandomNumberGenerator) -> void:
	while residents > 0:
		var index: int = state.households.size()
		var family: String = FAMILY_NAMES[index%FAMILY_NAMES.size()]
		var household := {"id":"household_%02d" % (index+1),"name":family,"home_id":home.id,"class":district,"members":[]}
		state.households.append(household)
		var size := mini(3,residents)
		if state.get("opening_population",0) == 50:
			# Ten three-person families, ten two-person families.
			size = mini(3 if index < 10 else 2,residents)
		for i in range(size):
			if i < 2:
				adults.append(_add_person(household,home,rng.randi_range(22,65),rng))
			else:
				var age := rng.randi_range(1,11) if rng.randi_range(0,2) < 2 else rng.randi_range(12,17)
				_add_person(household,home,age,rng)
		residents -= size

func assign_initial_jobs(adults: Array, rng: RandomNumberGenerator, use_actual_buildings: bool) -> void:
	_shuffle(adults,rng)
	var domains: Array = []
	for def in catalog.buildings.values():
		for slot in def.job_slots:
			var domain: String = Mastery.domain(str(slot.occupation))
			if not domain in domains: domains.append(domain)
	if not "official" in domains: domains.append("official")
	domains.sort()
	var ranked: Array = []
	for p in state.residents:
		if int(p.age)>=18: ranked.append(p)
	_shuffle(ranked,rng)
	# Existing upper households preferentially contain experienced adults.

	var ranks: Array = Mastery.initial_ranks(ranked.size())
	for i in range(ranked.size()):
		Mastery.seed_history(ranked[i],domains,rng,ranks[i])
	for p in state.residents:
		if int(p.age)<18: Mastery.seed_history(p,domains,rng)
	# The leader is the player (state.player), not a resident: the B01 official posts
	# are filled by ordinary recruitment like any other job.
	recruit(true)
	state.initial_money = 0
	for key in state.money:
		state.initial_money += int(state.money[key])

func fill_job(adults: Array, building: Dictionary, occupation: String, count: int) -> void:
	if building.is_empty():
		return
	for i in range(mini(count,adults.size())):
		var p: Dictionary = adults.pop_back()
		p.occupation_id = occupation
		p.work_id = building.id

func _add_person(household: Dictionary, home: Dictionary, age: int, rng: RandomNumberGenerator) -> Dictionary:
	var id: String = "resident_%03d" % (state.residents.size()+1)
	var skill_values: Dictionary = {}
	var keys: Array = catalog.skills.keys()
	keys.sort()
	for key in keys:
		skill_values[key] = rng.randi_range(3,25) if age < 18 else rng.randi_range(15,65)
	var p: Dictionary = {"id":id,"name":FIRST_NAMES[rng.randi_range(0,FIRST_NAMES.size()-1)]+" "+household.name,"age":age,"household_id":household.id,"home_id":home.id,"class":household["class"],"occupation_id":"child" if age < 12 else ("apprentice" if age < 18 else "unemployed"),"work_id":"","skills":skill_values,"health":rng.randi_range(85,100),"satiety":rng.randi_range(70,95),"hydration":rng.randi_range(70,95),"energy":rng.randi_range(80,100),"satisfaction":rng.randi_range(55,75),"support":rng.randi_range(45,75),"ration_sensitivity":rng.randi_range(1,3),"alive":true,"presence":"resident","pos":home.entry.duplicate(),"activity":"home","inside_id":home.id,"target_id":home.id,"meal_morning":-1,"meal_evening":-1,"food_received_today":0,"missed_food_today":0,"last_ration":0,"work_hours_today":0,"death_tick":-1}
	state.residents.append(p)
	household.members.append(id)
	state.money[id] = rng.randi_range(3,17) if state.get("opening_population",0) == 50 else (0 if age < 18 else rng.randi_range(40,100) if household["class"] == "upper" else rng.randi_range(3,35))
	return p

func resident_capacity(b: Dictionary) -> int:
	var capacities: Dictionary = {"B02":[38,40,60],"B03":[12,20,30]}
	return int(capacities.get(b.definition_id,[0,0,0])[clampi(int(b.level),1,3)-1])

func job_capacity(b: Dictionary, slot: Dictionary) -> int:
	var base: int = int(slot.count)
	var level: int = clampi(int(b.level),1,3)
	if slot.has("levels"):
		return int(slot.levels[level-1])
	if b.definition_id in ["B22","B04"]:
		return base*level
	if b.definition_id == "B01":
		return base+2*(level-1)
	if b.definition_id == "B08":
		return base+2*(level-1)
	if b.definition_id == "B10":
		return base+(3 if slot.occupation == "cook" else 1)*(level-1)
	return base+int(ceil(float(base)/2.0))*(level-1)

func total_jobs(b: Dictionary) -> int:
	var total: int = 1 if b.definition_id == "B01" else 0
	for slot in catalog.buildings[b.definition_id].job_slots:
		total += job_capacity(b,slot)
	return total

# Family links are stable even if a household changes address.
func ensure_parent_links() -> void:
	for child in state.residents:
		if int(child.age)>=18 or child.has("parent_ids"): continue
		child.parent_ids = []
		for adult in state.residents:
			if int(adult.age)>=18 and adult.household_id == child.household_id:
				child.parent_ids.append(adult.id)

func reconcile() -> void:
	ensure_parent_links()
	var used: Dictionary = {}
	var sizes: Dictionary = {}
	for hh in state.households:
		var size: int = 0
		for id in hh.members:
			if person(id).get("alive",false):
				size += 1
		sizes[hh.id] = size
		var home: Dictionary = building_by_id(hh.home_id)
		if size == 0:
			hh.home_id = ""
			continue
		if home.is_empty() or int(used.get(hh.home_id,0))+size > resident_capacity(home):
			hh.home_id = ""
		else:
			used[home.id] = int(used.get(home.id,0))+size
	for hh in state.households:
		if hh.home_id == "" and int(sizes[hh.id]) > 0:
			var preferred: String = "B03" if hh["class"] == "upper" else "B02"
			for kind in [preferred,"B02" if preferred == "B03" else "B03"]:
				for b in state.map.buildings:
					if b.definition_id == kind and int(used.get(b.id,0))+int(sizes[hh.id]) <= resident_capacity(b):
						hh.home_id = b.id
						used[b.id] = int(used.get(b.id,0))+int(sizes[hh.id])
						break
				if hh.home_id != "":
					break
		for id in hh.members:
			var p: Dictionary = person(id)
			p.home_id = hh.home_id
			p["class"] = "homeless" if hh.home_id == "" else ("upper" if building_by_id(hh.home_id).definition_id == "B03" else "popular")
	recruit()

func recruit(initial: bool = false) -> void:
	var vacancies: Array = []
	for b in state.map.buildings:
		if int(b.get("closed_until",0)) > int(state.tick/24)+1: continue
		for slot in catalog.buildings[b.definition_id].job_slots:
			var count: int = mini(job_capacity(b,slot),int(b.get("open_jobs",{}).get(str(slot.occupation),job_capacity(b,slot))))
			if b.definition_id == "B23":
				var free_total: int = count
				for p in state.residents:
					if p.alive and p.work_id == b.id and p.occupation_id == slot.occupation: free_total -= 1
				for faith in range(4):
					var remaining: int = int(count/4)
					for p in state.residents:
						if p.alive and p.work_id == b.id and p.occupation_id == slot.occupation and Beliefs.employer(p) == faith:
							remaining -= 1
					for i in range(maxi(0,mini(remaining,free_total))):
						vacancies.append({"id":b.id,"job":slot.occupation,"faith":faith,"vital":b.definition_id in VITAL_JOBS})
						free_total -= 1
				continue
			for p in state.residents:
				if p.alive and p.work_id == b.id and p.occupation_id == slot.occupation:
					count -= 1
			for i in range(maxi(0,count)):
				vacancies.append({"id":b.id,"job":slot.occupation,"vital":b.definition_id in VITAL_JOBS})
	var seekers: Array = []
	for p in state.residents:
		if not p.alive or p.presence == "expedition": continue
		for field in ["inside_id","target_id","work_id"]:
			if building_by_id(str(p.get(field,""))).is_empty(): p[field] = ""
		if p.work_id == "" and int(p.age) >= 18:
			p.occupation_id = "unemployed"
			if int(p.get("rehire_after_tick",0)) <= int(state.tick): seekers.append(p)
		if p.inside_id == "" and p.activity != "rest": p.activity = "travel"
	if initial:
		match_initial(seekers,vacancies)
	else:
		match_vacancies(seekers,vacancies)

# Hungarian minimum-cost assignment on a square padded matrix.
# Dummy slots represent unemployment; dummy residents represent vacancies.
func match_initial(seekers: Array, vacancies: Array) -> void:
	var n: int = maxi(seekers.size(),vacancies.size())
	if n == 0: return
	var u: Array = []
	var v: Array = []
	var match_row: Array = []
	var way: Array = []
	for a in [u,v,match_row,way]:
		a.resize(n+1)
		a.fill(0)
	for i in range(1,n+1):
		match_row[0] = i
		var j0: int = 0
		var minimum: Array = []
		minimum.resize(n+1)
		minimum.fill(1000000000)
		var used: Array = []
		used.resize(n+1)
		used.fill(false)
		while true:
			used[j0] = true
			var i0: int = match_row[j0]
			var delta: int = 1000000000
			var j1: int = 0
			for j in range(1,n+1):
				if used[j]: continue
				var score: int = recruitment_score(seekers[i0-1],vacancies[j-1]) if i0<=seekers.size() and j<=vacancies.size() else 0
				var cost: int = 800-score-int(u[i0])-int(v[j])
				if cost < int(minimum[j]):
					minimum[j] = cost
					way[j] = j0
				if int(minimum[j]) < delta:
					delta = minimum[j]
					j1 = j
			for j in range(n+1):
				if used[j]:
					u[match_row[j]] += delta
					v[j] -= delta
				else: minimum[j] -= delta
			j0 = j1
			if match_row[j0] == 0: break
		while j0 != 0:
			var previous: int = way[j0]
			match_row[j0] = match_row[previous]
			j0 = previous
	for j in range(1,vacancies.size()+1):
		var i: int = match_row[j]-1
		if i >= 0 and i < seekers.size() and religious_eligible(seekers[i],vacancies[j-1]):
			seekers[i].religious_employer = slot_faith(vacancies[j-1])
			seekers[i].work_id = vacancies[j-1].id
			seekers[i].occupation_id = vacancies[j-1].job

# Highest knowledge match first globally, deterministic tie break by resident and vacancy order.
# Already employed residents are never candidates.
func religious_eligible(p: Dictionary, slot: Dictionary) -> bool:
	var bid: String = building_by_id(slot.id).get("definition_id","")
	var faith: int = slot_faith(slot)
	return faith < 0 or Beliefs.value(p,faith) >= 0.2

func slot_faith(slot: Dictionary) -> int:
	var bid: String = building_by_id(slot.id).get("definition_id","")
	if bid == "B23": return int(slot.get("faith",-1))
	if bid in ["B24","B25","B26","B27"]: return int(bid.substr(1))-24
	return -1

# Water, food, upkeep and care posts are filled before any other job, so that a short
# workforce never leaves the vital chain understaffed (decision 2026-12-10).
const VITAL_JOBS = ["B06","B07","B09","B10","B11","B14","B15","B17","B29","B39"]
func recruitment_score(p: Dictionary, slot: Dictionary) -> int:
	if not religious_eligible(p,slot): return -1
	if bool(slot.get("vital",false)): return 1000000+experience_score(p,slot)
	return experience_score(p,slot)

func experience_score(p: Dictionary, slot: Dictionary) -> int:
	var faith: int = slot_faith(slot)
	if faith < 0: return Mastery.hours(p,str(slot.job))
	return int(round(400.0*Beliefs.value(p,faith)+0.5*Mastery.hours(p,"clerk")))

func match_vacancies(seekers: Array, vacancies: Array) -> void:
	seekers = seekers.filter(func(p): return p.alive and int(p.age) >= 18 and p.work_id == "" and p.occupation_id == "unemployed" and p.presence != "expedition")
	while not seekers.is_empty() and not vacancies.is_empty():
		var best: int = -1
		var person_index: int = 0
		var slot_index: int = 0
		for i in range(seekers.size()):
			for j in range(vacancies.size()):
				if not religious_eligible(seekers[i],vacancies[j]): continue
				var score: int = recruitment_score(seekers[i],vacancies[j])
				if score > best:
					best = score
					person_index = i
					slot_index = j
		if best < 0: break
		var p: Dictionary = seekers.pop_at(person_index)
		var slot: Dictionary = vacancies.pop_at(slot_index)
		p.religious_employer = slot_faith(slot)
		p.work_id = slot.id
		p.occupation_id = slot.job

# Vacant posts of a finished building, per occupation (decision 2026-12-12).
func vacancies(b: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if b.is_empty() or b.has("site"): return out
	for slot in catalog.buildings[b.definition_id].job_slots:
		var count: int = job_capacity(b,slot)
		for p in state.residents:
			if p.alive and p.work_id == b.id and p.occupation_id == slot.occupation: count -= 1
		if count > 0: out[str(slot.occupation)] = int(out.get(str(slot.occupation),0))+count
	return out

func vacant_total(b: Dictionary) -> int:
	var n: int = 0
	for v in vacancies(b).values(): n += int(v)
	return n

# Moves up to count workers from one building to the vacant posts of another, least
# experienced in their current job first. Lent and travelling workers stay put.
func transfer(from_id: String, to_id: String, count: int) -> int:
	var target: Dictionary = building_by_id(to_id)
	var open: Dictionary = vacancies(target)
	var movers: Array = []
	for p in state.residents:
		if p.alive and p.work_id == from_id and p.presence == "resident" and str(p.get("site_id","")) == "": movers.append(p)
	movers.sort_custom(func(a,b): return Mastery.hours(a,str(a.occupation_id)) < Mastery.hours(b,str(b.occupation_id)) or (Mastery.hours(a,str(a.occupation_id)) == Mastery.hours(b,str(b.occupation_id)) and str(a.id) < str(b.id)))
	var moved: int = 0
	for p in movers:
		if moved >= count: break
		var job: String = ""
		for k in open.keys():
			if int(open[k]) > 0: job = k; break
		if job == "": break
		open[job] = int(open[job])-1
		p.work_id = to_id
		p.occupation_id = job
		p.religious_employer = -1
		p.activity = "travel"
		moved += 1
	return moved

func dismiss(id: String) -> bool:
	var p: Dictionary = person(id)
	if p.is_empty() or not p.alive or p.work_id == "": return false
	p.work_id = ""
	p.site_id = ""
	p.religious_employer = -1
	p.occupation_id = "unemployed"
	p.activity = "home"
	# One day cooling-off prevents immediate return to the position just vacated.
	p.rehire_after_tick = int(state.tick)+24
	return true

func choose_visit(p: Dictionary, hour: int, day: int, idx: int) -> Dictionary:
	var options: Array = []
	for b in state.map.buildings:
		# Paid venues are visited only when the visit is bought (art studio: aspirations).
		if b.definition_id in ["B23","B24","B25","B26","B27","B30","B31","B43","B32"]: continue
		var kind: String = catalog.buildings[b.definition_id].visit
		if kind == "" or kind == "secret":
			continue
		if kind == "care" and int(p.health) >= 75:
			continue
		if kind == "school" and (int(p.age) >= 18 or int(p.age) < 6 or hour > 15):
			continue
		if kind in ["adult_leisure","administration","expedition"] and int(p.age) < 18:
			continue
		if kind == "training" and p.occupation_id != "guard":
			continue
		if kind in ["shopping","administration","expedition"] and (hour > 18 or hour < 8):
			continue
		if kind == "spiritual" and idx % 3 == 0:
			continue
		options.append(b)
	if options.is_empty():
		return {}
	return options[(idx + day*3 + int(hour/2)) % options.size()]

# Working timetables per trade (content/schedules.json, decision 2026-12-11).
static var schedule_book: Dictionary = {}

func schedules() -> Dictionary:
	if schedule_book.is_empty():
		schedule_book = JSON.parse_string(FileAccess.get_file_as_string("res://content/schedules.json"))
	return schedule_book

func schedule_for(p: Dictionary) -> Dictionary:
	var book: Dictionary = schedules()
	var kind: String = "standard"
	if p.work_id != "" and int(p.age) >= 18:
		var work: Dictionary = building_by_id(p.work_id)
		if not work.is_empty(): kind = str(book.by_building.get(work.definition_id,"standard"))
		if p.occupation_id == "clerk" and int(p.get("religious_employer",-1)) in [0,1,2,3]: kind = "faith"
	var variants: Array = book.schedules[kind]
	var idx: int = int(str(p.id).get_slice("_",1))
	if kind == "standard" or variants.size() == 1: return variants[idx % variants.size()]
	# Colleagues of one venue alternate between variants, so it stays staffed.
	var rank: int = 0
	for other in state.residents:
		if other.alive and other.work_id == p.work_id and int(str(other.id).get_slice("_",1)) < idx: rank += 1
	return variants[rank % variants.size()]

static func in_span(hour: int, span: Array) -> bool:
	var a: int = int(span[0])
	var b: int = int(span[1])
	return (hour >= a and hour < b) if a <= b else (hour >= a or hour < b)

static func work_hour(schedule: Dictionary, hour: int) -> bool:
	for span in schedule.work:
		if in_span(hour,span): return true
	return false

func plan(p: Dictionary, hour: int, day: int) -> Dictionary:
	var home: Dictionary = building_by_id(p.home_id)
	var restaurants: Array = []
	for b in state.map.buildings:
		if b.definition_id == "B10":
			restaurants.append(b)
	var restaurant: Dictionary = restaurants[int(str(p.id).get_slice("_",1)) % restaurants.size()] if not restaurants.is_empty() else home
	# Stable individual timetable, no random draws during hourly simulation.
	var idx: int = int(str(p.id).get_slice("_",1))
	var schedule: Dictionary = schedule_for(p)
	var employed: bool = p.work_id != "" and int(p.age) >= 18 and not bool(p.get("striking",false)) and not (int(state.get("army",{}).get("militia_day",-1)) == day and p.occupation_id != "guard")
	if int(p.health) <= 25 or int(p.energy) <= 8:
		# Weak or exhausted, but still fed: someone who stayed in bed through meals
		# never got their strength back and starved.
		if not in_span(hour,schedule.sleep) and not restaurant.is_empty():
			if hour >= int(schedule.meals[0]) and int(p.meal_morning) != day:
				return {"activity":"meal","target":restaurant,"meal":"meal_morning"}
			if hour >= int(schedule.meals[1]) and int(p.meal_evening) != day:
				return {"activity":"meal","target":restaurant,"meal":"meal_evening"}
		return {"activity":"rest","target":home,"meal":""}
	if employed and int(p.health) >= 60 and work_hour(schedule,hour):
		# A worker lent to a construction site spends the working hours there.
		var site: Dictionary = building_by_id(str(p.get("site_id","")))
		return {"activity":"work","target":site if not site.is_empty() else building_by_id(p.work_id),"meal":""}
	if in_span(hour,schedule.sleep):
		return {"activity":"rest","target":home,"meal":""}
	# Free hours: meals at the first free hour from each meal time, then care, visits.
	if hour >= int(schedule.meals[0]) and int(p.meal_morning) != day and not restaurant.is_empty():
		return {"activity":"meal","target":restaurant,"meal":"meal_morning"}
	if hour >= int(schedule.meals[1]) and int(p.meal_evening) != day and not restaurant.is_empty():
		return {"activity":"meal","target":restaurant,"meal":"meal_evening"}
	if int(p.health) < 60:
		var clinic: Dictionary = building_for("B17")
		if not clinic.is_empty():
			return {"activity":"care","target":clinic,"meal":""}
	# Visit a venue, another household or spend time outdoors. No invented productive jobs.
	var venue: Dictionary = choose_visit(p,hour,day,idx)
	if not venue.is_empty():
		return {"activity":catalog.buildings[venue.definition_id].visit,"target":venue,"meal":""}
	if not state.households.is_empty():
		var visit: Dictionary = state.households[(idx + day) % state.households.size()]
		var destination: Dictionary = building_by_id(visit.home_id)
		if not destination.is_empty(): return {"activity":"leisure","target":destination,"meal":""}
	return {"activity":"home","target":home,"meal":""}

func move_and_act(p: Dictionary, plan_data: Dictionary) -> Dictionary:
	var before: Vector2i = town.vec(p.pos)
	var target: Dictionary = plan_data.target
	if target.is_empty():
		target = building_by_id(p.home_id)
		plan_data = {"activity":plan_data.activity if plan_data.activity == "rest" else "home","target":target,"meal":""}
	if target.is_empty():
		p.inside_id = ""
		p.target_id = ""
		p.activity = "rest" if plan_data.activity == "rest" else "leisure"
		return {"id":p.id,"steps":[p.pos.duplicate()],"activity":p.activity,"meal":""}
	var goal: Vector2i = town.vec(target.entry)
	var previous_inside: String = str(p.get("inside_id",""))
	var steps: Array = [[before.x,before.y]]
	if before != goal:
		var route: Array = town.path(before,goal)
		if route.is_empty():
			return {"id":p.id,"steps":steps,"activity":p.activity,"meal":""}
		steps.append_array(route)
	# Complete the connected road journey within this hourly interval.
	# Logical positions stay on roads; doorway segments are visual only.
	p.pos = target.entry.duplicate()
	p.target_id = target.id
	p.activity = plan_data.activity
	p.inside_id = target.id
	if previous_inside != target.id:
		if previous_inside != "":
			var source: Dictionary = building_by_id(previous_inside)
			if not source.is_empty():
				steps.push_front(doorway(source))
		steps.append(doorway(target))
	return {"id":p.id,"steps":steps,"activity":p.activity,"meal":plan_data.meal if p.activity == "meal" else ""}

func doorway(b: Dictionary) -> Array:
	# Approach the footprint on the same side as its connected road entry.
	return b.get("door",[float(b.pos[0])-0.45,float(b.pos[1])+0.35])

func decay(p: Dictionary) -> void:
	p.satiety = maxi(0,int(p.satiety)-2)
	p.hydration = maxi(0,int(p.hydration)-3)
	match p.activity:
		"rest": p.energy = mini(100,int(p.energy)+9)
		"work": p.energy = maxi(0,int(p.energy)-3)
		"travel": p.energy = maxi(0,int(p.energy)-2)
		_: p.energy = maxi(0,int(p.energy)-1)

func finish_health(p: Dictionary) -> bool:
	# Hourly hunger/thirst affect health but cannot kill before daily Lab threshold.
	var damage: int = 0
	if int(p.satiety) <= 10: damage += 2
	if int(p.hydration) <= 10: damage += 4
	if int(p.energy) <= 5: damage += 1
	if damage > 0:
		p.health = maxi(1,int(p.health)-damage)
	elif int(p.satiety) >= 55 and int(p.hydration) >= 45 and int(p.energy) >= 40:
		p.health = mini(100,int(p.health)+1)
	return false

func close_day(p: Dictionary) -> void:
	if p.presence == "expedition":
		p.food_received_today = 0
		p.missed_food_today = 0
		p.work_hours_today = 0
		return
	# The provisional political response is individual and based on actual access.
	var housing: int = 0 if p.home_id == "" else (85 if p["class"] == "upper" else 65)
	var target: int = int(round((float(p.satiety)+float(p.hydration)+float(p.energy)+float(p.health)+housing)/5.0))
	p.satisfaction = clampi(int(round(float(p.satisfaction)*0.55+float(target)*0.45)),0,100)
	# Missing quarter-portions out of the eight expected per day (two full meals).
	var shortage: int = 8-clampi(int(p.get("demography_quarters",4*int(p.get("demography_meals",0)))),0,8)
	# Each part is recorded under its own cause (support.gd).
	# A generous ration (125 %, ten quarters a day) is appreciated: +2 instead of +1.
	var fed_gain: int = 2 if int(p.get("food_received_today",0)) >= 10 else 1
	Support.change(p,fed_gain if shortage == 0 else -maxi(1,int(round(float(shortage)*float(p.ration_sensitivity)/2.0))),"food")
	if int(p.health) < 50:
		Support.change(p,-2,"health")
	if p.has("aspiration"):
		var opinion: float = float(p.aspiration.get("opinion",50.0))
		var previous: float = float(p.aspiration.get("applied_opinion",50.0))
		var delta: int = int(opinion-previous)
		Support.change(p,delta,"aspiration")
		p.aspiration.applied_opinion = previous+delta
	# Income tax: residents who earn a wage feel the rate chosen by the player. The
	# effect is kept in hundredths of a point and applied as it reaches whole points.
	if p.work_id != "" and int(p.age) >= 18:
		var percent: int = int(state.economy.get("tax_percent",20))
		var mood: int = int(p.get("tax_mood",0)) + (20-percent)*3
		Support.change(p,int(mood/100),"tax")
		p.tax_mood = mood % 100
	p.food_received_today = 0
	p.missed_food_today = 0
	p.work_hours_today = 0

# Daily spontaneous immigration, independent of B41. The external account funds arrivals.
# 0 or 1 adult a day, with no condition on beds or stocks (decision 2026-12-11):
# newcomers without a bed are homeless until housing is built; controlling the flow
# is the Passeur relay's (B41) job.
# Passeur relay (B41, decision 2026-12-11): once built, the player sets how many
# adults may arrive a day, from 0 (immigration closed) to 3. Without it, 0 to 3 a day.
const MAX_IMMIGRANTS := 3

func relay_open() -> bool:
	for b in state.map.buildings:
		if b.definition_id == "B41" and not b.has("site"): return true
	return false

func immigration_quota() -> int:
	# The Council may close the gate to newcomers for a while (homeless event).
	if int(state.get("immigration_closed_until",-1)) > int(state.tick/24): return 0
	if not relay_open(): return MAX_IMMIGRANTS
	return clampi(int(state.get("immigration_quota",MAX_IMMIGRANTS)),0,MAX_IMMIGRANTS)

func immigrate(economy, day_index: int) -> int:
	if int(state.get("last_immigration_day",-1)) >= day_index: return 0
	state.last_immigration_day = day_index
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.seed)*173 + day_index*7919
	var domains: Array = []
	for def in catalog.buildings.values():
		for slot in def.job_slots:
			var domain: String = Mastery.domain(str(slot.occupation))
			if not domain in domains: domains.append(domain)
	if not "official" in domains: domains.append("official")
	domains.sort()
	var count: int = mini(rng.randi_range(0,3),immigration_quota())
	# A law turning away newcomers of another origin cuts arrivals by about 40 %, a
	# quarantine for everyone by about 10 %; the society's identity also counts
	# (society.gd: dictatorship 0.8, republic 1.1, segregated 0.9). The fraction left
	# is drawn, so that a small count is not rounded down to nothing.
	var origin: String = str(state.get("laws",{}).get("origin","open"))
	var regimes: Array = state.get("society",{}).get("regimes",[])
	var factor: float = (0.6 if origin == "closed" else (0.9 if origin == "quarantine" else 1.0))*(0.8 if "dictatorship" in regimes else 1.0)*(1.1 if "republic" in regimes else 1.0)*(0.9 if "segregated" in regimes else 1.0)
	if factor != 1.0 and count > 0:
		var scaled: float = count*factor
		count = int(scaled)+(1 if rng.randf() < scaled-int(scaled) else 0)
	for i in range(count):
		var index: int = state.households.size()+1
		var hh: Dictionary = {"id":"household_%02d" % index,"name":FAMILY_NAMES[rng.randi_range(0,FAMILY_NAMES.size()-1)],"home_id":"","class":"popular","members":[]}
		state.households.append(hh)
		var p: Dictionary = _add_person(hh,{"id":"","entry":state.map.gate},rng.randi_range(18,65),rng)
		mark_newcomer(p)
		var roll: int = rng.randi_range(1,100)
		var rank: int = 0 if roll<=30 else (1 if roll<=65 else (2 if roll<=85 else (3 if roll<=95 else 4)))
		Mastery.seed_history(p,domains,rng,rank)
		p.economic_traits = {}
		for key in ["alcohol","gambling","risk","brothel","culture","thrift","fervor"]:
			p.economic_traits[key] = rng.randf()
		p.faith = rng.randi_range(-1,4)
		p.job_xp = {}
		for key in p.profession_hours:
			p.job_xp[key] = int(p.profession_hours[key])/8
		p.mafia_support = false
		state.economy.balances[p.id] = 0
		var wealth: int = rng.randi_range(3,17) + rank - 1
		economy.transfer("external",p.id,maxi(0,wealth)*100,"immigration")
		state.money[p.id] = int(economy.balance(p.id)/100)
	reconcile()
	return count

# Newcomers (2026-12-15) are seen walking up the outer path to the gate, dressed in rags,
# until an adult has done a first hour of work and a child has entered a home.
func mark_newcomer(p: Dictionary) -> void:
	p.newcomer = true
	p.support = clampi(int(p.get("support",50))+LeaderEffects.newcomer_support(state),0,100)
	p.arrived_tick = int(state.get("tick",0))

static func settle_newcomer(p: Dictionary) -> void:
	if not p.has("newcomer"): return
	if int(p.age) >= 18:
		if p.activity == "work" and p.work_id != "" and p.inside_id == p.work_id: p.erase("newcomer")
	elif str(p.home_id) != "" and p.inside_id == p.home_id:
		p.erase("newcomer")

# A family of refugees admitted by the Council (event): adults of 18-50 with a few
# tokens, children of 2-15. They arrive at the gate like other newcomers.
func admit_family(economy, adult_count: int, child_count: int, rng: RandomNumberGenerator) -> Array:
	var index: int = state.households.size()+1
	var hh: Dictionary = {"id":"household_%02d" % index,"name":FAMILY_NAMES[rng.randi_range(0,FAMILY_NAMES.size()-1)],"home_id":"","class":"popular","members":[]}
	state.households.append(hh)
	var added: Array = []
	for i in range(adult_count+child_count):
		var age: int = rng.randi_range(18,50) if i < adult_count else rng.randi_range(2,15)
		var p: Dictionary = _add_person(hh,{"id":"","entry":state.map.gate},age,rng)
		mark_newcomer(p)
		Mastery.seed_history(p,["official"],rng)
		p.economic_traits = {}
		for key in ["alcohol","gambling","risk","brothel","culture","thrift","fervor"]:
			p.economic_traits[key] = rng.randf()
		p.faith = rng.randi_range(-1,4)
		p.job_xp = {}
		for key in p.get("profession_hours",{}):
			p.job_xp[key] = int(p.profession_hours[key])/8
		p.mafia_support = false
		state.economy.balances[p.id] = 0
		if i < adult_count: economy.transfer("external",p.id,rng.randi_range(0,3)*100,"immigration")
		state.money[p.id] = int(economy.balance(p.id)/100)
		added.append(p.id)
	reconcile()
	return added

# Demography (decision 2026-12-11): one year lasts 30 days.
# - Each resident has a birthday day in the 30-day year (from the id). On it the age
#   rises by one: a child becomes an apprentice at 12 and looks for work at 18.
# - From 60, each birthday carries a risk of dying of old age: 2 % per year above 55
#   (10 % at 60, 30 % at 70, 50 % at 80), at most 90 %.
# - A household with a woman of 18 to 42 and a man of 18 or more, both at home and
#   fed, may have a child: 1 % a day (about 26 % a year), at most one a year, and only
#   while the bastion has a free bed.
const DAYS_PER_YEAR := 30
const FEMALE_NAMES = ["Lina","Nika","Ana","Sara","Mila","Eva","Tara","Vera","Ada","Mira","Klara","Nora","Iris","Lena","Mara","Alina"]

static func gender_of(p: Dictionary) -> String:
	if p.has("gender"): return str(p.gender)
	return "female" if str(p.name).get_slice(" ",0) in FEMALE_NAMES else "male"

func birthday_offset(p: Dictionary) -> int:
	return (str(p.id).get_slice("_",1).to_int()*7) % DAYS_PER_YEAR

func free_beds() -> int:
	var alive: int = 0
	for p in state.residents:
		if p.alive and p.presence != "departed": alive += 1
	var beds: int = 0
	for b in state.map.buildings: beds += resident_capacity(b)
	return beds-alive

func die(p: Dictionary, cause: String, economy) -> void:
	p.death_cause = cause
	p.death_tick = int(state.tick)
	p.health = 0
	p.alive = false
	p.presence = "deceased"
	p.activity = "deceased"
	p.work_id = ""
	p.inside_id = ""
	p.target_id = ""
	economy.close_wallet(p)
	state.deaths = int(state.deaths)+1
	var counts: Dictionary = state.get("death_causes",{})
	counts[cause] = int(counts.get(cause,0))+1
	state.death_causes = counts

# Returns {"born":[ids],"dead":[ids]} for the day.
func age_and_births(economy, day_index: int) -> Dictionary:
	var result: Dictionary = {"born":[],"dead":[]}
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.seed)*6007 + day_index*15485863
	for p in state.residents.duplicate():
		if not p.alive or p.presence == "departed": continue
		if (day_index+birthday_offset(p)) % DAYS_PER_YEAR != 0: continue
		p.age = int(p.age)+1
		if int(p.age) == 12 and p.occupation_id == "child": p.occupation_id = "apprentice"
		if int(p.age) == 18 and p.occupation_id in ["child","apprentice"]: p.occupation_id = "unemployed"
		if int(p.age) >= 60 and rng.randf() < minf(0.9,float(int(p.age)-55)*0.02):
			die(p,"old_age",economy)
			result.dead.append(p.id)
	var beds: int = free_beds()
	for hh in state.households:
		if beds <= 0: break
		if str(hh.get("home_id","")) == "" or day_index-int(hh.get("last_birth_day",-1000)) < DAYS_PER_YEAR: continue
		var mother: Dictionary = {}
		var father: Dictionary = {}
		for id in hh.members:
			var m: Dictionary = person(id)
			if m.is_empty() or not m.alive or m.presence != "resident" or int(m.get("hunger_stress",0)) >= 10 or int(m.get("thirst_stress",0)) >= 10: continue
			if gender_of(m) == "female" and int(m.age) >= 18 and int(m.age) <= 42 and mother.is_empty(): mother = m
			elif gender_of(m) == "male" and int(m.age) >= 18 and father.is_empty(): father = m
		if mother.is_empty() or father.is_empty() or rng.randf() >= 0.01: continue
		var home: Dictionary = building_by_id(str(hh.home_id))
		if home.is_empty(): continue
		var baby: Dictionary = _add_person(hh,home,0,rng)
		var female: bool = rng.randf() < 0.5
		var pool: Array = FIRST_NAMES.filter(func(n): return (n in FEMALE_NAMES) == female)
		baby.name = str(pool[rng.randi_range(0,pool.size()-1)])+" "+str(hh.name)
		baby.gender = "female" if female else "male"
		baby.parent_ids = [mother.id,father.id]
		baby.economic_traits = {}
		for key in ["alcohol","gambling","risk","brothel","culture","thrift","fervor"]:
			baby.economic_traits[key] = rng.randf()
		baby.faith = int(mother.get("faith",-1))
		baby.job_xp = {}
		baby.profession_hours = {}
		baby.mafia_support = false
		state.economy.balances[baby.id] = 0
		state.money[baby.id] = 0
		hh.last_birth_day = day_index
		beds -= 1
		result.born.append(baby.id)
	if not result.born.is_empty() or not result.dead.is_empty(): reconcile()
	return result

# Daily deprivation and mortality follow the active Lab.
func close_demography(economy, day_index: int) -> Array:
	var departed: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.seed)*419 + day_index*104729
	for p in state.residents:
		if not p.alive or p.presence == "expedition": continue
		var meals: int = clampi(int(p.get("demography_meals",0)),0,2)
		var drinks: int = clampi(int(p.get("demography_drinks",0)),0,2)
		# Hunger follows quarters actually eaten: +2 per missing full meal, proportionally.
		var quarters: int = clampi(int(p.get("demography_quarters",meals*4)),0,8)
		# A member who left or came back today ate expedition rations for the meals and
		# drinks missed at the bastion (they used to starve on departure and return days).
		if int(state.tick)-int(p.get("expedition_tick",-1000)) <= 24:
			quarters = 8
			drinks = 2
		p.hunger_stress = maxi(0,int(p.get("hunger_stress",0))+ceili((8-quarters)/2.0)-(2 if quarters>=8 else 0))
		p.thirst_stress = maxi(0,int(p.get("thirst_stress",0))+(2-drinks)*5-(2 if drinks==2 else 0))
		p.demography_meals = 0
		p.demography_quarters = 0
		p.demography_drinks = 0
		var stress: int = int(p.hunger_stress)+int(p.thirst_stress)
		if stress >= 100:
			var cause: String = "mixed" if int(p.hunger_stress)>0 and int(p.thirst_stress)>0 else ("hunger" if int(p.hunger_stress)>0 else "thirst")
			p.death_cause = cause
			p.death_tick = int(state.tick)
			p.health = 0
			p.alive = false
			p.presence = "deceased"
			p.activity = "deceased"
			p.work_id = ""
			p.inside_id = ""
			p.target_id = ""
			economy.close_wallet(p)
			state.deaths = int(state.deaths)+1
			var counts: Dictionary = state.get("death_causes",{})
			counts[cause] = int(counts.get(cause,0))+1
			state.death_causes = counts
			departed.append(p.id)
			continue
		if stress < 45 or stress >= 100 or rng.randf() >= 0.03: continue
		departed.append_array(emigrate(p,economy))
	# Organised emigration (Passeur relay, decision 2026-12-11): when the player opens it,
	# 0 to 2 of the most discontented adults (satisfaction under 50) leave each day.
	if emigration_open():
		var unhappy: Array = []
		for p in state.residents:
			if p.alive and p.presence == "resident" and int(p.age) >= 18 and int(p.satisfaction) < EMIGRATION_THRESHOLD: unhappy.append(p)
		unhappy.sort_custom(func(a,b): return int(a.satisfaction) < int(b.satisfaction) or (int(a.satisfaction) == int(b.satisfaction) and str(a.id) < str(b.id)))
		var leaving: int = mini(rng.randi_range(0,MAX_EMIGRANTS),unhappy.size())
		for i in range(leaving):
			if not unhappy[i].alive: continue
			departed.append_array(emigrate(unhappy[i],economy))
	return departed

const MAX_EMIGRANTS := 2
const EMIGRATION_THRESHOLD := 50

func emigration_open() -> bool:
	return relay_open() and bool(state.get("emigration_open",false))

# Returns everyone who left: the emigrant, plus the household's children when the
# last adult leaves (decision 2026-12-12: the last parent takes the children along).
func emigrate(p: Dictionary, economy) -> Array:
	var gone: Array = [p.id]
	leave(p,economy)
	if int(p.age) < 18: return gone
	for other in state.residents:
		if other.alive and other.household_id == p.household_id and int(other.age) >= 18: return gone
	for child in state.residents:
		if not child.alive or child.household_id != p.household_id or int(child.age) >= 18: continue
		# A child away on an expedition (ronde harvests) follows the family on return.
		if child.presence == "expedition":
			child.follow_family = true
			continue
		leave(child,economy)
		gone.append(child.id)
	return gone

func leave(p: Dictionary, economy) -> void:
	economy.close_wallet(p,"emigration_outflow")
	p.alive = false
	p.presence = "departed"
	p.activity = "departed"
	p.work_id = ""
	p.inside_id = ""
	p.target_id = ""
	p.departure_tick = int(state.tick)
	state.emigrations = int(state.get("emigrations",0))+1
