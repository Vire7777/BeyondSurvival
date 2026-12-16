extends RefCounted
# Scenarios (decision 2026-12-14): a scripted start, imposed rules, letters, one main
# objective that decides victory (failed when its deadline passes) and two or three
# optional secondary objectives that give one to three stars. A won scenario shows the
# victory screen; the player may then keep playing freely (state.scenario.free).
#
# Data: res://content/scenarios.json. State: state.scenario.

const Locale = preload("res://presentation/localization.gd")
const Society = preload("res://simulation/society.gd")
const Army = preload("res://simulation/army.gd")
const Beliefs = preload("res://simulation/beliefs.gd")
const Research = preload("res://simulation/research.gd")
const SOURCE := "res://content/scenarios.json"
const FOOD := "R05.portion"
const RAW := "R05.raw"
const WATER := "R06.potable"
const RAW_PER_QUARTER := 125

static var cache: Dictionary = {}

# events.gd and burners.gd read the scenario's rules, so they are loaded at run time.
static func events() -> GDScript:
	return load("res://simulation/events.gd")

static func burners() -> GDScript:
	return load("res://simulation/burners.gd")

static func data() -> Dictionary:
	if cache.is_empty():
		var f := FileAccess.open(SOURCE,FileAccess.READ)
		if f != null: cache = JSON.parse_string(f.get_as_text())
	return cache

static func all() -> Array:
	return data().get("scenarios",[])

static func find(id: String) -> Dictionary:
	for s in all():
		if str(s.id) == id: return s
	return {}

static func say(entry, lang: String) -> String:
	if entry is Dictionary: return Locale.localized(entry,lang)
	return str(entry)

static func say2(lang: String, en: String, fr: String) -> String:
	return Locale.text(lang,en,fr)

# The scenario of this run, or {} (sandbox, debug, or won and continued freely).
static func current(state: Dictionary) -> Dictionary:
	var s: Dictionary = state.get("scenario",{})
	if s.is_empty(): return {}
	return find(str(s.id))

static func active(state: Dictionary) -> bool:
	var s: Dictionary = state.get("scenario",{})
	return not s.is_empty() and str(s.get("result","")) == ""

static func rules(state: Dictionary) -> Dictionary:
	if state.get("scenario",{}).is_empty(): return {}
	return current(state).get("rules",{})

# --- Start -------------------------------------------------------------------------

static func start_options(id: String) -> Dictionary:
	var spec: Dictionary = find(id)
	var start: Dictionary = spec.get("start",{})
	return {"mode":"scenario","scenario_id":id,"population":int(start.get("population",50)),"difficulty":str(start.get("difficulty","normal")),"seed":str(int(start.seed)) if start.has("seed") else ""}

static func start(sim) -> void:
	var id: String = str(sim.state.get("game_setup",{}).get("scenario_id",""))
	var spec: Dictionary = find(id)
	if spec.is_empty(): return
	sim.state.scenario = {"id":id,"result":"","day":sim.day(),"deaths_start":int(sim.state.get("deaths",0)),"held":0,"best":0,"counts":{"hunger_deaths":0,"soldiers_lost":0,"tributes":0,"repelled":0,"assaults":0,"research":[],"elections_won":0,"elections_unfree":0,"pacts_broken":0,"defence_pacts_at_assault":-1},"letters":[],"stars":0,"secondary":[]}
	var r: Dictionary = spec.get("rules",{})
	if r.has("food_days"):
		var alive: int = int(sim.overview().alive)
		var keep: int = int(float(r.food_days)*alive*8)
		var cooked: int = sim.ledger.amount(FOOD)
		if cooked > keep: sim.ledger.apply({FOOD:-(cooked-keep)},"scenario","external")
		var raw: int = sim.ledger.amount(RAW)
		if raw > 0: sim.ledger.apply({RAW:-raw},"scenario","external")
	for def in r.get("damage",{}):
		for b in sim.state.map.buildings:
			if str(b.definition_id) == str(def): b.condition = float(r.damage[def])
	for def in r.get("unlock",[]):
		events().ensure(sim).unlocked[str(def)] = true
	if r.has("converts"):
		var faith: int = int(r.converts.faith)
		var people: Array = sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 16)
		people.sort_custom(func(a,b): return str(a.id) < str(b.id))
		var wanted: int = int(ceil(people.size()*float(r.converts.share)/100.0))
		for p in people.slice(0,wanted):
			p.faith = faith
			p.beliefs = [0.0,0.0,0.0,0.0,0.0]
			p.beliefs[faith] = 1.0
	# The scenario's own past: the society already leans one way at the start.
	for axis in r.get("axes",{}):
		var soc: Dictionary = Society.ensure(sim.state)
		if soc.axes.has(axis): soc.axes[axis] = clampi(int(soc.axes[axis])+int(r.axes[axis]),-100,100)
	if r.has("partner_trust"):
		for p in sim.ExternalMarket.ensure(sim.state).partners: p.trust = maxi(int(p.get("trust",0)),int(r.partner_trust))
	if r.has("burner_relation"):
		burners().ensure(sim.state).relation = int(r.burner_relation)
	if r.has("influence"):
		sim.economy.ensure_organizations()
		for org in r.influence: sim.state.economy.influence[org] = float(r.influence[org])
	# An establishment already standing at the start (S05: the mafia is already here).
	if r.has("start_building"):
		var sb: Dictionary = r.start_building
		var pick := RandomNumberGenerator.new()
		pick.seed = int(sim.state.seed)*31+7
		var choices: Array = sb.get("choices",[])
		if not choices.is_empty():
			var bid: String = str(choices[pick.randi_range(0,choices.size()-1)])
			var plot: String = sim.economy.free_plot(sim,bid)
			if plot != "":
				var created: String = sim.construct(bid,plot,1)
				if created != "": sim.agents.building_by_id(created).owner = str(sb.get("org","public"))
	# Advisors already in a faction's pocket at the start (they plot for it).
	if r.has("mafia_supporters"):
		var adults: Array = sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 18)
		adults.sort_custom(func(a,b): return str(a.id) < str(b.id))
		for p in adults.slice(0,int(ceil(adults.size()*float(r.mafia_supporters)/100.0))): p.mafia_support = true
	if r.has("coup_followers"): sim.state.scenario.coup_followers = str(r.coup_followers)
	if r.has("advisor_plots"): events().ensure(sim)
	for faction in r.get("advisor_plots",{}):
		var bought: Array = sim.state.get("council",{}).get("advisors",[]).filter(func(a): return str(a.get("plot","")) == "")
		bought.sort_custom(func(a,b): return str(a.id) < str(b.id))
		for a in bought.slice(0,int(r.advisor_plots[faction])): a.plot = str(faction)
	if r.has("treasury"):
		var cash: int = sim.economy.balance("public")
		var target: int = int(r.treasury)*100
		if cash > target: sim.economy.transfer("public","external",cash-target,"scenario")
	open_letter(sim,"briefing")

static func open_letter(sim, key: String) -> void:
	var ev: GDScript = events()
	ev.open(sim,"scenario_letter",sim.day(),ev.rng_for(sim,key))
	ev.ensure(sim).pending.data = {"letter":key}

# --- Daily -------------------------------------------------------------------------

static func daily(sim, day: int) -> void:
	if not active(sim.state): return
	var spec: Dictionary = current(sim.state)
	var s: Dictionary = sim.state.scenario
	# Scripted letters, each once, on their day (or the first day without an open letter).
	var letters: Array = spec.get("letters",[])
	for i in range(letters.size()):
		var key: String = "letter%d" % i
		if key in s.letters or day < int(letters[i].day): continue
		if not events().pending(sim).is_empty(): break
		s.letters.append(key)
		open_letter(sim,key)
		break
	# Events forced on a given day.
	for force in spec.get("rules",{}).get("force_events",[]):
		var fkey: String = "force_"+str(force.id)
		if fkey in s.letters or day < int(force.day) or not events().pending(sim).is_empty(): continue
		s.letters.append(fkey)
		events().open(sim,str(force.id),day,events().rng_for(sim,fkey))
	var main: Dictionary = spec.main
	var check: Dictionary = evaluate(sim,main)
	s.best = maxi(int(s.best),int(check.get("value",0)))
	if bool(check.get("done",false)): win(sim)
	elif bool(check.get("failed",false)) or (main.has("deadline") and day >= int(main.deadline)): fail(sim)

# Facts that some objectives count (called from log_fact).
static func on_fact(state: Dictionary, kind: String, data: Dictionary) -> void:
	if not active(state): return
	var c: Dictionary = state.scenario.counts
	match kind:
		"death":
			if str(data.get("cause","")) in ["hunger","thirst","mixed"] or int(data.get("hunger",0)) > 0 or int(data.get("thirst",0)) > 0:
				c.hunger_deaths = int(c.hunger_deaths)+1
			if str(data.get("cause","")) in ["burner_assault","crocheuses"]: c.soldiers_lost = int(c.soldiers_lost)+1
		"burner_tribute": c.tributes = int(c.tributes)+1
		"burner_assault":
			c.assaults = int(c.assaults)+1
			if str(data.get("outcome","")) == "repelled": c.repelled = int(c.repelled)+1
			if int(c.get("defence_pacts_at_assault",-1)) < 0: c.defence_pacts_at_assault = defence_pacts(state)
		"research_done":
			if not c.has("research"): c.research = []
			c.research.append(str(data.get("id","")))
		"election":
			var outcome: String = str(data.get("outcome",""))
			if outcome == "won": c.elections_won = int(c.get("elections_won",0))+1
			elif outcome in ["rigged","rigged_found","cancelled"]: c.elections_unfree = int(c.get("elections_unfree",0))+1
		"election_suspended": c.elections_unfree = int(c.get("elections_unfree",0))+1
		"pact_broken": c.pacts_broken = int(c.get("pacts_broken",0))+1

# Partners bound by a defence pact (or a full alliance), still standing.
static func defence_pacts(state: Dictionary) -> int:
	var count: int = 0
	for p in state.get("external_market",{}).get("partners",[]):
		if bool(p.get("pacts",{}).get("defence",false)) and not bool(p.get("fallen",false)): count += 1
	return count

static func research_domains(c: Dictionary) -> int:
	var techs: Dictionary = Research.techs()
	var seen: Dictionary = {}
	for id in c.get("research",[]): seen[str(techs.get(id,{}).get("domain",""))] = true
	return seen.size()


# A main objective: {done, failed, value (for progress), target}.
static func evaluate(sim, o: Dictionary) -> Dictionary:
	var state: Dictionary = sim.state
	var s: Dictionary = state.scenario
	var day: int = sim.day()
	var ov: Dictionary = sim.overview()
	match str(o.type):
		"survive_assault":
			for a in burners().ensure(state).assaults:
				if bool(a.get("scripted",false)): return {"done":str(a.outcome) != "overrun","value":1,"target":1}
			return {"value":day,"target":int(rules(state).get("burner_assault",{}).get("day",0))}
		"population":
			var homeless_ok: bool = int(ov.homeless)*100 <= int(o.get("homeless_pct",100))*maxi(1,int(ov.alive))
			return {"done":int(ov.alive) >= int(o.count) and homeless_ok,"value":int(ov.alive),"target":int(o.count)}
		"takeover":
			return {"value":int(round(float(state.get("economy",{}).get("influence",{}).get("mafia",0.0)))),"target":maxi(5,50-15*sim.state.get("council",{}).get("advisors",[]).filter(func(a): return str(a.get("plot","")) == "mafia").size())}
		"treasury":
			var cash: int = sim.economy.balance("public")/100
			s.held = int(s.held)+1 if cash >= int(o.amount) else 0
			return {"done":int(s.held) >= int(o.days),"value":cash,"target":int(o.amount),"held":int(s.held)}
		"regime":
			var ok: bool = true
			for r in o.regimes: ok = ok and Society.has(state,str(r))
			s.held = int(s.held)+1 if ok else 0
			return {"done":int(s.held) >= int(o.days),"value":int(s.held),"target":int(o.days),"held":int(s.held)}
		"explore":
			var share: int = explored_share(state)
			return {"done":share >= int(o.share),"value":share,"target":int(o.share)}
		"survive":
			var start: int = maxi(1,int(state.get("reign",{}).get("start_population",ov.alive)))
			var report: Dictionary = sim.supply_report()
			if day < int(o.days): return {"failed":int(ov.alive)*100 < int(o.keep)*start,"value":day,"target":int(o.days)}
			var reserves: bool = float(report.food_days) >= float(o.get("reserve_days",0)) and float(report.water_days) >= float(o.get("reserve_days",0))
			return {"done":int(ov.alive)*100 >= int(o.keep)*start and reserves,"failed":true,"value":day,"target":int(o.days)}
		"faith":
			var adults: Array = state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 16)
			var faithful: int = adults.filter(func(p): return dominant_faith(p) == int(o.faith)).size()
			var share: int = int(100*faithful/maxi(1,adults.size()))
			var temple: bool = not sim.agents.building_for(str(o.temple)).is_empty()
			s.held = int(s.held)+1 if share >= int(o.share) and temple else 0
			return {"done":int(s.held) >= int(o.days),"value":share,"target":int(o.share),"held":int(s.held),"temple":temple}
		"food_autonomy":
			var flows: Dictionary = state.get("daily_flows",{})
			var made: int = int(flows.get(RAW,{}).get("in",0))/RAW_PER_QUARTER
			var need: int = int(ov.alive)*8
			var days_left: float = float(sim.supply_report().food_days)
			s.held = int(s.held)+1 if made >= need and days_left >= float(o.reserve_days) else 0
			return {"done":int(s.held) >= int(o.days),"value":int(s.held),"target":int(o.days),"held":int(s.held)}
		"deaths_max":
			var dead: int = int(state.get("deaths",0))-int(s.get("deaths_start",0))
			if dead > int(o.max): return {"failed":true,"value":dead,"target":int(o.max)}
			return {"done":day >= int(o.days),"value":day,"target":int(o.days),"dead":dead}
		"repel":
			return {"done":int(s.counts.repelled) >= int(o.count),"value":int(s.counts.repelled),"target":int(o.count)}
		"research":
			var done_count: int = s.counts.get("research",[]).size()
			var domains: int = research_domains(s.counts)
			return {"done":done_count >= int(o.count) and domains >= int(o.domains),"value":done_count,"target":int(o.count),"domains":domains}
		"elections":
			var won: int = int(s.counts.get("elections_won",0))
			return {"done":won >= int(o.won),"failed":int(s.counts.get("elections_unfree",0)) > 0,"value":won,"target":int(o.won)}
		"pacts":
			var now: int = defence_pacts(state)
			for a in burners().ensure(state).assaults:
				if bool(a.get("scripted",false)):
					var held: bool = str(a.outcome) != "overrun" and int(s.counts.get("defence_pacts_at_assault",0)) >= int(o.partners)
					return {"done":held,"failed":not held,"value":int(s.counts.get("defence_pacts_at_assault",0)),"target":int(o.partners)}
			return {"value":now,"target":int(o.partners),"assault":int(rules(state).get("burner_assault",{}).get("day",0))}
	return {}

# The faith a resident holds most strongly (beliefs grow with visits to the houses of
# worship); -1 when none. The declared faith wins a tie.
static func dominant_faith(p: Dictionary) -> int:
	var best: int = -1
	var top: float = 0.0
	for f in range(4):
		var v: float = Beliefs.value(p,f)
		if v > top or (v == top and v > 0.0 and f == int(p.get("faith",-1))):
			top = v
			best = f
	return best

static func explored_share(state: Dictionary) -> int:
	var total: int = 0
	var seen: int = 0
	for cell in state.get("region",{}).values():
		total += 1
		if int(cell.get("visited",-1)) >= 0: seen += 1
	return int(100*seen/maxi(1,total))

# A secondary objective: true if met (checked at victory, shown live).
static func secondary_met(sim, o: Dictionary) -> bool:
	var state: Dictionary = sim.state
	var c: Dictionary = state.scenario.counts
	var ov: Dictionary = sim.overview()
	match str(o.type):
		"no_hunger_deaths": return int(c.hunger_deaths) == 0
		"support_min": return int(ov.support) >= int(o.value)
		"soldiers_lost_max": return int(c.soldiers_lost) <= int(o.value)
		"partner_trust":
			for p in state.get("external_market",{}).get("partners",[]):
				if int(p.get("trust",0)) >= int(o.value): return true
			return false
		"relics": return sim.ledger.amount("R21") >= int(o.value)*1000
		"homeless_max": return int(ov.homeless)*100 <= int(o.value)*maxi(1,int(ov.alive))
		"deaths_max": return int(state.get("deaths",0))-int(state.scenario.get("deaths_start",0)) <= int(o.value)
		"no_tribute": return int(c.tributes) == 0
		"before_day": return sim.day() <= int(o.value)
		"population_min": return int(ov.alive) >= int(o.value)
		"tax_max": return int(sim.economy.tax_percent()) <= int(o.value)
		"regime": return Society.has(state,str(o.value))
		"no_regime": return not Society.has(state,str(o.value))
		"pacts_kept": return int(c.get("pacts_broken",0)) == 0
		"alliance":
			for p in state.get("external_market",{}).get("partners",[]):
				if bool(p.get("pacts",{}).get("alliance",false)): return true
			return false
		"research_min": return c.get("research",[]).size() >= int(o.value)
		"advisors_trust":
			var list: Array = state.get("events",{}).get("advisors",[])
			return list.filter(func(a): return int(a.trust) >= int(o.value)).size()*2 >= list.size()
	return false

static func win(sim) -> void:
	var s: Dictionary = sim.state.scenario
	if str(s.result) != "": return
	var spec: Dictionary = current(sim.state)
	var met: Array = []
	for o in spec.get("secondary",[]): met.append(secondary_met(sim,o))
	s.secondary = met
	# One star for the victory, two with at least one secondary objective, three with all.
	var count: int = met.filter(func(x): return x).size()
	s.stars = 3 if count == met.size() and count > 0 else (2 if count > 0 else 1)
	s.result = "won"
	s.won_day = sim.day()
	sim.state.status = "victory"
	sim.log_fact("scenario_won",{"id":str(s.id),"stars":int(s.stars)})

static func fail(sim) -> void:
	var s: Dictionary = sim.state.scenario
	if str(s.result) != "": return
	s.result = "failed"
	sim.lose_power("scenario_failed")

# After the victory screen: the run goes on, with no more objective or deadline.
static func continue_freely(sim) -> bool:
	var s: Dictionary = sim.state.get("scenario",{})
	if s.is_empty() or str(s.result) != "won" or sim.state.status != "victory": return false
	s.free = true
	sim.state.status = "active"
	return true

# A loss of power that is this scenario's goal (the mafia's coup in Le Conseil des ombres).
static func wins_by(state: Dictionary, reason: String) -> bool:
	return active(state) and reason in current(state).get("victory_reasons",[])

# --- Rules read by the other systems --------------------------------------------------

static func forbidden(state: Dictionary, definition_id: String) -> bool:
	return definition_id in rules(state).get("forbid",[])

static func event_factor(state: Dictionary, id: String) -> float:
	if not active(state) and not bool(state.get("scenario",{}).get("free",false)): return 1.0
	return float(rules(state).get("event_factor",{}).get(id,1.0))

# The announced assault: no visit before it, then an attack stronger than usual.
static func burner_assault(state: Dictionary) -> Dictionary:
	if not active(state): return {}
	return rules(state).get("burner_assault",{})

# The axes this scenario shows (all others stay hidden).
static func shown_axes(state: Dictionary) -> Array:
	if state.get("scenario",{}).is_empty(): return []
	return current(state).get("show_axes",[])

# --- Texts --------------------------------------------------------------------------

static func letter(state: Dictionary, key: String, lang: String) -> Dictionary:
	var spec: Dictionary = current(state)
	var entry: Dictionary = spec.get("briefing",{}) if key == "briefing" else spec.get("letters",[])[int(key.substr(6))]
	return {"title":say(entry.get("title",spec.get("title","")),lang),"text":say(entry.text,lang),"ok":say(entry.get("ok",data().get("meta",{}).get("ok","")),lang)}

# An objective's text with its figures ({amount}, {count}, {share}…).
static func objective_text(o: Dictionary, lang: String) -> String:
	var text: String = say(o.get("text",""),lang)
	for k in o:
		if o[k] is float or o[k] is int: text = text.replace("{"+str(k)+"}",str(int(o[k])))
	return text

# Lines for the objectives panel: the main objective with its progress, then the
# secondary ones with a mark.
static func objective_lines(sim, lang: String) -> Array:
	var state: Dictionary = sim.state
	var spec: Dictionary = current(state)
	if spec.is_empty() or bool(state.scenario.get("free",false)): return []
	var lines: Array = []
	var main: Dictionary = spec.main
	var deadline: String = (" · "+say2(lang,"by day %d","avant le jour %d") % (int(main.deadline)+1)) if main.has("deadline") else ""
	lines.append("◆ "+objective_text(main,lang)+deadline)
	var e: Dictionary = evaluate_view(sim,main)
	if not e.is_empty(): lines.append("   "+progress_text(main,e,lang))
	for axis in shown_axes(state):
		lines.append("   "+axis_text(state,str(axis),lang))
	for o in spec.get("secondary",[]):
		lines.append(("✓ " if secondary_met(sim,o) else "○ ")+say(o.text,lang))
	return lines

# Evaluation without changing counters (for display).
static func evaluate_view(sim, o: Dictionary) -> Dictionary:
	var s: Dictionary = sim.state.scenario
	var held: int = int(s.held)
	var e: Dictionary = evaluate(sim,o)
	s.held = held
	return e

static func progress_text(o: Dictionary, e: Dictionary, lang: String) -> String:
	match str(o.type):
		"survive_assault": return say2(lang,"Assault announced for day %d","Assaut annoncé pour le jour %d") % (int(e.target)+1)
		"population": return say2(lang,"%d / %d residents","%d / %d habitants") % [int(e.value),int(e.target)]
		"takeover": return say2(lang,"Mafia influence: %d / %d","Influence de la pègre : %d / %d") % [int(e.value),int(e.target)]
		"treasury": return say2(lang,"Treasury %d / %d j · held %d / %d days","Trésor %d / %d j · tenu %d / %d jours") % [int(e.value),int(e.target),int(e.held),int(o.days)]
		"regime": return say2(lang,"Held %d / %d days","Tenu %d / %d jours") % [int(e.held),int(o.days)]
		"explore": return say2(lang,"Map explored: %d / %d %%","Carte explorée : %d / %d %%") % [int(e.value),int(e.target)]
		"survive": return say2(lang,"Day %d / %d","Jour %d / %d") % [int(e.value)+1,int(e.target)]
		"faith": return say2(lang,"Faithful %d / %d %% · temple %s · held %d / %d days","Fidèles %d / %d %% · temple %s · tenu %d / %d jours") % [int(e.value),int(e.target),say2(lang,"built","bâti") if bool(e.temple) else say2(lang,"missing","manquant"),int(e.held),int(o.days)]
		"food_autonomy": return say2(lang,"Self-sufficient days in a row: %d / %d","Jours autonomes de suite : %d / %d") % [int(e.held),int(o.days)]
		"deaths_max": return say2(lang,"Day %d / %d · deaths %d / %d at most","Jour %d / %d · morts %d / %d au plus") % [int(e.value)+1,int(e.target),int(e.get("dead",0)),int(o.max)]
		"repel": return say2(lang,"Assaults repelled: %d / %d","Assauts repoussés : %d / %d") % [int(e.value),int(e.target)]
		"research": return say2(lang,"Research completed: %d / %d · domains %d / %d","Recherches achevées : %d / %d · domaines %d / %d") % [int(e.value),int(e.target),int(e.get("domains",0)),int(o.domains)]
		"elections": return say2(lang,"Free elections won: %d / %d","Élections libres gagnées : %d / %d") % [int(e.value),int(e.target)]
		"pacts":
			if e.has("assault"): return say2(lang,"Defence pacts: %d / %d · assault on day %d","Pactes de défense : %d / %d · assaut au jour %d") % [int(e.value),int(e.target),int(e.assault)+1]
			return say2(lang,"Defence pacts at the assault: %d / %d","Pactes de défense lors de l’assaut : %d / %d") % [int(e.value),int(e.target)]
	return ""

static func axis_text(state: Dictionary, axis: String, lang: String) -> String:
	var v: int = Society.axis(state,axis)
	var ends: Array = Society.ENDS.get(axis,["",""])
	var names: Dictionary = Society.data().get("regimes",{})
	var left: String = say(names.get(str(ends[0]),{}).get("name",str(ends[0])),lang)
	var right: String = say(names.get(str(ends[1]),{}).get("name",str(ends[1])),lang)
	var width: int = 20
	var pos: int = clampi(int(round((v+100)*width/200.0)),0,width)
	var bar: String = ""
	for i in range(width+1): bar += "●" if i == pos else ("|" if i == width/2 else "─")
	return "%s  %s  %s" % [left,bar,right]

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	var s: Dictionary = state.get("scenario",{})
	if s.is_empty(): return issues
	if find(str(s.id)).is_empty(): issues.append("Unknown scenario "+str(s.id))
	if not str(s.result) in ["","won","failed"]: issues.append("Scenario result "+str(s.result))
	return issues
