extends RefCounted
const HOURS = [0,80,200,360,560,800]
const FACTORS = [0.6,0.8,1.0,1.2,1.5]
const GROUPS = {"guard":"guard","medic":"medic","orderly":"medic","scout":"scout","scavenger":"scout","rondeRunner":"scout","driver":"scout"}

static func domain(role: String) -> String:
	var job: String = role.get_slice("@",0)
	return str(GROUPS.get(job,job))

static func normalize(p: Dictionary) -> void:
	var old: Dictionary = p.get("profession_hours",{})
	var known: Dictionary = {}
	for key in old:
		var id: String = domain(str(key))
		known[id] = maxi(int(known.get(id,0)),clampi(int(old[key]),0,800))
	p.profession_hours = known

static func hours(p: Dictionary, role: String) -> int:
	return clampi(int(p.get("profession_hours",{}).get(domain(role),0)),0,800)

static func percent(p: Dictionary, role: String) -> float:
	var h: int = hours(p,role)
	for i in range(5):
		if h < HOURS[i+1]:
			return 20.0*i+20.0*(h-HOURS[i])/float(HOURS[i+1]-HOURS[i])
	return 100.0

static func rank_for(p: Dictionary, role: String) -> int:
	return mini(4,int(percent(p,role)/20.0))

static func multiplier(p: Dictionary, role: String) -> float:
	return FACTORS[rank_for(p,role)]

static func learn(p: Dictionary, role: String) -> void:
	if not p.has("profession_hours"): p.profession_hours = {}
	p.profession_hours[domain(role)] = mini(800,hours(p,role)+1)

static func seed_history(p: Dictionary, jobs: Array, rng: RandomNumberGenerator, initial_rank: int = -1) -> void:
	p.profession_hours = {}
	if int(p.age)<18 or jobs.is_empty(): return
	var pool: Array = jobs.duplicate()
	for i in range(mini(3,pool.size())):
		var job: String = pool.pop_at(rng.randi_range(0,pool.size()-1))
		p.profession_hours[job] = rng.randi_range(1,79)
	if initial_rank > 0:
		var keys: Array = p.profession_hours.keys()
		var primary: String = keys[rng.randi_range(0,keys.size()-1)]
		p.profession_hours[primary] = rng.randi_range(HOURS[initial_rank],HOURS[initial_rank+1]-1)

static func initial_ranks(count: int) -> Array:
	var weights := [30,35,20,10,5]
	var result: Array = []
	var remainders: Array = []
	for i in range(5):
		var exact: float = count*weights[i]/100.0
		for j in range(floori(exact)): result.append(i)
		remainders.append({"rank":i,"fraction":exact-floori(exact)})
	remainders.sort_custom(func(a,b): return a.fraction > b.fraction if a.fraction != b.fraction else a.rank < b.rank)
	var missing: int = count-result.size()
	for i in range(missing): result.append(remainders[i].rank)
	result.sort()
	result.reverse()
	return result
