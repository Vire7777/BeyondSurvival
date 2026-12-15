extends RefCounted
# The SOUPIR bestiary in the bastion (decision 2026-12-14: every SOUPIR source counts,
# novels, The Bastion, In Search of Haven and Beyond Survival alike). Most of these
# creatures come back with an expedition or wait on a cell already explored: the
# Mange-Douce, the Criquets aux ailes dentelées, the Mange-Fer, the Vipère de suie, the
# Frelons-fumée, the Tisseurs gris, the Fleurs de verre, grey rodents (with Poche-Noire
# bait) and the Broutemousse. Older events already cover the Rondes, Crocheuses,
# Ignifères, Cendriers, Verriers, Voilards, the White Death and the Hum.
# events.gd delegates weight, prepare, options and apply for these ids; texts live in
# content/events.json like the others.
const Support = preload("res://simulation/support.gd")

const Agents = preload("res://simulation/agents.gd")
const RAW := "R05.raw"
const METAL := "R02"
const FUEL := "R04"
const MEDICINE := "R10"
const INSECTS := "R07.insects"
const HIDES := "R18"
const CLOTHES := "R09"
const WOOD := "R01"
const RONDES := "R17"
const COOLDOWN := 30
# The Mange-Douce (user design 2026-12-14): a lair hides in ruins, marshes and dense
# forests. The first expedition there vanishes whole; its members are held, alive, for
# HOLD_DAYS. Every later expedition to the cell vanishes too or comes back (one chance
# in two) with the survivors, the longer the wait the fewer; then the Council burns the
# lair or condemns the cell.
const LAIR_TERRAINS := ["old_world_ruins","ruined_building","marsh","dense_forest"]
const LAIR_CHANCE := 0.06
const HOLD_DAYS := 20
const QUEUED := ["mange_douce_lost","mange_douce"]

# Encyclopedia discoveries (user design 2026-12-14): each game starts with every
# creature hidden ("???") except the farmed insects; meeting one in an event reveals it
# for the rest of that game.
const KNOWN_AT_START := ["insects"]
const DISCOVERED_BY := {
	"white_death":["white_death"],"rondes_children":["ronde"],"matrices":["ronde","crocheuse"],
	"hum_fast":["ronde","crocheuse"],"hum_slow":["ronde"],"crocheuse_chant":["crocheuse"],
	"ignifers":["ignifere"],"cendriers":["cendrier"],"mange_douce":["mange_douce"],
	"voilard_hunt":["voilard"],"soot_viper":["soot_viper"],"locusts":["saw_winged_locusts"],
	"glass_flowers":["glass_flowers"],"smoke_hornets":["smoke_hornets"],"grey_weavers":["grey_weavers"],
	"iron_eater":["iron_eater"],"black_pocket":["black_pocket"],"broutemousse":["broutemousse"],
	"ronde_beetles":["ronde_beetles","ronde"],
}
const IDS := ["mange_douce_lost","mange_douce","black_pocket","ronde_beetles","locusts","iron_eater","soot_viper","smoke_hornets","grey_weavers","glass_flowers","rodent_traps","broutemousse"]

static func ids() -> Array:
	return IDS

static func cooldown(_id: String) -> int:
	return COOLDOWN

static func rng_for(sim, salt: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(sim.state.seed)*7907+salt.hash()
	return rng

static func adults(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 16)

# Explored cells of these terrains (sorted keys).
static func known_cells(sim, terrains: Array) -> Array:
	var result: Array = []
	for k in sim.state.get("region",{}):
		var cell: Dictionary = sim.state.region[k]
		if int(cell.get("visited",-1)) >= 0 and str(cell.terrain) in terrains: result.append(str(k))
	result.sort()
	return result

# The latest expedition back from these terrains within the last days, with survivors.
static func recent_return(sim, terrains: Array, days: int) -> Dictionary:
	var list: Array = sim.state.get("expeditions",{}).get("completed",[])
	for i in range(list.size()-1,-1,-1):
		var r: Dictionary = list[i]
		if int(sim.state.tick)-int(r.tick) > days*24: break
		var cell: Dictionary = sim.state.get("region",{}).get(str(r.key),{})
		if str(cell.get("terrain","")) in terrains and not r.get("survivors",[]).is_empty(): return r
	return {}

static func alive_of(sim, ids: Array) -> Array:
	return ids.map(func(id): return sim.agents.person(str(id))).filter(func(p): return not p.is_empty() and p.alive)

# Explored cells where Rondes grow.
static func rondes_cells(sim) -> Array:
	var result: Array = []
	for k in sim.state.get("region",{}):
		var cell: Dictionary = sim.state.region[k]
		if int(cell.get("visited",-1)) >= 0 and float(cell.get("stock",{}).get(RONDES,0)) > 0: result.append(str(k))
	result.sort()
	return result

static func building_of(sim, defs: Array) -> Dictionary:
	for def in defs:
		var b: Dictionary = sim.agents.building_for(str(def))
		if not b.is_empty(): return b
	return {}

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("bestiary"): state.bestiary = {"queue":[]}
	if not state.bestiary.has("seen"): state.bestiary.seen = KNOWN_AT_START.duplicate()
	return state.bestiary

static func seen(state: Dictionary) -> Array:
	return ensure(state).seen

static func discover(sim, creature: String) -> void:
	var list: Array = ensure(sim.state).seen
	if creature in list: return
	list.append(creature)
	sim.log_fact("creature_discovered",{"creature":creature})

# After a decision: the creatures this event showed (the ghosts are Verriers only if
# someone goes to look; the stray animal is a dog half the time).
static func discover_event(sim, id: String, option: String, d: Dictionary) -> void:
	for c in DISCOVERED_BY.get(id,[]): discover(sim,str(c))
	if id == "ghosts" and option == "investigate": discover(sim,"verrier")
	if id == "stray_animal" and str(d.get("animal","")) == "dog": discover(sim,"dog")
	if id == "rodent_traps" and option == "bait": discover(sim,"black_pocket")

# The next event a creature has caused (an expedition lost or found), opened before any
# drawn event.
static func next_queued(sim) -> String:
	var q: Array = ensure(sim.state).queue
	return "" if q.is_empty() else str(q[0].id)

# Called by Expeditions.settle when a team reaches its cell: "vanish", "found" or "".
static func lair_roll(sim, job: Dictionary, cell: Dictionary, rng: RandomNumberGenerator) -> String:
	var lair: Dictionary = cell.get("mange_douce",{})
	if not lair.is_empty():
		if str(lair.state) != "active": return ""
		return "vanish" if rng.randf() < 0.5 else "found"
	if str(cell.terrain) in LAIR_TERRAINS and str(job.mission) != "rondes" and rng.randf() < LAIR_CHANCE:
		cell.mange_douce = {"state":"active","held":[],"since":int(sim.state.tick)}
		return "vanish"
	return ""

# The whole team is held by the Mange-Douce: alive, away, and silent.
static func vanish(sim, job: Dictionary, cell: Dictionary) -> void:
	var lair: Dictionary = cell.mange_douce
	var again: bool = int(lair.get("lost_teams",0)) > 0
	lair.lost_teams = int(lair.get("lost_teams",0))+1
	var count: int = 0
	for id in job.team:
		var p: Dictionary = sim.agents.person(str(id))
		if p.is_empty() or not p.alive: continue
		p.activity = "missing"
		lair.held.append({"id":str(id),"tick":int(sim.state.tick)})
		count += 1
	ensure(sim.state).queue.append({"id":"mange_douce_lost","data":{"cell":str(job.key),"count":count,"variant":"again" if again else "first"}})
	sim.log_fact("expedition_vanished",{"key":str(job.key),"count":count})

# A team came back from the lair: it brings back those still alive.
static func rescue(sim, key: String, cell: Dictionary, rng: RandomNumberGenerator) -> void:
	var lair: Dictionary = cell.mange_douce
	var saved: Array = []
	var lost: int = 0
	var yard: Dictionary = sim.agents.building_for("B20")
	for h in lair.held:
		var p: Dictionary = sim.agents.person(str(h.id))
		if p.is_empty() or not p.alive: continue
		var days: float = float(int(sim.state.tick)-int(h.tick))/24.0
		if rng.randf() < clampf(1.0-days/float(HOLD_DAYS),0.0,0.9):
			p.presence = "resident"
			p.activity = "home"
			p.expedition_tick = int(sim.state.tick)
			p.health = maxi(1,int(p.health)-30) # numb: rest, water and the plant paste
			if not yard.is_empty(): p.pos = yard.entry.duplicate()
			saved.append(p)
		else:
			kill(sim,p,"mange_douce")
			lost += 1
	lair.held = []
	lair.state = "found"
	var d: Dictionary = {"cell":key,"saved":saved.size(),"lost":lost,"variant":"saved" if not saved.is_empty() else "none"}
	if not saved.is_empty(): d.merge(person_data(saved[0],"scout"))
	ensure(sim.state).queue.append({"id":"mange_douce","data":d})

# Those held too long die; called each day.
static func daily(sim) -> void:
	for k in sim.state.get("region",{}):
		var lair: Dictionary = sim.state.region[k].get("mange_douce",{})
		if lair.is_empty() or lair.held.is_empty(): continue
		for h in lair.held.duplicate():
			if int(sim.state.tick)-int(h.tick) < HOLD_DAYS*24: continue
			kill(sim,sim.agents.person(str(h.id)),"mange_douce")
			lair.held.erase(h)

static func weight(sim, id: String, day: int) -> float:
	match id:
		"mange_douce_lost","mange_douce":
			return 0.0 # opened from the queue only
		"locusts":
			return 0.9 if sim.ledger.amount(RAW) >= 5000 and not recent_return(sim,["plains","burned_plains"],3).is_empty() else 0.0
		"iron_eater":
			return 0.9 if sim.ledger.amount(METAL) >= 5000 and not recent_return(sim,["mountain","burned_forest","abandoned_mine","volcanic_fissures"],3).is_empty() else 0.0
		"soot_viper":
			return 1.0 if not recent_return(sim,["plains","hill","forest","dense_forest","marsh"],2).is_empty() else 0.0
		"smoke_hornets":
			return 0.7 if not recent_return(sim,["hill","mountain"],4).is_empty() and not building_of(sim,["B12","B10","B16"]).is_empty() else 0.0
		"grey_weavers":
			return 0.6 if day >= 12 and not known_cells(sim,["forest","dense_forest"]).is_empty() else 0.0
		"glass_flowers":
			return 0.7 if not recent_return(sim,["plains","hill","burned_plains"],3).is_empty() else 0.0
		"black_pocket":
			return 0.7 if not recent_return(sim,["marsh"],3).is_empty() else 0.0
		"ronde_beetles":
			return 0.6 if day >= 10 and not rondes_cells(sim).is_empty() else 0.0
		"rodent_traps":
			return 0.6 if day >= 8 and not known_cells(sim,["hill","mountain"]).is_empty() else 0.0
		"broutemousse":
			return 0.5 if day >= 10 and not known_cells(sim,["hill"]).is_empty() else 0.0
	return 0.0

static func person_data(p: Dictionary, prefix: String) -> Dictionary:
	return {prefix:str(p.id),prefix+"_name":str(p.name),"gender":Agents.gender_of(p)}

static func prepare(sim, id: String, rng: RandomNumberGenerator) -> Dictionary:
	var people: Array = adults(sim)
	if people.is_empty(): return {"cancel":true}
	match id:
		"mange_douce_lost","mange_douce":
			var q: Array = ensure(sim.state).queue
			if q.is_empty() or str(q[0].id) != id: return {"cancel":true}
			return q.pop_front().data
		"locusts":
			return {"raw":sim.ledger.amount(RAW)}
		"iron_eater":
			return {"metal":sim.ledger.amount(METAL)}
		"soot_viper":
			var r: Dictionary = recent_return(sim,["plains","hill","forest","dense_forest","marsh"],2)
			var bitten: Array = r.get("survivors",[]).map(func(x): return sim.agents.person(str(x))).filter(func(p): return not p.is_empty() and p.alive)
			if bitten.is_empty(): return {"cancel":true}
			return person_data(bitten[rng.randi_range(0,bitten.size()-1)],"victim")
		"smoke_hornets":
			var b: Dictionary = building_of(sim,["B12","B10","B16"])
			return {"target":str(b.id),"place":str(b.definition_id)}
		"grey_weavers":
			var cells: Array = known_cells(sim,["forest","dense_forest"])
			return {"cell":cells[rng.randi_range(0,cells.size()-1)]}
		"glass_flowers":
			# The team cut itself picking them: one or two are already hurt.
			var r: Dictionary = recent_return(sim,["plains","hill","burned_plains"],3)
			var team: Array = alive_of(sim,r.get("survivors",[]))
			if team.is_empty(): return {"cancel":true}
			var hurt_ids: Array = []
			for i in range(mini(team.size(),rng.randi_range(1,2))):
				hurt(team[i],10)
				hurt_ids.append(str(team[i].id))
			var d: Dictionary = person_data(team[0],"finder")
			d.team = team.map(func(p): return str(p.id))
			d.hurt = hurt_ids.size()
			return d
		"black_pocket":
			var r2: Dictionary = recent_return(sim,["marsh"],3)
			if alive_of(sim,r2.get("survivors",[])).is_empty(): return {"cancel":true}
			return {"bait":true}
		"ronde_beetles":
			var cells: Array = rondes_cells(sim)
			return {"cell":cells[rng.randi_range(0,cells.size()-1)]}
		"rodent_traps":
			return {"bait":not known_cells(sim,["marsh"]).is_empty()}
		"broutemousse":
			return {}
	return {"cancel":true}

static func opt(id: String, tags: Dictionary) -> Dictionary:
	return {"id":id,"tags":tags}

static func options(sim, id: String, d: Dictionary) -> Array:
	match id:
		"mange_douce_lost": return [opt("search",{"safety":-1,"morale":2,"money":-1}),opt("later",{"morale":-1}),opt("refuse",{"safety":1,"morale":-2})]
		"mange_douce": return [opt("burn",{"safety":2,"money":-1}),opt("condemn",{"safety":1,"money":-1})]
		"locusts": return [opt("smoke",{"food":2,"money":-1}),opt("catch",{"food":1,"children":-1,"morale":1}),opt("leave",{"money":1,"food":-3})]
		"iron_eater": return [opt("sort",{"money":1,"safety":1}),opt("burn",{"money":-1,"safety":2}),opt("leave",{"money":2,"safety":-2})]
		"soot_viper": return [opt("medicine",{"safety":2,"money":-1}),opt("cauterize",{"safety":1}),opt("rest",{"money":1,"safety":-2})]
		"smoke_hornets": return [opt("smoke_out",{"safety":2,"money":-1}),opt("flame",{"faith":2,"safety":1}),opt("wait",{"money":1,"safety":-2})]
		"grey_weavers": return [opt("burn",{"safety":2,"money":-1}),opt("cut",{"money":2,"safety":-2}),opt("avoid",{"safety":1,"money":-1})]
		"glass_flowers": return [opt("sell",{"money":3,"safety":-1}),opt("artists",{"morale":2,"money":-1}),opt("leave",{"safety":1})]
		"black_pocket": return [opt("bait",{"food":2}),opt("sell",{"money":2}),opt("throw",{"safety":1})]
		"ronde_beetles": return [opt("let",{"safety":2,"food":-1}),opt("burn",{"food":1,"money":-1}),opt("gather",{"food":2,"safety":-2})]
		"rodent_traps":
			var list: Array = [opt("trap",{"food":2})]
			if bool(d.get("bait",false)): list.append(opt("bait",{"food":3,"money":-1}))
			list.append(opt("breed",{"faith":2,"food":1}))
			return list
		"broutemousse": return [opt("hunt",{"food":1,"money":2,"safety":-1}),opt("protect",{"faith":1,"morale":1}),opt("refuse",{"safety":1})]
	return []

# A person's name and pronouns for an outcome text (both languages).
static func who(p: Dictionary, prefix: String) -> Dictionary:
	var f: bool = Agents.gender_of(p) == "female"
	return {prefix+"_name":str(p.get("name","")),"Il":"Elle" if f else "Il","il":"elle" if f else "il","e":"e" if f else "","He":"She" if f else "He","he":"she" if f else "he","his":"her" if f else "his"}

static func note(sim, key: String, values: Dictionary) -> void:
	var ev: Dictionary = sim.state.events
	ev.outcome = {"event":str(ev.pending.get("id","")),"key":key,"values":values}
	sim.log_fact("event_outcome",{"event":ev.outcome.event,"outcome":key})

# Takes a share of a stock; returns what was lost (in the stock's units).
static func lose_share(sim, key: String, percent: int, reason: String) -> int:
	var lost: int = int(sim.ledger.amount(key)*percent/100)
	if lost > 0: sim.ledger.apply({key:-lost},reason,"public")
	return lost

static func gain(sim, key: String, qty: int, reason: String) -> int:
	var added: int = mini(qty,sim.ledger.room(key))
	if added > 0: sim.ledger.apply({key:added},reason,"public")
	return added

static func burn_fuel(sim, litres: int, reason: String) -> bool:
	if sim.ledger.amount(FUEL) < litres*1000: return false
	sim.ledger.apply({FUEL:-litres*1000},reason,"public")
	return true

static func hurt(p: Dictionary, amount: int) -> void:
	if not p.is_empty() and p.alive: p.health = maxi(1,int(p.health)-amount)

static func kill(sim, p: Dictionary, cause: String) -> void:
	if p.is_empty() or not p.alive: return
	sim.agents.die(p,cause,sim.economy)
	sim.log_fact("death",{"id":p.id,"name":p.name,"cause":cause})
	sim.agents.reconcile()

static func shift(people: Array, amount: int) -> void:
	for p in people:
		if p.alive: Support.change(p,amount)

static func apply(sim, id: String, option: String, d: Dictionary, day: int) -> void:
	var rng := rng_for(sim,"%s%d" % [id,day])
	match id:
		"mange_douce_lost":
			if option == "search":
				var Expeditions = load("res://simulation/expeditions.gd")
				var parts: PackedStringArray = str(d.cell).split(",")
				var coord := Vector2i(int(parts[0]),int(parts[1]))
				var q: Dictionary = Expeditions.recommend(sim,coord,"scout")
				if q.is_empty(): q = Expeditions.quote(sim,coord,"scout",3,0)
				if int(q.get("count",0)) > 0 and Expeditions.launch(sim,coord,"scout",[],int(q.count),int(q.get("preferred",0))):
					note(sim,"sent",{"count":int(q.count)})
				else:
					note(sim,"no_team",{})
			elif option == "later":
				note(sim,"later",{})
			else:
				# The families of the missing feel abandoned.
				var cell: Dictionary = sim.state.region.get(str(d.cell),{})
				var homes: Array = []
				for h in cell.get("mange_douce",{}).get("held",[]):
					var p: Dictionary = sim.agents.person(str(h.id))
					if not p.is_empty(): homes.append(str(p.household_id))
				shift(sim.state.residents.filter(func(p): return p.alive and str(p.household_id) in homes and str(p.get("activity","")) != "missing"),-4)
				note(sim,"refused",{})
		"mange_douce":
			var cell: Dictionary = sim.state.region.get(str(d.cell),{})
			if cell.is_empty(): return
			var lair: Dictionary = cell.get("mange_douce",{})
			if option == "burn":
				if not burn_fuel(sim,15,"mange_douce"):
					lair.state = "active"
					note(sim,"no_fuel",{})
				elif rng.randf() < 0.75:
					lair.state = "burned"
					cell.danger = maxi(1,int(cell.danger)-1)
					cell.reported_danger = cell.danger
					note(sim,"burned",{})
				else:
					lair.state = "active"
					var helpers: Array = adults(sim)
					if not helpers.is_empty(): hurt(helpers[rng.randi_range(0,helpers.size()-1)],30)
					note(sim,"burned_hurt",{})
			else:
				lair.state = "condemned"
				cell.condemned = true
				note(sim,"condemned",{})
		"locusts":
			if option == "smoke":
				if burn_fuel(sim,10,"locusts"): note(sim,"smoked",{"lost":int(lose_share(sim,RAW,5,"locusts")/1000)})
				else: note(sim,"no_fuel",{"lost":int(lose_share(sim,RAW,30,"locusts")/1000)})
			elif option == "catch":
				var lost: int = lose_share(sim,RAW,12,"locusts")
				var caught: int = gain(sim,INSECTS,rng.randi_range(20,40),"locusts_caught")
				note(sim,"caught",{"lost":int(lost/1000),"insects":caught})
			else:
				note(sim,"devoured",{"lost":int(lose_share(sim,RAW,30,"locusts")/1000)})
		"iron_eater":
			if option == "sort":
				var lost: int = lose_share(sim,METAL,8,"iron_eater")
				var shop: Dictionary = sim.agents.building_for("B15")
				if not shop.is_empty(): shop.closed_until = maxi(int(shop.get("closed_until",0)),day+1)
				note(sim,"sorted",{"lost":int(lost/1000)})
			elif option == "burn":
				if burn_fuel(sim,10,"iron_eater"): note(sim,"burned",{"lost":int(lose_share(sim,METAL,4,"iron_eater")/1000)})
				else: note(sim,"no_fuel",{"lost":int(lose_share(sim,METAL,25,"iron_eater")/1000)})
			else:
				note(sim,"eaten",{"lost":int(lose_share(sim,METAL,25,"iron_eater")/1000)})
		"soot_viper":
			var victim: Dictionary = sim.agents.person(str(d.get("victim","")))
			if victim.is_empty() or not victim.alive: return
			if option == "medicine" and sim.ledger.amount(MEDICINE) >= 2000:
				sim.ledger.apply({MEDICINE:-2000},"soot_viper","public")
				hurt(victim,10)
				note(sim,"saved",who(victim,"victim"))
			elif option == "cauterize" or option == "medicine":
				hurt(victim,30)
				if rng.randf() < 0.25:
					kill(sim,victim,"soot_viper")
					note(sim,"died",who(victim,"victim"))
				else: note(sim,"scarred",who(victim,"victim"))
			else:
				if rng.randf() < 0.5:
					kill(sim,victim,"soot_viper")
					note(sim,"died",who(victim,"victim"))
				else:
					hurt(victim,20)
					note(sim,"pulled_through",who(victim,"victim"))
		"smoke_hornets":
			var b: Dictionary = sim.agents.building_by_id(str(d.get("target","")))
			if b.is_empty(): return
			var staff: Array = sim.state.residents.filter(func(p): return p.alive and str(p.work_id) == str(b.id))
			if option == "smoke_out":
				b.closed_until = maxi(int(b.get("closed_until",0)),day+1)
				note(sim,"smoked",{})
			elif option == "flame" and burn_fuel(sim,5,"smoke_hornets"):
				b.closed_until = maxi(int(b.get("closed_until",0)),day+1)
				shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) == 3),3)
				note(sim,"flame",{})
			elif option == "flame":
				b.closed_until = maxi(int(b.get("closed_until",0)),day+3)
				for p in staff: hurt(p,10)
				note(sim,"no_fuel",{"count":staff.size()})
			else:
				b.closed_until = maxi(int(b.get("closed_until",0)),day+3)
				for p in staff: hurt(p,10)
				note(sim,"stung",{"count":staff.size()})
		"grey_weavers":
			var cell: Dictionary = sim.state.region.get(str(d.cell),{})
			if cell.is_empty(): return
			if option == "burn" and not burn_fuel(sim,10,"grey_weavers"):
				note(sim,"no_fuel",{})
			elif option == "burn":
				cell.stock[WOOD] = float(cell.stock.get(WOOD,0))*0.6
				cell.report = cell.stock.duplicate(true)
				cell.danger = maxi(1,int(cell.danger)-1)
				note(sim,"burned",{})
			elif option == "cut":
				var wood: int = gain(sim,WOOD,rng.randi_range(20,40)*1000,"grey_weavers")
				var people: Array = adults(sim)
				if not people.is_empty(): hurt(people[rng.randi_range(0,people.size()-1)],20)
				note(sim,"cut",{"wood":int(wood/1000)})
			else:
				cell.danger = int(cell.danger)+2
				cell.reported_danger = int(cell.get("reported_danger",cell.danger))+2
				note(sim,"avoided",{})
		"glass_flowers":
			var finder: Dictionary = sim.agents.person(str(d.get("finder","")))
			if option == "sell":
				hurt(finder,5)
				var paid: int = sim.economy.transfer("external","public",rng.randi_range(15,30)*100,"glass_flowers")
				note(sim,"sold",{"amount":int(paid/100)})
			elif option == "artists":
				hurt(finder,5)
				shift(adults(sim),1)
				note(sim,"art",{})
			else:
				# Carrying them back cuts again.
				var cut: int = 0
				for p in alive_of(sim,d.get("team",[])):
					if rng.randf() < 0.5:
						hurt(p,10)
						cut += 1
				note(sim,"left",{"count":cut})
		"black_pocket":
			if option == "bait":
				if sim.ledger.amount(INSECTS) < 10:
					note(sim,"no_bait",{})
				else:
					sim.ledger.apply({INSECTS:-10},"black_pocket","public")
					note(sim,"baited",{"meat":int(gain(sim,RAW,rng.randi_range(15,30)*1000,"rodents")/1000)})
			elif option == "sell":
				note(sim,"sold",{"amount":int(sim.economy.transfer("external","public",rng.randi_range(5,12)*100,"black_pocket")/100)})
			else:
				note(sim,"thrown",{})
		"ronde_beetles":
			var cell: Dictionary = sim.state.region.get(str(d.cell),{})
			if cell.is_empty(): return
			var before: float = float(cell.stock.get(RONDES,0))
			if option == "burn":
				if burn_fuel(sim,10,"ronde_beetles"):
					cell.stock[RONDES] = before*0.9
					note(sim,"burned",{})
				else:
					cell.stock[RONDES] = before*0.4
					note(sim,"no_fuel",{})
			elif option == "gather":
				cell.stock[RONDES] = before*0.7
				var lots: int = gain(sim,INSECTS,rng.randi_range(20,40),"ronde_beetles")
				if rng.randf() < 0.2:
					var people: Array = adults(sim)
					if not people.is_empty():
						var victim: Dictionary = people[rng.randi_range(0,people.size()-1)]
						kill(sim,victim,"rondes")
						note(sim,"burst",who(victim,"victim").merged({"insects":lots}))
						cell.report = cell.stock.duplicate(true)
						return
				note(sim,"gathered",{"insects":lots})
			else:
				cell.stock[RONDES] = before*0.4
				note(sim,"let",{})
			cell.report = cell.stock.duplicate(true)
		"rodent_traps":
			if option == "bait" and sim.ledger.amount(INSECTS) < 10:
				note(sim,"no_bait",{"meat":int(gain(sim,RAW,rng.randi_range(5,12)*1000,"rodents")/1000)})
			elif option == "bait":
				sim.ledger.apply({INSECTS:-10},"rodent_bait","public")
				note(sim,"baited",{"meat":int(gain(sim,RAW,rng.randi_range(15,30)*1000,"rodents")/1000)})
			elif option == "breed":
				shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) == 0),2)
				note(sim,"bred",{"meat":int(gain(sim,RAW,5000,"rodents")/1000)})
			else:
				note(sim,"trapped",{"meat":int(gain(sim,RAW,rng.randi_range(5,12)*1000,"rodents")/1000)})
		"broutemousse":
			if option == "hunt":
				var hides: int = gain(sim,HIDES,rng.randi_range(3,6)*1000,"broutemousse")
				var blankets: int = gain(sim,CLOTHES,rng.randi_range(1,2)*1000,"broutemousse")
				note(sim,"hunted",{"hides":int(hides/1000),"blankets":int(blankets/1000)})
			elif option == "protect":
				shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) in [0,1,2,3]),1)
				note(sim,"protected",{})
			else:
				note(sim,"refused",{})
