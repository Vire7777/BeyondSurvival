extends RefCounted
const LeaderEffects = preload("res://simulation/leader_effects.gd")
# Elections (decisions 2026-12-14 and 2026-12-15). Once a year (every 30 days), unless
# the bastion has become a dictatorship, the residents vote. Ten days before, a rival
# declares: the advisor most likely to be popular with the residents (an advisor who
# fully trusts the leader does not stand; with no candidate, it is a plain vote of
# confidence). Every adult votes on their own: their support for the leader against
# the pull of the rival's leaning on them, and the advisors' endorsements.
#
# During the campaign the leader reads an approximate poll (sharper with informants
# on the Council or the dissidents) and may act once each: a public feast, tokens
# handed to the poorest, a speech, two promises that become commitments, and
# intimidation by the guard (works, pushes towards dictatorship, may backfire).
# On election day the leader holds the vote honestly, rigs it or cancels it. Losing
# an honest vote ends the reign.
const Support = preload("res://simulation/support.gd")
const Society = preload("res://simulation/society.gd")
const Revolution = preload("res://simulation/revolution.gd")
const Locale = preload("res://presentation/localization.gd")

const YEAR := 30
const CAMPAIGN_DAYS := 10
const LOYAL_TRUST := 75 # an advisor this loyal does not stand against the leader
const ENDORSE_TRUST := 60 # an advisor this loyal tells their followers to vote for the leader
const HOSTILE_TRUST := 30 # an advisor this hostile tells them to vote for the rival
const FOOD := "R05.portion"
const ACTIONS := ["feast","tokens","speech","promise_tax","promise_rations","intimidate"]
const BACKFIRE := 30 # percent: the intimidation is found out
const RIG_FOUND := 30 # percent: the rigging is found out
const PROMISE_DAYS := {"promise_tax":10,"promise_rations":15}

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("elections"):
		state.elections = {"next_vote":YEAR,"rival":"","confidence":false,"campaign":{},"results":[],"promises":[],"queue":[]}
	return state.elections

static func rng(sim, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = int((str(sim.state.seed)+"|elections|"+salt).hash())
	return r

static func voters(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 18)

static func advisors(sim) -> Array:
	return sim.state.get("council",{}).get("advisors",[])

static func advisor(sim, id: String) -> Dictionary:
	for a in advisors(sim):
		if str(a.id) == id: return a
	return {}

static func campaigning(state: Dictionary) -> bool:
	return not ensure(state).campaign.is_empty()

# --- Who follows whom -----------------------------------------------------------------

# How much a resident is drawn to an advisor's leaning, from 0 to 1.
static func affinity(sim, p: Dictionary, a: Dictionary, median: int) -> float:
	var money: int = sim.economy.balance(str(p.id))
	match str(a.leaning):
		"military":
			return 1.0 if str(p.occupation_id) == "guard" else (0.4 if Society.axis(sim.state,"army") > 20 else 0.25)
		"mafia":
			return 1.0 if bool(p.get("mafia_support",false)) else 0.15
		"merchant":
			return 0.8 if str(p.get("class","")) == "upper" or money >= 2*maxi(100,median) else 0.3
		"faith":
			var f: int = int(p.get("faith",-1))
			if f < 0: return 0.15
			return 1.0 if f == int(a.get("faith",-1)) else 0.25
		"traditionalist":
			return minf(1.0,(0.6 if int(p.get("faith",-1)) >= 0 else 0.3)+(0.2 if int(p.age) >= 50 else 0.0))
		"humanist":
			return 0.7 if money*2 <= median else 0.35
		"pragmatist":
			return 0.7 if int(p.get("satiety",100)) < 40 else 0.4
	return 0.3

static func median_money(sim, people: Array) -> int:
	if people.is_empty(): return 0
	var values: Array = []
	for p in people: values.append(sim.economy.balance(str(p.id)))
	values.sort()
	return int(values[values.size()/2])

# Share of the adults an advisor would draw (0-1).
static func popularity(sim, a: Dictionary) -> float:
	var people: Array = voters(sim)
	if people.is_empty(): return 0.0
	var median: int = median_money(sim,people)
	var total: float = 0.0
	for p in people: total += affinity(sim,p,a,median)
	return total/people.size()

# The advisor who would draw the most voters, among those who would stand.
static func likely_rival(sim) -> Dictionary:
	var best: Dictionary = {}
	var best_score: float = -1.0
	for a in advisors(sim):
		if int(a.trust) >= LOYAL_TRUST: continue
		var score: float = popularity(sim,a)
		if score > best_score or (score == best_score and str(a.id) < str(best.get("id",""))):
			best = a
			best_score = score
	return best

# --- The vote ----------------------------------------------------------------------------

# Whether this adult votes for the leader. Deterministic for a given vote day.
static func votes_for_leader(sim, p: Dictionary, rival: Dictionary, median: int, vote_day: int) -> bool:
	var el: Dictionary = ensure(sim.state)
	var leader: float = float(int(p.support))+LeaderEffects.vote(sim.state)
	var noise: float = float(abs(("%s|%d" % [str(p.id),vote_day]).hash()) % 17)-8.0
	for a in advisors(sim):
		if not rival.is_empty() and str(a.id) == str(rival.id): continue
		var pull: float = affinity(sim,p,a,median)
		if pull < 0.6: continue
		if int(a.trust) >= ENDORSE_TRUST: leader += 4.0
		elif int(a.trust) <= HOSTILE_TRUST: leader -= 4.0
	if rival.is_empty():
		return leader+noise >= 50.0
	var against: float = 30.0+45.0*affinity(sim,p,rival,median)+float(el.get("rival_boost",0))
	return leader+noise >= against

# Projected result today: share of the adults voting for the leader (0-100).
static func projection(sim) -> Dictionary:
	var el: Dictionary = ensure(sim.state)
	var people: Array = voters(sim)
	var rival: Dictionary = advisor(sim,str(el.rival)) if str(el.rival) != "" else {}
	if people.is_empty(): return {"leader":0,"voters":0}
	var median: int = median_money(sim,people)
	var yes: int = 0
	for p in people:
		if votes_for_leader(sim,p,rival,median,int(el.next_vote)): yes += 1
	return {"leader":int(round(100.0*yes/people.size())),"voters":people.size(),"yes":yes}

# The poll the leader reads: the projection blurred by a margin that informants narrow.
static func margin(state: Dictionary) -> int:
	var intel: Dictionary = state.get("intel",{}).get("knowledge",{})
	var k: float = maxf(float(intel.get("council",0.0)),float(intel.get("dissidents",0.0)))
	return maxi(2,12-int(k/10.0))

static func poll(sim, day: int) -> Dictionary:
	var m: int = margin(sim.state)
	var true_share: int = int(projection(sim).leader)
	var offset: int = rng(sim,"poll%d" % day).randi_range(-m,m)
	return {"estimate":clampi(true_share+offset,0,100),"margin":m}

# --- Daily -------------------------------------------------------------------------------

static func daily(sim, day: int) -> void:
	if str(sim.state.status) != "active": return
	var el: Dictionary = ensure(sim.state)
	follow_promises(sim,day)
	if el.campaign.is_empty():
		if day >= int(el.next_vote)-CAMPAIGN_DAYS:
			if Society.has(sim.state,"dictatorship"):
				# A dictator calls no election: the year passes without one.
				el.next_vote = int(el.next_vote)+YEAR
				sim.log_fact("election_suspended",{"day":day})
				return
			declare(sim,day)
		return
	if day >= int(el.next_vote) and not "election_day" in el.queue:
		el.queue.append("election_day")

static func declare(sim, day: int) -> void:
	var el: Dictionary = ensure(sim.state)
	var rival: Dictionary = likely_rival(sim)
	el.rival = str(rival.get("id",""))
	el.confidence = rival.is_empty()
	el.rival_boost = 0
	el.campaign = {"start":day,"done":{}}
	sim.log_fact("election_called",{"day":int(el.next_vote),"rival":str(rival.get("name",""))})
	el.queue.append("election_called")

static func next_event(sim) -> String:
	var el: Dictionary = ensure(sim.state)
	if el.queue.is_empty(): return ""
	var id: String = str(el.queue[0])
	el.queue.remove_at(0)
	return id

# --- Campaign ----------------------------------------------------------------------------

static func action_cost(sim, action: String) -> Dictionary:
	var people: Array = voters(sim)
	match action:
		"feast": return {"food":4*people.size()}
		"tokens": return {"cents":200*poorer_half(sim).size()}
	return {}

static func poorer_half(sim) -> Array:
	var people: Array = voters(sim)
	var median: int = median_money(sim,people)
	return people.filter(func(p): return sim.economy.balance(str(p.id)) <= median)

# Why an action cannot be taken now ("" when it can).
static func blocked(sim, action: String) -> String:
	var el: Dictionary = ensure(sim.state)
	if el.campaign.is_empty(): return "no_campaign"
	if el.campaign.done.has(action): return "done"
	var cost: Dictionary = action_cost(sim,action)
	if cost.has("food") and sim.ledger.amount(FOOD) < int(cost.food): return "food"
	if cost.has("cents") and sim.economy.balance("public") < int(cost.cents): return "money"
	if action == "promise_tax" and sim.economy.tax_percent() < 5: return "tax"
	if action == "intimidate":
		if el.confidence: return "no_rival"
		if Revolution.loyal_guards(sim).is_empty(): return "no_guard"
	return ""

static func campaign(sim, action: String, day: int) -> Dictionary:
	if not action in ACTIONS or blocked(sim,action) != "": return {}
	var el: Dictionary = ensure(sim.state)
	var people: Array = voters(sim)
	var result: Dictionary = {"action":action}
	match action:
		"feast":
			sim.ledger.apply({FOOD:-int(action_cost(sim,action).food)},"election_feast","public")
			for p in people: Support.change(p,3,"campaign")
		"tokens":
			var poor: Array = poorer_half(sim)
			for p in poor:
				sim.economy.transfer("public",str(p.id),200,"campaign_tokens")
				Support.change(p,4,"campaign")
			result.count = poor.size()
		"speech":
			for p in people:
				if int(p.support) >= 35 and int(p.support) <= 65: Support.change(p,2,"campaign")
		"promise_tax","promise_rations":
			for p in people: Support.change(p,3,"campaign")
			var target: int = sim.economy.tax_percent()-5 if action == "promise_tax" else 4
			el.promises.append({"kind":action,"target":target,"pending":true})
		"intimidate":
			var soc: Dictionary = Society.ensure(sim.state)
			soc.axes.power = clampi(int(soc.axes.power)+8,-100,100)
			Society.update(sim,day)
			if rng(sim,"intimidate%d" % day).randi_range(1,100) <= BACKFIRE:
				el.rival_boost = int(el.get("rival_boost",0))+6
				for p in people: Support.change(p,-4,"intimidation")
				var r: Dictionary = Revolution.ensure(sim.state)
				r.anger = mini(100,int(r.anger)+10)
				result.backfired = true
			else:
				el.rival_boost = int(el.get("rival_boost",0))-12
				result.backfired = false
	el.campaign.done[action] = day
	sim.log_fact("campaign",result)
	return result

# Campaign promises start counting once the leader is (re)elected.
static func follow_promises(sim, day: int) -> void:
	var el: Dictionary = ensure(sim.state)
	for promise in el.promises.duplicate():
		if bool(promise.get("pending",false)): continue
		var kept: bool = false
		if str(promise.kind) == "promise_tax": kept = sim.economy.tax_percent() <= int(promise.target)
		else: kept = int(sim.state.ration) >= int(promise.target)
		if str(promise.kind) == "promise_rations":
			# Rations must stay full every day until the term: one lean day breaks it.
			if not kept:
				broken(sim,promise)
			elif day >= int(promise.deadline):
				keep(sim,promise)
			continue
		if kept: keep(sim,promise)
		elif day >= int(promise.deadline): broken(sim,promise)

static func keep(sim, promise: Dictionary) -> void:
	ensure(sim.state).promises.erase(promise)
	for p in voters(sim): Support.change(p,2,"promise")
	sim.log_fact("promise_kept",{"kind":str(promise.kind)})

static func broken(sim, promise: Dictionary) -> void:
	ensure(sim.state).promises.erase(promise)
	for p in voters(sim): Support.change(p,-5,"promise")
	sim.log_fact("promise_broken",{"kind":str(promise.kind)})

# --- Election day --------------------------------------------------------------------------

static func ids() -> Array:
	return ["election_called","election_day"]

static func prepare(sim, id: String) -> Dictionary:
	var el: Dictionary = ensure(sim.state)
	var rival: Dictionary = advisor(sim,str(el.rival))
	var d: Dictionary = {"vote_day":int(el.next_vote)+1,"confidence":bool(el.confidence)}
	if not rival.is_empty():
		d.rival = str(rival.name)
		d.rival_leaning = str(rival.leaning)
		d.gender = str(rival.gender)
	var p: Dictionary = poll(sim,sim.day())
	d.poll = int(p.estimate)
	d.margin = int(p.margin)
	d.variant = "confidence" if bool(el.confidence) else "rival"
	if id == "election_day" and el.campaign.is_empty(): return {"cancel":true}
	return d

static func options(sim, id: String) -> Array:
	match id:
		"election_called": return [opt("campaign",{})]
		"election_day": return [opt("hold",{"freedom":3,"morale":1}),opt("rig",{"order":2,"freedom":-3}),opt("cancel",{"order":3,"freedom":-4,"morale":-2})]
	return []

static func opt(id: String, tags: Dictionary) -> Dictionary:
	return {"id":id,"tags":tags}

static func apply(sim, id: String, option: String, day: int) -> Dictionary:
	if id != "election_day": return {}
	var el: Dictionary = ensure(sim.state)
	var rival: Dictionary = advisor(sim,str(el.rival))
	var people: Array = voters(sim)
	var count: Dictionary = projection(sim)
	var share: int = int(count.leader)
	var result: Dictionary = {}
	var soc: Dictionary = Society.ensure(sim.state)
	match option:
		"hold":
			if share < 50 and not people.is_empty():
				end_campaign(sim,day,"lost",share)
				sim.lose_power("election_lost")
				return {"key":"lost","values":{"share":share}}
			for p in people: Support.change(p,2,"election")
			soc.axes.power = clampi(int(soc.axes.power)-6,-100,100)
			result = {"key":"won","values":{"share":share}}
		"rig":
			soc.axes.power = clampi(int(soc.axes.power)+6,-100,100)
			if rng(sim,"rig%d" % day).randi_range(1,100) <= RIG_FOUND:
				soc.axes.power = clampi(int(soc.axes.power)+10,-100,100)
				for p in people: Support.change(p,-6,"rigged")
				var r: Dictionary = Revolution.ensure(sim.state)
				r.anger = mini(100,int(r.anger)+20)
				result = {"key":"rigged_found","values":{"share":share}}
			else:
				result = {"key":"rigged","values":{"share":maxi(share,rng(sim,"rigshare%d" % day).randi_range(56,68))}}
		_:
			soc.axes.power = clampi(int(soc.axes.power)+12,-100,100)
			for p in people: Support.change(p,-4,"election_cancelled")
			var r: Dictionary = Revolution.ensure(sim.state)
			r.anger = mini(100,int(r.anger)+15)
			for promise in el.promises.duplicate():
				if bool(promise.get("pending",false)): broken(sim,promise)
			end_campaign(sim,day,"cancelled",share)
			Society.update(sim,day)
			return {"key":"cancelled","values":{}}
	Society.update(sim,day)
	# The rival who lost goes back to the Council table, a little bitter.
	if not rival.is_empty(): rival.trust = maxi(0,int(rival.trust)-5)
	# The campaign promises now run.
	for promise in el.promises:
		if bool(promise.get("pending",false)):
			promise.erase("pending")
			promise.deadline = day+int(PROMISE_DAYS.get(str(promise.kind),10))
	end_campaign(sim,day,str(result.key),share)
	return result

static func end_campaign(sim, day: int, outcome: String, share: int) -> void:
	var el: Dictionary = ensure(sim.state)
	var rival: Dictionary = advisor(sim,str(el.rival))
	el.results.append({"day":day,"outcome":outcome,"share":share,"rival":str(rival.get("name",""))})
	if el.results.size() > 10: el.results.pop_front()
	sim.log_fact("election",{"outcome":outcome,"share":share,"rival":str(rival.get("name",""))})
	el.campaign = {}
	el.rival = ""
	el.rival_boost = 0
	el.next_vote = int(el.next_vote)+YEAR

# --- For the player ----------------------------------------------------------------------

static func lines(sim, lang: String) -> Array:
	var el: Dictionary = ensure(sim.state)
	var out: Array = []
	var day: int = sim.day()
	if Society.has(sim.state,"dictatorship"):
		out.append(Locale.text(lang,"The bastion is a dictatorship: no election will be held.","Le bastion est une dictature : aucune élection n’aura lieu."))
	elif el.campaign.is_empty():
		out.append(Locale.text(lang,"Next election: day %d. The campaign opens on day %d.","Prochaine élection : jour %d. La campagne s’ouvrira le jour %d.") % [int(el.next_vote)+1,int(el.next_vote)-CAMPAIGN_DAYS+1])
	else:
		out.append(Locale.text(lang,"Election on day %d (in %d days).","Élection le jour %d (dans %d jours).") % [int(el.next_vote)+1,maxi(0,int(el.next_vote)-day)])
		var rival: Dictionary = advisor(sim,str(el.rival))
		if rival.is_empty():
			out.append(Locale.text(lang,"No rival stands: the residents vote for or against you.","Aucun rival ne se présente : les habitants votent pour ou contre vous."))
		else:
			out.append(Locale.text(lang,"Rival: %s, councillor.","Rival : %s, conseiller.") % str(rival.name))
		var p: Dictionary = poll(sim,day)
		out.append(Locale.text(lang,"Poll: about %d %% would vote for you (± %d).","Sondage : environ %d %% voteraient pour vous (± %d).") % [int(p.estimate),int(p.margin)])
	for promise in el.promises:
		var what: String = Locale.text(lang,"lower the tax to %d %%","baisser l’impôt à %d %%") % int(promise.target) if str(promise.kind) == "promise_tax" else Locale.text(lang,"keep full rations","garder des rations complètes")
		if bool(promise.get("pending",false)): out.append(Locale.text(lang,"Campaign promise: %s, once elected.","Promesse de campagne : %s, une fois élu.") % what)
		else: out.append(Locale.text(lang,"Campaign promise: %s, until day %d.","Promesse de campagne : %s, jusqu’au jour %d.") % [what,int(promise.deadline)+1])
	if not el.results.is_empty():
		var last: Dictionary = el.results.back()
		var names := {"won":["won with %d %%","gagnée avec %d %%"],"rigged":["won (rigged)","gagnée (truquée)"],"rigged_found":["rigged, and found out","truquée, et découverte"],"cancelled":["cancelled","annulée"],"lost":["lost with %d %%","perdue avec %d %%"]}
		var pair: Array = names.get(str(last.outcome),["",""])
		var text: String = Locale.text(lang,pair[0],pair[1])
		if text.contains("%d"): text = text % int(last.share)
		out.append(Locale.text(lang,"Last election (day %d): %s.","Dernière élection (jour %d) : %s.") % [int(last.day)+1,text])
	return out

static func errors(state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not state.has("elections"): return out
	var el: Dictionary = state.elections
	if int(el.next_vote) < 0: out.append("election day out of range")
	return out
