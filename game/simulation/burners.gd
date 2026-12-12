extends RefCounted
# The Burners (decision 2026-12-11, from the SOUPIR novels). They come to the bastion
# in armoured trucks every few weeks, bring "gifts" (rations, fuel, clothing, tools)
# and demand a tribute in return: children to cut their Rondes, young women (and
# sometimes a young man) for the Burners themselves, an older adult to escort the
# children, and goods (decision 2026-12-12, from The Bastion and SOUPIR III). The
# Council accepts or refuses. Giving keeps the relation good; refusing or failing to
# give damages it. When the relation turns chaotic, the next visit is an assault:
# the bastion's guards and defences against the Burners' strength. Repelled, it costs
# lives; overrun, the bastion falls and the run ends.
#
# Relation 0 to 100: 60 and above cordial, 35 to 59 tense, 15 to 34 hostile, below 15
# chaotic. Every amount is whole; all draws come from the saved random state.

const RELATION_START := 50
const CHAOTIC := 15
const ANSWER_DAYS := 3
const FIRST_VISIT = [20,30]
const VISIT_EVERY = [20,40]
const Agents = preload("res://simulation/agents.gd")
const Society = preload("res://simulation/society.gd")
const CHILD_AGES = [8,15] # light enough to cut Rondes
const YOUNG_AGES = [16,25]
const ESCORT_AGE := 40

static func ensure(state: Dictionary) -> Dictionary:
	if state.has("burners"): return state.burners
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.get("seed",0))*3301+29
	var first: int = int(state.get("tick",0))/24 + rng.randi_range(FIRST_VISIT[0],FIRST_VISIT[1])
	state.burners = {"relation":RELATION_START,"next_visit":first,"demand":{},"visits":0,"assaults":[],"rng":str(rng.state)}
	return state.burners

static func mood(relation: int) -> String:
	if relation >= 60: return "cordial"
	if relation >= 35: return "tense"
	if relation >= CHAOTIC: return "hostile"
	return "chaotic"

static func living(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident")

# Once a day, after the other daily steps.
static func daily(sim, day: int) -> void:
	var b: Dictionary = ensure(sim.state)
	if not b.demand.is_empty() and day > int(b.demand.deadline):
		answer(sim,false) # no answer is a refusal
	if day < int(b.next_visit) or not b.demand.is_empty(): return
	var rng := RandomNumberGenerator.new()
	rng.state = int(b.rng)
	b.visits = int(b.visits)+1
	b.next_visit = day+rng.randi_range(VISIT_EVERY[0],VISIT_EVERY[1])
	if int(b.relation) < CHAOTIC:
		assault(sim,day,rng)
	else:
		visit(sim,day,rng)
	b.rng = str(rng.state)

# Gifts first, then the demand, which waits for the Council's answer.
static func visit(sim, day: int, rng: RandomNumberGenerator) -> void:
	var b: Dictionary = sim.state.burners
	var people: int = living(sim).size()
	var gifts: Dictionary = {"R05.portion":4*maxi(10,people/2),"R04":rng.randi_range(10,30)*1000,"R09":rng.randi_range(1,4)*1000,"R11":rng.randi_range(1,3)*1000}
	var received: Dictionary = {}
	for key in gifts:
		var qty: int = mini(int(gifts[key]),sim.ledger.room(key))
		if qty > 0 and sim.ledger.apply({key:qty},"burner_gifts","external"): received[key] = qty
	var harsher: int = 1 if mood(int(b.relation)) == "hostile" else 0
	var children: int = 1+int(people/40)+harsher
	var demand: Dictionary = {
		"children":children,
		"women":1+int(people/60)+harsher,
		"men":1 if rng.randi_range(1,3) == 1 else 0, # sometimes a young man
		"escort":1 if children > 0 else 0, # an older adult goes with the children
		"goods":{"R05.raw":rng.randi_range(10,25)*1000*(1+harsher),"R02":rng.randi_range(5,15)*1000*(1+harsher)},
		"gifts":received,
		"day":day,
		"deadline":day+ANSWER_DAYS,
	}
	b.demand = demand
	sim.log_fact("burner_visit",{"relation":int(b.relation),"children":demand.children,"women":demand.women,"men":demand.men})

# Accepting hands over what the bastion has of the tribute: children of 8 to 15
# (youngest first), young women and young men of 16 to 25 (youngest first), an
# escort of 40 or more (eldest first) and goods. A full
# tribute improves the relation; a partial one or a refusal damages it. Every resident
# resents the children taken; their families resent it most.
static func answer(sim, accept: bool) -> bool:
	var b: Dictionary = ensure(sim.state)
	if b.demand.is_empty(): return false
	var d: Dictionary = b.demand
	b.demand = {}
	if not accept:
		b.relation = maxi(0,int(b.relation)-30)
		sim.log_fact("burner_refused",{"relation":int(b.relation)})
		return true
	var youngest := func(x,y): return int(x.age) < int(y.age) or (int(x.age) == int(y.age) and str(x.id) < str(y.id))
	var children: Array = living(sim).filter(func(p): return int(p.age) >= CHILD_AGES[0] and int(p.age) <= CHILD_AGES[1])
	children.sort_custom(youngest)
	var women: Array = living(sim).filter(func(p): return int(p.age) >= YOUNG_AGES[0] and int(p.age) <= YOUNG_AGES[1] and Agents.gender_of(p) == "female")
	women.sort_custom(youngest)
	var men: Array = living(sim).filter(func(p): return int(p.age) >= YOUNG_AGES[0] and int(p.age) <= YOUNG_AGES[1] and Agents.gender_of(p) == "male")
	men.sort_custom(youngest)
	var elders: Array = living(sim).filter(func(p): return int(p.age) >= ESCORT_AGE)
	elders.sort_custom(func(x,y): return int(x.age) > int(y.age) or (int(x.age) == int(y.age) and str(x.id) < str(y.id)))
	var asked: Dictionary = {"children":int(d.children),"women":int(d.get("women",d.get("adults",0))),"men":int(d.get("men",0)),"escort":int(d.get("escort",0))}
	var taken: Array = children.slice(0,asked.children)+women.slice(0,asked.women)+men.slice(0,asked.men)+elders.slice(0,asked.escort)
	var full: bool = children.size() >= asked.children and women.size() >= asked.women and men.size() >= asked.men and elders.size() >= asked.escort
	var families: Dictionary = {}
	for p in taken:
		families[p.household_id] = true
		sim.economy.close_wallet(p,"burner_tribute")
		p.alive = false
		p.presence = "taken"
		p.activity = "taken"
		p.work_id = ""
		p.inside_id = ""
		p.target_id = ""
		p.departure_tick = int(sim.state.tick)
	for key in d.goods:
		var qty: int = mini(int(d.goods[key]),sim.ledger.amount(key))
		if qty < int(d.goods[key]): full = false
		if qty > 0: sim.ledger.apply({key:-qty},"burner_tribute","public")
	var grief: int = 2*int(d.children)+int(asked.women)+int(asked.men)
	for p in living(sim):
		p.support = clampi(int(p.support)-(grief*4 if families.has(p.household_id) else grief),0,100)
	b.relation = mini(100,int(b.relation)+(15 if full else -15))
	sim.agents.reconcile()
	sim.log_fact("burner_tribute",{"taken":taken.map(func(p): return p.id),"full":full,"relation":int(b.relation)})
	return true

# Defence of the bastion: guards on duty, towers, the gate and barracks.
static func defence(sim) -> int:
	var total: int = 0
	for p in living(sim):
		if p.occupation_id == "guard" and p.work_id != "": total += Society.guard_strength(sim.state)
	for building in sim.state.map.buildings:
		if building.has("site"): continue
		var level: int = int(building.get("level",1))
		match str(building.definition_id):
			"B22": total += 6*level
			"B04": total += 5*level
			"B21": total += 4*level
			"B05": total += 4*level
	return maxi(0,total+Society.defence_bonus(sim.state))

static func strength(day: int, visits: int) -> int:
	return 30+int(day/6)+visits*2

# Repelled (defence at least 1.2 times the attack): a few guards die. Held at great
# cost (0.8 to 1.2): guards and residents die, stores are looted. Overrun: the bastion
# falls and the run ends.
static func assault(sim, day: int, rng: RandomNumberGenerator) -> void:
	var b: Dictionary = sim.state.burners
	var attack: int = strength(day,int(b.visits))
	var guard: int = defence(sim)
	var ratio: float = float(guard)/maxf(1.0,float(attack))
	var outcome: String = "repelled" if ratio >= 1.2 else ("held" if ratio >= 0.8 else "overrun")
	var dead: Array = []
	if outcome != "overrun":
		var guards: Array = living(sim).filter(func(p): return p.occupation_id == "guard" and p.work_id != "")
		var losses: int = rng.randi_range(0,2) if outcome == "repelled" else rng.randi_range(2,5)
		var pool: Array = guards if outcome == "repelled" else guards+living(sim).filter(func(p): return int(p.age) >= 18 and p.occupation_id != "guard")
		for i in range(mini(losses,pool.size())):
			var victim: Dictionary = pool.pop_at(rng.randi_range(0,pool.size()-1))
			sim.agents.die(victim,"burner_assault",sim.economy)
			dead.append(victim.id)
		if outcome == "held":
			for key in ["R05.raw","R05.portion","R04","R02"]:
				var lost: int = int(sim.ledger.amount(key)/3)
				if lost > 0: sim.ledger.apply({key:-lost},"burner_looting","public")
		b.relation = 30 if outcome == "repelled" else 20
		sim.agents.reconcile()
	b.assaults.append({"day":day,"attack":attack,"defence":guard,"outcome":outcome,"dead":dead.size()})
	sim.log_fact("burner_assault",{"attack":attack,"defence":guard,"outcome":outcome,"dead":dead})
	if outcome == "overrun": sim.lose_power("burners")

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	if not state.has("burners"): return issues
	var r: int = int(state.burners.relation)
	if r < 0 or r > 100: issues.append("Burner relation out of range")
	return issues
