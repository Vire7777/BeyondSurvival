extends RefCounted
## A councillor's general advice on the bastion (2026-12-15). Asked from Politics ->
## Council: the councillor looks at the whole bastion and says what he would do next.
## Every worry is weighed by what his leaning and traits care about, so two councillors
## facing the same bastion do not give the same advice, and some openly contradict each
## other (tax, immigration, patience). Pure presentation: it reads the state and changes
## nothing.

const Simulation = preload("res://simulation/simulation.gd")
const Events = preload("res://simulation/events.gd")

# Topics the political events do not use, cared about by leaning (added to Events.LEANINGS).
const EXTRA := {
	"humanist":{"health":3,"knowledge":2,"open":2,"tax_low":1,"closed":-2},
	"pragmatist":{"explore":3,"knowledge":1,"build":2,"fate":-2},
	"military":{"defense":3,"tax_high":2,"closed":2,"open":-2,"fate":-1},
	"merchant":{"explore":2,"build":2,"tax_low":3,"open":1,"tax_high":-3},
	"traditionalist":{"fate":2,"tax_high":2,"closed":1,"knowledge":-1},
	"mafia":{"tax_low":3,"open":1,"tax_high":-3,"defense":-1},
	"faith":{"fate":4,"health":1,"knowledge":-1},
}
# The building each leaning would rather see next, in order of preference.
const WISHES := {
	"humanist":["B17","B33","B18","B34","B32"],
	"pragmatist":["B20","B11","B13","B14","B12","B15"],
	"military":["B21","B22","B12","B17"],
	"merchant":["B19","B36","B32","B12","B13"],
	"traditionalist":["B34","B33","B17","B21"],
	"mafia":["B19","B36","B32"],
	"faith":["B17","B33","B34"],
}

static func count_of(sim, definition_id: String) -> int:
	var n: int = 0
	for b in sim.state.map.buildings:
		if str(b.definition_id) == definition_id: n += 1
	return n

# [worry, urgency 0..3, topic, advice]
static func worries(main) -> Array:
	var sim = main.sim
	var out: Array = []
	var supply: Dictionary = sim.supply_report()
	var food: float = float(supply.get("food_days",0.0))
	var water: float = float(supply.get("water_days",0.0))
	var o: Dictionary = sim.overview()
	var thirsty: int = 0
	var sick: int = 0
	for p in sim.state.residents:
		if not p.alive or p.presence != "resident": continue
		if int(p.hydration) < 30: thirsty += 1
		if int(p.health) < 50: sick += 1
	if food < 5.0:
		out.append(["food",3 if food < 3.0 else 2,"food",main.tr2("We must produce more food; it will not last (%s days). Upgrade our food buildings before building new ones, and send expeditions for provisions.","Il faut produire plus de nourriture ; nos vivres ne tiendront pas (%s jours). Améliorez nos bâtiments de vivres avant d’en bâtir d’autres, et envoyez des expéditions chercher des provisions.") % main.management.number(food)])
	elif int(o.hungry) >= 3:
		out.append(["hungry",2,"food",main.tr2("%d of our people are hungry. Fuller rations, or more insects and kitchens.","%d des nôtres ont faim. Des rations plus pleines, ou davantage d’insectes et de cuisines.") % int(o.hungry)])
	if water < 5.0 or thirsty >= 3:
		var urgency: int = 3 if water < 3.0 or thirsty >= 10 else 2
		out.append(["water",urgency,"food",main.tr2("The people are thirsty. The filtration station and the water points come before anything else.","Les gens sont assoiffés. La station de filtration et les points d’eau passent avant tout le reste.")])
	if sick >= 3:
		out.append(["sick",2 if sick >= 8 else 1,"health",main.tr2("%d residents are ill. A dispensary, and medicine, before it spreads.","%d habitants sont malades. Un dispensaire, et des remèdes, avant que cela ne s’étende.") % sick])
	var money: int = int(o.public_money)
	var history: Array = sim.state.economy.get("audit_history",[])
	var wages: int = int(history.back().get("public_wages_paid",0)) if not history.is_empty() else 0
	var falling: bool = history.size() >= 2 and int(history.back().get("closing",0)) < int(history[maxi(0,history.size()-7)].get("opening",0))
	if wages > 0 and money < wages*5:
		out.append(["money",3 if money < wages*2 else 2,"money",main.tr2("The treasury can pay barely a few days of wages. Raise the tax for a while, and build what our people want to buy: what they spend comes back to the Council.","Le trésor ne paie plus que quelques jours de salaires. Relevez l’impôt un temps, et construisez ce que nos habitants veulent acheter : ce qu’ils dépensent revient au Conseil.")])
	elif falling:
		out.append(["money",1,"money",main.tr2("The treasury has been sliding all week. Look at what we import, and at the buildings that cost more than they bring.","Le trésor glisse depuis une semaine. Regardez ce que nous importons, et les bâtiments qui coûtent plus qu’ils ne rapportent.")])
	var support: int = int(o.support)
	var anger: int = int(sim.state.get("revolution",{}).get("anger",0))
	if anger >= 25 or support < 40:
		var urgency: int = 3 if anger >= 50 or support < 25 else 2
		out.append(["morale",urgency,"morale",main.tr2("The people are unhappy (support %d %%). Lower the tax, give fuller rations, and keep the promises you made.","Le peuple est mécontent (soutien %d %%). Baissez l’impôt, donnez des rations plus pleines, et tenez les promesses faites.") % support])
		out.append(["order",urgency,"order",main.tr2("Discontent is growing (support %d %%). More guards in the streets would calm the troublemakers before they organise.","Le mécontentement grandit (soutien %d %%). Davantage de gardes dans les rues calmerait les agitateurs avant qu’ils ne s’organisent.") % support])
	var homeless: int = int(o.homeless)
	if homeless >= 3:
		out.append(["homes",2 if homeless >= 8 else 1,"children",main.tr2("%d of our people sleep in the street, children among them perhaps. Upgrade the housing we have, then build more.","%d des nôtres dorment dans la rue, peut-être des enfants parmi eux. Améliorez les logements existants, puis bâtissez-en d’autres.") % homeless])
	var burners: Dictionary = Simulation.Burners.ensure(sim.state)
	var mood: String = Simulation.Burners.mood(int(burners.relation))
	if not burners.demand.is_empty():
		out.append(["burners",3,"safety",main.tr2("The Burners await our answer on their tribute. Whatever we decide, our walls must be ready.","Les Brûleurs attendent notre réponse sur leur tribut. Quoi que nous décidions, nos murs doivent être prêts.")])
	elif mood in ["hostile","chaotic"]:
		out.append(["burners",3 if mood == "chaotic" else 2,"safety",main.tr2("The Burners are in a dark mood. Recruit guards, repair the gate and the towers: an assault may come.","Les Brûleurs sont d’humeur sombre. Recrutez des gardes, réparez la porte et les tours : un assaut peut venir.")])
	var army: int = Simulation.Army.soldiers(sim).size()
	if army < maxi(4,int(o.alive)/12):
		out.append(["guards",1,"defense",main.tr2("We have only %d soldiers. If a guard post is open, recruit among the unemployed.","Nous n’avons que %d soldats. Si un poste de garde est libre, recrutez parmi les chômeurs.") % army])
	var idle: int = Simulation.Army.unemployed(sim).size()
	var vacant: int = 0
	for b in sim.state.map.buildings: vacant += sim.agents.vacant_total(b)
	if vacant >= 3 and idle == 0:
		out.append(["hands",2,"open",main.tr2("%d posts are vacant and nobody is looking for work. Open the immigration for a while, then close it once the posts are filled.","%d postes sont vacants et personne ne cherche de travail. Ouvrez l’immigration un temps, puis refermez-la une fois les postes pourvus.") % vacant])
	elif idle >= 5:
		out.append(["idle",1,"build",main.tr2("%d adults have no work. A new workshop, or one more level to an existing one, would put them to use.","%d adultes n’ont pas de travail. Un nouvel atelier, ou un niveau de plus à un atelier existant, les occuperait.") % idle])
		out.append(["close",1,"closed",main.tr2("%d adults already have no work: close the gate to newcomers until we can feed and employ the ones we have.","%d adultes sont déjà sans travail : fermez la porte aux nouveaux venus tant que nous ne pouvons pas nourrir et employer ceux que nous avons.") % idle])
	var worn: int = 0
	for b in sim.state.map.buildings:
		if not b.has("site") and float(b.get("condition",100.0)) < 40.0: worn += 1
	if worn > 0:
		out.append(["worn",2 if worn >= 3 else 1,"safety",main.tr2("%d building(s) are falling apart. Spare parts for the repair workshop, before they close.","%d bâtiment(s) tombent en ruine. Des pièces pour l’atelier de réparation, avant qu’ils ne ferment.") % worn])
	var research: Dictionary = sim.state.get("research",{})
	if str(research.get("current","")) == "":
		out.append(["research",1,"knowledge",main.tr2("Our researchers have no subject. Give them one: every day without it is lost.","Nos chercheurs n’ont pas de sujet. Donnez-leur-en un : chaque jour sans sujet est perdu.")])
	elif float(research.get("points_yesterday",0.0)) < 3.0:
		out.append(["science",1,"knowledge",main.tr2("We lack knowledge. We must invest in science: a laboratory, and people to work in it.","Nous manquons de connaissances. Il faut investir dans la science : un laboratoire, et des gens pour y travailler.")])
	var running: int = sim.state.get("expeditions",{}).get("active",[]).size()
	if count_of(sim,"B20") > 0 and running == 0:
		out.append(["explore",1,"explore",main.tr2("More expeditions! We must discover new resources beyond the walls.","Plus d’expéditions ! Nous devons découvrir de nouvelles ressources au-delà des murs.")])
	if Events.has_mafia(sim):
		out.append(["mafia_for",1,"mafia",main.tr2("The underworld brings money and goods we lack. Be tolerant with them, and take your share through the levy rather than through the guards.","La pègre apporte l’argent et les biens qui nous manquent. Soyez tolérant avec elle, et prenez votre part par le prélèvement plutôt que par les gardes.")])
		out.append(["mafia_against",1,"order",main.tr2("The underworld grows in our shadow. Be strict with it and raise its levy before it buys half the bastion.","La pègre grandit dans notre ombre. Soyez strict avec elle et relevez son prélèvement avant qu’elle n’achète la moitié du bastion.")])
	# Stances: views that depend on convictions more than on the situation.
	var tax: int = sim.economy.tax_percent()
	if tax > 10:
		out.append(["tax_low",0,"tax_low",main.tr2("Lower the tax. Money must stay in people’s pockets to circulate: what they spend comes back to us anyway.","Baissez l’impôt. L’argent doit rester dans les poches pour circuler : ce que les gens dépensent nous revient de toute façon.")])
	if tax < 35:
		out.append(["tax_high",0,"tax_high",main.tr2("Raise the tax. A poor Council is a weak Council, and the walls do not pay for themselves.","Relevez l’impôt. Un Conseil pauvre est un Conseil faible, et les murs ne se paient pas tout seuls.")])
	out.append(["fate",0,"fate",main.tr2("Perhaps we should let the Bourdon carry us. Not every hour calls for a decision.","Peut-être devrions-nous laisser le Bourdon nous porter. Toutes les heures n’appellent pas une décision.")])
	out.append(["faith",0,"faith",main.tr2("Our people need something to believe in. Listen to the faiths when they ask for a place of worship.","Nos gens ont besoin de croire. Écoutez les cultes quand ils demandent un lieu de prière.")])
	out.append(["freedom",0,"freedom",main.tr2("Let people live: fewer bans, more trust. A bastion that breathes holds better.","Laissez vivre les gens : moins d’interdits, plus de confiance. Un bastion qui respire tient mieux.")])
	out.append(["children",0,"children",main.tr2("Think of the children: a school, and keep them away from the Rondes as long as we can.","Pensez aux enfants : une école, et tenez-les loin des Rondes le plus longtemps possible.")])
	out.append(["defend",0,"defense",main.tr2("All is calm, and that is precisely when one should build towers.","Tout est calme, et c’est justement quand il faut bâtir des tours.")])
	return out

# A building this councillor would like to see, if one he favours is missing.
static func wish(main, advisor: Dictionary) -> Array:
	var sim = main.sim
	for id in WISHES.get(str(advisor.leaning),[]):
		if count_of(sim,str(id)) == 0 and sim.player_may_build(str(id)):
			var label: String = main.evolution_art.name_for(str(id),1,main.language)
			return ["wish",1,"build",main.tr2("I think it would be good to build this: %s.","Je pense qu’il serait bon de construire ceci : %s.") % label]
	return []

# How much this councillor cares about a topic: his leaning, plus his traits.
static func weight(advisor: Dictionary, topic: String) -> int:
	var w: int = int(Events.LEANINGS.get(str(advisor.leaning),{}).get(topic,0))
	w += int(EXTRA.get(str(advisor.leaning),{}).get(topic,0))
	for t in advisor.get("traits",[]):
		w += int(Events.TRAITS.get(str(t),{}).get(topic,0))
	return w

# The worries this councillor would put first (at most two). A little daily variation
# keeps the same councillor from repeating himself word for word every day.
static func ranked(main, advisor: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = int((str(advisor.get("name",""))+"|"+str(main.sim.day())).hash())
	var all: Array = worries(main)
	var wanted: Array = wish(main,advisor)
	if not wanted.is_empty(): all.append(wanted)
	var scored: Array = []
	for w in all:
		var care: int = weight(advisor,str(w[2]))
		if care < 0: continue # he will not advise what he dislikes
		if int(w[1]) == 0 and care <= 0: continue
		var score: float = float(w[1])*3.0+float(care)*(1.0 if int(w[1]) > 0 else 0.7)+rng.randf()*1.2
		scored.append([score,w])
	scored.sort_custom(func(a,b): return float(a[0]) > float(b[0]))
	var out: Array = []
	for s in scored:
		if out.size() >= 2: break
		out.append(s[1])
	return out

static func lower_first(s: String) -> String:
	return s.left(1).to_lower()+s.substr(1) if s.length() > 1 else s

static func text(main, advisor: Dictionary) -> String:
	var female: bool = str(main.sim.state.get("player",{}).get("gender","male")) == "female"
	var title: String = main.tr2("Leader","dirigeante" if female else "dirigeant")
	var trust: int = int(advisor.get("trust",50))
	var top: Array = ranked(main,advisor)
	var calm: bool = top.is_empty() or int(top[0][1]) <= 1
	var lines: Array[String] = []
	if trust < 30: lines.append(main.tr2("Since you ask, Leader…","Puisque vous me le demandez, "+title+"…"))
	elif trust >= 70: lines.append(main.tr2("With pleasure, Leader. Here is how I see things.","Avec plaisir, "+title+". Voici comment je vois les choses."))
	else: lines.append(main.tr2("Here is my view, Leader.","Voici mon avis, "+title+"."))
	if calm: lines.append(main.tr2("We are doing well. Nothing is burning.","Nous nous portons bien. Rien ne brûle."))
	match str(advisor.leaning):
		"humanist": lines.append(main.tr2("I look at people before stocks.","Je regarde les gens avant les stocks."))
		"pragmatist": lines.append(main.tr2("Everything starts with the belly and the till.","Tout commence par le ventre et la caisse."))
		"military": lines.append(main.tr2("A bastion is first of all a wall that holds.","Un bastion, c’est d’abord un mur qui tient."))
		"merchant": lines.append(main.tr2("Money that moves is a bastion that lives.","L’argent qui circule, c’est un bastion qui vit."))
		"traditionalist": lines.append(main.tr2("Order and the old ways have kept us alive so far.","L’ordre et les usages nous ont gardés en vie jusqu’ici."))
		"mafia": lines.append(main.tr2("Let us be practical: some friends can help us, for a price.","Soyons pratiques : certains amis peuvent nous aider, moyennant un prix."))
		"faith": lines.append(main.tr2("Bodies are fed; souls too must be.","On nourrit les corps ; il faut aussi nourrir les âmes."))
	if top.is_empty():
		lines.append(main.tr2("I see nothing urgent. Carry on.","Je ne vois rien d’urgent. Continuez ainsi."))
	else:
		lines.append(main.tr2("First: ","D’abord : ")+lower_first(str(top[0][3])))
		if top.size() > 1: lines.append(main.tr2("Then: ","Ensuite : ")+lower_first(str(top[1][3])))
	if trust < 30: lines.append(main.tr2("Whether you listen to me is another matter.","Que vous m’écoutiez est une autre affaire."))
	return "\n\n".join(lines)
