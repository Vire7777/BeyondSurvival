extends "res://tests/test_base.gd"
# The SOUPIR bestiary events (decision 2026-12-14): each one can happen, every choice
# applies with a complete text, and the creatures named in the canon all have an event.
const Simulation = preload("res://simulation/simulation.gd")
const Events = preload("res://simulation/events.gd")
const Bestiary = preload("res://simulation/events_bestiary.gd")

const TERRAINS := ["plains","hill","mountain","forest","dense_forest","marsh","burned_plains","burned_forest","old_world_ruins","ruined_building","abandoned_mine"]

func run_test() -> void:
	# Every creature of the bestiary appears in at least one event text.
	var all: Dictionary = Events.texts().events
	var blob: String = JSON.stringify(all)
	for name in ["Rondes","Crocheuses","Mange-Douce","Verriers","Ignifères","Cendriers","Voilards","Mort Blanche","Bourdon","Vipère de suie","Criquets aux ailes dentelées","Fleurs de verre","Frelons-fumée","Tisseurs gris","Mange-Fer","Poche-Noire","Broutemousse","rongeurs"]:
		check(blob.find(name) >= 0,"the bestiary has an event: "+name)
	for id in Bestiary.ids():
		check(id in Events.all_ids(),"bestiary event is drawable: "+id)
		check(all.has(id),"bestiary event has texts: "+id)
	var sim = setup()
	for id in Bestiary.ids():
		if id in Bestiary.QUEUED: continue
		check(Events.weight(sim,id,sim.day()) > 0.0,"bestiary event can happen when its conditions are met: "+id)
	for id in Bestiary.ids():
		if id in Bestiary.QUEUED: continue
		for round in range(3):
			sim = setup()
			Events.open(sim,id,sim.day(),Events.rng_for(sim,id+str(round)))
			check(not Events.pending(sim).is_empty(),"bestiary event opens: "+id)
			if Events.pending(sim).is_empty(): break
			var opts: Array = Events.options(sim)
			if round >= opts.size(): break
			var text: Dictionary = Events.describe(sim,"fr")
			var full: bool = text.title != "" and text.body.find("{") < 0
			for c in text.options: full = full and str(c.label).find("{") < 0 and str(c.label) != str(c.id)
			var en: Dictionary = Events.describe(sim,"en")
			full = full and en.body.find("{") < 0
			check(full,"bestiary event text is complete: %s/%s" % [id,opts[round].id])
			check(sim.command_event_choice(str(opts[round].id)),"bestiary choice applies: %s/%s" % [id,opts[round].id])
			var out: String = Events.outcome_text(sim,"fr")
			check(out != "" and out.find("{") < 0,"bestiary outcome is complete: %s/%s · %s" % [id,opts[round].id,out])
			check(sim.errors().is_empty(),"invariants after %s/%s: %s" % [id,opts[round].id,"; ".join(sim.errors())])
	# Effects: locusts left alone eat 30 % of the raw food; the Mange-Fer eats metal.
	sim = setup()
	var raw: int = sim.ledger.amount("R05.raw")
	Events.open(sim,"locusts",sim.day(),Events.rng_for(sim,"l"))
	sim.command_event_choice("leave")
	check(sim.ledger.amount("R05.raw") == raw-int(raw*30/100),"locusts left alone devour 30 % of the raw food")
	sim = setup()
	var metal: int = sim.ledger.amount("R02")
	Events.open(sim,"iron_eater",sim.day(),Events.rng_for(sim,"m"))
	sim.command_event_choice("burn")
	check(sim.ledger.amount("R02") < metal and sim.ledger.amount("R02") > metal*9/10,"burning the Mange-Fer saves most of the metal")
	# Without a recent expedition from the right land, locusts and vipers do not come.
	sim = setup()
	sim.state.expeditions.completed.clear()
	check(Events.weight(sim,"locusts",sim.day()) == 0.0 and Events.weight(sim,"soot_viper",sim.day()) == 0.0,"locusts and vipers come back with an expedition only")

	mange_douce()
	discoveries()
	finish()

# Encyclopedia discoveries, game by game.
func discoveries() -> void:
	var sim = setup()
	check(Bestiary.seen(sim.state) == ["insects"],"a new game knows only the farmed insects")
	Events.open(sim,"locusts",sim.day(),Events.rng_for(sim,"d1"))
	sim.command_event_choice("leave")
	check("saw_winged_locusts" in Bestiary.seen(sim.state),"meeting the locusts reveals them")
	check(sim.state.history.any(func(f): return str(f.kind) == "creature_discovered"),"the discovery is logged")
	Events.clear_outcome(sim)
	Events.open(sim,"ghosts",sim.day(),Events.rng_for(sim,"d2"))
	if not Events.pending(sim).is_empty():
		sim.command_event_choice("superstition")
		check(not "verrier" in Bestiary.seen(sim.state),"the ghosts stay ghosts if nobody looks")
	var again = Simulation.new()
	check(again.restore(JSON.parse_string(JSON.stringify(sim.state))) and "saw_winged_locusts" in Bestiary.seen(again.state),"discoveries survive a save")
	# Across games: earlier discoveries come into a new game without a new-entry message,
	# and this game's discoveries join the list kept on the computer.
	var Discoveries = load("res://presentation/discoveries.gd")
	var path: String = "user://test_encyclopedia.cfg"
	Discoveries.save_known(["insects","dog"],path)
	var known: Array = Discoveries.load_known(path)
	var next = setup()
	var logged: int = next.state.history.filter(func(f): return f.kind == "creature_discovered").size()
	check(Discoveries.merge(next.state,known) == false and "dog" in Bestiary.seen(next.state),"a new game knows what earlier games found")
	Bestiary.discover(next,"dog")
	check(next.state.history.filter(func(f): return f.kind == "creature_discovered").size() == logged,"a creature found in an earlier game is not announced again")
	Bestiary.discover(next,"cendrier")
	check(Discoveries.merge(next.state,known) and "cendrier" in known,"a new discovery joins the list kept across games")
	Discoveries.save_known(known,path)
	check("cendrier" in Discoveries.load_known(path),"the list is saved on the computer")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var enc = load("res://presentation/encyclopedia.gd").new()
	enc.setup("fr",sim.catalog.data,null,["insects","saw_winged_locusts"])
	var hidden: int = enc.entries.filter(func(e): return e.cat == 1 and e.title == "???").size()
	var total: int = load("res://encyclopedia/catalog.gd").CREATURES.size()
	check(hidden == total-2,"the encyclopedia hides the creatures not met (%d of %d)" % [hidden,total])
	enc.free()
	# Every encyclopedia creature can be met by some event.
	var reachable: Array = ["insects","verrier","dog"]
	for list in Bestiary.DISCOVERED_BY.values(): reachable.append_array(list)
	for c in load("res://encyclopedia/catalog.gd").CREATURES:
		check(str(c.id) in reachable,"an event reveals "+str(c.id))

# The Mange-Douce: a team vanishes, a search brings back the living, the cell is condemned.
func mange_douce() -> void:
	var sim = setup()
	var key: String = ""
	for k in sim.state.region:
		if str(sim.state.region[k].terrain) == "marsh" and int(sim.state.region[k].visited) >= 0: key = str(k)
	if key == "":
		key = str(sim.state.region.keys()[2])
		sim.state.region[key].terrain = "marsh"
		sim.state.region[key].visited = 1
	var cell: Dictionary = sim.state.region[key]
	var team: Array = sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 18).slice(0,3).map(func(p): return str(p.id))
	for id in team:
		var m: Dictionary = sim.agents.person(id)
		m.presence = "expedition"
		m.inside_id = ""
		m.target_id = ""
	cell.mange_douce = {"state":"active","held":[],"since":sim.state.tick}
	Bestiary.vanish(sim,{"team":team,"key":key,"mission":"scout"},cell)
	check(cell.mange_douce.held.size() == 3 and sim.agents.person(team[0]).alive and sim.agents.person(team[0]).activity == "missing","the vanished team is held alive")
	Events.daily(sim,sim.day())
	check(str(Events.pending(sim).get("id","")) == "mange_douce_lost","the lost expedition is reported at once")
	var text: Dictionary = Events.describe(sim,"fr")
	check(text.body.find("{") < 0 and text.body.find("3 habitants") >= 0,"the report names how many vanished: "+text.body.left(80))
	var before: int = sim.state.expeditions.active.size()
	sim.command_event_choice("search")
	var out: String = Events.outcome_text(sim,"fr")
	check(out != "" and out.find("{") < 0,"the search outcome is complete: "+out)
	check(sim.state.expeditions.active.size() == before+1 or out.find("Impossible") >= 0,"a search team leaves when one can be formed")
	Events.clear_outcome(sim)
	# A search two days later brings most of them back.
	sim.state.tick = int(sim.state.tick)+48
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	Bestiary.rescue(sim,key,cell,rng)
	var back: int = team.filter(func(id): return sim.agents.person(id).alive and sim.agents.person(id).presence == "resident").size()
	var dead: int = team.filter(func(id): return not sim.agents.person(id).alive).size()
	check(back+dead == 3 and back >= 1,"the rescue brings back the living (%d back, %d lost)" % [back,dead])
	Events.daily(sim,sim.day())
	check(str(Events.pending(sim).get("id","")) == "mange_douce","the lair is reported after the rescue")
	text = Events.describe(sim,"fr")
	check(text.body.find("{") < 0 and text.body.find("Mange-Douce") >= 0,"the lair report is complete")
	sim.command_event_choice("condemn")
	check(bool(cell.get("condemned",false)),"the cell is condemned")
	var parts: PackedStringArray = key.split(",")
	check(not load("res://simulation/expeditions.gd").launch(sim,Vector2i(int(parts[0]),int(parts[1])),"scout",[],2,0),"no expedition can leave for a condemned cell")
	check(sim.errors().is_empty(),"invariants after the Mange-Douce: "+"; ".join(sim.errors()))
	# The three answers to the lost expedition: later sends nobody, refusing angers the families.
	for answer in ["later","refuse"]:
		sim = setup()
		cell = sim.state.region[sim.state.region.keys()[4]]
		team = sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 18).slice(0,2).map(func(p): return str(p.id))
		for id in team:
			var m2: Dictionary = sim.agents.person(id)
			m2.presence = "expedition"
			m2.inside_id = ""
			m2.target_id = ""
		cell.mange_douce = {"state":"active","held":[],"since":sim.state.tick}
		Bestiary.vanish(sim,{"team":team,"key":str(sim.state.region.keys()[4]),"mission":"scout"},cell)
		Events.daily(sim,sim.day())
		check(Events.options(sim).map(func(o): return o.id) == ["search","later","refuse"],"the lost expedition offers three answers")
		var kin: Array = sim.state.residents.filter(func(p): return p.alive and p.household_id == sim.agents.person(team[0]).household_id and not str(p.id) in team)
		var support: int = int(kin[0].support) if not kin.is_empty() else 0
		var active: int = sim.state.expeditions.active.size()
		sim.command_event_choice(answer)
		check(sim.state.expeditions.active.size() == active,"%s sends nobody" % answer)
		check(Events.outcome_text(sim,"fr").find("{") < 0 and Events.outcome_text(sim,"fr") != "","%s outcome is complete" % answer)
		if answer == "refuse" and not kin.is_empty(): check(int(kin[0].support) < support,"refusing angers the families of the missing")
		Events.clear_outcome(sim)
	# Those never found die after twenty days.
	sim = setup()
	cell = sim.state.region[sim.state.region.keys()[3]]
	team = sim.state.residents.filter(func(p): return p.alive and int(p.age) >= 18).slice(0,2).map(func(p): return str(p.id))
	cell.mange_douce = {"state":"active","held":[],"since":sim.state.tick}
	Bestiary.vanish(sim,{"team":team,"key":"x","mission":"scout"},cell)
	sim.state.tick = int(sim.state.tick)+24*21
	Bestiary.daily(sim)
	check(not sim.agents.person(team[0]).alive and str(sim.agents.person(team[0]).death_cause) == "mange_douce","the held die after twenty days")
	# In the expedition itself: a lair makes the team vanish or come back.
	var outcomes: Dictionary = {}
	for i in range(40):
		var c: Dictionary = {"terrain":"marsh","mange_douce":{"state":"active","held":[]}}
		var r := RandomNumberGenerator.new()
		r.seed = i
		outcomes[Bestiary.lair_roll(sim,{"mission":"scout"},c,r)] = true
	check(outcomes.has("vanish") and outcomes.has("found"),"a lair gives one chance in two")

# A bastion on day 20 with every land explored, full stores and a fresh expedition.
func setup():
	var sim = Simulation.new()
	sim.new_game(4401,{"mode":"sandbox","population":50,"difficulty":"normal"})
	sim.command_event_choice("walk")
	for h in range(24*2): sim.step()
	Events.ensure(sim).next_day = 9999
	sim.state.tick = 24*20
	var team: Array = []
	for p in sim.state.residents:
		if p.alive and int(p.age) >= 18 and team.size() < 2: team.append(str(p.id))
	var plains: String = ""
	for terrain in TERRAINS:
		for k in sim.state.region:
			var cell: Dictionary = sim.state.region[k]
			if str(cell.terrain) == terrain:
				cell.visited = 1
				if terrain == "plains" and plains == "": plains = str(k)
				break
	if plains == "":
		plains = str(sim.state.region.keys()[1])
		sim.state.region[plains].terrain = "plains"
		sim.state.region[plains].visited = 1
	if not sim.state.has("expeditions"): sim.state.expeditions = {"active":[],"completed":[],"day":-1,"launched":0,"seq":0}
	sim.state.expeditions.completed.append({"mission":"scout","key":plains,"loot":{},"losses":{},"tick":sim.state.tick-5,"success":true,"outcome":"normal","injured":[],"team":team,"survivors":team,"paid":0,"reserved":0,"refunded":0,"dead":[]})
	# Hill, mountain and marsh expeditions too (hornets, Mange-Fer, Poche-Noire).
	for terrain in ["hill","mountain","marsh"]:
		for k in sim.state.region:
			if str(sim.state.region[k].terrain) == terrain and int(sim.state.region[k].visited) >= 0:
				sim.state.expeditions.completed.append({"mission":"scout","key":str(k),"loot":{},"losses":{},"tick":sim.state.tick-4,"success":true,"outcome":"normal","injured":[],"team":team,"survivors":team,"paid":0,"reserved":0,"refunded":0,"dead":[]})
				break
	var add: Dictionary = {}
	for key in ["R05.raw","R02","R04","R10","R07.insects"]:
		var want: int = {"R05.raw":200000,"R02":100000,"R04":80000,"R10":10000,"R07.insects":60}[key]
		var room: int = sim.ledger.room(key)
		if mini(want,room) > 0: add[key] = mini(want,room)
	sim.ledger.apply(add,"test","public")
	if sim.agents.building_for("B12").is_empty() and sim.agents.building_for("B10").is_empty() and sim.agents.building_for("B16").is_empty():
		push_warning("no hornet target building")
	return sim
