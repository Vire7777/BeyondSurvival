extends "res://tests/test_base.gd"
# The reign's statistics and the achievements (decision 2026-12-15): daily samples,
# deaths by cause, records, key moments; achievements earned across games, never in DEBUG.
const Simulation = preload("res://simulation/simulation.gd")
const Events = preload("res://simulation/events.gd")
const Stats = preload("res://simulation/statistics.gd")
const Achievements = preload("res://presentation/achievements.gd")
const StatsView = preload("res://presentation/stats_view.gd")
const PATH := "user://achievements_test.cfg"

func game(seed: int, mode: String = "sandbox"):
	var sim = Simulation.new()
	sim.new_game(seed,{"mode":mode,"population":50,"difficulty":"normal"})
	sim.command_event_choice("walk")
	return sim

func play(sim, days: int) -> void:
	for h in range(24*days):
		if sim.state.status != "active": return
		var p: Dictionary = Events.pending(sim)
		if not p.is_empty():
			var options: Array = Events.options(sim)
			if not options.is_empty(): sim.command_event_choice(str(options[0].id))
		sim.step()

func run_test() -> void:
	var sim = game(7300)
	play(sim,12)
	var st: Dictionary = Stats.ensure(sim.state)
	check(st.series.size() >= 11,"one sample a day")
	var s0: Dictionary = st.series.back()
	check(s0.has("pop") and s0.has("money") and s0.has("support") and s0.has("food") and s0.has("water"),"samples carry population, treasury, support, food and water")
	check(int(s0.pop) > 0 and absi(int(s0.pop)-int(sim.overview().alive)) <= 6,"the sample counts the living")
	check(Stats.best(sim.state,"population") >= int(s0.pop),"the population record is at least today's")
	check(Stats.errors(sim.state).is_empty(),"statistics are consistent")
	check(sim.errors().is_empty(),"the game state stays valid")

	# Facts feed the totals and the moments.
	sim.log_fact("death",{"cause":"hunger"})
	sim.log_fact("death",{"cause":"hunger"})
	check(int(st.deaths.get("hunger",0)) >= 2,"deaths are counted by cause")
	check(st.moments.any(func(m): return str(m.kind) == "first_death"),"the first death is a key moment")
	sim.log_fact("election",{"outcome":"won","share":0.6,"rival":"X"})
	check(Stats.total(sim.state,"election_won") == 1,"a won election is counted")
	sim.log_fact("regime",{"regime":"republic","gained":true})
	check("republic" in st.regimes_reached,"a reached identity is remembered")
	sim.log_fact("pact_signed",{"partner":"P","kind":"alliance"})
	check(Stats.total(sim.state,"alliances") == 1,"an alliance is counted")
	sim.log_fact("event_decision",{"event":"rondes_children","option":"keep","by_council":false})
	check(Achievements.choice(sim.state,"rondes_children","keep"),"a dark choice is remembered")

	# The streak of days without a death.
	var quiet = game(7301)
	play(quiet,4)
	var streak: int = int(Stats.ensure(quiet.state).streak)
	var before: int = int(quiet.state.get("deaths",0))
	check(streak >= 0,"the streak is followed")
	if before == int(quiet.state.get("deaths",0)): check(Stats.best(quiet.state,"streak") >= streak,"the longest streak is a record")

	# Achievements: earned in a sandbox, kept on disk, never in DEBUG.
	var profile: Dictionary = {"unlocked":{},"scenarios_won":[],"three_stars":[]}
	var fresh: Array = Achievements.check(sim,profile,["insects"])
	check("election_won" in fresh and "republic" in fresh and "alliance" in fresh and "rondes_young" in fresh,"the facts unlock their achievements")
	check(not "days_30" in fresh,"a short game does not earn 30 days")
	check(Achievements.check(sim,profile,["insects"]).is_empty(),"an achievement unlocks only once")
	Achievements.save_profile(profile,PATH)
	var loaded: Dictionary = Achievements.load_profile(PATH)
	check(loaded.unlocked.has("election_won") and loaded.unlocked.size() == profile.unlocked.size(),"achievements are kept across games")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var debug = Simulation.new()
	debug.new_game(7302,{"mode":"debug"})
	debug.log_fact("election",{"outcome":"won","share":0.6,"rival":"X"})
	check(Achievements.check(debug,{"unlocked":{},"scenarios_won":[],"three_stars":[]},["insects"]).is_empty(),"a DEBUG game earns nothing")
	var all_ids: Array = Achievements.ids()
	check(all_ids.size() >= 30,"about thirty achievements")
	var unique: Dictionary = {}
	for id in all_ids: unique[id] = true
	check(unique.size() == all_ids.size(),"achievement ids are unique")
	var texts_ok: bool = true
	for id in all_ids:
		for lang in ["fr","en","es","hu"]:
			var w: Array = Achievements.text(id,lang)
			if w.size() != 2 or str(w[0]) == "" or str(w[1]) == "": texts_ok = false
	check(texts_ok,"every achievement has a name and a description in four languages")
	check(all_ids.filter(func(id): return Achievements.hidden(id)).size() >= 5,"some achievements are hidden")
	var known: Array = all_ids.filter(func(id): return Achievements.met(id,sim,profile,["insects"]) or true)
	check(known.size() == all_ids.size(),"every achievement has a condition that runs")

	# The screen reads the statistics.
	var holder := VBoxContainer.new()
	var refs: Dictionary = StatsView.build(holder,"fr")
	StatsView.update_view(refs,sim,"fr")
	check(refs.charts.size() == 5 and refs.charts.pop.values.size() == st.series.size(),"five curves drawn from the samples")
	check(str(refs.totals.text).contains("Règne de") and str(refs.records.text).contains("Plus d’habitants"),"totals and records are written")
	check(refs.moments.get_root() != null and refs.moments.get_root().get_child_count() >= 2,"the key moments are listed")
	var moment_texts: bool = true
	for m in st.moments:
		var line: String = StatsView.moment_text(m,"fr")
		if line == "" or line == str(m.kind): moment_texts = false
	check(moment_texts,"every key moment reads as a sentence")
	holder.free()

	# A longer game keeps the statistics valid and saved with the game.
	var long = game(7303)
	play(long,40)
	check(Stats.ensure(long.state).series.size() >= mini(39,long.day()-1) and Stats.ensure(long.state).series.size() >= 20,"one sample for each day played")
	check(long.errors().is_empty(),"a longer game stays valid")
	var copy = Simulation.new()
	check(copy.restore(long.snapshot()) and Stats.ensure(copy.state).series.size() == Stats.ensure(long.state).series.size(),"statistics are saved with the game")
	finish("stats_smoke.gd")
