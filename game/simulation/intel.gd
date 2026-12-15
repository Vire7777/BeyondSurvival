extends RefCounted
# Espionage (decision 2026-12-14), run from the Council house. There are no spies as
# people: the leader sets a daily budget for each target. The budget raises a
# knowledge bar towards a ceiling set by the budget; a lowered budget lets the bar sink
# slowly to the new ceiling. Reports grow more detailed with knowledge. The money pays
# informants among the residents, so it stays in the closed loop.

const Burners = preload("res://simulation/burners.gd")
const Revolution = preload("res://simulation/revolution.gd")
const ExternalMarket = preload("res://simulation/external_market.gd")
const PartnerLife = preload("res://simulation/partner_life.gd")
const Locale = preload("res://presentation/localization.gd")

const MAX_BUDGET := 10 # jetons a day for the most detailed reports
const TIERS := [25,50,75,100]
const DECAY := 2.0 # knowledge lost a day above the ceiling
const INFORMANTS := 3 # residents paid by each target's budget every day

static func targets(state: Dictionary) -> Array:
	var list: Array = ["council","dissidents","mafia","faith0","faith1","faith2","faith3","root","burners"]
	for i in range(ExternalMarket.ensure(state).partners.size()): list.append("partner%d" % i)
	return list

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("intel"): state.intel = {"budgets":{},"knowledge":{}}
	return state.intel

static func budget(state: Dictionary, target: String) -> int:
	return int(ensure(state).budgets.get(target,0))

static func knowledge(state: Dictionary, target: String) -> int:
	return int(float(ensure(state).knowledge.get(target,0.0)))

static func ceiling(jetons: int) -> float:
	return 100.0*float(clampi(jetons,0,MAX_BUDGET))/float(MAX_BUDGET)

static func set_budget(state: Dictionary, target: String, jetons: int) -> bool:
	if not target in targets(state): return false
	ensure(state).budgets[target] = clampi(jetons,0,MAX_BUDGET)
	return true

# Total paid each day, in jetons.
static func daily_cost(state: Dictionary) -> int:
	var total: int = 0
	for t in ensure(state).budgets: total += int(ensure(state).budgets[t])
	return total

# Once a day: pay the informants, move every bar towards its ceiling.
static func daily(sim, day: int) -> void:
	var intel: Dictionary = ensure(sim.state)
	var people: Array = sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 16)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s|intel|%d" % [str(sim.state.get("seed","")),day])
	for target in targets(sim.state):
		var wanted: int = int(intel.budgets.get(target,0))*100
		var paid: int = 0
		if wanted > 0 and not people.is_empty():
			# The budget is shared among a few informants, chosen each day.
			var share: int = maxi(100,int(wanted/INFORMANTS/100)*100)
			while paid < wanted:
				var amount: int = mini(share,wanted-paid)
				var p: Dictionary = people[rng.randi_range(0,people.size()-1)]
				var moved: int = sim.economy.transfer("public",str(p.id),amount,"intel")
				if moved <= 0: break
				paid += moved
		var cap: float = ceiling(int(paid/100))
		var k: float = float(intel.knowledge.get(target,0.0))
		if k < cap: k = minf(cap,k+2.0+float(paid)/100.0*0.8)
		elif k > cap: k = maxf(cap,k-DECAY)
		intel.knowledge[target] = snappedf(k,0.1)
	# Knowing a partner's roads makes caravans safer.
	var m: Dictionary = ExternalMarket.ensure(sim.state)
	for i in range(m.partners.size()):
		var kp: int = knowledge(sim.state,"partner%d" % i)
		m.partners[i].scouted = 50 if kp >= 100 else (25 if kp >= 75 else 0)

static func errors(state: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	if not state.has("intel"): return issues
	for t in state.intel.budgets:
		if int(state.intel.budgets[t]) < 0 or int(state.intel.budgets[t]) > MAX_BUDGET: issues.append("Invalid intel budget "+str(t))
	for t in state.intel.knowledge:
		if float(state.intel.knowledge[t]) < 0.0 or float(state.intel.knowledge[t]) > 100.0: issues.append("Invalid intel knowledge "+str(t))
	return issues

# --- Reports ---------------------------------------------------------------------------

static func say2(lang: String, en: String, fr: String) -> String:
	return Locale.text(lang,en,fr)

static func band(value: float, lang: String) -> String:
	if value < 20.0: return say2(lang,"very weak","très faible")
	if value < 40.0: return say2(lang,"weak","faible")
	if value < 60.0: return say2(lang,"notable","notable")
	if value < 80.0: return say2(lang,"strong","forte")
	return say2(lang,"overwhelming","écrasante")

static func rough(n: int, lang: String) -> String:
	if n <= 0: return say2(lang,"none","aucun")
	if n < 5: return say2(lang,"a handful","une poignée")
	if n < 15: return say2(lang,"about ten","une dizaine")
	if n < 35: return say2(lang,"a few dozen","quelques dizaines")
	return say2(lang,"many","beaucoup")

static func money_band(cents: int, lang: String) -> String:
	var j: int = int(cents/100)
	if j < 50: return say2(lang,"almost nothing","presque rien")
	if j < 300: return say2(lang,"a modest purse","une bourse modeste")
	if j < 1000: return say2(lang,"a comfortable treasury","un trésor confortable")
	return say2(lang,"a war chest","un trésor de guerre")

static func trust_word(trust: int, lang: String) -> String:
	if trust <= 20: return say2(lang,"hostile to you","hostile envers vous")
	if trust < 40: return say2(lang,"wary","méfiant")
	if trust < 60: return say2(lang,"undecided","partagé")
	if trust < 80: return say2(lang,"favourable","favorable")
	return say2(lang,"devoted","dévoué")

static func faction_name(id: String, lang: String) -> String:
	var t: Dictionary = load("res://simulation/events.gd").texts().get("factions",{}).get(id,{})
	return Locale.localized(t,lang,id)

# What the informants have found on a target, more detailed with knowledge.
static func report(sim, target: String, lang: String) -> Array:
	var k: int = knowledge(sim.state,target)
	var out: Array = []
	if k < TIERS[0]:
		out.append(say2(lang,"Nothing reliable yet. Raise the budget to learn more.","Rien de fiable encore. Augmentez le budget pour en savoir plus."))
		return out
	sim.economy.ensure_organizations()
	var influence: Dictionary = sim.state.economy.get("influence",{})
	var r: Dictionary = Revolution.ensure(sim.state)
	match target:
		"council":
			var list: Array = sim.state.get("council",{}).get("advisors",[])
			var total: int = 0
			for a in list: total += int(a.trust)
			if not list.is_empty(): out.append(say2(lang,"The Council as a whole is %s.","Le Conseil, dans l'ensemble, est %s.") % trust_word(int(total/list.size()),lang))
			if k >= TIERS[1]:
				for a in list:
					var line: String = "%s : %s" % [a.name,trust_word(int(a.trust),lang)]
					if k >= TIERS[2]: line += " (%d / 100)" % int(a.trust)
					out.append(line)
			if k >= TIERS[3]:
				var plotters: Array = list.filter(func(a): return str(a.get("plot","")) != "")
				if plotters.is_empty(): out.append(say2(lang,"No advisor is plotting against you.","Aucun conseiller ne complote contre vous."))
				for a in plotters: out.append(say2(lang,"%s secretly sides with %s.","%s s'est secrètement rangé aux côtés de %s.") % [a.name,faction_name(str(a.plot),lang)])
		"dissidents":
			out.append(say2(lang,"Anger in the streets: %s.","Colère dans les rues : %s.") % band(float(r.anger),lang))
			if k >= TIERS[1]:
				var unhappy: int = Revolution.adults(sim).filter(func(p): return int(p.support) <= Revolution.DISCONTENT).size()
				out.append(say2(lang,"Residents ready to rise: %s.","Habitants prêts à se soulever : %s.") % (str(unhappy) if k >= TIERS[2] else rough(unhappy,lang)))
				var gathering: Array = []
				for f in Revolution.FACTIONS:
					if int(r.watch.get(f,0)) > 0: gathering.append(faction_name(f,lang))
				out.append(say2(lang,"Groups gathering supporters: %s.","Groupes qui rassemblent des partisans : %s.") % (", ".join(gathering) if not gathering.is_empty() else say2(lang,"none","aucun")))
			if k >= TIERS[2]:
				for f in Revolution.FACTIONS:
					var n: int = Revolution.partisans(sim,f).size()
					if n > 0: out.append(say2(lang,"%s could count on %d partisans.","%s pourrait compter sur %d partisans.") % [faction_name(f,lang),n])
			if k >= TIERS[3]:
				if r.plot.is_empty(): out.append(say2(lang,"No coup is being prepared.","Aucun coup d'État ne se prépare."))
				else: out.append(say2(lang,"%s is preparing a coup for day %d.","%s prépare un coup d'État pour le jour %d.") % [faction_name(str(r.plot.faction),lang),int(r.plot.strike_day)+1])
		"mafia":
			out.append(say2(lang,"Influence of the underworld: %s.","Influence de la pègre : %s.") % band(float(influence.get("mafia",0.0)),lang))
			var members: int = sim.state.residents.filter(func(p): return p.alive and bool(p.get("mafia_support",false))).size()
			var purse: int = sim.economy.balance("mafia")
			if k >= TIERS[1]: out.append(say2(lang,"Its friends among the residents: %s. Its purse: %s.","Ses amis parmi les habitants : %s. Sa bourse : %s.") % [rough(members,lang),money_band(purse,lang)])
			if k >= TIERS[2]: out.append(say2(lang,"Precisely: %d friends, %d j in its coffers, influence %d / 100.","Précisément : %d amis, %d j dans ses caisses, influence %d / 100.") % [members,int(purse/100),int(float(influence.get("mafia",0.0)))])
			if k >= TIERS[3]: out.append_array(secrets(sim,"mafia",lang))
		"root":
			out.append_array(root_report(sim,k,lang))
		"burners":
			var b: Dictionary = Burners.ensure(sim.state)
			out.append(say2(lang,"Their mood towards the bastion: %s.","Leur humeur envers le bastion : %s.") % band(float(b.relation),lang))
			if k >= TIERS[1]: out.append(say2(lang,"Relation %d / 100. Next visit around day %d.","Relation %d / 100. Prochaine visite vers le jour %d.") % [int(b.relation),int(b.next_visit)+1])
			if k >= TIERS[2]: out.append(say2(lang,"An assault today would bring a strength of %d against your defence of %d.","Un assaut aujourd'hui aurait une force de %d contre votre défense de %d.") % [Burners.strength(sim.day(),int(b.visits)),Burners.defence(sim)])
			if k >= TIERS[3]: out.append(say2(lang,"They would attack once the relation falls under %d.","Ils attaqueraient si la relation tombait sous %d.") % Burners.CHAOTIC)
		_:
			if target.begins_with("faith"):
				var f: int = int(target.substr(5))
				out.append(say2(lang,"Influence of %s: %s.","Influence de %s : %s.") % [faction_name(target,lang),band(float(influence.get(target,0.0)),lang)])
				var faithful: int = sim.state.residents.filter(func(p): return p.alive and int(p.get("faith",-1)) == f).size()
				var purse: int = sim.economy.balance(target)
				if k >= TIERS[1]: out.append(say2(lang,"Faithful: %s. Offerings: %s.","Fidèles : %s. Offrandes : %s.") % [rough(faithful,lang),money_band(purse,lang)])
				if k >= TIERS[2]: out.append(say2(lang,"Precisely: %d faithful, %d j, influence %d / 100.","Précisément : %d fidèles, %d j, influence %d / 100.") % [faithful,int(purse/100),int(float(influence.get(target,0.0)))])
				if k >= TIERS[3]: out.append_array(secrets(sim,target,lang))
			elif target.begins_with("partner"):
				var m: Dictionary = ExternalMarket.ensure(sim.state)
				var i: int = int(target.substr(7))
				if i >= m.partners.size(): return out
				var partner: Dictionary = m.partners[i]
				out.append(say2(lang,"%s sees you as %s.","%s vous considère comme %s.") % [partner.name,say2(lang,"a stranger","un inconnu") if int(partner.trust) < 30 else (say2(lang,"a partner","un partenaire") if int(partner.trust) < 70 else say2(lang,"a friend","un ami"))])
				out.append(say2(lang,"Its situation: %s.","Sa situation : %s.") % PartnerLife.situation(sim.state,i,k,lang))
				if k >= TIERS[1] and not bool(partner.get("fallen",false)): out.append(say2(lang,"Its stalls will be restocked on day %d.","Ses étals seront renouvelés le jour %d.") % (int(partner.next)+1))
				if k >= TIERS[2] and partner.has("prosperity") and not bool(partner.fallen):
					var value: int = int(partner.prosperity)
					out.append(say2(lang,"Its stores are %s.","Ses réserves sont %s.") % (say2(lang,"almost empty","presque vides") if value < 20 else (say2(lang,"thin","maigres") if value < 45 else (say2(lang,"fair","correctes") if value < 75 else say2(lang,"plentiful","abondantes")))))
				if k >= TIERS[2]: out.append(say2(lang,"Your informants know its roads: caravan risk cut by a quarter.","Vos informateurs connaissent ses routes : risque des caravanes réduit d'un quart."))
				if k >= TIERS[3]: out.append(say2(lang,"Your informants know every pass: caravan risk halved.","Vos informateurs connaissent chaque passage : risque des caravanes réduit de moitié."))
	return out

# The hidden part: a coup in preparation, advisors who joined the faction.
static func secrets(sim, faction: String, lang: String) -> Array:
	var out: Array = []
	var r: Dictionary = Revolution.ensure(sim.state)
	if not r.plot.is_empty() and str(r.plot.faction) == faction: out.append(say2(lang,"It is preparing a coup for day %d.","Elle prépare un coup d'État pour le jour %d.") % (int(r.plot.strike_day)+1))
	else: out.append(say2(lang,"It is preparing no coup.","Elle ne prépare aucun coup d'État."))
	for a in Revolution.conspirators(sim,faction): out.append(say2(lang,"Advisor %s works for it in secret.","Le conseiller %s travaille pour elle en secret.") % str(a.name))
	return out

# The Patient Root: members, purse, its next action. The forecast is right only as
# often as the informants know the cult (decision 2026-12-14).
static func root_report(sim, k: int, lang: String) -> Array:
	var Root = load("res://simulation/events_root.gd")
	var out: Array = []
	var r: Dictionary = Root.ensure(sim.state)
	if not bool(r.awake):
		out.append(say2(lang,"No trace of the Patient Root in the bastion yet.","Aucune trace de la Racine patiente dans le bastion pour l'instant."))
		return out
	var list: Array = Root.members(sim)
	var purse: int = sim.economy.balance("root")
	out.append(say2(lang,"The Patient Root is at work among us. Its faithful: %s.","La Racine patiente est à l'œuvre parmi nous. Ses fidèles : %s.") % rough(list.size(),lang))
	if k >= TIERS[1]:
		out.append(say2(lang,"Its hidden purse: %s.","Sa bourse cachée : %s.") % money_band(purse,lang))
		out.append(say2(lang,"It is preparing an action.","Elle prépare une action.") if not r.plan.is_empty() else say2(lang,"It is saving for its next action.","Elle économise pour sa prochaine action."))
	if k >= TIERS[2]:
		out.append(say2(lang,"Precisely: %d fanatics, %d j gathered from their donations.","Précisément : %d fanatiques, %d j rassemblés par leurs dons.") % [list.size(),int(purse/100)])
		if not r.plan.is_empty():
			var p: Dictionary = r.plan
			var right: bool = float(p.roll) < float(k)/100.0
			var kind: String = str(p.kind) if right else str(p.decoy.get("kind",p.kind))
			var target: Dictionary = p.target if right else p.decoy
			var day: int = int(p.day) if right else int(p.day)+int(p.decoy_shift)
			if k >= TIERS[3]:
				out.append(say2(lang,"Next action: %s, on day %d.","Prochaine action : %s, le jour %d.") % [Root.action_text(sim,kind,target,lang),day+1])
			else:
				out.append(say2(lang,"Next action: %s, around day %d.","Prochaine action : %s, vers le jour %d.") % [Root.action_text(sim,kind,{},lang),day+1])
			out.append(say2(lang,"Reliability of this forecast: %d %%. Chance that the guards foil it: %d %%.","Fiabilité de cette prévision : %d %%. Chance que la garde la déjoue : %d %%.") % [k,int(round(Root.foil_chance(sim.state)*100.0))])
	if k >= TIERS[3]:
		var names: Array = list.map(func(p): return str(p.name))
		out.append(say2(lang,"Identified members: %s.","Membres identifiés : %s.") % ", ".join(names))
		if Root.can_arrest(sim): out.append(say2(lang,"You can order the guards to arrest them.","Vous pouvez ordonner à la garde de les arrêter."))
		elif sim.day() < int(r.raid_ready): out.append(say2(lang,"The guards will be ready for another raid on day %d.","La garde sera prête pour une autre rafle le jour %d.") % (int(r.raid_ready)+1))
	return out
