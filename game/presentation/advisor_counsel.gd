extends RefCounted
## A councillor's general advice on the bastion (2026-12-15). Asked from Politics ->
## Council: the councillor looks at the whole bastion and says what he would do next.
## Every worry is weighed by what his leaning and traits care about, so two councillors
## facing the same bastion do not give the same advice. Pure presentation: it reads the
## state and changes nothing.

const Simulation = preload("res://simulation/simulation.gd")
const Events = preload("res://simulation/events.gd")

# [worry, urgency 0..3, topic (a key of Events.LEANINGS), advice]
static func worries(main) -> Array:
	var sim = main.sim
	var out: Array = []
	var supply: Dictionary = sim.supply_report()
	var food: float = float(supply.get("food_days",0.0))
	var water: float = float(supply.get("water_days",0.0))
	if food < 5.0:
		out.append(["food",3 if food < 3.0 else 2,"food",main.tr2("Our food will not last (%s days). Upgrade our food buildings before building new ones, and send expeditions to bring back provisions.","Nos vivres ne tiendront pas (%s jours). Améliorez nos bâtiments de vivres avant d’en bâtir d’autres, et envoyez des expéditions rapporter des provisions.") % main.management.number(food)])
	if water < 5.0:
		out.append(["water",3 if water < 3.0 else 2,"food",main.tr2("Water is running short (%s days). The filtration station and the cisterns come first.","L’eau vient à manquer (%s jours). La station de filtration et les citernes passent avant tout.") % main.management.number(water)])
	var o: Dictionary = sim.overview()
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
		out.append(["guards",1,"safety",main.tr2("We have only %d soldiers. If a guard post is open, recruit among the unemployed.","Nous n’avons que %d soldats. Si un poste de garde est libre, recrutez parmi les chômeurs.") % army])
	var idle: int = Simulation.Army.unemployed(sim).size()
	var vacant: int = 0
	for b in sim.state.map.buildings: vacant += sim.agents.vacant_total(b)
	if vacant >= 3 and idle == 0:
		out.append(["hands",2,"money",main.tr2("%d posts are vacant and nobody is looking for work. Open the immigration for a while, then close it once the posts are filled.","%d postes sont vacants et personne ne cherche de travail. Ouvrez l’immigration un temps, puis refermez-la une fois les postes pourvus.") % vacant])
	elif idle >= 5:
		out.append(["idle",1,"money",main.tr2("%d adults have no work. A new workshop, or one more level to an existing one, would put them to use.","%d adultes n’ont pas de travail. Un nouvel atelier, ou un niveau de plus à un atelier existant, les occuperait.") % idle])
	var worn: int = 0
	for b in sim.state.map.buildings:
		if not b.has("site") and float(b.get("condition",100.0)) < 40.0: worn += 1
	if worn > 0:
		out.append(["worn",2 if worn >= 3 else 1,"safety",main.tr2("%d building(s) are falling apart. Spare parts for the repair workshop, before they close.","%d bâtiment(s) tombent en ruine. Des pièces pour l’atelier de réparation, avant qu’ils ne ferment.") % worn])
	if str(sim.state.get("research",{}).get("current","")) == "":
		out.append(["research",1,"money",main.tr2("Our researchers have no subject. Give them one: every day without it is lost.","Nos chercheurs n’ont pas de sujet. Donnez-leur-en un : chaque jour sans sujet est perdu.")])
	if Events.has_mafia(sim):
		out.append(["mafia_for",1,"mafia",main.tr2("The underworld brings money and goods we lack. Be tolerant with them, and take your share through the levy rather than through the guards.","La pègre apporte l’argent et les biens qui nous manquent. Soyez tolérant avec elle, et prenez votre part par le prélèvement plutôt que par les gardes.")])
		out.append(["mafia_against",1,"order",main.tr2("The underworld grows in our shadow. Be strict with it and raise its levy before it buys half the bastion.","La pègre grandit dans notre ombre. Soyez strict avec elle et relevez son prélèvement avant qu’elle n’achète la moitié du bastion.")])
	out.append(["faith",1,"faith",main.tr2("Our people need something to believe in. Listen to the faiths when they ask for a place of worship.","Nos gens ont besoin de croire. Écoutez les cultes quand ils demandent un lieu de prière.")])
	out.append(["freedom",0,"freedom",main.tr2("Let people live: fewer bans, more trust. A bastion that breathes holds better.","Laissez vivre les gens : moins d’interdits, plus de confiance. Un bastion qui respire tient mieux.")])
	out.append(["children",0,"children",main.tr2("Think of the children: a school, and keep them away from the Rondes as long as we can.","Pensez aux enfants : une école, et tenez-les loin des Rondes le plus longtemps possible.")])
	out.append(["grow",0,"money",main.tr2("All is calm: it is the moment to invest, to upgrade a workshop or open new trade with our partners.","Tout est calme : c’est le moment d’investir, d’améliorer un atelier ou d’ouvrir de nouveaux échanges avec nos partenaires.")])
	out.append(["defend",0,"safety",main.tr2("All is calm, and that is when one should build towers.","Tout est calme, et c’est justement quand il faut bâtir des tours.")])
	return out

# How much this councillor cares about a topic: his leaning, plus his traits.
static func weight(advisor: Dictionary, topic: String) -> int:
	var w: int = int(Events.LEANINGS.get(str(advisor.leaning),{}).get(topic,0))
	for t in advisor.get("traits",[]):
		w += int(Events.TRAITS.get(str(t),{}).get(topic,0))
	return w

# The two worries this councillor would put first.
static func ranked(main, advisor: Dictionary) -> Array:
	var scored: Array = []
	for w in worries(main):
		var care: int = weight(advisor,str(w[2]))
		if care < 0: continue # he will not advise what he dislikes
		var score: float = float(w[1])*3.0+float(care)*(1.0 if int(w[1]) > 0 else 0.6)
		if int(w[1]) == 0 and care == 0: continue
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
	var lines: Array[String] = []
	if trust < 30: lines.append(main.tr2("Since you ask, Leader…","Puisque vous me le demandez, "+title+"…"))
	elif trust >= 70: lines.append(main.tr2("With pleasure, Leader. Here is how I see things.","Avec plaisir, "+title+". Voici comment je vois les choses."))
	else: lines.append(main.tr2("Here is my view, Leader.","Voici mon avis, "+title+"."))
	match str(advisor.leaning):
		"humanist": lines.append(main.tr2("I look at people before stocks.","Je regarde les gens avant les stocks."))
		"pragmatist": lines.append(main.tr2("Everything starts with the belly and the till.","Tout commence par le ventre et la caisse."))
		"military": lines.append(main.tr2("A bastion is first of all a wall that holds.","Un bastion, c’est d’abord un mur qui tient."))
		"merchant": lines.append(main.tr2("Money that moves is a bastion that lives.","L’argent qui circule, c’est un bastion qui vit."))
		"traditionalist": lines.append(main.tr2("Order and the old ways have kept us alive so far.","L’ordre et les usages nous ont gardés en vie jusqu’ici."))
		"mafia": lines.append(main.tr2("Let us be practical: some friends can help us, for a price.","Soyons pratiques : certains amis peuvent nous aider, moyennant un prix."))
		"faith": lines.append(main.tr2("Bodies are fed; souls too must be.","On nourrit les corps ; il faut aussi nourrir les âmes."))
	var top: Array = ranked(main,advisor)
	if top.is_empty():
		lines.append(main.tr2("I see nothing urgent. Carry on.","Je ne vois rien d’urgent. Continuez ainsi."))
	else:
		lines.append(main.tr2("First: ","D’abord : ")+lower_first(str(top[0][3])))
		if top.size() > 1: lines.append(main.tr2("Then: ","Ensuite : ")+lower_first(str(top[1][3])))
	if trust < 30: lines.append(main.tr2("Whether you listen to me is another matter.","Que vous m’écoutiez est une autre affaire."))
	return "\n\n".join(lines)
