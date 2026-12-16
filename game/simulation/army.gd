extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# Army and combat (decisions 2026-12-13): a managed army, combat resolved by a
# calculation in phases, with a report.
#
# - Soldiers are residents in guard posts (gate and barracks B04, barracks B21, watch
#   tower B22), paid by the Council. Empty posts are filled by the unemployed as any
#   other job; the leader can also recruit at once from other public jobs (never from
#   vital ones). More posts come with more towers and barracks, or higher levels.
# - Each soldier fights with a force of 3 (4 in a military bastion), times their
#   training (guard mastery, 0.6 to 1.5, gained on duty and in the barracks), plus
#   half again with a weapon (R12) and a quarter again with armour (R13) from the
#   armoury. Armour also halves a soldier's chance to die.
# - A militia can be ordered in advance: when the bastion is attacked, every other
#   able adult goes to the walls with a force of 0.5 (far weaker than a soldier), and
#   the workshops stand still that day.
# - A battle has three phases: the walls (towers, gate, wall and barracks blunt the
#   attack, up to 60 %), the melee (soldiers and militia against what is left), then
#   the toll (dead soldiers and militia, damage to the gate and wall, lost equipment).

const Society = preload("res://simulation/society.gd")
const Mastery = preload("res://simulation/mastery.gd")
const Support = preload("res://simulation/support.gd")
const WEAPONS := "R12"
const ARMOUR := "R13"
const GUARD_BUILDINGS := ["B04","B21","B22"]
const FORTIFICATIONS := {"B22":6,"B04":5,"B21":4,"B05":4}
const MILITIA := 0.5
const WALL_CAP := 0.6
const VITAL := ["B06","B07","B09","B10","B15","B17"]

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("army"): state.army = {"militia":false,"militia_day":-1,"reports":[]}
	return state.army

static func soldiers(sim) -> Array:
	var list: Array = sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and p.occupation_id == "guard" and p.work_id != "")
	list.sort_custom(func(a,b): return str(a.id) < str(b.id))
	return list

static func militia_pool(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and p.occupation_id != "guard" and int(p.age) >= 18 and int(p.age) < 60 and int(p.health) >= 50)

# Who carries a weapon and who wears armour: the armoury is shared out in order.
static func equipment(sim) -> Dictionary:
	var list: Array = soldiers(sim)
	var weapons: int = int(sim.ledger.amount(WEAPONS)/1000)
	var armour: int = int(sim.ledger.amount(ARMOUR)/1000)
	var out: Dictionary = {}
	for i in range(list.size()):
		out[list[i].id] = {"weapon":i < weapons,"armour":i < armour}
	return out

static func soldier_force(sim, p: Dictionary, kit: Dictionary = {}) -> float:
	var f: float = float(Society.guard_strength(sim.state))*Mastery.multiplier(p,"guard")*LeaderEffects.defence(sim.state)
	if bool(kit.get("weapon",false)): f *= 1.5
	if bool(kit.get("armour",false)): f *= 1.25
	return f

static func fortifications(sim) -> int:
	var total: int = 0
	for b in sim.state.map.buildings:
		if b.has("site"): continue
		total += int(FORTIFICATIONS.get(str(b.definition_id),0))*int(b.get("level",1))
	return total

static func army_force(sim) -> float:
	var kit: Dictionary = equipment(sim)
	var total: float = 0.0
	for p in soldiers(sim): total += soldier_force(sim,p,kit.get(p.id,{}))
	return total

# The defence shown to the player and used against raids before militia: walls plus
# soldiers, with the identity bonus.
static func defence(sim) -> int:
	return maxi(0,fortifications(sim)+int(round(army_force(sim)))+Society.defence_bonus(sim.state))

# --- The battle -------------------------------------------------------------------------

# enemy: "burners" or "crocheuses". Returns the report; the caller decides what an
# overrun means (the Burners end the run; Crocheuses decimate the bastion).
static func battle(sim, day: int, enemy: String, attack: int, rng: RandomNumberGenerator, bonus: int = 0) -> Dictionary:
	var a: Dictionary = ensure(sim.state)
	var fort: int = fortifications(sim)
	# Phase 1: the walls blunt the attack.
	var blunted: float = clampf(float(fort)/float(maxi(1,fort+attack)),0.0,WALL_CAP)
	var reaching: int = maxi(1,int(round(float(attack)*(1.0-blunted))))
	# Phase 2: the melee.
	var kit: Dictionary = equipment(sim)
	var army: Array = soldiers(sim)
	var force: float = 0.0
	for p in army: force += soldier_force(sim,p,kit.get(p.id,{}))
	var militia: Array = militia_pool(sim) if bool(a.militia) else []
	var militia_force: float = MILITIA*militia.size()
	if not militia.is_empty(): a.militia_day = day
	var defence: float = (force+militia_force+float(Society.defence_bonus(sim.state)+bonus))*rng.randf_range(0.85,1.15)
	var ratio: float = defence/maxf(1.0,float(reaching))
	var outcome: String = "repelled" if ratio >= 1.2 else ("held" if ratio >= 0.8 else "overrun")
	# Phase 3: the toll.
	var dead_soldiers: int = 0
	var dead_militia: int = 0
	var lost_kit: int = 0
	# An overrun is settled by the caller (the Burners take the bastion; the
	# Crocheuses decimate it).
	if outcome != "overrun":
		var losses: int = rng.randi_range(0,2) if outcome == "repelled" else rng.randi_range(2,5)
		var front: Array = army+militia
		for i in range(losses):
			if front.is_empty(): break
			var victim: Dictionary = front.pop_at(rng.randi_range(0,front.size()-1))
			var guard: bool = victim.occupation_id == "guard"
			if guard and bool(kit.get(victim.id,{}).get("armour",false)) and rng.randf() < 0.5: continue
			sim.agents.die(victim,"burner_assault" if enemy == "burners" else "crocheuses",sim.economy)
			sim.log_fact("death",{"id":victim.id,"cause":"burner_assault" if enemy == "burners" else "crocheuses"})
			if guard:
				dead_soldiers += 1
				if bool(kit.get(victim.id,{}).get("weapon",false)): lost_kit += 1
			else: dead_militia += 1
		if lost_kit > 0: sim.ledger.apply({WEAPONS:-mini(lost_kit*1000,sim.ledger.amount(WEAPONS))},"battle_losses","public")
	# The gate and the wall take the blows the towers did not stop.
	var damage: int = 0
	if outcome != "repelled":
		damage = rng.randi_range(5,15) if outcome == "held" else rng.randi_range(15,30)
		for b in sim.state.map.buildings:
			if str(b.definition_id) in ["B04","B05"] and not b.has("site"):
				b.condition = maxf(0.0,float(b.get("condition",100.0))-float(damage))
	if dead_soldiers+dead_militia > 0: sim.agents.reconcile()
	var report: Dictionary = {"day":day,"enemy":enemy,"attack":attack,"fortifications":fort,"reaching":reaching,"soldiers":army.size(),"army":int(round(force)),"militia":militia.size(),"militia_force":int(round(militia_force)),"defence":int(round(defence)),"outcome":outcome,"dead_soldiers":dead_soldiers,"dead_militia":dead_militia,"damage":damage}
	a.reports.append(report)
	if a.reports.size() > 10: a.reports.pop_front()
	return report

# While the militia is ordered, the adults who would have to fight grumble (2026-12-15):
# nobody likes the idea of going to the walls without knowing how to fight. A quarter of a
# point a day, applied as it reaches whole points. A last resort, then.
const MILITIA_MOOD := 25 # hundredths of a point a day
static func daily(sim) -> void:
	if not bool(ensure(sim.state).militia): return
	for p in militia_pool(sim):
		var mood: int = int(p.get("militia_mood",0))+MILITIA_MOOD
		if mood >= 100:
			Support.change(p,-int(mood/100),"militia")
		p.militia_mood = mood % 100

# A militia day: the adults who went to the walls do not work.
static func at_the_walls(state: Dictionary, p: Dictionary, day: int) -> bool:
	return int(ensure(state).militia_day) == day and p.occupation_id != "guard"

# --- Recruiting ------------------------------------------------------------------------

static func guard_posts(sim) -> Array:
	return sim.state.map.buildings.filter(func(b): return str(b.definition_id) in GUARD_BUILDINGS and not b.has("site") and int(sim.agents.vacancies(b).get("guard",0)) > 0)

static func open_posts(sim) -> int:
	var n: int = 0
	for b in guard_posts(sim): n += int(sim.agents.vacancies(b).get("guard",0))
	return n

# The unemployed adults who could take up a guard post.
static func unemployed(sim) -> Array:
	var out: Array = sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 18 and p.work_id == "" and str(p.get("site_id","")) == "")
	out.sort_custom(func(x,y): return str(x.id) < str(y.id))
	return out

# How many the player can recruit now (2026-12-15): no more than the unemployed, and no
# more than the open guard posts.
static func recruitable(sim) -> int:
	return mini(open_posts(sim),unemployed(sim).size())

# Moves up to count residents into vacant guard posts. The player recruits only among the
# unemployed (2026-12-15); the starting garrison (from_jobs) may also take the least
# needed workers of non-vital public buildings, the most staffed first.
static func recruit(sim, count: int, from_jobs: bool = false) -> int:
	var moved: int = 0
	for b in guard_posts(sim):
		var room: int = int(sim.agents.vacancies(b).get("guard",0))
		var candidates: Array = unemployed(sim)
		for p in candidates:
			if moved >= count or room <= 0: break
			p.work_id = b.id
			p.occupation_id = "guard"
			p.activity = "travel"
			room -= 1
			moved += 1
		while from_jobs and moved < count and room > 0:
			var donor: Dictionary = donor_building(sim)
			if donor.is_empty(): break
			var n: int = sim.agents.transfer(donor.id,b.id,mini(count-moved,room))
			if n <= 0: break
			moved += n
			room -= n
	return moved

static func donor_building(sim) -> Dictionary:
	var best: Dictionary = {}
	var best_staff: int = 0
	for b in sim.state.map.buildings:
		var def: String = str(b.definition_id)
		if b.has("site") or def in GUARD_BUILDINGS or def in VITAL or sim.economy.owner(def) != "public": continue
		var staff: int = 0
		for p in sim.state.residents:
			if p.alive and p.work_id == b.id and p.presence == "resident" and str(p.get("site_id","")) == "": staff += 1
		if staff > best_staff:
			best = b
			best_staff = staff
	return best

static func errors(state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not state.has("army"): return out
	for r in state.army.reports:
		if not str(r.outcome) in ["repelled","held","overrun"]: out.append("invalid battle report")
	return out
