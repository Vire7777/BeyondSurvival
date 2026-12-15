extends RefCounted
# The statistics screen (decision 2026-12-15), built in the Journal and in a window
# opened from the end screen: daily curves, totals of the reign, records, and a
# timeline of key moments.
const UI = preload("res://presentation/bastion_ui.gd")
const Menu = preload("res://presentation/menu_style.gd")
const Chart = preload("res://presentation/stat_chart.gd")
const Locale = preload("res://presentation/localization.gd")
const Stats = preload("res://simulation/statistics.gd")
const Society = preload("res://simulation/society.gd")
const Creatures = preload("res://encyclopedia/catalog.gd")

const SERIES := [["pop","Population","Population",Color("e3bd89"),""],["money","Treasury (tokens)","Trésor (jetons)",Color("d9c36a"),""],["support","Average support","Soutien moyen",Color("8fc58a")," %"],["food","Days of food","Jours de vivres",Color("d98b5f"),""],["water","Days of water","Jours d’eau",Color("6fa8d0"),""]]

static func t(lang: String, en: String, fr: String) -> String:
	return Locale.text(lang,en,fr)

# Builds the screen in parent; returns the parts that update_view fills.
static func build(parent: Node, lang: String) -> Dictionary:
	var refs: Dictionary = {"charts":{}}
	var columns := UI.row(parent)
	var left := UI.column(columns,1.25)
	var curves := UI.card(left,t(lang,"Day by day","Jour après jour"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",6)
	curves.add_child(grid)
	for s in SERIES:
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(box)
		UI.label(box,t(lang,str(s[1]),str(s[2])),13,Menu.MUTED)
		var chart := Chart.new()
		box.add_child(chart)
		refs.charts[str(s[0])] = chart
	var records := UI.card(left,t(lang,"Records","Records"))
	refs.records = UI.label(records,"",14)
	var right := UI.column(columns)
	var totals := UI.card(right,t(lang,"Totals of the reign","Totaux du règne"))
	refs.totals = UI.label(totals,"",14)
	var moments := UI.card(right,t(lang,"Key moments","Moments marquants"))
	refs.moments = UI.table(moments,[t(lang,"Day","Jour"),t(lang,"Moment","Moment")],230)
	refs.moments.set_column_expand_ratio(0,1)
	refs.moments.set_column_expand_ratio(1,5)
	return refs

static func update_view(refs: Dictionary, sim, lang: String) -> void:
	if refs.is_empty() or sim == null: return
	var st: Dictionary = Stats.ensure(sim.state)
	for s in SERIES:
		var key: String = str(s[0])
		refs.charts[key].set_series(st.series.map(func(x): return float(x.get(key,0))),s[3],str(s[4]))
	var r: Dictionary = st.records
	var lines: Array[String] = []
	lines.append(t(lang,"Most residents: %d (day %d).","Plus d’habitants : %d (jour %d).") % record(r,"population"))
	lines.append(t(lang,"Largest treasury: %d tokens (day %d).","Plus gros trésor : %d jetons (jour %d).") % record(r,"treasury"))
	lines.append(t(lang,"Highest support: %d %% (day %d).","Plus haut soutien : %d %% (jour %d).") % record(r,"support"))
	lines.append(t(lang,"Longest run without a death: %d days (until day %d).","Plus longue période sans un mort : %d jours (jusqu’au jour %d).") % record(r,"streak"))
	refs.records.text = "\n".join(lines)
	var reign: Dictionary = sim.reign_summary()
	var tot: Dictionary = st.totals
	var out: Array[String] = []
	out.append(t(lang,"Reign of %d days.","Règne de %d jours.") % int(reign.days))
	out.append(t(lang,"Births %d · arrivals %d · departures %d.","Naissances %d · arrivées %d · départs %d.") % [int(reign.births),int(reign.arrivals),int(reign.departures)])
	out.append(t(lang,"Deaths %d%s","Morts %d%s") % [int(reign.deaths),death_detail(st.deaths,lang)])
	out.append(t(lang,"Buildings completed %d · expeditions returned %d.","Bâtiments achevés %d · expéditions revenues %d.") % [int(reign.built),int(reign.expeditions)])
	out.append(t(lang,"Letters answered %d.","Lettres tranchées %d.") % int(tot.get("letters",0)))
	out.append(t(lang,"Elections %d (won %d) · uprisings put down %d.","Élections %d (gagnées %d) · soulèvements matés %d.") % [int(tot.get("elections",0)),int(tot.get("election_won",0))+int(tot.get("election_rigged",0)),int(reign.revolts_held)])
	out.append(t(lang,"Burner assaults %d (held %d) · tributes refused %d.","Assauts des Brûleurs %d (repoussés %d) · tributs refusés %d.") % [int(tot.get("assaults",0)),int(tot.get("assaults_held",0)),int(tot.get("tributes_refused",0))])
	out.append(t(lang,"Pacts signed %d · partners fallen %d.","Pactes signés %d · partenaires tombés %d.") % [int(tot.get("pacts",0)),int(tot.get("partners_fallen",0))])
	refs.totals.text = "\n".join(out)
	var rows: Array = []
	for i in range(st.moments.size()-1,-1,-1):
		var m: Dictionary = st.moments[i]
		rows.append([str(i),t(lang,"Day %d","Jour %d") % (int(m.day)+1),moment_text(m,lang)])
	UI.fill(refs.moments,rows)

static func record(r: Dictionary, key: String) -> Array:
	var e: Dictionary = r.get(key,{"value":0,"day":0})
	return [int(e.value),int(e.day)+1]

static func death_detail(deaths: Dictionary, lang: String) -> String:
	if deaths.is_empty(): return "."
	var keys: Array = deaths.keys()
	keys.sort_custom(func(a,b): return int(deaths[a]) > int(deaths[b]))
	var parts: Array = []
	for k in keys.slice(0,4): parts.append("%s %d" % [cause_name(str(k),lang),int(deaths[k])])
	return " ("+", ".join(parts)+")."

static func cause_name(cause: String, lang: String) -> String:
	match cause:
		"hunger": return t(lang,"hunger","faim")
		"thirst": return t(lang,"thirst","soif")
		"mixed": return t(lang,"hunger and thirst","faim et soif")
		"old_age": return t(lang,"old age","vieillesse")
		"untreated": return t(lang,"illness","maladie")
		"burner_assault": return t(lang,"Burners","Brûleurs")
		"crocheuses": return t(lang,"Crocheuses","Crocheuses")
		"revolution": return t(lang,"unrest","troubles")
		"execution": return t(lang,"executions","exécutions")
		"rondes","ronde": return t(lang,"Rondes","Rondes")
		"root_attack","root_operation","root_raid": return t(lang,"Patient Root","Racine patiente")
		"partner_siege": return t(lang,"siege abroad","siège au loin")
	return t(lang,"misfortune","malheur")

static func moment_text(m: Dictionary, lang: String) -> String:
	var d: Dictionary = m.get("data",{})
	match str(m.kind):
		"first_death": return t(lang,"First death in the bastion (%s).","Premier mort dans le bastion (%s).") % cause_name(str(d.get("cause","")),lang)
		"regime":
			var names: Dictionary = Society.data().get("regimes",{})
			var name: Dictionary = names.get(str(d.get("regime","")),{}).get("name",{})
			return t(lang,"The bastion becomes: %s.","Le bastion devient : %s.") % str(name.get(lang,name.get("en",str(d.get("regime","")))))
		"election":
			var outcome: String = str(d.get("outcome",""))
			var word: String = {"won":t(lang,"won","gagnée"),"rigged":t(lang,"rigged","truquée"),"rigged_found":t(lang,"rigged, found out","truquée, découverte"),"cancelled":t(lang,"cancelled","annulée"),"lost":t(lang,"lost","perdue")}.get(outcome,outcome)
			return t(lang,"Election: %s.","Élection : %s.") % word
		"burner_assault":
			var o: String = str(d.get("outcome",""))
			return t(lang,"Burner assault: %s.","Assaut des Brûleurs : %s.") % {"repelled":t(lang,"repelled","repoussé"),"held":t(lang,"held at great cost","tenu à grand prix"),"overrun":t(lang,"the walls fell","les murs sont tombés")}.get(o,o)
		"insurrection": return t(lang,"Insurrection: %s.","Insurrection : %s.") % (t(lang,"put down","matée") if str(d.get("outcome","")) == "held" else t(lang,"the leader fell","le dirigeant est tombé"))
		"coup": return t(lang,"A coup was attempted.","Une tentative de coup d’État.")
		"partner_fallen": return t(lang,"Fall of %s.","Chute de %s.") % str(d.get("partner",""))
		"partner_reborn": return t(lang,"%s rises again.","%s renaît.") % str(d.get("partner",""))
		"partner_siege_held": return t(lang,"%s held its siege.","%s a tenu son siège.") % str(d.get("partner",""))
		"pact_signed": return t(lang,"Full alliance with %s.","Alliance complète avec %s.") % str(d.get("partner",""))
		"scenario_won": return t(lang,"Scenario won.","Scénario gagné.")
		"creature_discovered": return t(lang,"Creature discovered: %s.","Créature découverte : %s.") % creature_name(str(d.get("creature","")),lang)
		"burner_refused": return t(lang,"The Burners' tribute is refused.","Le tribut des Brûleurs est refusé.")
		"crocheuse_raid": return t(lang,"The Crocheuses attack.","Les Crocheuses attaquent.")
		"expedition_vanished": return t(lang,"An expedition vanished.","Une expédition a disparu.")
		"root_raid": return t(lang,"Raid on the Patient Root.","Descente contre la Racine patiente.")
	return str(m.kind)

static func creature_name(id: String, lang: String) -> String:
	for c in Creatures.CREATURES:
		if str(c.id) == id: return str(c.names.get(lang,c.names.get("en",id)))
	return id
