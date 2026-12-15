extends RefCounted
# Achievements (decision 2026-12-15): about thirty, kept on the player's computer across
# all games and shown on the start screen. Sandbox and scenario games unlock them, DEBUG
# games never do. A few are hidden ("???") until unlocked. The conditions read the
# reign's statistics (simulation/statistics.gd) and what earlier games discovered.
const Stats = preload("res://simulation/statistics.gd")
const Scenario = preload("res://simulation/scenario.gd")
const Creatures = preload("res://encyclopedia/catalog.gd")
const PATH := "user://achievements.cfg"

# id, category, hidden, then fr/en/es/hu names and descriptions.
const LIST := [
	["days_30","survival",false,{"fr":["Un mois de cendre","Tenir 30 jours."],"en":["A month of ash","Hold on for 30 days."],"es":["Un mes de ceniza","Resistir 30 días."],"hu":["Egy hónapnyi hamu","Kitartani 30 napig."]}],
	["days_60","survival",false,{"fr":["Deux saisons","Tenir 60 jours."],"en":["Two seasons","Hold on for 60 days."],"es":["Dos estaciones","Resistir 60 días."],"hu":["Két évszak","Kitartani 60 napig."]}],
	["days_100","survival",false,{"fr":["Cent jours","Tenir 100 jours."],"en":["A hundred days","Hold on for 100 days."],"es":["Cien días","Resistir 100 días."],"hu":["Száz nap","Kitartani 100 napig."]}],
	["streak_30","survival",false,{"fr":["Personne n'est mort","Passer 30 jours de suite sans un mort."],"en":["Nobody died","Go 30 days in a row without a death."],"es":["Nadie ha muerto","Pasar 30 días seguidos sin un muerto."],"hu":["Senki sem halt meg","30 egymást követő nap halál nélkül."]}],
	["pop_75","population",false,{"fr":["Un bastion qui grandit","Compter 75 habitants."],"en":["A growing bastion","Reach 75 residents."],"es":["Un bastión que crece","Llegar a 75 habitantes."],"hu":["Növekvő bástya","Elérni a 75 lakost."]}],
	["pop_100","population",false,{"fr":["Cent âmes","Compter 100 habitants."],"en":["A hundred souls","Reach 100 residents."],"es":["Cien almas","Llegar a 100 habitantes."],"hu":["Száz lélek","Elérni a 100 lakost."]}],
	["pop_150","population",false,{"fr":["Une ville","Compter 150 habitants."],"en":["A town","Reach 150 residents."],"es":["Una ciudad","Llegar a 150 habitantes."],"hu":["Egy város","Elérni a 150 lakost."]}],
	["births_10","population",false,{"fr":["Les enfants de la cendre","Voir naître 10 enfants."],"en":["Children of the ash","See 10 children born."],"es":["Los hijos de la ceniza","Ver nacer a 10 niños."],"hu":["A hamu gyermekei","10 gyermek születése."]}],
	["treasury_2000","economy",false,{"fr":["Coffres pleins","Réunir 2 000 jetons au trésor."],"en":["Full coffers","Gather 2,000 tokens in the treasury."],"es":["Arcas llenas","Reunir 2.000 fichas en el tesoro."],"hu":["Teli kincstár","2000 zsetont gyűjteni a kincstárban."]}],
	["built_10","economy",false,{"fr":["Bâtisseur","Achever 10 bâtiments."],"en":["Builder","Complete 10 buildings."],"es":["Constructor","Terminar 10 edificios."],"hu":["Építő","10 épületet befejezni."]}],
	["expeditions_20","economy",false,{"fr":["Au-delà des murs","Voir revenir 20 expéditions."],"en":["Beyond the walls","See 20 expeditions come back."],"es":["Más allá de las murallas","Ver volver 20 expediciones."],"hu":["A falakon túl","20 expedíció visszatérése."]}],
	["first_pact","diplomacy",false,{"fr":["Une main tendue","Signer un pacte avec un bastion partenaire."],"en":["A hand held out","Sign a pact with a partner bastion."],"es":["Una mano tendida","Firmar un pacto con un bastión socio."],"hu":["Kinyújtott kéz","Szövetséget kötni egy partnerbástyával."]}],
	["alliance","diplomacy",false,{"fr":["La Grande Alliance","Conclure une alliance complète."],"en":["The Great Alliance","Form a full alliance."],"es":["La Gran Alianza","Concluir una alianza completa."],"hu":["A Nagy Szövetség","Teljes szövetséget kötni."]}],
	["partner_saved","diplomacy",false,{"fr":["Frères d'armes","Aider un bastion assiégé qui tient bon."],"en":["Brothers in arms","Help a besieged bastion that holds."],"es":["Hermanos de armas","Ayudar a un bastión sitiado que resiste."],"hu":["Fegyvertársak","Segíteni egy ostromlott bástyát, amely kitart."]}],
	["election_won","politics",false,{"fr":["Le peuple a parlé","Gagner une élection honnête."],"en":["The people have spoken","Win an honest election."],"es":["El pueblo ha hablado","Ganar unas elecciones limpias."],"hu":["A nép szólt","Tisztességes választást nyerni."]}],
	["revolt_held","politics",false,{"fr":["L'ordre règne","Mater un soulèvement."],"en":["Order reigns","Put down an uprising."],"es":["Reina el orden","Sofocar un levantamiento."],"hu":["Rend van","Leverni egy felkelést."]}],
	["dictatorship","politics",false,{"fr":["La main de fer","Faire du bastion une dictature."],"en":["The iron hand","Make the bastion a dictatorship."],"es":["La mano de hierro","Convertir el bastión en una dictadura."],"hu":["A vasököl","Diktatúrává tenni a bástyát."]}],
	["republic","politics",false,{"fr":["La voix de tous","Faire du bastion une république."],"en":["Everyone's voice","Make the bastion a republic."],"es":["La voz de todos","Convertir el bastión en una república."],"hu":["Mindenki hangja","Köztársasággá tenni a bástyát."]}],
	["theocracy","politics",false,{"fr":["Sous le regard des cultes","Faire du bastion une théocratie."],"en":["Under the eyes of the faiths","Make the bastion a theocracy."],"es":["Bajo la mirada de los cultos","Convertir el bastión en una teocracia."],"hu":["A hitek szeme előtt","Teokráciává tenni a bástyát."]}],
	["five_identities","politics",false,{"fr":["Mille visages","Voir le bastion prendre 5 identités dans une même partie."],"en":["A thousand faces","See the bastion take 5 identities in one game."],"es":["Mil caras","Ver al bastión adoptar 5 identidades en una misma partida."],"hu":["Ezer arc","A bástya 5 identitást vesz fel egyetlen játékban."]}],
	["assault_held","war",false,{"fr":["Les murs ont tenu","Repousser un assaut des Brûleurs."],"en":["The walls held","Repel a Burner assault."],"es":["Las murallas resistieron","Rechazar un asalto de los Quemadores."],"hu":["A falak kitartottak","Visszaverni az Égetők rohamát."]}],
	["tribute_refused","war",false,{"fr":["Non.","Refuser le tribut des Brûleurs."],"en":["No.","Refuse the Burners' tribute."],"es":["No.","Negar el tributo a los Quemadores."],"hu":["Nem.","Megtagadni az Égetők sarcát."]}],
	["creatures_5","bestiary",false,{"fr":["Naturaliste","Découvrir 5 créatures (toutes parties confondues)."],"en":["Naturalist","Discover 5 creatures (across all games)."],"es":["Naturalista","Descubrir 5 criaturas (en todas las partidas)."],"hu":["Természetbúvár","5 lényt felfedezni (az összes játékban)."]}],
	["creatures_all","bestiary",false,{"fr":["Le bestiaire complet","Découvrir toutes les créatures de l'encyclopédie."],"en":["The full bestiary","Discover every creature in the encyclopedia."],"es":["El bestiario completo","Descubrir todas las criaturas de la enciclopedia."],"hu":["A teljes bestiárium","Felfedezni az enciklopédia összes lényét."]}],
	["scenario_won","scenarios",false,{"fr":["Premier défi","Gagner un scénario."],"en":["First challenge","Win a scenario."],"es":["Primer desafío","Ganar un escenario."],"hu":["Első kihívás","Megnyerni egy forgatókönyvet."]}],
	["scenario_3stars","scenarios",false,{"fr":["Trois étoiles","Gagner un scénario avec trois étoiles."],"en":["Three stars","Win a scenario with three stars."],"es":["Tres estrellas","Ganar un escenario con tres estrellas."],"hu":["Három csillag","Három csillaggal megnyerni egy forgatókönyvet."]}],
	["scenario_all","scenarios",false,{"fr":["Tous les défis","Gagner tous les scénarios."],"en":["Every challenge","Win every scenario."],"es":["Todos los desafíos","Ganar todos los escenarios."],"hu":["Minden kihívás","Megnyerni az összes forgatókönyvet."]}],
	["election_rigged","dark",true,{"fr":["Les urnes ont parlé","Truquer une élection."],"en":["The ballot boxes have spoken","Rig an election."],"es":["Las urnas han hablado","Amañar unas elecciones."],"hu":["Az urnák szóltak","Elcsalni egy választást."]}],
	["election_lost","dark",true,{"fr":["Remercié","Perdre une élection honnête."],"en":["Dismissed","Lose an honest election."],"es":["Despedido","Perder unas elecciones limpias."],"hu":["Elbocsátva","Elveszíteni egy tisztességes választást."]}],
	["rondes_young","dark",true,{"fr":["Petites mains","Garder les enfants de 10 ans à la coupe des Rondes."],"en":["Small hands","Keep ten-year-olds cutting Rondes."],"es":["Manos pequeñas","Mantener a los niños de 10 años en el corte de Rondas."],"hu":["Kis kezek","A tízéveseket a Rondák vágásánál tartani."]}],
	["offerts","dark",true,{"fr":["Les Offerts","Laisser les anciens partir comme Offerts."],"en":["The Offered","Let the elders leave as Offered."],"es":["Los Ofrecidos","Dejar que los ancianos partan como Ofrecidos."],"hu":["A Felajánlottak","Hagyni, hogy az öregek Felajánlottként távozzanak."]}],
	["segregated","dark",true,{"fr":["Les quartiers bas","Faire du bastion une ville ségréguée."],"en":["The low quarters","Make the bastion a segregated town."],"es":["Los barrios bajos","Convertir el bastión en una ciudad segregada."],"hu":["Az alsó negyedek","Szegregált várossá tenni a bástyát."]}],
	["refugees_refused","dark",true,{"fr":["Portes closes","Refuser l'entrée aux rescapés d'un bastion tombé."],"en":["Closed gates","Turn away the survivors of a fallen bastion."],"es":["Puertas cerradas","Negar la entrada a los supervivientes de un bastión caído."],"hu":["Zárt kapuk","Elutasítani egy elesett bástya túlélőit."]}],
	["burners_fed","dark",true,{"fr":["Le prix de la paix","Payer le tribut des Brûleurs."],"en":["The price of peace","Pay the Burners' tribute."],"es":["El precio de la paz","Pagar el tributo a los Quemadores."],"hu":["A béke ára","Megfizetni az Égetők sarcát."]}],
]

static func ids() -> Array:
	return LIST.map(func(a): return str(a[0]))

static func entry(id: String) -> Array:
	for a in LIST:
		if str(a[0]) == id: return a
	return []

static func text(id: String, lang: String) -> Array:
	var a: Array = entry(id)
	if a.is_empty(): return ["",""]
	var t: Dictionary = a[3]
	return t.get(lang,t.en)

static func hidden(id: String) -> bool:
	return bool(entry(id)[2]) if not entry(id).is_empty() else false

# --- On the player's computer ---------------------------------------------------------------

static func load_profile(path: String = PATH) -> Dictionary:
	var cfg := ConfigFile.new()
	var profile: Dictionary = {"unlocked":{},"scenarios_won":[],"three_stars":[]}
	if cfg.load(path) == OK:
		profile.unlocked = cfg.get_value("achievements","unlocked",{})
		profile.scenarios_won = cfg.get_value("scenarios","won",[])
		profile.three_stars = cfg.get_value("scenarios","three_stars",[])
	return profile

static func save_profile(profile: Dictionary, path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("achievements","unlocked",profile.unlocked)
	cfg.set_value("scenarios","won",profile.scenarios_won)
	cfg.set_value("scenarios","three_stars",profile.three_stars)
	cfg.save(path)

# --- Conditions ----------------------------------------------------------------------------

static func met(id: String, sim, profile: Dictionary, creatures: Array) -> bool:
	var s: Dictionary = sim.state
	var reign: Dictionary = s.get("reign",{})
	var reached: Array = Stats.ensure(s).regimes_reached
	match id:
		"days_30": return sim.day() >= 30
		"days_60": return sim.day() >= 60
		"days_100": return sim.day() >= 100
		"streak_30": return Stats.best(s,"streak") >= 30
		"pop_75": return Stats.best(s,"population") >= 75
		"pop_100": return Stats.best(s,"population") >= 100
		"pop_150": return Stats.best(s,"population") >= 150
		"births_10": return int(reign.get("births",0)) >= 10
		"treasury_2000": return Stats.best(s,"treasury") >= 2000
		"built_10": return int(reign.get("built",0)) >= 10
		"expeditions_20": return int(reign.get("expeditions",0)) >= 20
		"first_pact": return Stats.total(s,"pacts") >= 1
		"alliance": return Stats.total(s,"alliances") >= 1
		"partner_saved": return Stats.total(s,"partners_saved") >= 1
		"election_won": return Stats.total(s,"election_won") >= 1
		"election_rigged": return Stats.total(s,"election_rigged")+Stats.total(s,"election_rigged_found") >= 1
		"election_lost": return Stats.total(s,"election_lost") >= 1
		"revolt_held": return int(reign.get("revolts_held",0)) >= 1
		"dictatorship","republic","theocracy","segregated": return id in reached
		"five_identities": return reached.size() >= 5
		"assault_held": return int(reign.get("assaults_held",0)) >= 1
		"tribute_refused": return Stats.total(s,"tributes_refused") >= 1
		"creatures_5": return creatures.size()-1 >= 5
		"creatures_all":
			for c in Creatures.CREATURES:
				if not str(c.id) in creatures: return false
			return true
		"scenario_won": return not profile.scenarios_won.is_empty()
		"scenario_3stars": return not profile.three_stars.is_empty()
		"scenario_all":
			for sc in Scenario.all():
				if not str(sc.id) in profile.scenarios_won: return false
			return true
		"rondes_young": return choice(s,"rondes_children","keep")
		"offerts": return choice(s,"offerts","allow")
		"refugees_refused": return choice(s,"partner_fallen","refuse") or choice(s,"burned_bastion","refuse")
		"burners_fed": return Stats.total(s,"tributes_paid") >= 1
	return false

static func choice(state: Dictionary, event: String, option: String) -> bool:
	return bool(Stats.ensure(state).totals.get("choice_%s_%s" % [event,option],false))

# Unlocks what this game has earned (never in DEBUG) and returns the new ids.
static func check(sim, profile: Dictionary, creatures: Array) -> Array:
	if sim == null or sim.is_debug(): return []
	var sc: Dictionary = sim.state.get("scenario",{})
	if str(sc.get("result","")) == "won" and sc.has("id"):
		if not str(sc.id) in profile.scenarios_won: profile.scenarios_won.append(str(sc.id))
		if int(sc.get("stars",0)) >= 3 and not str(sc.id) in profile.three_stars: profile.three_stars.append(str(sc.id))
	var fresh: Array = []
	for id in ids():
		if profile.unlocked.has(id): continue
		if met(id,sim,profile,creatures):
			profile.unlocked[id] = Time.get_date_string_from_system()
			fresh.append(id)
	return fresh
