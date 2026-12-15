extends RefCounted
## Why support moves (readability, 2026-12-14). Every change to a resident's support
## goes through change(), which records the amount actually applied under its cause.
## The day's amounts are folded each evening: per resident (the last 7 days, shown on
## his sheet) and for the whole bastion (the last 14 days, shown on the support gauge
## and in the weekly summary).

const KEEP_PERSON := 7
const KEEP_BASTION := 14

# While an event's choice is applied, its effects are put down to that event.
static var context: String = ""

static func change(p: Dictionary, amount: int, cause: String = "") -> int:
	var before := int(p.support)
	p.support = clampi(before+amount,0,100)
	var applied := int(p.support)-before
	if applied != 0:
		var key := cause if cause != "" else (context if context != "" else "other")
		var today: Dictionary = p.get("support_today",{})
		today[key] = int(today.get(key,0))+applied
		p.support_today = today
	return applied

static func close_day(state: Dictionary, day: int) -> void:
	var total: Dictionary = {}
	var alive := 0
	var sum := 0
	for p in state.residents:
		if not p.alive or str(p.get("presence","resident")) == "departed": continue
		var today: Dictionary = p.get("support_today",{})
		var recent: Array = p.get("support_recent",[])
		recent.append(today)
		while recent.size() > KEEP_PERSON: recent.pop_front()
		p.support_recent = recent
		p.support_today = {}
		for k in today: total[k] = int(total.get(k,0))+int(today[k])
		if int(p.age) >= 18:
			alive += 1
			sum += int(p.support)
	var history: Array = state.get("support_history",[])
	history.append({"day":day,"causes":total,"adults":alive,"support":(float(sum)/alive if alive > 0 else 0.0)})
	while history.size() > KEEP_BASTION: history.pop_front()
	state.support_history = history

# Causes summed over a list of daily dictionaries, largest effect first:
# [[cause, points], ...].
static func merged(days: Array) -> Array:
	var total: Dictionary = {}
	for d in days:
		var causes: Dictionary = d.get("causes",d)
		for k in causes: total[k] = int(total.get(k,0))+int(causes[k])
	var out: Array = []
	for k in total:
		if int(total[k]) != 0: out.append([k,int(total[k])])
	out.sort_custom(func(a,b): return absi(int(a[1])) > absi(int(b[1])))
	return out

# The bastion's causes over the last n days, in points per adult (a float).
static func bastion_causes(state: Dictionary, days: int = 7) -> Array:
	var history: Array = state.get("support_history",[])
	var window: Array = history.slice(maxi(0,history.size()-days))
	var adults := 0
	for d in window: adults = maxi(adults,int(d.get("adults",0)))
	var out: Array = []
	for row in merged(window):
		out.append([row[0],float(row[1])/maxf(1.0,float(adults))])
	return out.filter(func(r): return absf(float(r[1])) >= 0.05)

# A resident's own causes over his last days (whole points).
static func person_causes(p: Dictionary) -> Array:
	var days: Array = p.get("support_recent",[]).duplicate()
	days.append(p.get("support_today",{}))
	return merged(days)

# --- The weekly summary (decision 2026-12-14: weekly, not daily) ----------------------
# Every seventh evening the Council's young aide writes to the leader: what changed in
# the week. The figures are kept here; the letter is written by the presentation. It
# waits behind any other letter and is shown as soon as the way is clear.

static func tally(sim, day: int) -> Dictionary:
	sim.count_reign("",{})
	var r: Dictionary = sim.state.reign
	var o: Dictionary = sim.overview()
	var adults: int = 0
	var fans: int = 0
	for q in sim.state.residents:
		if q.alive and str(q.get("presence","resident")) == "resident" and int(q.get("age",0)) >= 18:
			adults += 1
			fans += 1 if int(q.support) >= 50 else 0
	return {"day":day,"alive":int(o.alive),"money":int(o.public_money),"deaths":int(sim.state.get("deaths",0)),"death_causes":sim.state.get("death_causes",{}).duplicate(),"births":int(r.births),"arrivals":int(r.arrivals),"departures":int(r.departures),"built":int(r.built),"support":int(o.support),"fans":float(fans)/maxi(1,adults),"homeless":int(o.homeless)}

static func weekly(sim, day: int) -> void:
	var s: Dictionary = sim.state
	if not s.has("week_start"): s.week_start = tally(sim,day)
	if day > 0 and day % 7 == 0:
		var now := tally(sim,day)
		s.weekly_report = {"from":s.week_start,"to":now,"causes":bastion_causes(s,7).slice(0,3)}
		s.week_start = now
		s.weekly_due = true
	if bool(s.get("weekly_due",false)) and s.has("events") and s.events.get("pending",{}).is_empty() and s.events.get("outcome",{}).is_empty() and s.events.get("notice",{}).is_empty():
		s.events.notice = {"event":"weekly","key":"report","values":{},"day":day}
		s.weekly_due = false

# Average support of adults a week ago and now, from the history.
static func trend(state: Dictionary, days: int = 7) -> Array:
	var history: Array = state.get("support_history",[])
	if history.is_empty(): return []
	var first: Dictionary = history[maxi(0,history.size()-days-1)]
	return [float(first.support),float(history[-1].support)]
