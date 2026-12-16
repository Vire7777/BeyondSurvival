extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
const Support = preload("res://simulation/support.gd")
const BastionSetup = preload("res://simulation/bastion_setup.gd")
const LeaderProfiles = preload("res://simulation/leader_profiles.gd")
const Catalog = preload("res://simulation/catalog.gd")
const Ledger = preload("res://simulation/ledger.gd")
const Town = preload("res://generation/town_generator.gd")
const Agents = preload("res://simulation/agents.gd")
const Aspirations = preload("res://simulation/aspirations.gd")
const Economy = preload("res://simulation/economy.gd")
var economy
const Production = preload("res://simulation/production.gd")
var production
const Maintenance = preload("res://simulation/maintenance.gd")
const IndustrialSupply = preload("res://simulation/industrial_supply.gd")
const Construction = preload("res://simulation/construction.gd")
const Research = preload("res://simulation/research.gd")
const Burners = preload("res://simulation/burners.gd")
const Events = preload("res://simulation/events.gd")
const Revolution = preload("res://simulation/revolution.gd")
const Elections = preload("res://simulation/elections.gd")
const Demands = preload("res://simulation/advisor_demands.gd")
const PartnerLife = preload("res://simulation/partner_life.gd")
const Stats = preload("res://simulation/statistics.gd")
const Society = preload("res://simulation/society.gd")
const Intel = preload("res://simulation/intel.gd")
const RootCult = preload("res://simulation/events_root.gd")
const Scenario = preload("res://simulation/scenario.gd")
const ExternalMarket = preload("res://simulation/external_market.gd")
const Army = preload("res://simulation/army.gd")
const START_GUARDS := 4
# Ring of burned forest around a new town, room for growing beyond the walls.
const MAP_RING := 4
var maintenance
var industrial_supply
const Expeditions = preload("res://simulation/expeditions.gd")
const Region = preload("res://simulation/region_resources.gd")
var region_model = Region.new()
# Format of the saved simulation state (not the game version, see res://version.gd).
# Change it only when the saved structure changes incompatibly.
const VERSION = "0.0.1"
const FOOD = "R05.portion"
const WATER = "R06.potable"
const INSECTS = "R07.insects"
# Unique institutions, irrespective of their level.
const UNIQUE_BUILDINGS = ["B01","B23","B24","B25","B26","B27","B28","B30","B31","B36","B43","B45"]
var catalog = Catalog.new()
var town = Town.new()
var ledger
var agents
var state: Dictionary = {}
# Presentation-only: never persisted or consumed by rules.
var visual_paths: Dictionary = {}
var last_tick_ms: float = 0.0
var last_error: String = ""

func new_game(seed_value: int, options: Dictionary = {}) -> bool:
	if not catalog.error.is_empty():
		last_error = catalog.error
		return false
	if not options.is_empty() and not LeaderProfiles.valid(options.get("leader_traits",[]),str(options.get("background","gatherer"))):
		last_error = "Invalid leader profile"
		return false
	var configured_start: bool = options.get("mode") in ["sandbox","scenario"] or (options.has("population") and options.get("mode","") != "debug")
	var population := int(options.get("population",BastionSetup.DEFAULT_POPULATION)) if configured_start else 0
	var difficulty := str(options.get("difficulty",BastionSetup.DEFAULT_DIFFICULTY))
	if configured_start and (not BastionSetup.WORKER_HOUSING.has(population) or not BastionSetup.DIFFICULTIES.has(difficulty)):
		last_error = "Unsupported starting population or difficulty"
		return false
	var starting_scale := BastionSetup.starting_scale(population,difficulty) if configured_start else 1.0
	var gen := RandomNumberGenerator.new()
	var pop := RandomNumberGenerator.new()
	gen.seed = seed_value * 37 + 19
	pop.seed = seed_value * 71 + 43
	state = {"schema_version":1,"content_version":VERSION,"game_version":preload("res://version.gd").GAME,"seed":str(seed_value),"run_id":"sandbox_%s" % seed_value,"tick":6,"status":"active","ration":4,"command_seq":0,"history":[],"daily_meals":0,"daily_shortage":0,"last_daily_meals":0,"last_daily_shortage":0,"deaths":0}
	region_model.initialize(state)
	Expeditions.initialize(state)
	state.map = town.generate(gen)
	town.pad(state.map,MAP_RING)
	if configured_start:
		town.place_opening(state.map,BastionSetup.opening_buildings(population,gen))
		state.map.configured_opening = true
	ledger = Ledger.new(state,catalog.data.resources)
	ledger.initialize(starting_scale)
	agents = Agents.new(state,catalog.data,town)
	agents.initialize(pop,population,starting_scale)
	economy = Economy.new(state)
	economy.initialize()
	economy.ensure_organizations()
	production = Production.new(state)
	maintenance = Maintenance.new(state)
	industrial_supply = IndustrialSupply.new(state)
	# At least four guards man the gate from the first day (decision 2026-12-13),
	# taken from non-vital jobs when the adults are too few.
	Army.recruit(self,maxi(0,START_GUARDS-Army.soldiers(self).size()),true)
	if not options.is_empty():
		state.game_setup = options.duplicate(true)
		if configured_start:
			state.game_setup.population = population
			state.game_setup.difficulty = difficulty
		if not str(options.get("bastion_name", "")).is_empty():
			state.map.name = str(options.bastion_name)
	# The leader is the player: a separate profile, never a resident (no body, needs,
	# home, job, wallet or death). Only a revolution (lose_power) can end the run.
	state.player = new_player_profile(seed_value,options)
	LeaderProfiles.apply(state,state.player,options.get("leader_traits",[]))
	if state.has("game_setup"):
		state.game_setup.leader_traits = state.player.leader_traits.duplicate()
		state.game_setup.leader_name = state.player.name
		state.game_setup.bastion_name = state.map.name
	state.rng = {"generation":{"seed":str(gen.seed),"state":str(gen.state)},"population":{"seed":str(pop.seed),"state":str(pop.state)}}
	visual_paths.clear()
	Aspirations.start(state,economy,ledger,agents) # every adult starts with an aspiration
	Research.setup(state)
	log_fact("start",{"population":state.residents.size()})
	# A new game from the menu opens on the welcome letter (no tutorial).
	# A scenario opens on its own briefing instead.
	if str(options.get("mode","")) == "scenario":
		Scenario.start(self)
	elif state.has("game_setup") and str(options.get("mode","")) != "debug":
		Events.welcome(self)
	Events.ensure(self)
	LeaderEffects.start(self)
	return true

func new_player_profile(seed_value: int, options: Dictionary) -> Dictionary:
	var name: String = str(options.get("leader_name","")).strip_edges()
	if name.is_empty():
		var naming := RandomNumberGenerator.new()
		naming.seed = seed_value*53+7
		name = "%s %s" % [Agents.FIRST_NAMES[naming.randi_range(0,Agents.FIRST_NAMES.size()-1)],Agents.FAMILY_NAMES[naming.randi_range(0,Agents.FAMILY_NAMES.size()-1)]]
	return {"name":name,"age":clampi(int(options.get("age",35)),18,80),"gender":str(options.get("gender","male")),"background":str(options.get("background","gatherer")),"leader_traits":[]}

func day() -> int:
	return int(int(state.tick)/24)+1

func hour() -> int:
	return int(state.tick)%24

func log_fact(kind: String, data: Dictionary) -> void:
	count_reign(kind,data)
	Stats.on_fact(state,kind,data)
	Scenario.on_fact(state,kind,data)
	state.history.append({"tick":int(state.tick),"kind":kind,"data":data.duplicate(true)})
	if state.history.size() > 200:
		state.history.pop_front()

# Reserves in days and yesterday's balance, for the player (decision 2026-12-12).
# Food counts raw food (125 milli-units a quarter portion) plus cooked quarters;
# a resident needs 8 quarters and 2 drinks a day.
const RAW_PER_QUARTER := 125
func supply_report() -> Dictionary:
	var alive: int = maxi(1,int(overview().alive))
	var flows: Dictionary = state.get("last_daily_flows",{})
	var raw: int = ledger.amount("R05.raw")
	var quarters: int = raw/RAW_PER_QUARTER+ledger.amount(FOOD)
	var water: int = ledger.amount(WATER)
	var w: Dictionary = flows.get(WATER,{"in":0,"out":0})
	var f: Dictionary = flows.get(FOOD,{"in":0,"out":0})
	var r: Dictionary = flows.get("R05.raw",{"in":0,"out":0})
	return {"water_days":float(water)/float(alive*2),"food_days":float(quarters)/float(alive*8),
		"water_made":int(w["in"]),"water_used":int(w["out"]),"water_need":alive*2,
		"raw_made_quarters":int(r["in"])/RAW_PER_QUARTER,"meals_eaten_quarters":int(f["out"]),"food_need":alive*8}

func dismiss_worker(id: String) -> bool:
	if state.status != "active" or not agents.dismiss(id): return false
	log_fact("dismissal",{"id":id})
	agents.reconcile()
	return true

# The player moves workers between Council buildings to fill vacant posts.
func command_transfer(from_id: String, to_id: String, count: int) -> int:
	var a: Dictionary = agents.building_by_id(from_id)
	var b: Dictionary = agents.building_by_id(to_id)
	if state.status != "active" or count <= 0 or a.is_empty() or b.is_empty() or from_id == to_id or b.has("site"): return 0
	if economy.owner(str(a.definition_id)) != "public" or economy.owner(str(b.definition_id)) != "public": return 0
	var moved: int = agents.transfer(from_id,to_id,count)
	if moved > 0:
		log_fact("transfer",{"from":from_id,"to":to_id,"count":moved})
		agents.recruit()
	return moved

func command_forge(id: String, tools: int, weapons: int, armor: int) -> bool:
	if state.status != "active" or mini(tools,mini(weapons,armor)) < 0 or tools+weapons+armor != 100: return false
	var b: Dictionary = agents.building_by_id(id)
	if b.is_empty() or b.definition_id != "B12": return false
	b.forge_allocation = {"outils":tools,"armes":weapons,"armures":armor}
	log_fact("forge_allocation",{"id":id,"allocation":b.forge_allocation})
	return true

func command_industrial_import(enabled: bool) -> void:
	if state.status != "active": return
	state.industrial_supply.enabled = enabled
	log_fact("industrial_import_policy",{"enabled":enabled})

# --- Trade screen (decision 2026-12-13) --------------------------------------------------
# Buying from and selling to partners goes through the trading post (B36), which must
# stand and be open; buying from the smugglers needs their den (B28).

func trading_post_open() -> bool:
	var post: Dictionary = agents.building_for("B36")
	return not post.is_empty() and int(post.get("closed_until",0)) <= day()

func smugglers_open() -> bool:
	var den: Dictionary = agents.building_for("B28")
	return not den.is_empty() and int(den.get("closed_until",0)) <= day()

# Pacts with a partner bastion (partner_life.gd): trade, defence, welcome, alliance.
func command_pact(partner: int, kind: String) -> bool:
	if state.status != "active": return false
	return PartnerLife.sign(self,partner,kind)

func command_end_pact(partner: int, kind: String) -> bool:
	if state.status != "active": return false
	return PartnerLife.cancel(self,partner,kind)

func command_trade_buy(partner: int, key: String, lots: int) -> int:
	if state.status != "active" or not trading_post_open(): return 0
	var bought: int = ExternalMarket.order_from(state,economy,partner,key,lots)
	if bought > 0:
		log_fact("trade",{"kind":"buy","partner":partner,"good":key,"lots":bought})
		economy.sync_public()
	return bought

func command_trade_sell(partner: int, key: String, units: int) -> int:
	if state.status != "active" or not trading_post_open(): return 0
	var sent: int = ExternalMarket.export_to(state,ledger,partner,key,units)
	if sent > 0:
		log_fact("trade",{"kind":"sell","partner":partner,"good":key,"units":sent})
		economy.sync_public()
	return sent

func command_smuggler_buy(key: String, lots: int) -> int:
	if state.status != "active" or not smugglers_open(): return 0
	var bought: int = ExternalMarket.smuggler_buy(state,economy,ledger,key,lots)
	if bought > 0:
		log_fact("trade",{"kind":"smugglers","good":key,"lots":bought})
		economy.sync_public()
	return bought

# --- Army (decision 2026-12-13) ----------------------------------------------------------

func command_recruit(count: int) -> int:
	if state.status != "active" or count <= 0: return 0
	var moved: int = Army.recruit(self,count)
	if moved > 0: log_fact("recruit",{"count":moved})
	return moved

func command_militia(on: bool) -> bool:
	if state.status != "active": return false
	Army.ensure(state).militia = on
	log_fact("militia",{"on":on})
	return true

# Espionage (decision 2026-12-14): a daily budget per target, from the Council house.
func command_intel_budget(target: String, jetons: int) -> bool:
	if state.status != "active": return false
	if not Intel.set_budget(state,target,jetons): return false
	log_fact("intel_budget",{"target":target,"jetons":clampi(jetons,0,Intel.MAX_BUDGET)})
	return true

# Election campaign (decision 2026-12-15): one of the actions, once per campaign.
func command_campaign(action: String) -> Dictionary:
	if state.status != "active": return {}
	return Elections.campaign(self,action,day())

# The Patient Root (decision 2026-12-14): with full knowledge, the guards raid the cult.
func command_root_arrest() -> bool:
	if state.status != "active": return false
	var report: Dictionary = RootCult.arrest(self,day())
	if report.is_empty(): return false
	if Events.pending(self).is_empty():
		Events.open(self,"root_raid",day(),Events.rng_for(self,"root_raid%d" % day()))
	return true

func command_trade_auto(kind: String, on: bool) -> bool:
	if state.status != "active" or not kind in ExternalMarket.AUTO: return false
	ExternalMarket.set_auto(state,kind,on)
	log_fact("trade_auto",{"kind":kind,"on":on})
	return true

# Political events (decision 2026-12-12): the leader picks a choice, asks the
# advisors once, or lets them decide.
func command_event_choice(option_id: String) -> bool:
	if state.status != "active": return false
	return Events.resolve(self,option_id)

func command_event_advice() -> Array:
	return Events.ask_advice(self)

func command_event_council() -> bool:
	if state.status != "active": return false
	return Events.let_council_decide(self)

func player_may_build(definition_id: String) -> bool:
	return Events.player_may_build(self,definition_id) and Research.allows(state,definition_id)

# The technology the researchers work on; "" pauses research.
func command_research(id: String) -> bool:
	if state.status != "active" or not Research.choose(state,id): return false
	Research.spend_banked(self)
	log_fact("research_chosen",{"id":id})
	return true

# The Council's answer to the Burners' demand: hand over the tribute or refuse it.
# After a won scenario: keep playing freely.
func command_scenario_continue() -> bool:
	return Scenario.continue_freely(self)

func command_burner_tribute(accept: bool) -> bool:
	if state.status != "active": return false
	return Burners.answer(self,accept)

# Passeur relay (B41): daily immigration quota, 0 to 3; refused without the relay.
func command_immigration_quota(quota: int) -> bool:
	if state.status != "active" or not agents.relay_open() or quota < 0 or quota > agents.MAX_IMMIGRANTS: return false
	state.immigration_quota = quota
	log_fact("immigration_quota",{"quota":quota})
	return true

# Passeur relay (B41): organised emigration of 0 to 2 discontented adults a day.
func command_emigration(open: bool) -> bool:
	if state.status != "active" or not agents.relay_open(): return false
	state.emigration_open = open
	log_fact("emigration_policy",{"open":open})
	return true

func command_tax(percent: int) -> bool:
	if state.status != "active": return false
	var old: int = economy.tax_percent()
	if not economy.set_tax(percent): return false
	if old != percent:
		state.command_seq = int(state.command_seq)+1
		log_fact("tax",{"old":old,"new":percent,"sequence":state.command_seq})
	return true

func command_ration(quarters: int) -> bool:
	if state.status != "active" or quarters not in [0,1,2,3,4,5]:
		return false
	if int(state.ration) == quarters:
		return true
	var old: int = int(state.ration)
	state.ration = quarters
	state.command_seq = int(state.command_seq)+1
	log_fact("ration",{"old":old,"new":quarters,"sequence":state.command_seq})
	return true

func unique_building_exists(definition_id: String) -> bool:
	if definition_id not in UNIQUE_BUILDINGS:
		return false
	for building in state.get("map",{}).get("buildings",[]):
		if str(building.definition_id) == definition_id:
			return true
	return false

func is_debug() -> bool:
	return state.get("game_setup",{}).get("mode","") == "debug"

# DEBUG only: starts an ash storm at once (or ends the one under way), without the event.
func debug_toggle_ash_storm() -> bool:
	if not is_debug(): return false
	var ev: Dictionary = Events.ensure(self)
	if Events.ash_storm_active(state): ev.ash_storm_until = 0
	else: ev.ash_storm_until = int(state.tick)+Events.ASH_STORM_HOURS
	return Events.ash_storm_active(state)

func can_construct_at(definition_id: String, parcel_id: String, level: int = 1, debug_override: bool = false) -> bool:
	if level not in [1,2,3] or unique_building_exists(definition_id):
		return false
	if definition_id == "B22":
		return not state.map.get("tower_slots",{}).get(parcel_id,{}).is_empty() and agents.building_by_id(parcel_id).is_empty()
	if not catalog.data.buildings.has(definition_id):
		return false
	if not bool(catalog.data.buildings[definition_id].get("placeable",false)) and not (debug_override and is_debug() and definition_id not in ["B04","B05"]):
		return false
	for parcel in state.map.parcels:
		if parcel.id == parcel_id and parcel.building_id == "":
			var pos: Array = parcel.pos
			var entry := Vector2i(int(pos[0])-1,int(pos[1]))
			return town.roads.has(entry) and not town.path(entry,town.vec(state.map.gate)).is_empty()
	return false

# Player construction (decision 2026-12-11): pays wood, metal and stone from the public
# stores and opens a site that unemployed builders finish over the following days.
# construct() below places a finished building (debug mode, events, tests).
# The player lends workers to a construction site; returns how many are lent.
func command_site_crew(site_id: String, count: int) -> int:
	if state.status != "active": return 0
	var lent: int = Construction.lend(self,site_id,count)
	log_fact("site_crew",{"id":site_id,"count":lent})
	return lent

# Clearing waste ground inside the walls: the next zone, chosen by the game, opens
# 3 to 5 plots once cleared and yields some wood, stone or metal.
func command_clear_land() -> String:
	if state.status != "active": return ""
	var id: String = Construction.Clearing.start(self)
	if id != "": log_fact("clearing_started",{"zone":id})
	return id

func command_build(definition_id: String, parcel_id: String, level: int = 1) -> String:
	if state.status != "active" or not can_construct_at(definition_id,parcel_id,level): return ""
	if not player_may_build(definition_id): return ""
	var c: Dictionary = Construction.cost(definition_id,level)
	if not Construction.affordable(ledger,definition_id,level): return ""
	if not ledger.apply({"R01":-int(c.R01),"R02":-int(c.R02),"R03":-int(c.R03)},"construction","public"): return ""
	# The site is marked before hiring runs, so a building under construction never
	# recruits its staff (that used to take the unemployed builders).
	var id: String = construct(definition_id,parcel_id,level,false,maxi(1,int(c.work)))
	if id == "":
		ledger.apply({"R01":int(c.R01),"R02":int(c.R02),"R03":int(c.R03)},"construction_refund","public")
		return ""
	var building: Dictionary = agents.building_by_id(id)
	if not building.has("site"): # towers (B22) are placed by construct_tower()
		building.site = {"work":maxi(1,int(c.work)),"done":0,"crew":0}
		building.closed_until = Construction.SITE_CLOSED
	log_fact("construction_started",{"id":id,"definition_id":definition_id,"level":level})
	return id

# Upgrade to the next level (decision 2026-12-11): pays the materials, then lent
# workers and unemployed builders do the works while the building keeps running.
func command_upgrade(id: String) -> bool:
	var b: Dictionary = agents.building_by_id(id)
	if state.status != "active" or not Construction.can_upgrade(b): return false
	if not Research.allows(state,str(b.definition_id),int(b.level)+1): return false
	var c: Dictionary = Construction.upgrade_cost(str(b.definition_id),int(b.level))
	for key in ["R01","R02","R03"]:
		if ledger.amount(key) < int(c[key]): return false
	if not ledger.apply({"R01":-int(c.R01),"R02":-int(c.R02),"R03":-int(c.R03)},"construction","public"): return false
	b.upgrade = {"to":int(b.level)+1,"work":int(c.work),"done":0,"crew":0}
	log_fact("upgrade_started",{"id":id,"definition_id":b.definition_id,"level":int(b.level)+1})
	return true

func construct(definition_id: String, parcel_id: String, level: int = 1, debug_override: bool = false, site_work: int = 0) -> String:
	if not can_construct_at(definition_id,parcel_id,level,debug_override):
		return ""
	if level not in [1,2,3]:
		return ""
	if definition_id == "B22":
		return construct_tower(parcel_id,level)
	for parcel in state.map.parcels:
		if parcel.id != parcel_id or parcel.building_id != "":
			continue
		var pos: Array = parcel.pos
		var entry: Array = [int(pos[0])-1,int(pos[1])]
		if not town.roads.has(town.vec(entry)) or town.path(town.vec(entry),town.vec(state.map.gate)).is_empty():
			return ""
		state.command_seq = int(state.command_seq)+1
		var id: String = "constructed_%d" % int(state.command_seq)
		state.map.buildings.append({"id":id,"definition_id":definition_id,"parcel_id":parcel_id,"pos":pos.duplicate(),"entry":entry,"level":level,"condition":100.0,"owner":economy.owner(definition_id) if debug_override and is_debug() else "public"})
		parcel.building_id = id
		if site_work > 0:
			var placed: Dictionary = state.map.buildings.back()
			placed.site = {"work":site_work,"done":0,"crew":0}
			placed.closed_until = Construction.SITE_CLOSED
		for y in range(int(pos[1]),int(pos[1])+2):
			for x in range(int(pos[0]),int(pos[0])+2):
				state.map.tiles[y][x] = "building"
		agents.reconcile()
		return id
	return ""

func debug_set_level(id: String, level: int) -> bool:
	if not is_debug() or level not in [1,2,3]:
		return false
	var building: Dictionary = agents.building_by_id(id)
	if building.is_empty():
		return false
	building.level = level
	agents.reconcile()
	return true

func register_towers(defenses: Dictionary) -> void:
	if state.map.get("towers_registered",false):
		return
	state.map.towers_registered = true
	state.map.tower_slots = {}
	for id in defenses:
		var d: Dictionary = defenses[id]
		if d.type != "tower":
			continue
		var point: Vector2 = d.pos
		var x: float = (point.x/32.0+point.y/16.0)*0.5
		var y: float = (point.y/16.0-point.x/32.0)*0.5
		var nearest: Vector2i = town.vec(state.map.gate)
		var distance: float = INF
		for cell in town.roads:
			var score: float = Vector2(cell).distance_squared_to(Vector2(x,y))
			if score < distance and not town.path(cell,town.vec(state.map.gate)).is_empty():
				nearest = cell
				distance = score
		var tower := {"id":id,"definition_id":"B22","parcel_id":id,"pos":[x,y],"entry":[nearest.x,nearest.y],"door":[x,y],"level":1,"condition":100.0,"owner":"public","perimeter_tower":true}
		state.map.tower_slots[id] = tower
		if not state.map.get("configured_opening",false):
			state.map.buildings.append(tower.duplicate(true))
	agents.reconcile()
	# Tower vacancies are filled by unemployed residents through reconcile/recruit.

func construct_tower(id: String, level: int) -> String:
	if level not in [1,2,3] or not agents.building_by_id(id).is_empty():
		return ""
	var slot: Dictionary = state.map.get("tower_slots",{}).get(id,{})
	if slot.is_empty():
		return ""
	var b: Dictionary = slot.duplicate(true)
	b.level = level
	b.condition = 100.0
	state.map.buildings.append(b)
	state.command_seq = int(state.command_seq)+1
	agents.reconcile()
	return id

func demolish(id: String) -> bool:
	var b: Dictionary = agents.building_by_id(id)
	if b.is_empty():
		return false
	Construction.release(state,id)
	# Cancel only journeys involving the removed destination or origin.
	for person in state.residents:
		var route: Array = visual_paths.get(person.id,[])
		var door: Array = agents.doorway(b)
		if person.get("inside_id","") == id or person.get("target_id","") == id or (not route.is_empty() and (route.front() == door or route.back() == door)):
			visual_paths.erase(person.id)
	if b.get("perimeter_tower",false):
		if not state.map.has("tower_slots"):
			state.map.tower_slots = {}
		state.map.tower_slots[id] = b.duplicate(true)
	state.map.buildings.erase(b)
	for parcel in state.map.parcels:
		if parcel.building_id == id:
			parcel.building_id = ""
	if not b.get("perimeter_tower",false):
		for y in range(int(b.pos[1]),int(b.pos[1])+2):
			for x in range(int(b.pos[0]),int(b.pos[0])+2):
				state.map.tiles[y][x] = "ground"
	agents.reconcile()
	return true

# Provisional autonomous commercial project; no general development planner yet.
func consider_trading_post() -> void:
	if unique_building_exists("B36") or economy.balance("public") < 5000: return
	var population: int = 0
	var free: int = 0
	for p in state.residents:
		if not p.alive: continue
		population += 1
		if int(p.age) >= 18 and p.work_id == "" and p.presence != "expedition" and float(p.health) >= 60: free += 1
	if free == 0: return
	var potential: int = mini(40,maxi(0,int(ledger.amount("R05.raw")/1000)-population*2))*2
	var remaining: int = 40
	var policy: Dictionary = ledger.storage_policy()
	var prices: Dictionary = {"R01":2,"R02":3,"R03":1,"R04":3}
	for key in prices:
		var reserve: float = float(ledger.storage_capacity())*float(policy.get(key,0))/100.0*0.8
		var qty: int = mini(remaining,maxi(0,int((ledger.amount(key)-reserve)/1000.0)))
		potential += qty*int(prices[key])
		remaining -= qty
	if potential < 40: return
	var cost: Dictionary = {"R01":-25000,"R02":-10000,"R03":-15000}
	for key in cost:
		if ledger.amount(key) < -int(cost[key]): return
	for parcel in state.map.parcels:
		if not can_construct_at("B36",str(parcel.id)): continue
		if not ledger.apply(cost,"construction","public"): return
		var id: String = construct("B36",str(parcel.id))
		if id == "":
			ledger.apply({"R01":25000,"R02":10000,"R03":15000},"construction_refund","public")
		else:
			log_fact("autonomous_construction",{"id":id,"definition_id":"B36","potential":potential})
		return

func step() -> bool:
	if state.is_empty() or state.status != "active":
		return false
	var started: int = Time.get_ticks_usec()
	Expeditions.settle(self)
	agents.reconcile()
	var h: int = hour()
	var d: int = day()
	if h == 0 and state.get("game_setup",{}).get("mode","") in ["sandbox","scenario"]:
		var arrivals: int = agents.immigrate(economy,d)
		if arrivals > 0: log_fact("immigration",{"count":arrivals})
		consider_trading_post()
	var live: Array = []
	for p in state.residents:
		if p.alive and p.presence != "expedition":
			live.append(p)
	# Rotation protects the same ID from always being first in line.
	if not live.is_empty():
		var offset: int = int(state.tick)%live.size()
		live = live.slice(offset)+live.slice(0,offset)
	var plans: Dictionary = {}
	visual_paths.clear()
	for p in live:
		var intention: Dictionary = agents.plan(p,h,d)
		if intention.activity in ["leisure","shopping","adult_leisure","spiritual","home"] and int(p.get("paid_visit_attempt_day",-1)) != d:
			var paid_plan: Dictionary = economy.visit_plan(p,agents,d)
			if not paid_plan.is_empty():
				p.paid_visit_attempt_day = d
				intention = paid_plan
		if intention.activity in ["leisure","shopping","adult_leisure","spiritual","home"]:
			var aspiration_plan: Dictionary = Aspirations.travel_plan(p,state,economy,ledger,agents)
			if not aspiration_plan.is_empty(): intention = aspiration_plan
		var result: Dictionary = agents.move_and_act(p,intention)
		plans[p.id] = result
		visual_paths[p.id] = result.steps
		agents.decay(p)
	var hourly: Dictionary = production.record(live,agents,d)
	Research.hourly(self,hourly,d)
	production.close_day(ledger,d,false,hourly,true)
	if h == 16: production.publish_art(d) # the artists' shift ends at 17 h
	for p in live:
		if p.activity == "paid_visit":
			var venue: Dictionary = agents.building_by_id(p.inside_id)
			if not venue.is_empty() and p.pos == venue.entry: economy.settle_visit(p,venue,d)
	for p in live:
		Agents.settle_newcomer(p)
		if p.activity == "work" and p.work_id != "" and p.inside_id == p.work_id and int(agents.building_by_id(p.work_id).get("closed_until",0)) <= d:
			p.work_hours_today = int(p.work_hours_today)+1
		var meal: String = str(plans[p.id].meal)
		if not meal.is_empty():
			var wanted: int = int(state.ration)
			var premium: bool = wanted == 4 and preload("res://simulation/mastery.gd").rank_for(p,p.occupation_id)>=3 and economy.balance(p.id)>=economy.PREMIUM_MEAL_PRICE and ledger.amount(FOOD)>=4
			var price: int = economy.PREMIUM_MEAL_PRICE if premium else economy.MEAL_PRICE
			economy.fund_child(p,price)
			# A meal is an indivisible purchase at the selected ration size.
			var paid: int = 0
			if wanted > 0 and economy.balance(p.id)>=price and ledger.amount(FOOD)>=wanted:
				paid = ledger.take(FOOD,wanted,"meal",p.id)
				if paid == wanted: economy.transfer(p.id,"public",price,"premium" if premium else "food",str(p.get("inside_id","")))
			var meal_failure: String = "stockout" if ledger.amount(FOOD)<wanted and paid<wanted else "insolvent"
			var served: int = paid
			if wanted > 0 and paid == wanted:
				if not p.has("aspiration"):
					var aspiration_seed := RandomNumberGenerator.new()
					aspiration_seed.seed = int(state.seed)*917+str(p.id).hash()
					Aspirations.initialize(p,aspiration_seed)
				Aspirations.record_meal(p,premium)
			served += economy.clandestine_supply(p,FOOD,wanted-served,agents,ledger) if served < wanted else 0
			p[meal] = d
			# A meal counts as full only with four quarter-portions: a reduced ration law is not a full meal.
			if served >= 4: p.demography_meals = int(p.get("demography_meals",0))+1
			p.demography_quarters = int(p.get("demography_quarters",0))+mini(4,served)
			p.last_ration = served
			p.food_received_today = int(p.food_received_today)+served
			p.satiety = mini(100,int(p.satiety)+served*8)
			state.daily_meals = int(state.daily_meals)+1
			if served < wanted:
				state.daily_shortage = int(state.daily_shortage)+1
				p.missed_food_today = int(p.missed_food_today)+1
				var key: String = "meal_"+meal_failure
				p[key] = int(p.get(key,0))+1
		# Public potable water is distributed at home/work; delivery logistics deferred.
		if h in [8,18] and int(p.get("last_drink_tick",-1)) != int(state.tick):
			p.last_drink_tick = int(state.tick)
			economy.fund_child(p,economy.WATER_PRICE)
			var water_failure: String = "stockout" if ledger.amount(WATER)<1 else "insolvent"
			var drink: int = ledger.take(WATER,1,"drink",p.id) if economy.balance(p.id)>=economy.WATER_PRICE else 0
			economy.transfer(p.id,"public",drink*economy.WATER_PRICE,"water")
			if drink == 0: drink = economy.clandestine_supply(p,WATER,1,agents,ledger)
			if drink > 0: p.demography_drinks = int(p.get("demography_drinks",0))+1
			if drink == 0:
				var key: String = "water_"+water_failure
				p[key] = int(p.get(key,0))+1
			p.hydration = mini(100,int(p.hydration)+drink*36)
		if p.activity == "rest" and not bool(p.get("aspiration_rest",false)):
			Aspirations.bedtime(p,state,economy,ledger,agents)
		p.aspiration_rest = p.activity == "rest"
		if p.activity in ["leisure","shopping","adult_leisure","spiritual","home","aspiration_visit"]:
			Aspirations.free_hour(p,state,economy,ledger,agents)
		if agents.finish_health(p):
			economy.close_wallet(p)
			p.inside_id = ""
			state.deaths = int(state.deaths)+1
			log_fact("death",{"id":p.id,"name":p.name})
			visual_paths.erase(p.id)
	economy.sync_public()
	state.tick = int(state.tick)+1
	if hour() == 0:
		region_model.regenerate(state)
		maintenance.close_day(production,ledger,economy,d)
		economy.pay_day(agents,ledger)
		Construction.daily(self,d)
		Research.daily(self,d)
		Army.daily(self)
		state.production.hours.clear()
		state.production.service_slots = {} # unused places of the day are lost
		industrial_supply.close_day(production,ledger,economy,agents,d)
		economy.organization_day(self)
		for p in state.residents:
			if p.alive:
				agents.close_day(p)
		Support.close_day(state,d)
		var life: Dictionary = agents.age_and_births(economy,d)
		for born_id in life.born:
			log_fact("birth",{"id":born_id,"name":agents.person(born_id).name})
		for dead_id in life.dead:
			log_fact("death",{"id":dead_id,"cause":"old_age"})
			visual_paths.erase(dead_id)
		for departed_id in agents.close_demography(economy,d):
			var departed: Dictionary = agents.person(departed_id)
			if departed.presence == "deceased":
				log_fact("death",{"id":departed_id,"cause":departed.death_cause,"hunger":departed.hunger_stress,"thirst":departed.thirst_stress})
			else:
				log_fact("emigration",{"id":departed_id})
				PartnerLife.on_emigrant(self)
			visual_paths.erase(departed_id)
		economy.close_daily_accounts()
		Burners.daily(self,d)
		Intel.daily(self,d)
		RootCult.daily(self,d)
		Revolution.daily(self,d)
		Elections.daily(self,d)
		Demands.daily(self,d)
		PartnerLife.daily(self,d)
		Events.daily(self,d)
		Support.weekly(self,d)
		LeaderEffects.weekly(self,d)
		Stats.daily(self,d)
		Scenario.daily(self,d)
		count_reign("",{})
		state.reign.peak = maxi(int(state.reign.peak),int(overview().alive))
		state.last_daily_meals = state.daily_meals
		state.last_daily_shortage = state.daily_shortage
		state.daily_meals = 0
		state.daily_shortage = 0
		ledger.close_day()
		var summary: Dictionary = overview()
		log_fact("day",{"alive":summary.alive,"support":summary.support,"food":ledger.amount(FOOD),"water":ledger.amount(WATER)})
	economy.sync_public()
	# The leader cannot die. Defeat comes from losing power (revolution.gd).
	last_tick_ms = float(Time.get_ticks_usec()-started)/1000.0
	return true

# --- The reign, for the end screen ----------------------------------------------------
# Counted as facts happen (history keeps only the last 200).
func count_reign(kind: String, data: Dictionary) -> void:
	if not state.has("reign"):
		state.reign = {"start_population":0,"peak":0,"births":0,"arrivals":0,"departures":0,"built":0,"expeditions":0,"revolts_held":0,"assaults_held":0}
	var r: Dictionary = state.reign
	match kind:
		"start":
			r.start_population = int(data.get("population",0))
			r.peak = int(r.start_population)
		"birth": r.births = int(r.births)+1
		"immigration": r.arrivals = int(r.arrivals)+int(data.get("count",0))
		"emigration": r.departures = int(r.departures)+1
		"construction_done": r.built = int(r.built)+1
		"expedition_return": r.expeditions = int(r.expeditions)+1
		"insurrection":
			if str(data.get("outcome","")) == "held": r.revolts_held = int(r.revolts_held)+1
		"burner_assault":
			if str(data.get("outcome","")) != "overrun": r.assaults_held = int(r.assaults_held)+1

# What the end screen tells: how the reign ended and what it left behind.
func reign_summary() -> Dictionary:
	count_reign("",{})
	var s: Dictionary = state.reign.duplicate()
	s.reason = str(state.get("defeat_reason",""))
	s.days = day()
	s.alive = int(overview().alive)
	s.peak = maxi(int(s.peak),int(s.alive))
	s.deaths = int(state.get("deaths",0))
	s.treasury = economy.balance("public")
	s.regimes = Society.ensure(state).regimes.duplicate()
	return s

# Ends the run when the player loses power (revolution.gd: an uprising or a coup that
# the loyal guard could not hold, or an abdication).
func lose_power(reason: String) -> void:
	if state.status != "active": return
	# In some scenarios, losing power to the right faction is the goal.
	if Scenario.wins_by(state,reason):
		state.defeat_reason = reason
		Scenario.win(self)
		return
	state.status = "defeat"
	state.defeat_reason = reason
	log_fact("defeat",{"reason":reason})

func overview() -> Dictionary:
	var alive: int = 0
	var working: int = 0
	var travelling: int = 0
	var hungry: int = 0
	var support: int = 0
	var satisfaction: int = 0
	for p in state.residents:
		if not p.alive:
			continue
		alive += 1
		working += 1 if p.activity == "work" else 0
		travelling += 1 if p.activity == "travel" else 0
		hungry += 1 if int(p.satiety) < 30 else 0
		support += int(p.support)
		satisfaction += int(p.satisfaction)
	return {"alive":alive,"homeless":state.residents.filter(func(p): return p.alive and p.home_id == "").size(),"working":working,"travelling":travelling,"hungry":hungry,"support":int(round(float(support)/maxi(1,alive))),"satisfaction":int(round(float(satisfaction)/maxi(1,alive))),"food_days":float(ledger.amount(FOOD))/maxi(1,alive*8),"public_money":int(state.money.public)}

func snapshot() -> Dictionary:
	return state.duplicate(true)

func restore(candidate: Dictionary) -> bool:
	# Candidate validation occurs on a fresh instance, not the live simulation.
	if int(candidate.get("schema_version",-1)) != 1 or str(candidate.get("content_version","")) != VERSION:
		last_error = "Unsupported save version"
		return false
	for key in ["map","residents","households","money","stocks","initial_stocks","net_flows","daily_flows","last_daily_flows","transactions","transaction_seq","initial_money","history","tick","seed","rng","status","ration","command_seq","run_id","daily_meals","daily_shortage","last_daily_meals","last_daily_shortage","deaths"]:
		if not candidate.has(key):
			last_error = "Missing save field: "+key
			return false
	if not candidate.map is Dictionary or not candidate.residents is Array or not candidate.money is Dictionary or not candidate.households is Array or not candidate.stocks is Dictionary:
		last_error = "Invalid save structure"
		return false
	if not candidate.map.has("tiles") or not candidate.map.has("buildings") or not candidate.map.has("gate") or not candidate.map.has("name") or not candidate.map.has("parcels") or not int(candidate.map.get("size",0)) in [21,21+2*MAP_RING]:
		last_error = "Invalid map structure"
		return false
	if not candidate.map.tiles is Array or not candidate.map.buildings is Array or not candidate.map.parcels is Array or not candidate.map.gate is Array or candidate.map.gate.size() != 2:
		last_error = "Invalid map collections"
		return false
	for key in ["initial_stocks","net_flows","daily_flows","last_daily_flows","rng"]:
		if not candidate[key] is Dictionary:
			last_error = "Invalid dictionary: "+key
			return false
	for key in ["transactions","history"]:
		if not candidate[key] is Array:
			last_error = "Invalid array: "+key
			return false
	for key in catalog.data.resources:
		if not key in [FOOD,WATER,INSECTS,"R06.raw"] and not candidate.stocks.has(key):
			continue
		if not candidate.daily_flows.has(key) or not candidate.daily_flows[key] is Dictionary or not candidate.daily_flows[key].has("in") or not candidate.daily_flows[key].has("out"):
			last_error = "Invalid daily resource flow: "+key
			return false
	# 21 x 21 before v0.0.106; 29 x 29 since, with the forest ring.
	var side: int = int(candidate.map.get("size",21))
	if not side in [21,21+2*MAP_RING] or candidate.map.tiles.size() != side:
		last_error = "Invalid map height"
		return false
	for row in candidate.map.tiles:
		if not row is Array or row.size() != side:
			last_error = "Invalid map width"
			return false
	for p in candidate.residents:
		if not p is Dictionary:
			last_error = "Invalid resident"
			return false
		for key in ["id","name","age","home_id","household_id","occupation_id","work_id","alive","presence","activity","pos","target_id","skills","health","satiety","hydration","energy","satisfaction","support","ration_sensitivity","class","meal_morning","meal_evening","food_received_today","missed_food_today","last_ration","work_hours_today","death_tick"]:
			if not p.has(key):
				last_error = "Missing resident field: "+key
				return false
		if not p.pos is Array or p.pos.size() != 2 or not p.skills is Dictionary:
			last_error = "Invalid resident data"
			return false
	for b in candidate.map.buildings:
		if not b is Dictionary or not b.has("id") or not b.has("definition_id") or not b.has("pos") or not b.has("entry") or not b.has("parcel_id") or not b.has("level"):
			last_error = "Invalid building data"
			return false
		if not b.pos is Array or not b.entry is Array or b.pos.size() != 2 or b.entry.size() != 2:
			last_error = "Invalid building coordinates"
			return false
	for hh in candidate.households:
		if not hh is Dictionary or not hh.has("id") or not hh.has("name") or not hh.has("home_id") or not hh.has("members") or not hh.has("class") or not hh.members is Array:
			last_error = "Invalid household"
			return false
	state = candidate.duplicate(true)
	region_model.initialize(state)
	Expeditions.initialize(state)
	for citizen in state.residents:
		Agents.Mastery.normalize(citizen)
	for key in catalog.data.resources:
		if not state.stocks.has(key):
			state.stocks[key] = 0
			state.initial_stocks[key] = 0
			state.net_flows[key] = 0
			state.daily_flows[key] = {"in":0,"out":0}
	# Migrate older saves without changing the save schema.
	migrate_leader_to_player()
	for p in state.residents:
		if not p.has("inside_id"):
			p.inside_id = ""
			for b in state.map.buildings:
				if p.alive and p.activity != "travel" and p.target_id == b.id and p.pos == b.entry:
					p.inside_id = b.id
	town.rebuild(state.map)
	ledger = Ledger.new(state,catalog.data.resources)
	agents = Agents.new(state,catalog.data,town)
	economy = Economy.new(state)
	economy.initialize()
	economy.ensure_organizations()
	economy.migrate_whole_tokens()
	production = Production.new(state)
	maintenance = Maintenance.new(state)
	industrial_supply = IndustrialSupply.new(state)
	var issues: Array[String] = errors()
	if not issues.is_empty():
		last_error = "; ".join(issues)
		return false
	visual_paths.clear()
	return true

# Saves made before 2026-12-10 stored the leader as a resident (state.leader_id).
# The leader is now the player profile: move identity and traits to state.player,
# remove the body from residents and household, return the wallet to the public
# treasury (total money unchanged) and reopen a run lost only to the leader's death.
func migrate_leader_to_player() -> void:
	if state.has("player") and not state.has("leader_id"): return
	var old_id: String = str(state.get("leader_id",""))
	var body: Dictionary = {}
	for p in state.residents:
		if p.id == old_id: body = p
	var setup: Dictionary = state.get("game_setup",{})
	state.player = {"name":str(body.get("name",setup.get("leader_name","—"))),"age":int(body.get("age",setup.get("age",35))),"gender":str(body.get("gender",setup.get("gender","male"))),"background":str(body.get("background",setup.get("background","gatherer"))),"leader_traits":body.get("leader_traits",setup.get("leader_traits",[])).duplicate()}
	if not body.is_empty():
		var was_dead: bool = not body.alive
		state.residents.erase(body)
		for hh in state.households:
			hh.members.erase(old_id)
		state.money["public"] = int(state.money.get("public",0))+int(state.money.get(old_id,0))
		state.money.erase(old_id)
		if state.has("economy") and state.economy.has("arrears"): state.economy.arrears.erase(old_id)
		if was_dead:
			state.deaths = maxi(0,int(state.deaths)-1)
			if state.status == "defeat": state.status = "active"
	state.erase("leader_id")

func errors() -> Array[String]:
	var issues: Array[String] = ledger.errors()
	issues.append_array(economy.errors())
	issues.append_array(industrial_supply.errors())
	issues.append_array(Construction.errors(state))
	issues.append_array(Burners.errors(state))
	issues.append_array(Events.errors(state))
	issues.append_array(Revolution.errors(state))
	issues.append_array(Elections.errors(state))
	issues.append_array(Demands.errors(state))
	issues.append_array(PartnerLife.errors(state))
	issues.append_array(Stats.errors(state))
	issues.append_array(Intel.errors(state))
	issues.append_array(RootCult.errors(state))
	issues.append_array(Scenario.errors(state))
	issues.append_array(Army.errors(state))
	for b in state.map.buildings:
		if float(b.get("condition",100)) < 0 or float(b.get("condition",100)) > 100: issues.append("Building condition "+str(b.id))
	issues.append_array(town.errors(state.map))
	var ids: Dictionary = {}
	var household_members: Dictionary = {}
	for hh in state.households:
		if household_members.has(hh.id):
			issues.append("Duplicate household "+str(hh.id))
		household_members[hh.id] = hh.members
	for p in state.residents:
		if ids.has(p.id):
			issues.append("Duplicate resident "+str(p.id))
		ids[p.id] = true
		if not household_members.has(p.household_id) or not (p.id in household_members.get(p.household_id,[])):
			issues.append("Household reference "+str(p.id))
		if (p.home_id != "" and agents.building_by_id(p.home_id).is_empty()) or (p.work_id != "" and agents.building_by_id(p.work_id).is_empty()):
			issues.append("Building reference "+str(p.id))
		if not catalog.data.occupations.has(p.occupation_id):
			issues.append("Occupation reference "+str(p.id))
		if not state.money.has(p.id):
			issues.append("Money reference "+str(p.id))
		if p.alive and not town.roads.has(town.vec(p.pos)):
			issues.append("Resident outside road network "+str(p.id))
		if str(p.get("inside_id","")) != "":
			var interior: Dictionary = agents.building_by_id(p.inside_id)
			if interior.is_empty() or town.vec(p.pos) != town.vec(interior.entry) or p.target_id != p.inside_id or not p.alive:
				issues.append("Invalid interior "+str(p.id))
		if int(p.age) < 18 and p.work_id != "":
			issues.append("Unexpected minor employment "+str(p.id))
		for field in ["health","satiety","hydration","energy","support","satisfaction"]:
			if int(p[field]) < 0 or int(p[field]) > 100:
				issues.append("Resident bounds "+str(p.id)+"/"+field)
	var money: int = 0
	for key in state.money:
		money += int(state.money[key])
		if int(state.money[key]) < 0:
			issues.append("Negative money "+str(key))
	if money != int(state.initial_money):
		issues.append("Money conservation")
	if not state.get("player") is Dictionary or str(state.player.get("name","")).is_empty():
		issues.append("Missing player profile")
	if int(state.ration) not in [0,1,2,3,4,5]:
		issues.append("Invalid ration")
	return issues
