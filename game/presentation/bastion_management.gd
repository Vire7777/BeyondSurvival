extends RefCounted

const UI = preload("res://presentation/bastion_ui.gd")
const Sim = preload("res://simulation/simulation.gd")
const Market = preload("res://simulation/external_market.gd")
const Mastery = preload("res://simulation/mastery.gd")
const Menu = preload("res://presentation/menu_style.gd")
const STOCKS := ["R06.potable","R05.portion","R05.raw","R06.raw","R07.insects","R01","R02","R03","R04","R15"]
const MATERIALS := ["R01","R02","R03","R04","R15"]
const ORGS := ["mafia","faith0","faith1","faith2","faith3"]
var main
var overview_pages: VBoxContainer
var people_pages: VBoxContainer
var building_pages: VBoxContainer
var economy_pages: VBoxContainer
var politics_pages: VBoxContainer
var journal_pages: VBoxContainer
var stats_refs: Dictionary = {}
const StatsView = preload("res://presentation/stats_view.gd")
var expedition_pages: VBoxContainer
var stock_filter := 0
var people_filter := 0
var journal_filter := 0
var catalog_filter := 0
var catalog_page := 0
var catalog_search: LineEdit
var catalog_grid: GridContainer
var catalog_page_text: Label
var catalog_previous: Button
var catalog_next: Button
var catalog_buttons: Dictionary = {}
var research_selected: String = "" # research page (2026-12-14)
var research_detail: Label
var research_summary: Label
var research_button: Button
var metrics: Dictionary = {}
var tables: Dictionary = {}
var summaries: Dictionary = {}
var actions: Dictionary = {}
var journal_facts: Dictionary = {}
var commitments: Dictionary = {}
var expedition_reports: Dictionary = {}
var expedition_destinations: Dictionary = {}
var trade_inputs: Dictionary = {}

func _init(host) -> void:
	main = host

func t(en: String, fr: String) -> String:
	return main.tr2(en,fr)

func number(value: float) -> String:
	return UI.number(value,main.language != "en")

func money(cents: int) -> String:
	return number(float(cents)/100.0)+" "+t("tokens","jetons")

func metric_row(parent: Node, entries: Array) -> void:
	var row := UI.row(parent)
	for pair in entries:
		metrics[pair[0]] = UI.metric(row,pair[1])

func values(data: Dictionary) -> void:
	for key in data:
		metrics[key].text = str(data[key])

func summaries_for(parent: Node, key: String, title: String, paper: bool = false) -> VBoxContainer:
	var card := UI.card(parent,title,paper)
	summaries[key] = UI.label(card,"",15,Color("3a2a1e") if paper else Menu.IVORY)
	return card

func summary(key: String, value: String) -> void:
	summaries[key].text = value

func table_for(parent: Node, key: String, headers: Array, height: int = 235) -> Tree:
	var table := UI.table(parent,headers,height)
	tables[key] = table
	return table

func build_overview(parent: VBoxContainer) -> void:
	overview_pages = UI.pages(parent,[t("Situation","Situation"),t("Projects and promises","Projets et promesses")])
	var situation := UI.view(overview_pages,0)
	metric_row(situation,[["water",t("Potable water","Eau potable")],["food",t("Food reserves","Réserve de vivres")],["homes",t("People housed","Habitants logés")],["jobs",t("Vacant jobs","Postes vacants")]])
	var columns := UI.row(situation)
	var left := UI.column(columns,1.35)
	var reserves := summaries_for(left,"supply",t("Reserves and production","Réserves et production"))
	UI.button(reserves,t("Open public stocks","Voir les stocks publics"),open_economy.bind(0))
	var treasury := summaries_for(left,"balance",t("Council treasury","Trésor du Conseil"))
	UI.button(treasury,t("Open the accounts","Voir les comptes"),open_economy.bind(1))
	var right := UI.column(columns)
	var decisions := summaries_for(right,"deadline",t("Decisions and deadlines","Décisions et échéances"))
	actions["tribute"] = UI.button(decisions,t("Review the tribute","Examiner le tribut"),open_politics.bind(4),true)
	UI.button(decisions,t("Projects and promises","Projets et promesses"),UI.activate.bind(overview_pages,1))
	var leader := UI.card(right,t("Your mandate","Votre mandat"),true)
	main.overview_label = UI.label(leader,"",15,Color("3a2a1e"))
	var promises := UI.view(overview_pages,1)
	var promise_columns := UI.row(promises)
	var register := UI.card(UI.column(promise_columns,1.65),t("Open commitments","Engagements en cours"))
	table_for(register,"promises",[t("Commitment","Engagement"),t("Due","Échéance"),t("Status","État")],320).item_selected.connect(refresh_promise_detail)
	var selected := summaries_for(UI.column(promise_columns),"promise",t("Selected commitment","Engagement sélectionné"),true)
	actions.promise = UI.button(selected,t("Open commitment","Ouvrir l’engagement"),open_promise,true)

func build_people(parent: VBoxContainer) -> void:
	people_pages = UI.pages(parent,[t("Residents","Habitants"),t("Housing and jobs","Logements et emplois")])
	var columns := UI.row(UI.view(people_pages,0))
	var roster := UI.card(columns,t("Resident register","Registre des habitants"))
	var filters := UI.row(roster)
	main.people_filter = LineEdit.new()
	main.people_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.people_filter.placeholder_text = t("Name or occupation","Nom ou métier")
	main.people_filter.text_changed.connect(main._filter_people)
	filters.add_child(main.people_filter)
	var filter := OptionButton.new()
	for item in [t("All residents","Tous les habitants"),t("Without work","Sans emploi"),t("Without housing","Sans logement"),t("On expeditions","En expédition"),t("Archived","Registre des absents")]:
		filter.add_item(item)
	filters.add_child(filter)
	filter.item_selected.connect(func(i: int):
		people_filter = i
		main.populate_people())
	main.people_list = table_for(roster,"people",[t("Name","Nom"),t("Age","Âge"),t("Occupation","Métier"),t("Activity","Activité")],370)
	main.people_list.set_column_expand_ratio(1,1)
	main.people_list.set_column_expand_ratio(2,2)
	main.people_list.item_selected.connect(main.choose_from_list)
	var dossier := UI.column(columns,1.25)
	summaries["person_title"] = UI.heading(dossier,t("Select a resident","Choisir un habitant"),26)
	summaries["person_status"] = UI.label(dossier,"",14,Menu.MUTED)
	metric_row(dossier,[["health",t("Health","Santé")],["satiety",t("Satiety","Satiété")],["hydration",t("Hydration","Hydratation")],["energy",t("Energy","Énergie")]])
	var links := UI.flow(dossier)
	actions["locate_person"] = UI.button(links,t("Locate","Localiser"),main.locate_resident)
	actions["person_work"] = UI.button(links,t("Open workplace","Voir le lieu de travail"),main.open_resident_work)
	main.dismiss_button = UI.button(links,t("Dismiss worker","Licencier"),main.ask_dismiss_worker)
	main.dismiss_button.modulate = UI.DANGER
	var details := UI.pages(dossier,[t("Household and work","Foyer et emploi"),t("Aspirations and finances","Aspirations et comptes"),t("Skills","Compétences")])
	main.person_label = UI.label(UI.card(UI.view(details,0)),"")
	main.person_aspirations = UI.label(UI.card(UI.view(details,1)),"")
	main.person_career = UI.label(UI.card(UI.view(details,2)),"")
	var housing := UI.view(people_pages,1)
	metric_row(housing,[["alive",t("Living residents","Habitants vivants")],["without_homes",t("Without housing","Sans logement")],["idle",t("Without work","Sans emploi")],["vacancy",t("Vacant posts","Postes vacants")]])
	var housing_columns := UI.row(housing)
	var jobs := UI.card(housing_columns,t("Vacant posts","Postes vacants"))
	table_for(jobs,"jobs",[t("Building","Bâtiment"),t("Vacant","À pourvoir")]).item_selected.connect(func(): open_selected_building("jobs"))
	var relay := summaries_for(housing_columns,"relay",t("Passeur relay","Relais des Passeurs"))
	actions["relay"] = UI.button(relay,t("Open relay controls","Ouvrir les réglages du relais"),main.open_relay,true)

func build_buildings(parent: VBoxContainer) -> Array:
	building_pages = UI.pages(parent,[t("Catalogue","Catalogue"),t("Buildings in service","Bâtiments en service"),t("Sites and clearing","Chantiers et défrichage"),t("Research","Recherche")])
	var catalogue := UI.view(building_pages,0)
	var controls := UI.row(catalogue)
	catalog_search = LineEdit.new()
	catalog_search.placeholder_text = t("Find a building","Chercher un bâtiment")
	catalog_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(catalog_search)
	catalog_search.text_changed.connect(func(_value):
		catalog_page = 0
		refresh_catalogue())
	var categories := OptionButton.new()
	for item in [t("All buildings","Tous les bâtiments"),t("Water and food","Eau et vivres"),t("Housing","Logement"),t("Workshops","Ateliers"),t("Defence","Défense"),t("Institutions","Institutions")]:
		categories.add_item(item)
	controls.add_child(categories)
	categories.item_selected.connect(func(index: int):
		catalog_filter = index
		catalog_page = 0
		refresh_catalogue())
	var catalog_columns := UI.row(catalogue)
	var left := UI.column(catalog_columns,1.65)
	catalog_grid = GridContainer.new()
	catalog_grid.columns = 3
	catalog_grid.add_theme_constant_override("h_separation",8)
	catalog_grid.add_theme_constant_override("v_separation",8)
	left.add_child(catalog_grid)
	var pager := UI.row(left)
	catalog_previous = UI.button(pager,"‹",step_catalogue.bind(-1))
	catalog_page_text = UI.label(pager,"",14,Menu.MUTED)
	catalog_next = UI.button(pager,"›",step_catalogue.bind(1))
	var catalog_detail := UI.card(UI.column(catalog_columns),t("Building blueprint","Fiche de construction"))
	var service_columns := UI.row(UI.view(building_pages,1))
	var register := UI.card(UI.column(service_columns,0.87),t("Building register","Registre des bâtiments"))
	var register_table := table_for(register,"buildings",[t("Building","Bâtiment"),t("Level","Niveau"),t("Workers","Personnel"),t("Condition","État")],300)
	register_table.set_column_expand_ratio(0,4)
	register_table.item_selected.connect(func(): open_selected_building("buildings"))
	var service := UI.column(service_columns,1.46)
	var sites_columns := UI.row(UI.view(building_pages,2))
	var sites := UI.card(UI.column(sites_columns,1.35),t("Construction and upgrades","Construction et améliorations"))
	table_for(sites,"sites",[t("Building","Bâtiment"),t("Work done","Avancement"),t("Builders","Ouvriers")],280).item_selected.connect(func(): open_selected_building("sites"))
	var clearing := UI.card(UI.column(sites_columns),t("Clear land inside the walls","Défricher dans l’enceinte"))
	# Research (2026-12-14): the tree, the technology in progress and where points come from.
	var research_columns := UI.row(UI.view(building_pages,3))
	var tree_card := UI.card(UI.column(research_columns,1.35),t("Technologies","Technologies"))
	var research_table := table_for(tree_card,"research",[t("Technology","Technologie"),t("Domain","Domaine"),t("Progress","Avancement"),t("Status","État")],330)
	research_table.set_column_expand_ratio(0,3)
	research_table.item_selected.connect(func():
		var item: TreeItem = research_table.get_selected()
		if item == null: return
		research_selected = str(item.get_metadata(0))
		update_research())
	var research_side := UI.card(UI.column(research_columns),t("Researchers","Chercheurs"))
	research_summary = UI.label(research_side,"",14)
	research_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	research_detail = UI.label(research_side,"",14,Menu.MUTED)
	research_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	research_button = UI.button(research_side,"",func():
		var sim = main.sim
		var r: Dictionary = Sim.Research.ensure(sim.state)
		if research_selected == str(r.current): sim.command_research("")
		else: sim.command_research(research_selected)
		update_research(),true)
	return [catalog_detail,service,clearing]

func research_name(id: String) -> String:
	return main.Locale.localized(Sim.Research.techs().get(id,{}).get("name",{}),main.language,id)

func update_research() -> void:
	if not is_instance_valid(research_summary): return
	var sim = main.sim
	var R = Sim.Research
	var r: Dictionary = R.ensure(sim.state)
	var techs: Dictionary = R.techs()
	var domains: Dictionary = R.content().get("domains",{})
	var rows: Array = []
	var order: Array = techs.keys()
	order.sort_custom(func(a,b):
		var ka: int = 0 if R.known(sim.state,a) else (1 if R.available(sim.state,a) else 2)
		var kb: int = 0 if R.known(sim.state,b) else (1 if R.available(sim.state,b) else 2)
		if ka != kb: return ka > kb
		return int(techs[a].cost) < int(techs[b].cost))
	for id in order:
		var tech: Dictionary = techs[id]
		var status: String
		if R.known(sim.state,id): status = t("Known","Connue")
		elif id == str(r.current): status = t("In progress","En cours")
		elif R.available(sim.state,id): status = t("Available","Disponible")
		else: status = t("Locked","Verrouillée")
		var done: String = "—" if R.known(sim.state,id) else "%d / %d" % [int(R.progress(sim.state,id)),int(tech.cost)]
		rows.append([id,research_name(id),main.Locale.localized(domains.get(str(tech.domain),{}),main.language,str(tech.domain)),done,status])
	if research_selected == "" or not techs.has(research_selected):
		research_selected = str(r.current) if str(r.current) != "" else ("" if order.is_empty() else str(order[0]))
	UI.fill(tables.research,rows,research_selected)
	# Where points come from.
	var lines: Array[String] = []
	var current: String = str(r.current)
	if current == "": lines.append(t("No research under way: choose a technology.","Aucune recherche en cours : choisissez une technologie."))
	else:
		var left: int = R.days_left(sim.state,current)
		lines.append(t("In progress: %s · %d / %d points","En cours : %s · %d / %d points") % [research_name(current),int(R.progress(sim.state,current)),int(techs[current].cost)]+("" if left < 0 else t(" · about %d day(s) left"," · environ %d jour(s) restant(s)") % left))
	lines.append(t("Points yesterday: %s","Points d’hier : %s") % number(float(r.get("points_yesterday",0.0))))
	var sources: Dictionary = r.get("sources",{})
	for bid in sources:
		lines.append("· %s : %s" % [main.building_name(str(bid)),number(float(sources[bid]))])
	if float(r.get("banked",0.0)) > 0.0:
		lines.append(t("Plans waiting for a research: %d points","Plans en attente d’une recherche : %d points") % int(r.banked))
	research_summary.text = "\n".join(lines)
	# The selected technology.
	if not techs.has(research_selected):
		research_detail.text = ""
		research_button.hide()
		return
	var tech: Dictionary = techs[research_selected]
	var needs: Array[String] = []
	for req in tech.requires:
		needs.append(research_name(str(req))+(" ✓" if R.known(sim.state,str(req)) else ""))
	var opens: Array[String] = []
	for u in tech.unlocks:
		var parts: PackedStringArray = str(u).split(":")
		var title: String = sim.catalog.label("buildings",parts[0],main.language)
		opens.append(title if parts.size() == 1 else t("%s level %s","%s niveau %s") % [title,parts[1]])
	var text: Array[String] = [research_name(research_selected),main.Locale.localized(tech.get("text",{}),main.language,""),t("Cost: %d points","Coût : %d points") % int(tech.cost),t("Opens: ","Ouvre : ")+", ".join(opens)]
	if not needs.is_empty(): text.append(t("Requires: ","Prérequis : ")+", ".join(needs))
	research_detail.text = "\n".join(text)
	research_button.visible = not R.known(sim.state,research_selected)
	research_button.disabled = not R.available(sim.state,research_selected) and research_selected != current
	research_button.text = t("Pause this research","Mettre cette recherche en pause") if research_selected == current else t("Research this","Lancer cette recherche")

func build_economy(parent: VBoxContainer) -> Array:
	economy_pages = UI.pages(parent,[t("Reserves","Réserves"),t("Treasury","Trésor"),t("External trade","Commerce extérieur")])
	var reserves := UI.view(economy_pages,0)
	var tools := UI.row(reserves)
	var filter := OptionButton.new()
	for title in [t("Essentials","Essentiels"),t("Materials","Matériaux"),t("All resources","Toutes les ressources")]:
		filter.add_item(title)
	tools.add_child(filter)
	filter.item_selected.connect(func(i: int):
		stock_filter = i
		refresh_stock_rows())
	UI.button(tools,t("Manage storage","Gérer le stockage"),main.open_storage_policy)
	var stock_columns := UI.row(reserves)
	var stocks := UI.card(UI.column(stock_columns,1.8),t("Public stocks","Stocks publics"))
	table_for(stocks,"stocks",[t("Resource","Ressource"),t("In stock","En réserve"),t("Daily inflow","Entrées hier"),t("Daily outflow","Sorties hier"),t("Days of reserve","Jours de réserve")],330).item_selected.connect(refresh_stock_detail)
	var side := UI.column(stock_columns)
	var stock_detail := summaries_for(side,"stock_detail",t("Selected resource","Ressource sélectionnée"))
	actions["water"] = UI.button(stock_detail,t("Open filtration station","Voir la station de filtration"),main.open_filtration)
	summaries_for(side,"storage",t("Shared storage","Entrepôt commun"))
	var accounts := UI.view(economy_pages,1)
	metric_row(accounts,[["public",t("Available treasury","Trésor disponible")],["inflow",t("Inflow yesterday","Entrées hier")],["outflow",t("Outflow yesterday","Sorties hier")],["net",t("Yesterday’s balance","Bilan d’hier")]])
	var account_columns := UI.row(accounts)
	table_for(UI.card(UI.column(account_columns,1.6),t("Public receipts and expenses","Recettes et dépenses publiques")),"accounts",[t("Transaction","Transaction"),t("Net flow","Flux net")],285)
	var account_side := UI.column(account_columns)
	var policy := summaries_for(account_side,"tax",t("Current policies","Politiques actuelles"))
	UI.button(policy,t("Open rations and taxation","Ouvrir les rations et l’impôt"),open_politics.bind(0))
	var loan := UI.card(account_side,t("Underworld loan","Prêt de la pègre"))
	var trade := UI.view(economy_pages,2)
	var trade_columns := UI.row(trade)
	var trade_left := UI.column(trade_columns,1.65)
	var partners := UI.card(trade_left,t("Trade partners","Bastions partenaires"))
	table_for(partners,"trade",[t("Bastion","Bastion"),t("Situation","Situation"),t("Trust","Confiance"),t("Journey","Trajet"),t("Risk","Risque"),t("Next offer","Nouvelle offre")],150)
	actions["partner"] = UI.button(partners,t("Show on the map","Voir sur la carte"),main.open_partner)
	tables.trade.item_selected.connect(refresh_trade)
	var pacts := UI.card(trade_left,t("Pacts with the selected bastion","Pactes avec le bastion sélectionné"))
	summaries["pacts"] = UI.label(pacts,"")
	var pact_row := UI.row(pacts)
	for kind in PACTS:
		actions["pact_"+kind] = UI.button(pact_row,"",toggle_pact.bind(kind))
	var offer_card := UI.card(trade_left,t("Offer of the selected bastion","Offre du bastion sélectionné"))
	table_for(offer_card,"offer",[t("Good","Bien"),t("Lots left","Lots restants"),t("Lot","Lot"),t("Price per lot","Prix du lot")],150).item_selected.connect(refresh_trade)
	var buy_row := UI.row(offer_card)
	trade_inputs["buy"] = spin(buy_row)
	actions["buy"] = UI.button(buy_row,t("Order","Commander"),buy_selected,true)
	summaries["buy"] = UI.label(offer_card,"")
	var trade_right := UI.column(trade_columns)
	var sell := UI.card(trade_right,t("Demands of the selected bastion","Demandes du bastion sélectionné"))
	table_for(sell,"demand",[t("Good","Bien"),t("Still wanted","Encore demandé"),t("Price per unit","Prix unitaire"),t("In stock","En réserve")],120).item_selected.connect(refresh_trade)
	var sell_row := UI.row(sell)
	trade_inputs["sell"] = spin(sell_row)
	actions["sell"] = UI.button(sell_row,t("Send","Envoyer"),sell_selected,true)
	summaries["sell"] = UI.label(sell,"")
	var smugglers := UI.card(trade_right,t("Smugglers","Contrebandiers"))
	trade_inputs["smuggle_good"] = choice(smugglers,Market.GOODS.keys())
	var smuggle_row := UI.row(smugglers)
	trade_inputs["smuggle"] = spin(smuggle_row)
	actions["smuggle"] = UI.button(smuggle_row,t("Buy now","Acheter tout de suite"),smuggle_selected,true)
	summaries["smuggle"] = UI.label(smugglers,"")
	var trade_policy := UI.card(trade_right,t("Automatic trade","Commerce automatique"))
	for pair in [["essentials",t("Emergency food and water","Vivres et eau d’urgence")],["retail",t("Workshop goods for the shops","Biens d’atelier pour les boutiques")],["exports",t("Surplus exports","Exportation des surplus")]]:
		var check := CheckButton.new()
		check.text = pair[1]
		check.toggled.connect(func(on: bool): main.sim.command_trade_auto(pair[0],on))
		trade_policy.add_child(check)
		trade_inputs["auto_"+pair[0]] = check
	table_for(UI.card(trade,t("Caravans on the road","Caravanes en route")),"caravans",[t("Partner","Partenaire"),t("Cargo","Cargaison"),t("Arrival","Arrivée")],170)
	return [stocks,loan,trade_policy]

func build_politics(parent: VBoxContainer) -> Array:
	politics_pages = UI.pages(parent,[t("Rations and tax","Rations et impôt"),t("Laws","Lois"),t("Council","Conseil"),t("Organizations","Organisations"),t("Burners","Brûleurs"),t("Army","Armée"),t("Intelligence","Renseignement"),t("Elections","Élections")])
	var policies := UI.row(UI.view(politics_pages,0))
	var ration := UI.card(UI.column(policies),t("Public rations","Rations publiques"))
	var tax := UI.card(UI.column(policies),t("Income tax","Impôt sur le revenu"))
	var laws := UI.row(UI.view(politics_pages,1))
	summaries_for(laws,"laws",t("Laws in force","Lois en vigueur"))
	summaries_for(laws,"identities",t("Bastion identity","Orientation du bastion"),true)
	var council := UI.row(UI.view(politics_pages,2))
	var advisors := table_for(UI.card(UI.column(council,1.65),t("Councillors","Conseillers")),"council",[t("Councillor","Conseiller"),t("Leaning","Orientation"),t("Trust","Confiance")],285)
	advisors.set_column_expand_ratio(1,2)
	advisors.item_selected.connect(refresh_councillor_detail)
	var council_side := UI.column(council)
	summaries_for(council_side,"councillor",t("Selected councillor","Conseiller sélectionné"),true)
	var council_note := UI.card(council_side,t("Consulting the Council","Consulter le Conseil"))
	UI.label(council_note,t("For eligible decisions, ask the councillors for advice or let their majority decide.","Pour les décisions éligibles, demandez l’avis des conseillers ou laissez la majorité trancher."))
	actions["councillor_advice"] = UI.button(council_note,t("Ask for their view of the bastion","Demander son avis sur le bastion"),ask_councillor_advice,true)
	var orgs := UI.row(UI.view(politics_pages,3))
	var org_controls := UI.card(UI.column(orgs,1.55),t("Underworld and public faiths","Pègre et cultes publics"))
	var projects := UI.card(UI.column(orgs),t("Project submitted to the Council","Projet soumis au Conseil"))
	var tribute := UI.row(UI.view(politics_pages,4))
	var demands := UI.card(UI.column(tribute,1.45),t("Tribute and defence","Tribut et défense"))
	var reply := summaries_for(UI.column(tribute),"tribute",t("Reply to the tribute","Répondre au tribut"))
	build_army(UI.view(politics_pages,5))
	build_intel(UI.view(politics_pages,6))
	build_elections(UI.view(politics_pages,7))
	return [ration,tax,org_controls,projects,demands,reply]

# --- Elections and advisors' demands (decision 2026-12-15) -----------------------------------

const CAMPAIGN := [
	["feast","Public feast","Fête publique","One portion of food for every adult. Everyone's opinion rises a little.","Une portion de vivres par adulte. L’opinion de tous monte un peu."],
	["tokens","Tokens for the poorest","Jetons aux plus pauvres","2 tokens to each adult in the poorer half. Their opinion rises.","2 jetons à chaque adulte de la moitié la plus pauvre. Leur opinion monte."],
	["speech","Speech","Discours","Free. Convinces some of the undecided.","Gratuit. Convainc une partie des indécis."],
	["promise_tax","Promise a lower tax","Promettre une baisse d’impôt","Everyone's opinion rises now. Once elected, you must lower the tax by 5 points within 10 days.","L’opinion de tous monte tout de suite. Une fois élu, il faudra baisser l’impôt de 5 points en 10 jours."],
	["promise_rations","Promise full rations","Promettre des rations complètes","Everyone's opinion rises now. Once elected, rations must stay full for 15 days.","L’opinion de tous monte tout de suite. Une fois élu, les rations devront rester complètes pendant 15 jours."],
	["intimidate","Send the guard to the rival's friends","Envoyer la garde chez les amis du rival","Weakens the rival, but pushes the bastion towards dictatorship, and may be found out.","Affaiblit le rival, mais pousse le bastion vers la dictature, et peut se savoir."],
]

func build_elections(page: VBoxContainer) -> void:
	var columns := UI.row(page)
	var left := UI.column(columns,1.3)
	summaries_for(left,"election",t("The next vote","Le prochain scrutin"))
	var campaign := UI.card(left,t("Campaign","Campagne"))
	summaries["campaign_note"] = UI.label(campaign,"")
	for item in CAMPAIGN:
		var row := UI.row(campaign)
		var b := UI.button(row,t(item[1],item[2]),run_campaign.bind(str(item[0])))
		b.tooltip_text = t(item[3],item[4])
		b.custom_minimum_size.x = 330
		actions["campaign_"+str(item[0])] = b
		summaries["campaign_"+str(item[0])] = UI.label(row,"",13)
	summaries_for(UI.column(columns),"demands",t("Word given to the advisors","Parole donnée aux conseillers"),true)

var campaign_message: String = ""

func run_campaign(action: String) -> void:
	if main.sim == null: return
	var result: Dictionary = main.sim.command_campaign(action)
	if result.is_empty(): return
	main.refresh(false)
	update_elections()
	if action == "intimidate":
		campaign_message = t("The guard's visit was found out: the whole bastion talks about it.","La visite de la garde s’est sue : tout le bastion en parle.") if bool(result.get("backfired",false)) else t("The rival's friends have understood. Nobody saw anything.","Les amis du rival ont compris. Personne n’a rien vu.")

func campaign_status(why: String) -> String:
	match why:
		"": return t("possible","possible")
		"no_campaign": return t("outside the campaign","hors campagne")
		"done": return t("already done","déjà fait")
		"food": return t("not enough food","pas assez de vivres")
		"money": return t("treasury too low","trésor insuffisant")
		"tax": return t("tax already minimal","impôt déjà minimal")
		"no_rival": return t("no rival","aucun rival")
		"no_guard": return t("no loyal guard","aucun garde fidèle")
	return why

func update_elections() -> void:
	var sim = main.sim
	if sim == null or not summaries.has("election"): return
	summary("election","\n".join(Sim.Elections.lines(sim,main.language)))
	var open: bool = Sim.Elections.campaigning(sim.state)
	if not open: campaign_message = ""
	summaries.campaign_note.text = campaign_message if campaign_message != "" else t("The campaign opens ten days before the vote. Each action can be taken once.","La campagne s’ouvre dix jours avant le scrutin. Chaque action ne peut être faite qu’une fois.") if not open else t("Each action can be taken once. Hover over an action to read what it does.","Chaque action ne peut être faite qu’une fois. Survolez une action pour lire son effet.")
	for item in CAMPAIGN:
		var why: String = Sim.Elections.blocked(sim,str(item[0]))
		actions["campaign_"+str(item[0])].disabled = why != ""
		summaries["campaign_"+str(item[0])].text = campaign_status(why)
	var given: Array = Sim.Demands.lines(sim,main.language)
	summary("demands",t("No word given to an advisor at the moment. Their requests arrive as letters; keeping your word raises their trust, and their followers' votes.","Aucune parole donnée à un conseiller en ce moment. Leurs demandes arrivent par lettre ; tenir parole fait monter leur confiance, et les voix de leurs partisans.") if given.is_empty() else "\n".join(given))

# --- Intelligence (decision 2026-12-14) --------------------------------------------------
# From the Council house: a daily budget per target fills a knowledge bar; the reports
# grow more detailed with it.

func intel_name(target: String) -> String:
	match target:
		"council": return t("The Council","Le Conseil")
		"dissidents": return t("Dissidents and plots","Dissidents et complots")
		"mafia": return t("The underworld","La pègre")
		"root": return t("The Patient Root","La Racine patiente")
		"burners": return t("The Burners","Les Brûleurs")
	if target.begins_with("faith"): return org_name(target)
	if target.begins_with("partner"):
		var partners: Array = Market.ensure(main.sim.state).partners
		var i: int = int(target.substr(7))
		if i < partners.size(): return str(partners[i].name)
	return target

func build_intel(page: VBoxContainer) -> void:
	var columns := UI.row(page)
	var left := UI.column(columns,1.4)
	var card := UI.card(left,t("Informants","Informateurs"))
	table_for(card,"intel",[t("Target","Cible"),t("Budget a day","Budget par jour"),t("Knowledge","Connaissance")],260).item_selected.connect(refresh_intel_report)
	var row := UI.row(card)
	var box := SpinBox.new()
	box.min_value = 0
	box.max_value = Sim.Intel.MAX_BUDGET
	box.step = 1
	box.suffix = " j"
	box.custom_minimum_size.x = 110
	row.add_child(box)
	trade_inputs["intel"] = box
	actions["intel"] = UI.button(row,t("Set the budget","Fixer le budget"),set_intel_budget,true)
	summaries["intel_cost"] = UI.label(card,"")
	var report := summaries_for(UI.column(columns),"intel_report",t("Report","Rapport"),true)
	# With full knowledge of the Patient Root, the guards can raid it: the order
	# sits under the Root's report, at the bottom right.
	var arrest_row := UI.row(report)
	arrest_row.alignment = BoxContainer.ALIGNMENT_END
	actions["root_arrest"] = UI.button(arrest_row,t("Arrest the Patient Root","Arrêter la Racine patiente"),order_root_arrest)

func set_intel_budget() -> void:
	var target := UI.selection(tables.intel)
	if target == "": return
	main.sim.command_intel_budget(target,int(trade_inputs.intel.value))
	update_intel()

func order_root_arrest() -> void:
	if main.sim == null: return
	main.sim.command_root_arrest()
	update_intel()

func update_intel() -> void:
	var sim = main.sim
	if sim == null or not tables.has("intel"): return
	var rows: Array = []
	for target in Sim.Intel.targets(sim.state):
		var k: int = Sim.Intel.knowledge(sim.state,target)
		var bar: String = "▮".repeat(int(k/10))+"▯".repeat(10-int(k/10))
		rows.append([target,intel_name(target),"%d j" % Sim.Intel.budget(sim.state,target),"%s %d %%" % [bar,k]])
	var selected := UI.selection(tables.intel)
	UI.fill(tables.intel,rows,"council" if selected == "" else selected)
	summary("intel_cost",t("Paid every day to informants among the residents: %d j. Up to %d j a target; the most detailed reports need the most. A lowered budget lets knowledge fade slowly.","Versé chaque jour à des informateurs parmi les habitants : %d j. Jusqu’à %d j par cible ; les rapports les plus détaillés demandent le maximum. Un budget réduit laisse la connaissance s’effacer lentement.") % [Sim.Intel.daily_cost(sim.state),Sim.Intel.MAX_BUDGET])
	actions.intel.disabled = sim.state.status != "active"
	actions.root_arrest.disabled = sim.state.status != "active" or not Sim.RootCult.can_arrest(sim)
	actions.root_arrest.tooltip_text = t("Needs full knowledge of the Root and soldiers at the barracks.","Demande une connaissance complète de la Racine et des soldats à la caserne.")
	refresh_intel_report()

func refresh_intel_report() -> void:
	var target := UI.selection(tables.intel)
	actions.root_arrest.visible = target == "root"
	if target == "":
		summary("intel_report",t("Select a target.","Choisissez une cible."))
		return
	if not trade_inputs.intel.has_focus(): trade_inputs.intel.set_value_no_signal(Sim.Intel.budget(main.sim.state,target))
	summary("intel_report",intel_name(target)+"\n\n"+"\n".join(Sim.Intel.report(main.sim,target,main.language)))

# What the leader knows of an advisor's trust: nothing without informants.
func advisor_trust_text(a: Dictionary) -> String:
	var k: int = Sim.Intel.knowledge(main.sim.state,"council")
	if k >= Sim.Intel.TIERS[2]: return "%d / 100" % int(a.trust)
	if k >= Sim.Intel.TIERS[1]: return Sim.Intel.trust_word(int(a.trust),main.language)
	return t("unknown","inconnue")

func build_journal(root: VBoxContainer) -> void:
	journal_pages = UI.pages(root,[t("Chronicle","Chronique"),t("Statistics","Statistiques")])
	var parent := UI.view(journal_pages,0)
	stats_refs = StatsView.build(UI.view(journal_pages,1),main.language)
	var filter := OptionButton.new()
	for caption in [t("All facts","Tous les faits"),t("Economy","Économie"),t("Population","Population"),t("Construction","Construction"),t("Expeditions","Expéditions"),t("Politics","Politiques")]:
		filter.add_item(caption)
	parent.add_child(filter)
	filter.item_selected.connect(func(i: int):
		journal_filter = i
		main.update_journal())
	var columns := UI.row(parent)
	var facts := table_for(UI.card(UI.column(columns,1.7),t("Bastion chronicle","Chronique du bastion")),"journal",[t("Date","Date"),t("Fact","Fait")],345)
	facts.set_column_expand_ratio(0,1)
	facts.set_column_expand_ratio(1,5)
	facts.item_selected.connect(refresh_journal_detail)
	var detail := summaries_for(UI.column(columns),"journal",t("Selected entry","Entrée sélectionnée"),true)
	actions.journal = UI.button(detail,t("Open related panel","Ouvrir l’écran associé"),open_journal_entry,true)

func build_diagnostics(parent: VBoxContainer) -> void:
	var sections := UI.pages(parent,[t("Simulation","Simulation"),t("Stocks","Stocks"),t("Transactions","Transactions"),t("Rendering","Rendu")])
	var simulation := UI.view(sections,0)
	metric_row(simulation,[["debug_fps","FPS"],["debug_tick",t("Last tick","Dernier tick")],["debug_paths",t("Cached routes","Trajets en cache")],["debug_transactions",t("Transactions","Transactions")]])
	var columns := UI.row(simulation)
	summaries_for(columns,"debug_state",t("Game state","État de la partie"))
	var checks := summaries_for(columns,"debug_check",t("Simulation invariants","Invariants de simulation"))
	summary("debug_check",t("Run a check to validate the current state.","Lancez une vérification de l’état actuel."))
	UI.button(checks,t("Check invariants","Vérifier les invariants"),main.check_invariants,true)
	var controls := UI.flow(simulation)
	UI.button(controls,t("Advance 1 hour","Avancer d’une heure"),main.manual_step.bind(1))
	UI.button(controls,t("Advance 1 day","Avancer d’un jour"),main.manual_step.bind(24))
	var ledger := UI.card(UI.view(sections,1),t("Stock reconciliation","Rapprochement des stocks"))
	table_for(ledger,"debug_stocks",[t("Resource","Ressource"),t("Initial","Initial"),t("Change","Variation"),t("Current","Actuel")],325)
	summaries_for(ledger,"debug_money",t("Currency","Monnaie"))
	var transactions := UI.card(UI.view(sections,2),t("Recent physical transactions","Transactions physiques récentes"))
	table_for(transactions,"debug_transactions",[t("Number","Numéro"),t("Reason","Motif"),t("Amounts","Quantités")],350)
	summaries_for(UI.view(sections,3),"debug_render",t("Rendering and caches","Rendu et caches"))

func update_diagnostics() -> void:
	var sim = main.sim
	var painter = main.map_view
	values({"debug_fps":Engine.get_frames_per_second(),"debug_tick":"%.2f ms" % sim.last_tick_ms,"debug_paths":sim.town.path_cache.size(),"debug_transactions":int(sim.state.transaction_seq)})
	summary("debug_state",t("Seed %s\nTick %d\nGodot %s\nStatic memory %.1f MB","Graine %s\nTick %d\nGodot %s\nMémoire statique %.1f Mo") % [str(sim.state.seed),int(sim.state.tick),Engine.get_version_info().string,float(Performance.get_monitor(Performance.MEMORY_STATIC))/1048576.0])
	var stock_rows: Array = []
	for key in sim.catalog.data.resources:
		stock_rows.append([key,"%s · %s" % [key,resource_name(str(key))],int(sim.state.initial_stocks[key]),int(sim.state.net_flows[key]),int(sim.state.stocks[key])])
	UI.fill(tables.debug_stocks,stock_rows)
	var current_money := 0
	for amount in sim.state.money.values():
		current_money += int(amount)
	summary("debug_money",t("Current / initial: %d / %d","Actuelle / initiale : %d / %d") % [current_money,int(sim.state.initial_money)])
	var transaction_rows: Array = []
	var transactions: Array = sim.state.transactions
	for i in range(transactions.size()-1,maxi(-1,transactions.size()-40),-1):
		var transaction: Dictionary = transactions[i]
		var deltas: Array[String] = []
		for key in transaction.delta:
			deltas.append("%s %s" % [resource_name(str(key)),quantity(str(key),int(transaction.delta[key]))])
		transaction_rows.append([transaction.id,"#%d" % int(transaction.id),transaction_name(str(transaction.reason)),", ".join(deltas)])
	UI.fill(tables.debug_transactions,transaction_rows)
	var ash = painter.ash_world
	summary("debug_render",t("Layout: %s\nGraphic Lab: %s\nRendering CPU: %.2f ms\nResidents drawn: %d / %d\nEnvironment sprites: %d\nForest stands: %d\nWall modules: %d\nGate edges: %d\nTowers: %d\nGround cache: %d builds, %d decals, %.2f ms on last build","Plan : %s\nLabo graphique : %s\nRendu CPU : %.2f ms\nHabitants dessinés : %d / %d\nÉléments d’environnement : %d\nMassifs forestiers : %d\nModules de rempart : %d\nArêtes de porte : %d\nTours : %d\nCache du sol : %d générations, %d décors, %.2f ms à la dernière génération") % [str(sim.state.map.get("layout","classic")),str(painter.lab_enabled),painter.last_paint_ms,painter.drawn_residents,sim.state.residents.size(),painter.drawn_environment,ash.forest_clusters,ash.wall_modules,ash.gate_span,ash.tower_count,ash.builds,ash.decal_count,ash.last_build_ms])

func build_expeditions(parent: VBoxContainer) -> void:
	expedition_pages = UI.pages(parent,[t("Active","En cours"),t("History","Historique")])
	for i in [0,1]:
		var columns := UI.row(UI.view(expedition_pages,i))
		var key: String = "active" if i == 0 else "reports"
		var card := UI.card(UI.column(columns,1.65),t("Active missions","Missions en cours") if i == 0 else t("Completed missions","Missions terminées"))
		table_for(card,key,[t("Mission","Mission"),t("Destination","Destination"),t("Return","Retour")],285).item_selected.connect(refresh_expedition_detail.bind(key))
		var side := UI.column(columns)
		var detail := summaries_for(side,key,t("Selected mission","Mission sélectionnée"),true)
		# Locating only makes sense once a mission is selected.
		actions["locate_"+key] = UI.button(detail,t("Locate destination","Localiser la destination"),locate_expedition.bind(key))
		actions["locate_"+key].visible = false
		# A new expedition starts from the active missions only, under their detail.
		if i == 0:
			actions["create_expedition"] = UI.button(side,t("Create expedition","Créer une expédition"),main.begin_world_contract,true)

func open_economy(page: int) -> void:
	main.open_tab(5)
	UI.activate(economy_pages,page)

func open_politics(page: int) -> void:
	main.open_tab(6)
	UI.activate(politics_pages,page)

func open_selected_building(key: String) -> void:
	var id := UI.selection(tables[key])
	if id != "":
		main.select_building(id)

func org_name(key: String) -> String:
	match key:
		"mafia": return t("Underworld","Pègre")
		"faith0": return t("The Circle","Le Cercle")
		"faith1": return t("Witnesses of the Ash","Témoins de la Cendre")
		"faith2": return t("Listeners of the Hum","Auditeurs du Bourdon")
		"faith3": return t("The Last Flame","Dernière Flamme")
		_: return key

func update_overview(data: Dictionary, supply: Dictionary) -> void:
	var sim = main.sim
	var available := 0
	var vacant := 0
	var jobs: Array = []
	for person in sim.state.residents:
		if person.alive and int(person.age) >= 18 and person.work_id == "" and person.presence == "resident":
			available += 1
	for b in sim.state.map.buildings:
		var count: int = sim.agents.vacant_total(b)
		if count > 0:
			vacant += count
			jobs.append([b.id,main.building_name(b.id),count])
	UI.fill(tables.jobs,jobs)
	var days := " "+t("d","j")
	values({
		"water":number(supply.water_days)+days,"food":number(supply.food_days)+days,
		"homes":"%d / %d" % [int(data.alive)-int(data.homeless),int(data.alive)],"jobs":vacant,
		"alive":data.alive,"without_homes":data.homeless,"idle":available,"vacancy":vacant
	})
	metrics.water.modulate = UI.WARN if float(supply.water_days) < 5.0 else Color.WHITE
	metrics.food.modulate = UI.WARN if float(supply.food_days) < 5.0 else Color.WHITE
	summary("supply",t("Water yesterday: %d L in · %d L needed per day.\nFood: %d quarters consumed · %d needed per day.","Eau hier : %d L entrés · %d L nécessaires par jour.\nVivres : %d quarts consommés · %d nécessaires par jour.") % [supply.water_made,supply.water_need,supply.meals_eaten_quarters,supply.food_need])
	summary("balance",money(sim.economy.balance("public")))
	var relay: Dictionary = sim.agents.building_for("B41")
	actions.relay.disabled = relay.is_empty()
	summary("relay",t("Build the Passeur relay to regulate arrivals and organized departures.","Construisez le relais des Passeurs pour régler les arrivées et les départs organisés.") if relay.is_empty() else t("Maximum arrivals per day: %d\nOrganized departures: %s","Arrivées par jour au plus : %d\nÉmigration organisée : %s") % [int(sim.state.get("immigration_quota",3)),t("open","ouverte") if bool(sim.state.get("emigration_open",false)) else t("closed","fermée")])
	var demand: Dictionary = Sim.Burners.ensure(sim.state).demand
	actions.tribute.visible = not demand.is_empty()
	var rows: Array = []
	commitments.clear()
	if not demand.is_empty():
		add_commitment(rows,"tribute",t("Burner tribute","Tribut des Brûleurs"),int(demand.deadline),t("Awaiting a decision","À décider"),"tribute")
	for promise in Sim.Events.ensure(sim).promises:
		var definition: String = "B23" if promise.kind == "assembly" else str(promise.get("building",""))
		var title: String = main.evolution_art.name_for(definition,1,main.language)
		add_commitment(rows,"building:"+definition,title,int(promise.deadline),t("Promised","Promis") if promise.promised else t("Requested","Demandé"),"blueprint",definition)
	# The vote, the campaign promises and the word given to the advisors.
	var el: Dictionary = Sim.Elections.ensure(sim.state)
	if Sim.Elections.campaigning(sim.state):
		add_commitment(rows,"election",t("Election","Élection"),int(el.next_vote),t("Campaign under way","Campagne en cours"),"elections")
	for i in range(el.promises.size()):
		var promise: Dictionary = el.promises[i]
		if bool(promise.get("pending",false)): continue
		var what: String = t("Campaign promise: lower tax","Promesse de campagne : baisse d’impôt") if str(promise.kind) == "promise_tax" else t("Campaign promise: full rations","Promesse de campagne : rations complètes")
		add_commitment(rows,"campaign:%d" % i,what,int(promise.deadline),t("Promised","Promis"),"elections")
	var given: Array = Sim.Demands.ensure(sim.state).open
	for i in range(given.size()):
		var adv: Dictionary = Sim.Demands.advisor(sim,str(given[i].advisor))
		add_commitment(rows,"demand:%d" % i,t("Word given to %s","Parole donnée à %s") % str(adv.get("name","")),int(given[i].deadline),t("Promised","Promis"),"elections")
	var request: Dictionary = sim.state.economy.project
	if not request.is_empty():
		var project_name: String = main.evolution_art.name_for(str(request.bid),int(request.level),main.language)
		var project_due: int = int(request.get("finish",-1)) if request.approved else int(request.get("deadline",-1))
		add_commitment(rows,"project",project_name,project_due,t("Approved","Autorisé") if request.approved else t("Awaiting a decision","À décider"),"project")
	for building in sim.state.map.buildings:
		var work: Dictionary = building.get("upgrade",building.get("site",{}))
		if not work.is_empty():
			add_commitment(rows,"site:"+str(building.id),main.building_name(building.id),-1,t("%d / %d workdays","%d / %d journées de travail") % [int(work.done),int(work.work)],"site",str(building.id))
	rows.sort_custom(func(a: Array,b: Array): return int(commitments[a[0]].deadline) < int(commitments[b[0]].deadline))
	var selected := UI.selection(tables.promises)
	UI.fill(tables.promises,rows,selected if commitments.has(selected) else ("" if rows.is_empty() else str(rows[0][0])))
	refresh_promise_detail()
	summary("deadline",t("No commitments awaiting action.","Aucun engagement en attente.") if commitments.is_empty() else t("%d open commitments.","%d engagements en cours.") % commitments.size())

func add_commitment(rows: Array, id: String, title: String, deadline: int, state: String, destination: String, target: String = "") -> void:
	var date := t("Day %d","Jour %d") % (deadline+1) if deadline >= 0 else "—"
	rows.append([id,title,date,state])
	commitments[id] = {"title":title,"date":date,"deadline":deadline if deadline >= 0 else 2147483647,"state":state,"destination":destination,"target":target}

func refresh_promise_detail() -> void:
	var row: Dictionary = commitments.get(UI.selection(tables.promises),{})
	actions.promise.visible = not row.is_empty()
	if row.is_empty():
		summary("promise",t("No current commitments.","Aucun engagement en cours."))
		return
	summary("promise",str(row.title)+"\n\n"+str(row.state)+("\n"+t("Due date: ","Échéance : ")+str(row.date) if row.date != "—" else ""))
	match str(row.destination):
		"tribute": actions.promise.text = t("Review tribute","Examiner le tribut")
		"blueprint": actions.promise.text = t("Open the blueprint","Ouvrir la fiche de construction")
		"project": actions.promise.text = t("Open the organization project","Voir le projet de l’organisation")
		"site": actions.promise.text = t("Open construction site","Voir le chantier")
		"elections": actions.promise.text = t("Open the elections","Voir les élections")

func open_promise() -> void:
	var row: Dictionary = commitments.get(UI.selection(tables.promises),{})
	match str(row.get("destination","")):
		"tribute": open_politics(4)
		"blueprint":
			main.show_tab(4)
			main.choose_blueprint(str(row.target))
		"project": open_politics(3)
		"site": main.select_building(str(row.target))
		"elections": open_politics(7)

func update_people() -> void:
	var content: Array = []
	var needle: String = main.people_filter.text.strip_edges().to_lower()
	for p in main.sim.state.residents:
		var occupation: String = main.job_label(p.occupation_id)
		if not needle.is_empty() and not (str(p.name)+" "+occupation).to_lower().contains(needle):
			continue
		match people_filter:
			1:
				if not p.alive or int(p.age) < 18 or p.work_id != "" or p.presence != "resident": continue
			2:
				if not p.alive or p.home_id != "" or p.presence != "resident": continue
			3:
				if p.presence != "expedition": continue
			4:
				if p.alive and p.presence != "departed": continue
		var activity: String = main.activity_label(str(p.activity)) if p.alive else t("Absent","Absent")
		content.append([p.id,p.name,p.age,occupation,activity])
	UI.fill(tables.people,content,main.selected_resident)

func update_person(person: Dictionary) -> void:
	var empty := person.is_empty()
	summary("person_title",t("Select a resident","Choisir un habitant") if empty else str(person.name))
	summary("person_status","" if empty else ("%d %s · %s · %s" % [int(person.age),t("years","ans"),main.job_label(person.occupation_id),main.activity_label(person.activity)]))
	for key in ["health","satiety","hydration","energy"]:
		var amount := int(person.get(key,0))
		metrics[key].text = "—" if empty else "%d %%" % amount
		metrics[key].modulate = UI.WARN if not empty and amount < 35 else Color.WHITE
	actions.locate_person.disabled = empty or not bool(person.get("alive",false)) or person.get("presence","") != "resident"
	actions.person_work.disabled = empty or str(person.get("work_id","")) == ""

func step_catalogue(offset: int) -> void:
	catalog_page += offset
	refresh_catalogue()

func catalogue_matches(id: String) -> bool:
	var category_matches: bool = true
	match catalog_filter:
		1: category_matches = id in ["B06","B07","B08","B09","B10","B39","B42"]
		2: category_matches = id in ["B02","B03","B44"]
		3: category_matches = id in ["B11","B12","B13","B14","B15","B16","B18","B19","B29","B32","B38"]
		4: category_matches = id in ["B04","B05","B21","B22"]
		5: category_matches = id not in ["B02","B03","B04","B05","B06","B07","B08","B09","B10","B11","B12","B13","B14","B15","B16","B18","B19","B21","B22","B29","B32","B38","B39","B42","B44"]
	var needle := catalog_search.text.strip_edges().to_lower()
	return category_matches and (needle == "" or (id+" "+main.evolution_art.name_for(id,1,main.language)).to_lower().contains(needle))

func refresh_catalogue() -> void:
	for child in catalog_grid.get_children():
		catalog_grid.remove_child(child)
		child.queue_free()
	catalog_buttons.clear()
	var ids: Array = main.evolution_art.entries.keys().filter(func(id): return catalogue_matches(str(id)))
	var count := maxi(1,ceili(float(ids.size())/6.0))
	catalog_page = clampi(catalog_page,0,count-1)
	catalog_previous.disabled = catalog_page == 0
	catalog_next.disabled = catalog_page >= count-1
	catalog_page_text.text = t("%d buildings · page %d / %d","%d bâtiments · page %d / %d") % [ids.size(),catalog_page+1,count]
	for option in ids.slice(catalog_page*6,(catalog_page+1)*6):
		var id := str(option)
		var tile := UI.card(catalog_grid)
		var image := TextureRect.new()
		image.texture = main.evolution_art.texture_for(id,1)
		image.custom_minimum_size = Vector2(0,91)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tile.add_child(image)
		var choice := UI.button(tile,main.evolution_art.name_for(id,1,main.language),main.choose_blueprint.bind(id))
		choice.toggle_mode = true
		choice.clip_text = true
		choice.tooltip_text = choice.text
		var need: String = Sim.Research.needed_for(id)
		if need != "" and not Sim.Research.allows(main.sim.state,id):
			image.modulate = Color(1,1,1,0.45)
			choice.tooltip_text += "\n"+t("Research needed: ","Recherche nécessaire : ")+research_name(need)
		catalog_buttons[id] = choice
	select_blueprint()

func select_blueprint() -> void:
	for id in catalog_buttons:
		catalog_buttons[id].set_pressed_no_signal(id == main.lab_type)

func update_buildings() -> void:
	var sim = main.sim
	var opened: Array = []
	var sites: Array = []
	for b in sim.state.map.buildings:
		var name: String = main.building_name(b.id)
		var assigned: int = int(sim.agents.total_jobs(b))-int(sim.agents.vacant_total(b))
		var capacity: int = sim.agents.total_jobs(b)
		var work: Dictionary = b.get("upgrade",b.get("site",{}))
		if not work.is_empty():
			sites.append([b.id,name,"%d / %d" % [int(work.done),int(work.work)],int(work.get("crew",0))])
		if not b.has("site"):
			opened.append([b.id,name,b.level,"%d / %d" % [assigned,capacity] if capacity > 0 else "—","%d %%" % int(b.get("condition",100))])
	UI.fill(tables.buildings,opened,main.selected_building)
	UI.fill(tables.sites,sites)
	select_blueprint()
	update_research()

func resource_name(id: String) -> String:
	var title: String = main.sim.catalog.label("resources",id,main.language)
	return title.get_slice(" (",0)

func quantity(id: String, raw_count: int) -> String:
	if id == Sim.FOOD or id == "R05.free":
		return number(float(raw_count)/4.0)+" "+t("portions","portions")
	if id.begins_with("R06."):
		return "%d L" % raw_count
	if id == Sim.INSECTS:
		return "%d %s" % [raw_count,t("lots","lots")]
	var unit := "u"
	if id in ["R05.raw","R08","R17","R18"]: unit = "kg"
	if id in ["R04","R19"]: unit = "L"
	if id == "R10": unit = t("doses","doses")
	return number(float(raw_count)/1000.0)+" "+unit

func refresh_stock_rows() -> void:
	var sim = main.sim
	var supply: Dictionary = sim.supply_report()
	var ids: Array = STOCKS
	if stock_filter == 1: ids = MATERIALS
	if stock_filter == 2: ids = sim.catalog.data.resources.keys()
	var content: Array = []
	var flows: Dictionary = sim.state.last_daily_flows
	var selection := UI.selection(tables.stocks)
	for id in ids:
		var flow: Dictionary = flows.get(id,{})
		var coverage: String = "—"
		if id == Sim.FOOD: coverage = number(supply.food_days)+" "+t("with raw food","avec le brut")
		if id == Sim.WATER: coverage = number(supply.water_days)
		content.append([id,resource_name(id),quantity(id,sim.ledger.amount(id)),quantity(id,int(flow.get("in",0))),quantity(id,int(flow.get("out",0))),coverage])
	UI.fill(tables.stocks,content,selection if selection in ids else str(ids[0]))
	refresh_stock_detail()

func refresh_stock_detail() -> void:
	var id := UI.selection(tables.stocks)
	var sim = main.sim
	var supply: Dictionary = sim.supply_report()
	var text := "%s\n%s" % [resource_name(id),quantity(id,sim.ledger.amount(id))] if id != "" else "—"
	if id == Sim.WATER:
		text += "\n"+t("%s days of reserve\n%d L came in yesterday · %d L needed daily.","%s jours de réserve\n%d L entrés hier · %d L nécessaires par jour.") % [number(supply.water_days),supply.water_made,supply.water_need]
	if id == Sim.FOOD:
		text += "\n"+t("%s days, counting raw food and ready meals.","%s jours, vivres bruts et repas prêts compris.") % number(supply.food_days)
	summary("stock_detail",text)
	actions.water.visible = id == Sim.WATER
	actions.water.disabled = sim.agents.building_for("B07").is_empty()

func update_economy() -> void:
	var sim = main.sim
	refresh_stock_rows()
	var capacity: int = sim.ledger.storage_capacity()
	var used: int = sim.ledger.storage_used()
	summary("storage",t("%s / %s used\nRaw water, potable water and ready meals have separate capacities.","%s / %s utilisés\nL’eau brute, l’eau potable et les repas prêts ont des capacités séparées.") % [number(used/1000.0),number(capacity/1000.0)])
	var history: Array = sim.state.economy.get("audit_history",[])
	var audit: Dictionary = {} if history.is_empty() else history.back()
	values({"public":money(sim.economy.balance("public")),"inflow":"—" if audit.is_empty() else money(int(audit.receipts)),"outflow":"—" if audit.is_empty() else money(int(audit.outflow)),"net":"—" if audit.is_empty() else money(int(audit.closing)-int(audit.opening))})
	var entries: Array = []
	for key in audit.get("public_by_reason",{}):
		if not str(key).begins_with("root_"):
			entries.append([key,transaction_name(str(key)),money(int(audit.public_by_reason[key]))])
	UI.fill(tables.accounts,entries)
	summary("tax",t("Income tax: %d %%\nPublic rations: %d %%","Impôt sur le revenu : %d %%\nRations publiques : %d %%") % [sim.economy.tax_percent(),int(sim.state.ration)*25])
	var market: Dictionary = Market.ensure(sim.state)
	var partners: Array = []
	for i in market.partners.size():
		var partner: Dictionary = market.partners[i]
		var situation: String = Sim.PartnerLife.situation(sim.state,i,Sim.Intel.knowledge(sim.state,"partner%d" % i),main.language)
		var closed: bool = Market.closed(partner)
		partners.append([i,partner.name,situation,"%d / 100" % int(partner.trust),"—" if bool(partner.get("fallen",false)) else t("%d days","%d jours") % Market.travel_days(partner),"—" if bool(partner.get("fallen",false)) else "%d %%" % Market.risk(partner),"—" if closed else t("Day %d","Jour %d") % (int(partner.next)+1)])
	UI.fill(tables.trade,partners)
	refresh_trade()
	var caravans: Array = []
	for caravan in market.caravans:
		var cargo: Array[String] = []
		for key in caravan.items:
			cargo.append(main.trade_amount(str(key),int(caravan.items[key])))
		caravans.append([str(caravan.id),str(market.partners[int(caravan.partner)].name),", ".join(cargo),t("Day %d","Jour %d") % (int(caravan.arrival)+1)])
	for shipment in sim.state.industrial_supply.pending:
		caravans.append([str(shipment.resource)+str(shipment.arrival),t("External supply","Fourniture extérieure"),quantity(str(shipment.resource),int(shipment.quantity)),t("Day %d","Jour %d") % (int(shipment.arrival)+1)])
	UI.fill(tables.caravans,caravans)

# --- Trade screen ------------------------------------------------------------------------

func spin(parent: Node) -> SpinBox:
	var box := SpinBox.new()
	box.min_value = 1
	box.max_value = 99
	box.value = 1
	box.custom_minimum_size.x = 96
	box.value_changed.connect(func(_v): refresh_trade())
	parent.add_child(box)
	return box

func choice(parent: Node, keys: Array) -> OptionButton:
	var box := OptionButton.new()
	for key in keys:
		box.add_item(str(key))
		box.set_item_metadata(box.item_count-1,str(key))
	box.item_selected.connect(func(_i): refresh_trade())
	parent.add_child(box)
	return box

func chosen(box: OptionButton) -> String:
	return str(box.get_item_metadata(box.selected)) if box.selected >= 0 else ""

func selected_partner() -> int:
	var id := UI.selection(tables.trade)
	return int(id) if id != "" else -1

func buy_selected() -> void:
	var key := UI.selection(tables.offer)
	if key == "" or selected_partner() < 0: return
	main.sim.command_trade_buy(selected_partner(),key,int(trade_inputs.buy.value))
	main.update_economy()

func sell_selected() -> void:
	if selected_partner() < 0: return
	var key := UI.selection(tables.demand)
	if key == "": return
	main.sim.command_trade_sell(selected_partner(),key,int(trade_inputs.sell.value))
	main.update_economy()

func smuggle_selected() -> void:
	main.sim.command_smuggler_buy(chosen(trade_inputs.smuggle_good),int(trade_inputs.smuggle.value))
	main.update_economy()

const PACTS := ["trade","defence","welcome","alliance"]

func pact_label(kind: String) -> String:
	match kind:
		"trade": return t("trade pact","pacte commercial")
		"defence": return t("defence pact","pacte de défense")
		"welcome": return t("welcome pact","pacte d’accueil")
		_: return t("full alliance","alliance complète")

func pact_effect(kind: String) -> String:
	match kind:
		"trade": return t("Its goods cost 10 % less and it pays 10 % more for yours. Entry fee: 30 tokens. Needs trust 50.","Ses biens coûtent 10 % de moins et il paie 10 % de plus les vôtres. Droit d’entrée : 30 jetons. Confiance 50 requise.")
		"defence": return t("It sends soldiers when the Burners attack us; we must help when it is besieged, or the pact breaks. Needs trust 60 and at least 2 soldiers.","Il envoie des soldats quand les Brûleurs nous attaquent ; nous devons l’aider quand il est assiégé, sinon le pacte se rompt. Confiance 60 et au moins 2 soldats requis.")
		"welcome": return t("Its migrants come to us first, and more of its survivors if it falls; our emigrants go to it. Needs trust 40.","Ses migrants viennent d’abord chez nous, et davantage de rescapés s’il tombe ; nos émigrants partent chez lui. Confiance 40 requise.")
		_: return t("The three pacts at once, with better prices and twice the help in battle. Needs the three pacts and trust 80.","Les trois pactes à la fois, avec de meilleurs prix et deux fois plus d’aide au combat. Les trois pactes et une confiance de 80 requis.")

func toggle_pact(kind: String) -> void:
	var index := selected_partner()
	if index < 0: return
	var partner: Dictionary = Sim.PartnerLife.partner(main.sim.state,index)
	if bool(partner.get("pacts",{}).get(kind,false)): main.sim.command_end_pact(index,kind)
	else: main.sim.command_pact(index,kind)
	main.update_economy()

func refresh_pacts(partner: Dictionary, index: int) -> void:
	var sim = main.sim
	if partner.is_empty():
		summaries.pacts.text = t("Select a bastion to see its situation and the pacts you can sign with it.","Choisissez un bastion pour voir sa situation et les pactes possibles avec lui.")
	else:
		var lines: Array[String] = []
		lines.append(t("Situation: %s.","Situation : %s.") % Sim.PartnerLife.situation(sim.state,index,Sim.Intel.knowledge(sim.state,"partner%d" % index),main.language))
		if bool(partner.get("fallen",false)):
			lines.append(t("Only ruins remain. Survivors may raise it again one day.","Il n’en reste que des ruines. Des survivants le relèveront peut-être un jour."))
		else:
			lines.append(t("Pacts in force: %s.","Pactes en vigueur : %s.") % Sim.PartnerLife.pact_names(partner,main.language))
			if int(partner.get("quarantine_until",-1)) >= 0: lines.append(t("The road is closed by our quarantine until day %d.","La route est fermée par notre quarantaine jusqu’au jour %d.") % (int(partner.quarantine_until)+1))
		summaries.pacts.text = "\n".join(lines)
	for kind in PACTS:
		var button: Button = actions["pact_"+kind]
		var signed: bool = not partner.is_empty() and bool(partner.get("pacts",{}).get(kind,false))
		button.text = (t("End the %s","Rompre le %s") if signed else t("Sign the %s","Signer le %s")) % pact_label(kind)
		if kind == "alliance": button.text = (t("End the alliance","Rompre l’alliance") if signed else t("Form the alliance","Conclure l’alliance"))
		var blocked: String = "" if partner.is_empty() else Sim.PartnerLife.pact_blocked(sim,index,kind)
		button.disabled = partner.is_empty() or sim.state.status != "active" or (not signed and blocked != "")
		var why: String = ""
		match blocked:
			"fallen": why = t("This bastion has fallen.","Ce bastion est tombé.")
			"trust": why = t("Its trust is too low.","Sa confiance est trop basse.")
			"pacts": why = t("The three pacts must be signed first.","Il faut d’abord les trois pactes.")
			"soldiers": why = t("We need at least 2 soldiers.","Il nous faut au moins 2 soldats.")
			"money": why = t("The treasury cannot pay the fee.","Le trésor ne peut pas payer le droit d’entrée.")
		button.tooltip_text = pact_effect(kind)+("" if signed or why == "" else "\n"+why)+("\n"+t("Ending it lowers its trust a little.","Le rompre baisse un peu sa confiance.") if signed else "")

func refresh_trade() -> void:
	var sim = main.sim
	if sim == null or trade_inputs.is_empty(): return
	var market: Dictionary = Market.ensure(sim.state)
	for box in [trade_inputs.smuggle_good]:
		for i in box.item_count:
			box.set_item_text(i,resource_name(str(box.get_item_metadata(i))))
	var active: bool = sim.state.status == "active"
	var post: bool = sim.trading_post_open()
	var index := selected_partner()
	var partner: Dictionary = market.partners[index] if index >= 0 and index < market.partners.size() else {}
	actions.partner.disabled = partner.is_empty()
	refresh_pacts(partner,index)
	var offers: Array = []
	if not partner.is_empty():
		for key in partner.offer:
			var o: Dictionary = partner.offer[key]
			offers.append([key,resource_name(str(key)),str(int(o.lots)),quantity(str(key),int(Market.GOODS[key].unit)),money(int(o.price))])
	UI.fill(tables.offer,offers)
	var good := UI.selection(tables.offer)
	var lots: int = int(trade_inputs.buy.value)
	var treasury: int = sim.economy.balance("public")
	if partner.is_empty():
		summaries.buy.text = t("Select a bastion, then a good.","Choisissez un bastion, puis un bien.")
	elif Market.closed(partner):
		summaries.buy.text = t("No trade with this bastion for now.","Pas de commerce avec ce bastion pour l’instant.")
	elif not post:
		summaries.buy.text = t("Trading with the partners needs an open trading post (B36).","Commercer avec les partenaires demande un comptoir (B36) ouvert.")
	elif good == "" or not partner.offer.has(good):
		summaries.buy.text = t("Select a good in the offer.","Choisissez un bien dans l’offre.")
	else:
		var price: int = int(partner.offer[good].price)
		summaries.buy.text = t("Total %s, paid now. Arrival in %d days; %d %% risk of trouble on the way.","Total %s, payé tout de suite. Arrivée dans %d jours ; %d %% de risque d’incident en route.") % [money(price*lots),Market.travel_days(partner),Market.risk(partner)]
	actions.buy.disabled = not active or not post or partner.is_empty() or good == "" or not partner.offer.has(good) or int(partner.offer.get(good,{}).get("lots",0)) <= 0 or treasury < int(partner.offer.get(good,{}).get("price",1 << 30))
	var demands: Array = []
	if not partner.is_empty():
		for key in partner.get("demand",{}):
			demands.append([key,resource_name(str(key)),"%d / %d" % [Market.demand_left(partner,str(key)),int(partner.demand[key].units)],money(Market.export_price(partner,str(key))),str(int(sim.ledger.amount(str(key))/1000))])
	UI.fill(tables.demand,demands)
	var sell_good := UI.selection(tables.demand)
	var units: int = int(trade_inputs.sell.value)
	var in_stock: int = int(sim.ledger.amount(sell_good)/1000) if sell_good != "" else 0
	var left: int = Market.demand_left(partner,sell_good) if not partner.is_empty() and sell_good != "" else 0
	if partner.is_empty():
		summaries.sell.text = t("Select a bastion first.","Choisissez d’abord un bastion.")
	elif sell_good == "":
		summaries.sell.text = t("Select a demand. Demands change with the bastion's offer. Filling a whole demand raises its trust by 5; a part, by its share.","Choisissez une demande. Les demandes changent avec l’offre du bastion. Remplir toute une demande augmente sa confiance de 5 ; une partie, de sa part.")
	else:
		summaries.sell.text = t("%d still wanted, %d in stock. %s for %d units, paid when the caravan arrives (%d days); %d %% risk of trouble on the way.","Encore %d demandés, %d en réserve. %s pour %d unités, payé à l’arrivée de la caravane (%d jours) ; %d %% de risque d’incident en route.") % [left,in_stock,money(Market.export_price(partner,sell_good)*mini(units,left)),mini(units,left),Market.travel_days(partner),Market.risk(partner)]
	actions.sell.disabled = not active or not post or partner.is_empty() or sell_good == "" or in_stock < 1 or left < 1
	var smuggle_good := chosen(trade_inputs.smuggle_good)
	var den: bool = sim.smugglers_open()
	var smuggle_price: int = Market.smuggler_lot_price(sim.state,smuggle_good)
	if not den:
		summaries.smuggle.text = t("No smugglers' den (B28) in the bastion.","Pas de comptoir des contrebandiers (B28) dans le bastion.")
	else:
		summaries.smuggle.text = t("Lot of %s: %s. Delivered at once. Total %s.","Lot de %s : %s. Livré tout de suite. Total %s.") % [quantity(smuggle_good,int(Market.GOODS[smuggle_good].unit)),money(smuggle_price),money(smuggle_price*int(trade_inputs.smuggle.value))]
	actions.smuggle.disabled = not active or not den or treasury < smuggle_price*int(trade_inputs.smuggle.value)
	for kind in ["essentials","retail","exports"]:
		var check: CheckButton = trade_inputs["auto_"+kind]
		check.set_pressed_no_signal(Market.auto_enabled(sim.state,kind))
		check.disabled = not active

func transaction_name(key: String) -> String:
	match key:
		"food": return t("Meals","Repas")
		"premium": return t("Premium meals","Repas améliorés")
		"water": return t("Water","Eau")
		"rent": return t("Rent","Loyers")
		"tax": return t("Taxes","Impôts")
		"wages": return t("Wages","Salaires")
		"construction_wage": return t("Construction wages","Salaires de chantier")
		"intel": return t("Informants","Informateurs")
		"expedition_wages": return t("Expedition pay","Rémunération d’expédition")
		"expedition_reserve": return t("Expedition reservation","Réservation d’expédition")
		"expedition_refund": return t("Expedition refund","Remboursement d’expédition")
		_: return key.replace("_"," ").capitalize()

func update_politics() -> void:
	var sim = main.sim
	var lines: Array = Sim.Events.law_lines(sim,main.language)
	lines.push_front(t("Ronde cutters: ages %d to 19.","Coupe des Rondes : de %d à 19 ans.") % Sim.Expeditions.rondes_min_age(sim.state))
	lines.push_front("\n".join(Sim.Revolution.lines(sim.state,main.language)))
	summary("laws","\n\n".join(lines))
	var identities: Array = Sim.Events.Society.lines(sim.state,main.language)
	summary("identities",t("No distinct identity has emerged yet.","Aucune identité distincte n’a encore émergé.") if identities.is_empty() else "\n\n".join(identities))
	var council: Array = []
	var texts := Sim.Events.texts()
	for a in Sim.Events.advisors(sim):
		var leaning := Sim.Events.say(texts.leanings.get(str(a.leaning),{}),main.language)
		council.append([a.id,a.name,leaning,advisor_trust_text(a)])
	var selected := UI.selection(tables.council)
	UI.fill(tables.council,council,(str(council[0][0]) if not council.is_empty() else "") if selected == "" else selected)
	refresh_councillor_detail()
	update_intel()
	update_elections()
	var b: Dictionary = Sim.Burners.ensure(sim.state)
	var relation := int(b.relation)
	var refusal := maxi(0,relation-30)
	var refusal_text := t("Refusal: %s. The next visit will be an assault.","Refus : %s. La prochaine visite sera un assaut.") if refusal < Sim.Burners.CHAOTIC else t("Refusal: %s.","Refus : %s.")
	update_army()
	summary("tribute",t("No tribute awaiting a response.","Aucun tribut en attente.") if b.demand.is_empty() else t("What each answer would make of our relation.\nComplete tribute: %s.\nPartial tribute: %s.\n","Ce que chaque réponse ferait de notre relation.\nTribut complet : %s.\nTribut incomplet : %s.\n") % [burner_word(mini(100,relation+15)),burner_word(maxi(0,relation-15))]+(refusal_text % burner_word(refusal)))

# The Burners' mood in a word: the leader never reads their relation as a figure.
func burner_word(r: int) -> String:
	match Sim.Burners.mood(r):
		"cordial": return t("cordial","cordiale")
		"tense": return t("tense","tendue")
		"hostile": return t("hostile","hostile")
	return t("chaotic","chaotique")

# --- Army ---------------------------------------------------------------------------------

func build_army(page: VBoxContainer) -> void:
	var columns := UI.row(page)
	var left := UI.column(columns,1.6)
	table_for(UI.card(left,t("Soldiers","Soldats")),"soldiers",[t("Soldier","Soldat"),t("Post","Poste"),t("Training","Entraînement"),t("Equipment","Équipement"),t("Force","Force")],250)
	var recruit := UI.card(left,t("Recruit","Recruter"))
	summaries["recruit"] = UI.label(recruit,"")
	var row := UI.row(recruit)
	trade_inputs["recruit"] = spin(row)
	actions["recruit"] = UI.button(row,t("Recruit now","Recruter tout de suite"),recruit_now,true)
	var right := UI.column(columns)
	summaries_for(right,"army",t("Strength of the bastion","Forces du bastion"))
	var militia := UI.card(right,t("Militia","Milice"))
	UI.label(militia,t("When the bastion is attacked, every able adult goes to the walls (far weaker than a soldier). The workshops stand still that day. While the order stands, opinion slowly drops: people do not like the idea of fighting without knowing how. A last resort.","Quand le bastion est attaqué, tous les adultes valides montent aux murs (bien moins forts qu’un soldat). Les ateliers s’arrêtent ce jour-là. Tant que l’ordre est donné, l’opinion baisse doucement : personne n’aime l’idée d’aller se battre sans savoir comment. Un dernier recours."))
	var check := CheckButton.new()
	check.text = t("Raise the militia in an attack","Lever la milice en cas d’attaque")
	check.toggled.connect(func(on: bool): main.sim.command_militia(on))
	militia.add_child(check)
	trade_inputs["militia"] = check
	summaries_for(right,"battle",t("Last battle","Dernière bataille"),true)

func recruit_now() -> void:
	main.sim.command_recruit(int(trade_inputs.recruit.value))
	main.refresh(false)
	update_army()

func update_army() -> void:
	var sim = main.sim
	if sim == null or not tables.has("soldiers"): return
	var Army = Sim.Army
	var kit: Dictionary = Army.equipment(sim)
	var rows: Array = []
	var ranks := [t("Recruit","Recrue"),t("Trained","Formé"),t("Seasoned","Aguerri"),t("Veteran","Vétéran"),t("Elite","Élite")]
	for p in Army.soldiers(sim):
		var gear: Array = []
		if bool(kit.get(p.id,{}).get("weapon",false)): gear.append(t("weapon","arme"))
		if bool(kit.get(p.id,{}).get("armour",false)): gear.append(t("armour","armure"))
		var post: String = sim.catalog.label("buildings",str(sim.agents.building_by_id(p.work_id).get("definition_id","")),main.language)
		rows.append([p.id,p.name,post,ranks[Mastery.rank_for(p,"guard")],", ".join(gear) if not gear.is_empty() else "—",number(snappedf(Army.soldier_force(sim,p,kit.get(p.id,{})),0.1))])
	UI.fill(tables.soldiers,rows)
	var posts: int = Army.open_posts(sim)
	var idle: int = Army.unemployed(sim).size()
	var can: int = Army.recruitable(sim)
	if posts <= 0:
		summaries.recruit.text = t("No guard post open: build or upgrade a tower, a barracks or the gate.","Aucun poste de garde libre : construisez ou améliorez une tour, une caserne ou la porte.")
	elif idle <= 0:
		summaries.recruit.text = t("%d guard posts open, but nobody is unemployed: recruits only come from the unemployed. Open immigration or free some workers.","%d postes de garde libres, mais aucun chômeur : les recrues ne viennent que des chômeurs. Ouvre l’immigration ou libère des travailleurs.") % posts
	else:
		summaries.recruit.text = t("%d guard posts open, %d unemployed: up to %d recruits.","%d postes de garde libres, %d chômeurs : jusqu’à %d recrues.") % [posts,idle,can]
	trade_inputs.recruit.max_value = maxi(1,can)
	actions.recruit.disabled = can <= 0 or sim.state.status != "active"
	var weapons: int = int(sim.ledger.amount(Army.WEAPONS)/1000)
	var armour: int = int(sim.ledger.amount(Army.ARMOUR)/1000)
	var soldiers: int = Army.soldiers(sim).size()
	var a: Dictionary = Army.ensure(sim.state)
	summary("army",t("Soldiers: %d
Armoury: %d weapons, %d armours
Fortifications: %d
Army force: %d
Defence: %d
Militia available: %d adults (force %d)","Soldats : %d
Armurerie : %d armes, %d armures
Fortifications : %d
Force de l’armée : %d
Défense : %d
Milice disponible : %d adultes (force %d)") % [soldiers,weapons,armour,Army.fortifications(sim),int(round(Army.army_force(sim))),Army.defence(sim),Army.militia_pool(sim).size(),int(round(Army.MILITIA*Army.militia_pool(sim).size()))])
	trade_inputs.militia.set_pressed_no_signal(bool(a.militia))
	trade_inputs.militia.disabled = sim.state.status != "active"
	if a.reports.is_empty():
		summary("battle",t("No battle yet.","Aucune bataille pour l’instant."))
	else:
		var r: Dictionary = a.reports.back()
		var enemy: String = t("Burners","Brûleurs") if str(r.enemy) == "burners" else t("Crocheuses","Crocheuses")
		var result: String = {"repelled":t("repelled","repoussés"),"held":t("held at great cost","contenus au prix fort"),"overrun":t("the walls fell","les murs sont tombés")}.get(str(r.outcome),"")
		summary("battle",t("Day %d · %s: %s
1. The walls: attack %d, fortifications %d, %d reach the walls.
2. The melee: %d soldiers (force %d), militia %d (force %d), defence %d.
3. The toll: %d soldiers and %d militia dead, gate and wall −%d.","Jour %d · %s : %s
1. Les murs : attaque %d, fortifications %d, %d atteignent les murs.
2. La mêlée : %d soldats (force %d), milice %d (force %d), défense %d.
3. Le bilan : %d soldats et %d miliciens morts, porte et enceinte −%d.") % [int(r.day)+1,enemy,result,int(r.attack),int(r.fortifications),int(r.reaching),int(r.soldiers),int(r.army),int(r.militia),int(r.militia_force),int(r.defence),int(r.dead_soldiers),int(r.dead_militia),int(r.damage)])

# The selected councillor's general view of the bastion and what he would do next.
func ask_councillor_advice() -> void:
	var id := UI.selection(tables.council)
	for advisor in Sim.Events.advisors(main.sim):
		if str(advisor.id) == id:
			main.show_councillor_advice(advisor)
			return

func refresh_councillor_detail() -> void:
	var id := UI.selection(tables.council)
	for advisor in Sim.Events.advisors(main.sim):
		if str(advisor.id) == id:
			summary("councillor",Sim.Events.advisor_line(advisor,main.language,advisor_trust_text(advisor)))
			actions.councillor_advice.disabled = false
			actions.councillor_advice.text = t("Ask %s for their view of the bastion","Demander à %s son avis sur le bastion") % str(advisor.name).get_slice(" ",0)
			return
	summary("councillor",t("Select a councillor.","Sélectionnez un conseiller."))
	actions.councillor_advice.disabled = true

# The end screen's "Statistics" button opens the Journal on its statistics page.
func open_stats() -> void:
	main.open_tab(2)
	UI.activate(journal_pages,1)
	StatsView.update_view(stats_refs,main.sim,main.language)

func update_journal() -> void:
	StatsView.update_view(stats_refs,main.sim,main.language)
	var history: Array = main.sim.state.history
	var content: Array = []
	journal_facts.clear()
	for i in range(history.size()-1,-1,-1):
		var entry: Dictionary = history[i]
		var kind: String = str(entry.kind)
		if journal_filter != 0 and fact_category(kind) != journal_filter:
			continue
		var id := "%d:%d" % [int(entry.tick),i]
		var caption: String = main.journal_entry(entry)
		var date := t("D%d · %02d:00","J%d · %02d:00") % [int(int(entry.tick)/24)+1,int(entry.tick)%24]
		journal_facts[id] = {"text":date+"\n\n"+caption,"kind":kind,"data":entry.data}
		content.append([id,date,caption])
	var selection := UI.selection(tables.journal)
	UI.fill(tables.journal,content,selection if journal_facts.has(selection) else ("" if content.is_empty() else str(content[0][0])))
	refresh_journal_detail()

func fact_category(kind: String) -> int:
	if kind in ["day","ration","tax","caravan","caravan_arrived","loan","storage_overflow"]: return 1
	if kind in ["start","death","birth","immigration","emigration","dismissal","immigration_quota","emigration_policy"]: return 2
	if kind.begins_with("construction") or kind.begins_with("upgrade") or kind.begins_with("clearing") or kind.begins_with("research") or kind in ["build","demolish","site_crew"]: return 3
	if kind.begins_with("expedition"): return 4
	if kind.begins_with("burner") or kind.begins_with("event") or kind.begins_with("promise") or kind in ["policy","regime","defeat"]: return 5
	return 0

func refresh_journal_detail() -> void:
	var row: Dictionary = journal_facts.get(UI.selection(tables.journal),{})
	summary("journal",str(row.get("text",t("No entry in this category.","Aucun fait dans cette catégorie."))))
	actions.journal.visible = not row.is_empty() and fact_category(str(row.kind)) > 0
	var kind := str(row.get("kind",""))
	match fact_category(kind):
		1:
			if kind == "ration" or kind == "tax":
				actions.journal.text = t("Open policies","Ouvrir les politiques")
			elif kind.begins_with("caravan"):
				actions.journal.text = t("Open caravans","Ouvrir les caravanes")
			else:
				actions.journal.text = t("Open the economy","Ouvrir l’économie")
		2: actions.journal.text = t("Open the resident register","Ouvrir le registre des habitants")
		3: actions.journal.text = t("Open the building register","Ouvrir le registre des bâtiments")
		4: actions.journal.text = t("Open expedition history","Ouvrir l’historique des expéditions")
		5: actions.journal.text = t("Open political decisions","Ouvrir les décisions politiques")

func open_journal_entry() -> void:
	var row: Dictionary = journal_facts.get(UI.selection(tables.journal),{})
	var kind := str(row.get("kind",""))
	var data: Dictionary = row.get("data",{})
	var id := str(data.get("id",""))
	match fact_category(kind):
		1:
			if kind == "ration" or kind == "tax":
				open_politics(0)
			else:
				open_economy(2 if kind.begins_with("caravan") else 0)
		2:
			if id != "" and not main.sim.agents.person(id).is_empty():
				main.select_resident(id)
			else:
				main.open_tab(1)
				UI.activate(people_pages,1 if kind in ["immigration","emigration","immigration_quota","emigration_policy"] else 0)
		3:
			if id != "" and not main.sim.agents.building_by_id(id).is_empty():
				main.select_building(id)
			else:
				main.show_tab(4)
				UI.activate(building_pages,2)
		4:
			main.open_tab(7)
			UI.activate(expedition_pages,1)
			select_expedition_report(data)
		5:
			if kind.begins_with("promise"):
				main.open_tab(0)
				UI.activate(overview_pages,1)
			else:
				open_politics(4 if kind.begins_with("burner") else (1 if kind in ["policy","regime"] else 2))

func select_expedition_report(data: Dictionary) -> void:
	for id in expedition_reports:
		if str(id).begins_with("report:") and expedition_reports[id] == data:
			UI.select(tables.reports,id)
			refresh_expedition_detail("reports")
			return

func update_expeditions() -> void:
	var data: Dictionary = main.sim.state.get("expeditions",{})
	var active: Array = []
	var finished: Array = []
	expedition_reports.clear()
	expedition_destinations.clear()
	for job in data.get("active",[]):
		var id: String = str(job.account)
		active.append([id,main.expedition_mission_name(str(job.mission)),str(job.key),"%d h" % maxi(0,int(job.due)-int(main.sim.state.tick))])
		expedition_reports[id] = job
		expedition_destinations[id] = str(job.key)
	var reports: Array = data.get("completed",[]).duplicate()
	reports.reverse()
	for i in reports.size():
		var report: Dictionary = reports[i]
		var id := "report:%s:%s:%d" % [str(report.tick),str(report.key),i]
		finished.append([id,main.expedition_mission_name(str(report.mission)),str(report.key),t("Day %d","Jour %d") % (int(int(report.tick)/24)+1)])
		expedition_reports[id] = report
		expedition_destinations[id] = str(report.key)
	for pair in [["active",active],["reports",finished]]:
		var table: Tree = tables[pair[0]]
		var selected := UI.selection(table)
		UI.fill(table,pair[1],selected if expedition_reports.has(selected) else ("" if pair[1].is_empty() else str(pair[1][0][0])))
		refresh_expedition_detail(str(pair[0]))

func refresh_expedition_detail(key: String) -> void:
	var report: Dictionary = expedition_reports.get(UI.selection(tables[key]),{})
	actions["locate_"+key].visible = not report.is_empty()
	if report.is_empty():
		summary(key,t("No mission to show.","Aucune mission à afficher."))
		return
	var lines: Array[String] = [main.expedition_mission_name(str(report.mission))+" · "+str(report.key)]
	if key == "active":
		var names: Array[String] = []
		for id in report.team:
			names.append(str(main.sim.agents.person(str(id)).get("name",id)))
		lines.append(t("Team: ","Équipe : ")+", ".join(names))
		lines.append(t("Reserved pay: ","Rémunération réservée : ")+money(main.sim.economy.balance(str(report.account))))
	else:
		lines.append(main.expedition_result(report))
		lines.append(t("Survivors: %d / %d · injuries: %d","Survivants : %d / %d · blessés : %d") % [report.get("survivors",[]).size(),report.get("team",[]).size(),report.get("injured",[]).size()])
		lines.append(t("Reserved / paid / refunded: ","Réservé / versé / remboursé : ")+"/".join([money(int(report.get("reserved",0))),money(int(report.get("paid",0))),money(int(report.get("refunded",0)))]))
		for id in report.get("loot",{}):
			lines.append(t("Loot: ","Butin : ")+Sim.Region.resource_name(str(id),main.language)+" · "+number(float(report.loot[id])))
		for id in report.get("losses",{}):
			lines.append(t("Lost to overflow: ","Excédent perdu : ")+Sim.Region.resource_name(str(id),main.language)+" · "+number(float(report.losses[id])))
	summary(key,"\n\n".join(lines))

func locate_expedition(key: String) -> void:
	var dest: String = str(expedition_destinations.get(UI.selection(tables[key]),""))
	if dest == "":
		return
	var parts := dest.split(",")
	if parts.size() == 2:
		main.open_destination(Vector2i(int(parts[0]),int(parts[1])))
