extends RefCounted
const Region = preload("res://simulation/region_resources.gd")

static var json_cache: Dictionary = {}

# Content files are read once per run, not on every quote or return.
static func cached_json(path: String) -> Dictionary:
	if not json_cache.has(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		json_cache[path] = parsed if parsed is Dictionary else {}
	return json_cache[path]

static func initialize(s: Dictionary) -> void:
	if not s.has("expeditions"): s.expeditions = {"active":[],"completed":[],"day":-1,"launched":0,"seq":0}

const Mastery = preload("res://simulation/mastery.gd")
static func rank(p: Dictionary) -> int:
	var r: int = 0
	for threshold in [80,200,360,560,800]:
		if Mastery.hours(p,"scout") >= threshold: r += 1
	return r

static func candidates(sim, preferred: int) -> Array:
	var yard: Dictionary = sim.agents.building_for("B20")
	var result: Array = []
	var busy: Dictionary = {}
	for job in sim.state.get("expeditions",{}).get("active",[]):
		for id in job.team: busy[id] = true
	if yard.is_empty(): return result
	for p in sim.state.residents:
		if not busy.has(p.id) and p.alive and str(p.get("site_id","")) == "" and int(p.age)>=18 and p.presence == "resident" and int(p.health)>=60 and (sim.agents.building_by_id(p.work_id).get("definition_id", "") == "B20" or (p.work_id == "" and p.occupation_id == "unemployed")):
			result.append(p)
	result.sort_custom(func(a,b): return abs(rank(a)-preferred)<abs(rank(b)-preferred) if abs(rank(a)-preferred)!=abs(rank(b)-preferred) else rank(a)>rank(b))
	return result

static func quote(sim, coord: Vector2i, mission: String, count: int, preferred: int, priorities: Array = []) -> Dictionary:
	var pool: Array = candidates(sim,preferred)
	var cell: Dictionary = sim.state.region.get(Region.key(coord),{})
	var danger: int = int(cell.get("reported_danger",3)) if int(cell.get("visited",-1))>=0 else 3
	var team: Array = pool.slice(0,mini(count,6))
	var strength: float = 0.0
	var cost: int = 0
	var rates: Array = []
	var factor: float = 0.7 if mission=="scout" else 1.3 if mission=="dig" else 1.0
	for p in team:
		var r: int = rank(p)
		strength += 0.6+r*0.25
		var pay: int = ceili((2+r)*(1+danger*0.1)*factor)
		rates.append(pay*100)
		cost += pay
	return {"count":team.size(),"team":team,"rates":rates,"cost":cost,"value":estimate(cell.get("report",{}),team.size(),mission,priorities),"chance":minf(0.98,1-exp(-strength/maxf(0.1,danger*factor)))}

static func recommend(sim, coord: Vector2i, mission: String, priorities: Array = []) -> Dictionary:
	var best: Dictionary = {}
	for n in range(1,7):
		for r in range(6):
			var q: Dictionary = quote(sim,coord,mission,n,r,priorities)
			if q.count==n and q.chance>=0.75 and (mission=="scout" or q.value>q.cost) and (best.is_empty() or q.cost<best.cost):
				best = q
				best.preferred = r
	return best

static func launch(sim, coord: Vector2i, mission: String, priorities: Array, count: int, preferred_rank: int) -> bool:
	var s: Dictionary = sim.state
	initialize(s)
	var e: Dictionary = s.expeditions
	var key: String = Region.key(coord)
	var cell: Dictionary = s.region.get(key,{})
	if s.status != "active" or coord == Vector2i.ZERO or cell.is_empty() or count < 1 or count > 6 or preferred_rank < 0 or preferred_rank > 5: return false
	var spec: Dictionary = Region.catalog().get(cell.terrain,{})
	if spec.get("kind","") == "settlement": return false # foreign bastions are not expedition targets
	if mission not in ["scout","harvest","dig"]: return false
	if mission != "scout" and (int(cell.visited)<0 or mission != ("dig" if spec.get("kind") == "special" else "harvest")): return false
	for k in priorities:
		if not cell.report.has(k): return false
	var yard: Dictionary = sim.agents.building_for("B20")
	if yard.is_empty() or int(yard.get("closed_until",0)) > sim.day(): return false
	if int(e.day) != sim.day():
		e.day = sim.day()
		e.launched = 0
	var q: Dictionary = quote(sim,coord,mission,count,preferred_rank,priorities)
	var budget: int = q.cost
	if int(e.launched) >= int(yard.level) or sim.economy.balance("public") < budget*100: return false
	if q.count != count: return false
	e.seq = int(e.seq)+1
	var account: String = "expedition_%d" % int(e.seq)
	s.economy.balances[account] = 0
	sim.economy.transfer("public",account,budget*100,"expedition_reserve")
	var team: Array = []
	for p in q.team:
		team.append(p.id)
		p.presence = "expedition"
		p.activity = "expedition"
		p.expedition_tick = int(s.tick)
		p.inside_id = ""
		p.target_id = ""
		sim.visual_paths.erase(p.id)
	var duration: int = sim.region_model.hex_distance(coord)*6 + (4 if mission == "scout" else 8 if mission == "harvest" else 12)
	e.active.append({"account":account,"team":team,"key":key,"mission":mission,"priorities":priorities.duplicate(),"due":int(s.tick)+duration,"rates":q.rates,"chance":q.chance})
	e.launched = int(e.launched)+1
	return true

static func settle(sim) -> void:
	var s: Dictionary = sim.state
	initialize(s)
	var e: Dictionary = s.expeditions
	for job in e.active.duplicate():
		if int(job.due)>int(s.tick): continue
		var cell: Dictionary = s.region[job.key]
		var rng := RandomNumberGenerator.new()
		# int(): job.due is a float after a JSON load and str() would change the seed.
		rng.seed = hash(str(job.account)+str(int(job.due))+str(job.key))
		var rules: Dictionary = cached_json("res://content/expedition_outcomes.json")
		var success: bool = rng.randf()<float(job.get("chance",1.0))
		var weights: Array = rules.success_weights if success else rules.failure_weights
		var roll: float = rng.randf()
		var idx: int = 0
		for weight in weights:
			roll -= float(weight)
			if roll <= 0.0: break
			idx += 1
		idx = mini(idx,weights.size()-1)+(0 if success else 2)
		var outcome: Dictionary = rules.outcomes[idx]
		var fill: float = rng.randf_range(float(outcome.fill[0]),float(outcome.fill[1]))
		var danger: float = float(cell.danger)/6.0
		var survivors: Array = []
		var injured: Array = []
		for id in job.team:
			var member: Dictionary = sim.agents.person(id)
			if not member.alive: continue
			if rng.randf()<float(outcome.death)*danger:
				member.alive = false
				member.presence = "deceased"
				member.activity = "deceased"
				member.work_id = ""
				member.inside_id = ""
				member.target_id = ""
				member.death_tick = int(s.tick)
				member.death_cause = "expedition"
				s.deaths = int(s.deaths)+1
				var counts: Dictionary = s.get("death_causes",{})
				counts["expedition"] = int(counts.get("expedition",0))+1
				s.death_causes = counts
				sim.economy.close_wallet(member)
			else:
				survivors.append(id)
				if rng.randf()<float(outcome.injury)*danger:
					member.health = maxi(1,int(member.health)-25)
					injured.append(id)
		var capacity: float = survivors.size()*20.0*fill*(0.1 if job.mission == "scout" else 1.0)
		var preferred: Array = []
		var other: Array = []
		for k in cell.stock:
			if k in job.priorities: preferred.append(k)
			else: other.append(k)
		var loot: Dictionary = {}
		var losses: Dictionary = {}
		if not preferred.is_empty():
			collect(sim,cell,preferred,capacity*0.8,loot,losses)
			collect(sim,cell,other,capacity*0.2,loot,losses)
		var used: float = 0.0
		for v in loot.values(): used += float(v)
		for v in losses.values(): used += float(v)
		collect(sim,cell,preferred+other,maxf(0,capacity-used),loot,losses)
		if not survivors.is_empty():
			cell.report = cell.stock.duplicate(true)
			cell.visited = sim.day()
			cell.reported_danger = cell.danger
		var remaining: int = sim.economy.balance(job.account)
		var reserved: int = remaining
		for i in range(job.team.size()):
			var p: Dictionary = sim.agents.person(job.team[i])
			if not p.alive: continue
			var pay: int = int(job.get("rates",[])[i]) if job.has("rates") else int(remaining/(job.team.size()-i))
			remaining -= sim.economy.transfer(job.account,p.id,pay,"expedition_wages")
			p.presence = "resident"
			p.activity = "home"
			p.expedition_tick = int(sim.state.tick)
			for hour in range(int(rules.experience_hours[job.mission])):
				Mastery.learn(p,"scout")
		var yard: Dictionary = sim.agents.building_for("B20")
		for id in job.team:
			var p: Dictionary = sim.agents.person(id)
			if p.alive and not yard.is_empty(): p.pos = yard.entry.duplicate()
		# A child whose last parent emigrated meanwhile leaves on return, with its pay.
		for id in job.team:
			var p: Dictionary = sim.agents.person(id)
			if p.alive and bool(p.get("follow_family",false)):
				p.erase("follow_family")
				sim.agents.leave(p,sim.economy)
				sim.log_fact("emigration",{"id":p.id,"follows_family":true})
				sim.visual_paths.erase(p.id)
		var refunded: int = sim.economy.transfer(job.account,"public",sim.economy.balance(job.account),"expedition_refund")
		s.economy.balances.erase(job.account)
		e.active.erase(job)
		e.completed.append({"mission":job.mission,"key":job.key,"loot":loot,"losses":losses,"tick":s.tick,"success":success,"outcome":outcome.id,"injured":injured,"team":job.team.duplicate(),"survivors":survivors.duplicate(),"paid":reserved-remaining,"reserved":reserved,"refunded":refunded,"dead":job.team.filter(func(id): return not id in survivors)})
		sim.economy.sync_public()
		sim.log_fact("expedition_return",e.completed.back())

static func collect(sim, cell: Dictionary, keys: Array, budget: float, loot: Dictionary, losses: Dictionary) -> void:
	for k in keys:
		if budget <= 0: break
		var scale: int = 1 if k == "R06.raw" or k == "R16" else 1000
		var amount: int = floori(minf(float(cell.stock[k]),budget)*scale)
		if k == "R16":
			amount = mini(amount,int(sim.economy.balance("external")/100))
			amount = int(sim.economy.transfer("external","public",amount*100,"expedition_tokens")/100)
		else:
			var gathered: int = amount
			amount = mini(amount,sim.ledger.room(k))
			if amount>0 and not sim.ledger.apply({k:amount},"expedition_return"): amount = 0
			var lost: int = gathered-amount
			if lost>0:
				cell.stock[k] = maxf(0,float(cell.stock[k])-float(lost)/scale)
				budget -= float(lost)/scale
				losses[k] = float(losses.get(k,0))+float(lost)/scale
				sim.log_fact("storage_overflow",{"resource":k,"quantity":lost})
		if amount<=0: continue
		var units: float = float(amount)/scale
		cell.stock[k] = maxf(0,float(cell.stock[k])-units)
		loot[k] = float(loot.get(k,0))+units
		budget -= units

static func estimate(stock: Dictionary, count: int, mission: String, priorities: Array) -> float:
	var prices: Dictionary = cached_json("res://content/expedition_values.json")
	var capacity: float = count*15.0*(0.1 if mission=="scout" else 1.0)
	var remaining: float = capacity
	var first: Array = []
	var other: Array = []
	var available: Dictionary = stock.duplicate()
	for k in stock:
		if k in priorities: first.append(k)
		else: other.append(k)
	var groups: Array = [[first,capacity*0.8],[other,capacity*0.2],[first+other,capacity]] if not first.is_empty() else [[other,capacity]]
	var value: float = 0.0
	for group in groups:
		var budget: float = group[1]
		for k in group[0]:
			var amount: float = minf(float(available[k]),minf(budget,remaining))
			available[k] -= amount
			budget -= amount
			remaining -= amount
			value += amount*float(prices.get(k,0))
	return value
