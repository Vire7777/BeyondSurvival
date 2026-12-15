extends RefCounted
# The partner bastions' own lives (decision 2026-12-15). Each partner has a prosperity
# (0-100) that drifts from day to day: thriving, stable, struggling. Crises strike them
# (famine, epidemic, a Burner siege) and reach the leader by letter, with a request for
# help; helping raises trust and prosperity, refusing lowers them. A partner may fall:
# it leaves the trade, its caravans are lost, its survivors ask to come in. Its hex
# becomes a ruin and the burned land around it slowly grows back into plains and
# forests. 20 to 40 days later survivors raise it again, on the same site or elsewhere.
# Four pacts can be signed from the trade screen: trade, defence, welcome, and the full
# alliance (all three, very high trust).
const ExternalMarket = preload("res://simulation/external_market.gd")
const Region = preload("res://simulation/region_resources.gd")
const Army = preload("res://simulation/army.gd")
const Support = preload("res://simulation/support.gd")
const Locale = preload("res://presentation/localization.gd")

const FIRST_CRISIS_DAY := 12
const MEAN := 60.0
const THRIVING := 75
const STABLE := 45
const PORTION := 4 # quarters in a portion (the food ledger counts quarters)
const SIEGE_DAYS := 5
const CRISIS_DAYS := 10
const QUARANTINE_DAYS := 10
const REBIRTH := [20,40]
const REGROW := [10,30]
const SENT_SOLDIERS := 3
const WEAPONS := 4
const SIEGE_MONEY := 5000
const PACT_TRUST := {"trade":50,"defence":60,"welcome":40,"alliance":80}
const PACT_FEE := {"trade":3000}
const LAPSE := 15
const DEFENCE_BONUS := 8
const WELCOME_CHANCE := 0.15
const NEW_NAMES := ["Bastion de Combe-Rousse","Bastion des Hauts-Fours","Bastion de Gris-Val","Bastion de la Tourbe","Bastion de Lansecendre","Bastion de Clairmoutier"]

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("partner_life"):
		state.partner_life = {"day":-1,"queue":[],"waiting":{}}
	var m: Dictionary = ExternalMarket.ensure(state)
	for i in range(m.partners.size()):
		var p: Dictionary = m.partners[i]
		if p.has("prosperity"): continue
		var r := RandomNumberGenerator.new()
		r.seed = int((str(state.get("seed",0))+"|partner|%d" % i).hash())
		p.prosperity = r.randi_range(50,70)
		p.crisis = {}
		p.pacts = {"trade":false,"defence":false,"welcome":false,"alliance":false}
		p.fallen = false
		p.regrow = []
	return state.partner_life

static func rng(sim, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = int((str(sim.state.seed)+"|partner_life|"+salt).hash())
	return r

static func partners(state: Dictionary) -> Array:
	ensure(state)
	return ExternalMarket.ensure(state).partners

static func partner(state: Dictionary, index: int) -> Dictionary:
	var list: Array = partners(state)
	return list[index] if index >= 0 and index < list.size() else {}

# thriving, stable, struggling, besieged or fallen.
static func status(p: Dictionary) -> String:
	if bool(p.get("fallen",false)): return "fallen"
	if str(p.get("crisis",{}).get("kind","")) == "siege": return "besieged"
	var value: int = int(p.get("prosperity",60))
	return "thriving" if value >= THRIVING else ("stable" if value >= STABLE else "struggling")

static func open_for_trade(p: Dictionary) -> bool:
	return not status(p) in ["fallen","besieged"] and int(p.get("quarantine_until",-1)) < 0

# --- The day -----------------------------------------------------------------------------

static func daily(sim, day: int) -> void:
	var life: Dictionary = ensure(sim.state)
	if int(life.day) == day: return
	life.day = day
	var list: Array = partners(sim.state)
	for i in range(list.size()):
		var p: Dictionary = list[i]
		var r := rng(sim,"%d|%d" % [i,day])
		regrow(sim,p,day)
		if bool(p.fallen):
			if day >= int(p.get("rebirth_day",0)): rebirth(sim,i,day,r)
			continue
		if int(p.get("quarantine_until",-1)) >= 0 and day >= int(p.quarantine_until): p.quarantine_until = -1
		drift(p,r)
		follow_crisis(sim,i,day,r)
		if bool(p.fallen): continue
		if p.crisis.is_empty() and day >= FIRST_CRISIS_DAY: maybe_crisis(sim,i,day,r)
		if int(p.prosperity) <= 0 and p.crisis.is_empty(): fall(sim,i,day,"decline",r)
		lapse_pacts(sim,p)
		if bool(p.pacts.welcome) and not bool(p.fallen) and sim.agents.immigration_quota() > 0 and r.randf() < WELCOME_CHANCE:
			var came: Array = sim.agents.admit_family(sim.economy,r.randi_range(1,2),r.randi_range(0,2),r)
			if not came.is_empty(): sim.log_fact("partner_migrants",{"partner":str(p.name),"count":came.size()})

static func drift(p: Dictionary, r: RandomNumberGenerator) -> void:
	var value: float = float(p.prosperity)+r.randf_range(-3.0,3.0)+(MEAN-float(p.prosperity))*0.03
	match str(p.crisis.get("kind","")):
		"famine","epidemic": value -= 2.0
		"siege": value -= 3.0
	if bool(p.pacts.get("alliance",false)): value += 0.5
	var before: int = int(p.prosperity)
	p.prosperity = clampi(int(round(value)),0,100)
	p.trend = signi(int(p.prosperity)-before)

static func maybe_crisis(sim, index: int, day: int, r: RandomNumberGenerator) -> void:
	var p: Dictionary = partners(sim.state)[index]
	var chance: float = 0.02+maxf(0.0,float(STABLE-int(p.prosperity)))/1500.0
	if r.randf() >= chance: return
	# One partner crisis at a time in the letters.
	for other in partners(sim.state):
		if other != p and not other.crisis.is_empty(): return
	var kinds: Array = ["famine","epidemic","siege"]
	var weights: Array = [3.0 if int(p.prosperity) < STABLE else 1.5,1.0,1.2]
	var total: float = 0.0
	for w in weights: total += w
	var roll: float = r.randf()*total
	var kind: String = "siege"
	for k in range(kinds.size()):
		roll -= float(weights[k])
		if roll <= 0.0:
			kind = kinds[k]
			break
	p.crisis = {"kind":kind,"start":day,"end":day+(SIEGE_DAYS if kind == "siege" else CRISIS_DAYS),"help":0.0,"sent":[]}
	match kind:
		"famine": p.crisis.portions = r.randi_range(30,60)
		"epidemic": p.crisis.medicine = r.randi_range(4,8)
	queue(sim,"partner_"+kind,index,{})
	sim.log_fact("partner_crisis",{"partner":str(p.name),"kind":kind})

static func follow_crisis(sim, index: int, day: int, r: RandomNumberGenerator) -> void:
	var p: Dictionary = partners(sim.state)[index]
	if p.crisis.is_empty() or day < int(p.crisis.end): return
	var kind: String = str(p.crisis.kind)
	if kind != "siege":
		if not bool(p.crisis.get("helped",false)): p.prosperity = maxi(0,int(p.prosperity)-10)
		p.crisis = {}
		if int(p.prosperity) <= 0: fall(sim,index,day,kind,r)
		return
	# The siege is decided: the Burners take it, or it holds.
	var chance: float = clampf(0.45-float(p.prosperity)/250.0-float(p.crisis.help),0.05,0.8)
	var sent: Array = p.crisis.get("sent",[])
	if r.randf() < chance:
		var dead: int = return_soldiers(sim,sent,0.4,r)
		p.crisis = {}
		fall(sim,index,day,"siege",r,dead)
		return
	var dead_held: int = return_soldiers(sim,sent,0.25,r)
	p.prosperity = maxi(5,int(p.prosperity)-10)
	if float(p.crisis.help) > 0.0: change_trust(p,15)
	sim.log_fact("partner_siege_held",{"partner":str(p.name),"helped":float(p.crisis.help) > 0.0})
	p.crisis = {}
	queue(sim,"partner_siege_end",index,{"dead":dead_held,"sent":sent.size()})

# Soldiers sent to help come back, but some die there.
static func return_soldiers(sim, ids: Array, death: float, r: RandomNumberGenerator) -> int:
	var dead: int = 0
	for id in ids:
		var s: Dictionary = sim.agents.person(str(id))
		if s.is_empty() or not s.alive: continue
		if r.randf() < death:
			sim.agents.die(s,"partner_siege",sim.economy)
			sim.log_fact("death",{"id":s.id,"name":s.name,"cause":"partner_siege"})
			dead += 1
		else:
			s.presence = "resident"
			s.activity = "home"
	if dead > 0: sim.agents.reconcile()
	return dead

# --- Fall and rebirth ---------------------------------------------------------------------

static func fall(sim, index: int, day: int, cause: String, r: RandomNumberGenerator, soldiers_dead: int = 0) -> void:
	var p: Dictionary = partners(sim.state)[index]
	var welcomed: bool = bool(p.pacts.welcome)
	p.fallen = true
	p.prosperity = 0
	p.crisis = {}
	p.fall_day = day
	p.rebirth_day = day+r.randi_range(REBIRTH[0],REBIRTH[1])
	p.offer = {}
	p.demand = {}
	p.next = int(p.rebirth_day)
	for k in p.pacts: p.pacts[k] = false
	# Caravans on the road to or from it are lost.
	var m: Dictionary = ExternalMarket.ensure(sim.state)
	var kept: Array = []
	var lost: int = 0
	for caravan in m.caravans:
		if int(caravan.partner) == index: lost += 1
		else: kept.append(caravan)
	m.caravans = kept
	# Its hex becomes a ruin; the burned ring around it will grow back.
	var coord := Vector2i(int(p.coord[0]),int(p.coord[1]))
	set_terrain(sim.state,coord,"ruined_building")
	var region := Region.new()
	p.regrow = []
	for k in sim.state.region:
		var c: Vector2i = coord_of(str(k))
		if region.hex_distance(c-coord) != 1 or region.hex_distance(c) <= 1: continue
		if str(sim.state.region[k].terrain) in ["burned_plains","burned_forest"]:
			p.regrow.append({"coord":[c.x,c.y],"day":day+r.randi_range(REGROW[0],REGROW[1])})
	queue(sim,"partner_fallen",index,{"cause":cause,"families":r.randi_range(2,4)+(2 if welcomed else 0),"lost":r.randi_range(5,20),"caravans":lost,"dead":soldiers_dead})
	sim.log_fact("partner_fallen",{"partner":str(p.name),"cause":cause})

static func regrow(sim, p: Dictionary, day: int) -> void:
	if p.get("regrow",[]).is_empty(): return
	var left: Array = []
	for item in p.regrow:
		if day < int(item.day):
			left.append(item)
			continue
		var c := Vector2i(int(item.coord[0]),int(item.coord[1]))
		var cell: Dictionary = sim.state.region.get(Region.key(c),{})
		if cell.is_empty(): continue
		var natural: String = natural_at(int(sim.state.seed),c)
		if str(cell.terrain) == "burned_forest": set_terrain(sim.state,c,natural if natural in ["forest","dense_forest"] else "forest")
		elif str(cell.terrain) == "burned_plains": set_terrain(sim.state,c,natural if natural in ["plains","hill"] else "plains")
	p.regrow = left

static func rebirth(sim, index: int, day: int, r: RandomNumberGenerator) -> void:
	var p: Dictionary = partners(sim.state)[index]
	var region := Region.new()
	var old := Vector2i(int(p.coord[0]),int(p.coord[1]))
	var site: Vector2i = old
	var same: bool = r.randf() < 0.5
	if not same:
		var candidates: Array = []
		for k in sim.state.region:
			var c: Vector2i = coord_of(str(k))
			var dist: int = region.hex_distance(c)
			if dist < 4 or dist > Region.RADIUS-1: continue
			if not str(sim.state.region[k].terrain) in ["plains","hill","forest","dense_forest"]: continue
			var apart: bool = true
			for other in sim.state.region:
				if str(sim.state.region[other].terrain) in Region.SETTLEMENTS+["ruined_building"] and region.hex_distance(coord_of(str(other))-c) < 4:
					apart = false
					break
			if apart: candidates.append(c)
		candidates.sort()
		if candidates.is_empty(): same = true
		else: site = candidates[r.randi_range(0,candidates.size()-1)]
	if not same:
		var used: Array = partners(sim.state).map(func(x): return str(x.name))
		var names: Array = NEW_NAMES.filter(func(n): return not n in used)
		if not names.is_empty(): p.name = names[r.randi_range(0,names.size()-1)]
		p.coord = [site.x,site.y]
		p.distance = region.hex_distance(site)
		for k in sim.state.region:
			var c: Vector2i = coord_of(str(k))
			if region.hex_distance(c-site) == 1 and region.hex_distance(c) > 1 and not str(sim.state.region[k].terrain) in Region.SETTLEMENTS:
				set_terrain(sim.state,c,"burned_forest" if str(sim.state.region[k].terrain) in ["forest","dense_forest"] else "burned_plains")
	set_terrain(sim.state,site,"partner_bastion",true)
	p.fallen = false
	p.prosperity = 35
	p.trust = 5
	p.trust_tenths = 0
	p.crisis = {}
	p.next = day
	p.reborn = day
	queue(sim,"partner_reborn",index,{"variant":"same" if same else "new"})
	sim.log_fact("partner_reborn",{"partner":str(p.name)})

static func natural_at(seed_value: int, c: Vector2i) -> String:
	var region := Region.new()
	return region.natural_terrain(c,region.make_noise(seed_value+18472,0.085),region.make_noise(seed_value+73491,0.095),region.make_noise(seed_value+45821,0.18))

static func coord_of(k: String) -> Vector2i:
	var parts: PackedStringArray = k.split(",")
	return Vector2i(int(parts[0]),int(parts[1]))

# Changes a hex of the regional map, with the resources of its new terrain. A hex
# already explored stays known, and the report shows what is there now.
static func set_terrain(state: Dictionary, c: Vector2i, terrain: String, known: bool = false) -> void:
	var spec: Dictionary = Region.catalog().get(terrain,{})
	var cell: Dictionary = state.region.get(Region.key(c),{})
	var visited: int = int(cell.get("visited",-1))
	if known and visited < 0: visited = 1
	var stock: Dictionary = spec.get("stock",{}).duplicate(true)
	state.region[Region.key(c)] = {"terrain":terrain,"stock":stock,"report":stock.duplicate(true) if visited >= 0 else {},"visited":visited,"danger":int(spec.get("danger",0)),"reported_danger":int(spec.get("danger",0)) if visited >= 0 else -1}

# --- Letters -------------------------------------------------------------------------------

static func queue(sim, id: String, index: int, data: Dictionary) -> void:
	ensure(sim.state).queue.append({"id":id,"index":index,"data":data})

static func next_event(sim) -> String:
	var life: Dictionary = ensure(sim.state)
	if life.queue.is_empty(): return ""
	var item: Dictionary = life.queue.pop_front()
	life.waiting = item
	return str(item.id)

static func ids() -> Array:
	return ["partner_famine","partner_epidemic","partner_siege","partner_siege_end","partner_fallen","partner_reborn"]

static func prepare(sim, id: String) -> Dictionary:
	var w: Dictionary = ensure(sim.state).waiting
	var p: Dictionary = partner(sim.state,int(w.get("index",-1)))
	if p.is_empty() or str(w.get("id","")) != id: return {"cancel":true}
	var d: Dictionary = {"index":int(w.index),"partner":str(p.name),"days":maxi(1,int(p.crisis.get("end",0))-sim.day())}
	d.merge(w.get("data",{}),true)
	match id:
		"partner_famine":
			if str(p.crisis.get("kind","")) != "famine": return {"cancel":true}
			d.portions = int(p.crisis.portions)
			d.price = int(d.portions)*2
		"partner_epidemic":
			if str(p.crisis.get("kind","")) != "epidemic": return {"cancel":true}
			d.medicine = int(p.crisis.medicine)
		"partner_siege":
			if str(p.crisis.get("kind","")) != "siege": return {"cancel":true}
			d.soldiers = SENT_SOLDIERS
			d.weapons = WEAPONS
			d.money = int(SIEGE_MONEY/100)
			d.variant = "pact" if bool(p.pacts.defence) else "plain"
		"partner_siege_end":
			d.variant = "losses" if int(d.get("dead",0)) > 0 else ("help" if int(d.get("sent",0)) > 0 else "plain")
		"partner_fallen":
			d.variant = str(d.get("cause","decline"))
	return d

static func options(sim, id: String) -> Array:
	var w: Dictionary = ensure(sim.state).waiting
	var p: Dictionary = partner(sim.state,int(w.get("index",-1)))
	var list: Array = []
	match id:
		"partner_famine":
			var needed: int = int(p.get("crisis",{}).get("portions",0))*PORTION
			if sim.ledger.amount("R05.portion") >= needed:
				list.append({"id":"gift","tags":{"food":-2,"morale":1}})
				list.append({"id":"sell","tags":{"food":-1,"money":1}})
			list.append({"id":"refuse","tags":{"food":1}})
		"partner_epidemic":
			if sim.ledger.amount("R10") >= int(p.get("crisis",{}).get("medicine",0))*1000: list.append({"id":"medicine","tags":{"morale":1}})
			list.append({"id":"quarantine","tags":{"safety":1,"money":-1}})
			list.append({"id":"keep","tags":{"money":1,"safety":-1}})
		"partner_siege":
			if Army.soldiers(sim).size() >= SENT_SOLDIERS: list.append({"id":"soldiers","tags":{"safety":-2,"morale":1}})
			if sim.ledger.amount("R12") >= WEAPONS*1000: list.append({"id":"weapons","tags":{"safety":-1}})
			if sim.economy.balance("public") >= SIEGE_MONEY: list.append({"id":"money","tags":{"money":-2}})
			list.append({"id":"refuse","tags":{"safety":1}})
		"partner_fallen":
			list = [{"id":"accept","tags":{"children":3,"morale":1,"food":-2}},{"id":"select","tags":{"money":1,"food":-1,"children":-2}},{"id":"refuse","tags":{"food":1,"children":-3}}]
		_:
			list = [{"id":"noted","tags":{}}]
	return list

static func change_trust(p: Dictionary, amount: int) -> void:
	p.trust = clampi(int(p.trust)+amount,0,100)

static func apply(sim, id: String, option: String, d: Dictionary, day: int) -> Dictionary:
	ensure(sim.state).waiting = {}
	var index: int = int(d.get("index",-1))
	var p: Dictionary = partner(sim.state,index)
	if p.is_empty(): return {}
	var name: String = str(p.name)
	match id:
		"partner_famine":
			if option in ["gift","sell"]:
				var needed: int = int(d.portions)*PORTION
				if not sim.ledger.apply({"R05.portion":-needed},"partner_famine","public"): return {}
				p.crisis.helped = true
				if option == "gift":
					change_trust(p,15)
					p.prosperity = mini(100,int(p.prosperity)+20)
					p.crisis.end = day
					return {"key":"gift","values":{"partner":name}}
				sim.economy.transfer("external","public",int(d.price)*100,"partner_food")
				change_trust(p,5)
				p.prosperity = mini(100,int(p.prosperity)+12)
				p.crisis.end = day
				return {"key":"sold","values":{"partner":name,"price":int(d.price)}}
			change_trust(p,-6)
			return {"key":"refused","values":{"partner":name}}
		"partner_epidemic":
			if option == "medicine":
				if not sim.ledger.apply({"R10":-int(d.medicine)*1000},"partner_epidemic","public"): return {}
				p.crisis.helped = true
				p.crisis.end = day
				change_trust(p,12)
				p.prosperity = mini(100,int(p.prosperity)+15)
				return {"key":"medicine","values":{"partner":name}}
			if option == "quarantine":
				p.quarantine_until = day+QUARANTINE_DAYS
				change_trust(p,-3)
				return {"key":"quarantine","values":{"partner":name,"day":day+QUARANTINE_DAYS+1}}
			p.crisis.open_trade = true
			return {"key":"keep","values":{"partner":name}}
		"partner_siege":
			match option:
				"soldiers":
					var sent: Array = []
					for s in Army.soldiers(sim).slice(0,SENT_SOLDIERS):
						s.presence = "expedition"
						s.activity = "expedition"
						sent.append(str(s.id))
					p.crisis.sent = sent
					p.crisis.help = float(p.crisis.help)+0.15*sent.size()
				"weapons":
					if not sim.ledger.apply({"R12":-WEAPONS*1000},"partner_siege","public"): return {}
					p.crisis.help = float(p.crisis.help)+0.12
				"money":
					if sim.economy.transfer("public","external",SIEGE_MONEY,"partner_siege") != SIEGE_MONEY: return {}
					p.crisis.help = float(p.crisis.help)+0.08
				_:
					if bool(p.pacts.defence):
						p.pacts.defence = false
						p.pacts.alliance = false
						change_trust(p,-20)
						sim.log_fact("pact_broken",{"partner":name})
						return {"key":"pact_broken","values":{"partner":name}}
					change_trust(p,-5)
					return {"key":"refused","values":{"partner":name}}
			p.crisis.helped = true
			change_trust(p,5)
			return {"key":"helped","values":{"partner":name}}
		"partner_fallen":
			if option == "refuse": return {"key":"refused","values":{"partner":name}}
			var r := rng(sim,"refugees%d|%d" % [index,day])
			var arrived: int = 0
			var families: int = int(d.families)
			for i in range(families if option == "accept" else maxi(1,int(families/2))):
				arrived += sim.agents.admit_family(sim.economy,r.randi_range(1,2) if option == "accept" else r.randi_range(2,3),r.randi_range(0,3) if option == "accept" else 0,r).size()
			return {"key":"arrived","values":{"count":arrived,"partner":name}}
	return {}

# --- Pacts -----------------------------------------------------------------------------------

# "" when the pact can be signed, otherwise why not.
static func pact_blocked(sim, index: int, kind: String) -> String:
	var p: Dictionary = partner(sim.state,index)
	if p.is_empty() or not PACT_TRUST.has(kind): return "unknown"
	if bool(p.fallen): return "fallen"
	if bool(p.pacts.get(kind,false)): return "signed"
	if int(p.trust) < int(PACT_TRUST[kind]): return "trust"
	if kind == "alliance" and not (bool(p.pacts.trade) and bool(p.pacts.defence) and bool(p.pacts.welcome)): return "pacts"
	if kind == "defence" and Army.soldiers(sim).size() < 2: return "soldiers"
	if sim.economy.balance("public") < int(PACT_FEE.get(kind,0)): return "money"
	return ""

static func sign(sim, index: int, kind: String) -> bool:
	if pact_blocked(sim,index,kind) != "": return false
	var fee: int = int(PACT_FEE.get(kind,0))
	if fee > 0 and sim.economy.transfer("public","external",fee,"pact_fee") != fee: return false
	var p: Dictionary = partner(sim.state,index)
	p.pacts[kind] = true
	sim.log_fact("pact_signed",{"partner":str(p.name),"kind":kind})
	return true

static func cancel(sim, index: int, kind: String) -> bool:
	var p: Dictionary = partner(sim.state,index)
	if p.is_empty() or not bool(p.pacts.get(kind,false)): return false
	p.pacts[kind] = false
	if kind != "alliance": p.pacts.alliance = false
	change_trust(p,-5)
	sim.log_fact("pact_ended",{"partner":str(p.name),"kind":kind})
	return true

# A pact lapses when trust falls well below what it needed.
static func lapse_pacts(sim, p: Dictionary) -> void:
	for kind in ["alliance","trade","defence","welcome"]:
		if bool(p.pacts[kind]) and int(p.trust) < int(PACT_TRUST[kind])-LAPSE:
			p.pacts[kind] = false
			if kind != "alliance": p.pacts.alliance = false
			sim.log_fact("pact_ended",{"partner":str(p.name),"kind":kind})

# Allies with a defence pact send soldiers when the Burners attack the bastion.
static func defence_bonus(sim) -> int:
	if not sim.state.has("partner_life"): return 0
	var bonus: int = 0
	for p in partners(sim.state):
		if bool(p.get("pacts",{}).get("defence",false)) and status(p) != "besieged" and not bool(p.fallen):
			bonus += DEFENCE_BONUS*(2 if bool(p.pacts.alliance) else 1)
	return bonus

static func allies(state: Dictionary) -> int:
	return partners(state).filter(func(p): return bool(p.get("pacts",{}).get("alliance",false))).size()

# An emigrant who leaves goes to a partner with a welcome pact, which grows a little.
static func on_emigrant(sim) -> void:
	if not sim.state.has("partner_life"): return
	for p in partners(sim.state):
		if bool(p.pacts.get("welcome",false)) and not bool(p.fallen):
			p.prosperity = mini(100,int(p.prosperity)+1)
			return

# --- For the player ----------------------------------------------------------------------------

# What the leader knows of a partner: the word for its state, from rumours, unless an
# informant sharpens it. Sieges and falls are always known (they come by letter).
static func situation(state: Dictionary, index: int, knowledge: int, lang: String) -> String:
	var p: Dictionary = partner(state,index)
	if p.is_empty(): return ""
	var s: String = status(p)
	var word: String = {"thriving":Locale.text(lang,"thriving","florissant"),"stable":Locale.text(lang,"stable","stable"),"struggling":Locale.text(lang,"struggling","en difficulté"),"besieged":Locale.text(lang,"besieged by the Burners","assiégé par les Brûleurs"),"fallen":Locale.text(lang,"fallen","tombé")}[s]
	if s in ["besieged","fallen"]: return word
	var crisis: String = str(p.crisis.get("kind",""))
	if crisis != "": word += " · "+(Locale.text(lang,"famine","famine") if crisis == "famine" else Locale.text(lang,"epidemic","épidémie"))
	if knowledge < 25: return Locale.text(lang,"Rumours: %s","Rumeurs : %s") % word
	if knowledge >= 50 and int(p.get("trend",0)) != 0:
		word += " · "+(Locale.text(lang,"improving","en mieux") if int(p.trend) > 0 else Locale.text(lang,"worsening","en pire"))
	return word

static func pact_names(p: Dictionary, lang: String) -> String:
	if bool(p.get("pacts",{}).get("alliance",false)): return Locale.text(lang,"full alliance","alliance complète")
	var out: Array = []
	if bool(p.get("pacts",{}).get("trade",false)): out.append(Locale.text(lang,"trade","commerce"))
	if bool(p.get("pacts",{}).get("defence",false)): out.append(Locale.text(lang,"defence","défense"))
	if bool(p.get("pacts",{}).get("welcome",false)): out.append(Locale.text(lang,"welcome","accueil"))
	return Locale.text(lang,"none","aucun") if out.is_empty() else ", ".join(out)

static func errors(state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not state.has("partner_life"): return out
	for p in ExternalMarket.ensure(state).partners:
		if not p.has("prosperity"): continue
		if int(p.prosperity) < 0 or int(p.prosperity) > 100: out.append("partner prosperity out of range")
		if bool(p.fallen) and not p.offer.is_empty(): out.append("a fallen partner still sells")
		if bool(p.fallen) and not p.crisis.is_empty(): out.append("a fallen partner in crisis")
	return out
