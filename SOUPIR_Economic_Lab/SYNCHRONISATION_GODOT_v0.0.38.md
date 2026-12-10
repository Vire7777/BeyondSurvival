# Synchronisation Economic Lab v0.7 / Godot v0.0.38

État documentaire uniquement. Le code Python et les résultats historiques restent inchangés. `careers.py` utilise THRESHOLDS=[0,10,25,50,90] pour les grades salariaux ; ne pas confondre avec la maîtrise Godot.

## Connaissances professionnelles et emploi — arbitrages du 9 décembre

[V/I] Chaque citoyen possède des connaissances indépendantes par domaine, de 0 à 100 %, conservées lors des reconversions, sans plafond du nombre de domaines. Le modèle RPG de 32 compétences hérité de The Bastion n’est pas le modèle de progression professionnelle cible ; les données historiques restent des références. Les domaines apparentés partagent leur connaissance : garde ; soins (medic/orderly) ; expéditions (scout/scavenger/rondeRunner/driver). Les autres métiers utilisent leur domaine propre. La fiche citoyen affiche uniquement les domaines non nuls, triés par connaissance, avec rang et pourcentage.

| Rang | Seuil | Jours supplémentaires | Jours cumulés | Heures cumulées | Rendement individuel [P/I] |
|---|---:|---:|---:|---:|---:|
| Débutant | 0 % | 0 | 0 | 0 | 60 % |
| Apprenti | 20 % | 10 | 10 | 80 | 80 % |
| Confirmé | 40 % | 15 | 25 | 200 | 100 % |
| Expert | 60 % | 20 | 45 | 360 | 120 % |
| Maître | 80 % | 25 | 70 | 560 | 150 % |
| Maîtrise maximale (même rang) | 100 % | 30 | 100 | 800 | 150 % |

[V/I] Progression linéaire à l’intérieur de chaque tranche, de plus en plus lente entre tranches ; une journée équivaut à huit heures effectivement travaillées, pas huit heures calendaires garanties. Absence, maladie, trajet, repos et chômage ne donnent pas d’expérience. [I] Historiques initiaux déterministes selon âge et graine : mineurs à zéro, adultes spécialistes ou généralistes. Paramètres actuels [P] : 45 % spécialistes, 1–3 domaines contre 3–6 pour les généralistes, plafond initial dépendant de l’âge. Les anciennes sauvegardes ne sont pas réinitialisées.

[V/I] Les chômeurs adultes recherchent les postes vacants selon leurs connaissances ; le plus qualifié est prioritaire, repli sur un autre domaine possible, débutants admissibles. Aucun remplacement automatique d’un salarié ni changement spontané de poste. Exemple : Davor connaît expéditions 100 %, soins 47 %, garde 14 % ; il privilégie les expéditions, accepte les soins si aucun poste d’expédition et aucun candidat plus qualifié. [I] Le moteur sélectionne globalement la meilleure paire candidat/poste, avec départage stable ; ce n’est pas un optimiseur global de toutes les affectations. Le dirigeant peut licencier manuellement, sauf lui-même ; délai de réembauche de 24 heures [P/I]. [V, différé] Une future loi de spécialisation permettra une réaffectation autonome vers les métiers les mieux maîtrisés ; modalités de remplacement, fréquence, protection des services essentiels et conséquences sociales [O]. La politique actuelle protège les emplois occupés.

[P] Harmoniser ultérieurement salaires et maîtrise : les grades salariaux historiques restent distincts et ne sont pas automatiquement remplacés par les cinq rangs. Les expéditions réelles et la formation professionnelle restent à intégrer à cette progression.

## Production, ressources et services — état v0.0.38

[I] 45 familles B01–B45, 135 configurations de niveaux, catalogue issu du Lab v0.7. Treize familles ont des recettes natives : B06/07/09/10/11/12/13/14/15/16/18/29/39. Les autres capacités sont descriptives ou relèvent de systèmes existants ; ne pas assimiler catalogue à service fonctionnel.

[V] Un bâtiment actif ne fonctionne qu’avec du personnel effectivement présent. [I] Pour la production native, les heures de présence dans le lieu de travail ouvert sont pondérées par le coefficient de maîtrise. Rendement nominal = effectif complet confirmé ; cinq débutants = 60 %, cinq maîtres = 150 %, aucun présent = 0 %. Intrants, capacité de sortie et état du bâtiment limitent la production. [V, à étendre] Appliquer la présence aux soins, commerces, sécurité et autres services ; stockage physique passif par exception. [I] B08/B38 : capacité sèche cumulable ; l’eau et les repas gardent leurs limites propres ; débordement ancien conservé, nouveaux ajouts limités. [P] unité de charge sèche uniforme provisoire. [V, différé] réduction d’usure B38 non cumulable, meilleur niveau uniquement.

[I] B06 eau brute, B07 eau potable, B09 nourriture directe 40/90/160 kg/jour au nominal, B10 repas payants, B29 repas gratuits. B12 outils par défaut, B16 fabrication par défaut. [V, différé] répartition outils/armes/armures à 100 %, réparation véhicules, entretien réel conditionné aux pièces B15, approvisionnement extérieur et fouilles, quotas de cantine. [O] Réconcilier kg de nourriture, portions et consommation journalière ; stocks initiaux, conversion des unités et capacités à équilibrer. L’ancien stock insectes est conservé uniquement pour compatibilité. Les ressources R17–R20 et distinctions eau brute/potable/mycélium suivent les arbitrages du 8 décembre ; ne pas revenir aux seules 16 catégories historiques.

## Travail restant
Porter la maîtrise indépendante, les heures de présence, historiques et matching des postes dans le Lab ou établir un export commun ; conserver les grilles salariales tant que leur harmonisation n’est pas validée. Comparer recettes, capacités, unités et conditions initiales ; reproduire les benchmarks 60/120/250 à J50/J180/J365 sur plusieurs graines. Les 30 simulations historiques v0.7 ne prouvent pas la stabilité de Godot.


## Addendum actif — v0.0.39 (9 décembre 2026)

[I] Entretien journalier des 45 familles et trois niveaux, pièces R15 réelles et main-d’œuvre B15 présente, priorité aux bâtiments vitaux ; état du bâti pondère les recettes. Forge B12 : répartition outils/armes/armures totalisant 100 %, selon les recettes Lab. Achats industriels limités, payés et différés de deux jours, avec réserve salariale essentielle et cargaisons persistantes ; désactivation des nouvelles commandes par le dirigeant. Voir `RELEASE_REPORT_v0.0.39.md` pour règles techniques et paramètres provisoires (50/50 atelier, vitesse d'entretien, stock extérieur, prix). Ne pas assimiler production, état et capacité théorique à la disponibilité de tous les services. Réparations B16, équipements/usure B38, expéditions et véritables échanges régionaux restent différés.

QA : 73/73 tests principaux et six smoke réussis. Diagnostic sans intervention : neuf départs (50/75/100 habitants, trois graines) s'effondrent entre J15 et J20, aux mêmes dates que v0.0.38, sans import industriel réel. Pas d'équilibrage long validé. Prochaine tranche proposée : rendre le démarrage économiquement jouable avec stratégie de construction active, vérifier accès à eau/nourriture/stockage et financement, puis équipements et réparations. Ne pas imposer des bâtiments de départ supplémentaires sans arbitrage du créateur.

Le catalogue Lab est la source des coûts R15 et recettes B12 ; le fonctionnement du Lab Python reste distinct (entretien sans atelier réel, commerce différent). Pas de mise à jour des résultats du Lab ni de modification Python dans cette version.


## Arbitrage actif v0.0.42 (prioritaire sur les valeurs historiques)
# v0.0.42 — Viabilité, candidat
Décisions : stockage sec commun fixe 500 unités, eau et portions séparées ; bâtiments initiaux N1 sauf logements populaires ; aucun B08/B15 initial. Répartition des meilleures compétences adultes 30/35/20/10/5, arrondi par plus forts restes, priorité aux ménages hauts existants. Recettes de repas à 0,5 kg. Capacités N1 B07 200 L/j, B10 120 repas/j (provisoires). Les expéditions restent un modèle expérimental Python, non implémentées dans le jeu. Mobilité sociale et qualité des repas restent à implémenter.
## Validation
20 tests Python réussis, dont 4 nouveaux. 360 simulations ciblées (10 graines, 3 horizons, 3 rendements, 4 configurations démographiques). Le module viability_v042.py lit les capacités du catalogue de production natif. Hypothèses : rendement constant 85,5 %, retours tous les 3 jours, 250 unités de stocks secs autres, 50 kg de nourriture initiale, 100 repas, 200 L, croissance exogène optionnelle de 0,1 personne/j. Aucun coût, recrutement, usure, mortalité ou pénurie d'intrants simulé ; ce n'est pas une validation économique intégrale. Le laboratoire historique reste inchangé. Pas de test Godot demandé. Les capacités et textes historiques de catalogue hors production restent à réconcilier.


## Arbitrage actif v0.0.44 — économie monétaire
# v0.0.44 — Lab monétaire expérimental
[V] Méthode 2 prioritaire : salaires payés par Conseil, mafia ou religions selon propriétaire ; pas d'employeurs privés indépendants. Méthode 1 de repli : création des salaires. Transactions locales conservatrices ; entrées par immigration, exportations et découvertes ; sorties par importations, tributs, émigration et approvisionnement mafieux. Naissances sans création monétaire. Construction locale redistributive.
[V] Bois : marché officiel 3, import clandestin 2, revente 6. Client ménage : marge mafia 4 en permissif, 2 en restreint et 2 au Conseil. Client Conseil : marge 4 dans les deux politiques. Sortie extérieure à l'achat du stock uniquement. Pas de vente sans stock ou liquidités.
[I Lab] monetary_v044.py et viability_v044.py : comptes Conseil, ménages, mafia, religion, séquestre ; contrôle journalier de conservation, recettes publiques des deux quartiers et repas premium, impôt expérimental 15 %, dons, exportations alimentaires à demande limitée, immigration et découvertes, imports et tributs, stock clandestin. Mode fermé sans immigration ni flux extérieurs. Mode mint comparatif crée les salaires ordinaires uniquement. Base 50 habitants, Conseil 500 (extrapolation de 1000/100), patrimoine aléatoire 3–17 par résident, sans modulation par rang pour cette tranche. Activation mafieuse de stress : transfert initial expérimental 30 du Conseil. Les dons ne financent pas encore de personnel religieux ; pas de salariés mafieux dans ce modèle ciblé. Le marché officiel à 3 est une référence de conception, pas un marché du bois simulé. Achats clandestins probabilistes, pas encore déclenchés par une pénurie réelle. Les imports industriels ajoutent du stock agrégé, sans utilisation industrielle. Pas de construction, émigration, mortalité, héritage, ni commerce régional complet. Les impayés sont cumulés, pas encore des créances remboursables. Aucun portage Godot.
[QA] 27 tests Python réussis, 900 simulations (10 graines, 3 horizons, 3 cibles alimentaires, 2 options de croissance, 5 configurations monétaires). Conservation vérifiée chaque jour. En normal 60 kg, sans croissance ni mafia, circulaire ouvert : trésorerie moyenne J50/J180/J365 272/51,8/45,4 ; salaires impayés cumulés 94,1/9145/30114,8. Fermé : masse constante moyenne 1014,6. Mint : masse J365 62851, impayés ordinaires zéro. Pas de validation de viabilité complète. Prochaine priorité : budget des ménages, salaires/avantages, recettes et débouchés, coûts de construction, organisations autonomes. Aucun test Godot.

## Addendum v0.0.45 — aspirations (prototype Lab)
Décisions validées : besoins primaires > secondaires > rêves; objectif de consommation de 70 % du revenu, épargne mobilisable pour les besoins secondaires puis les aspirations. Traits multiples pondérés (2–4 par adulte), patrimoine et usure, aspirations renouvelables. Expert : recherche de logement haut et préférence alimentaire supérieure, sous contraintes de budget et de disponibilité. Aucun achat fictif. Économie fermée ou ouverte uniquement; création salariale exclue des nouveaux benchmarks.
Implémentation expérimentale : aspirations_v045.py et viability_v045.py. Les offres initiales se limitent aux suppléments alimentaires et dons, ainsi qu'aux transferts entre ménages. Les biens absents bloquent les besoins et aspirations; les stocks, prix et recettes de qualité détaillés restent à développer. Durées d'usure provisoires 60/90/180 jours. Le seuil 70 % est une cible, non une garantie; les achats de rêves peuvent dépasser ce seuil en utilisant le patrimoine. Pas de portage Godot.
720 simulations Python, 10 graines, J50/J180/J365, scénarios 40/60/80 et croissance optionnelle. Conservation monétaire vérifiée quotidiennement. Le manque de biens secondaires bloque les aspirations à long terme.

### v0.0.46
Prototype Python aspirations_v046 / viability_v046 : tirage local/general, patience 3-7 jours eligibles, opinion du dirigeant. Pas de synchronisation du code Godot a ce stade. Les rangs sont derives de l'XP simplifiee du Lab, non de la connaissance native. Les offres restent limitees aux services du prototype v045.


## v0.0.47 — Approvisionnement expérimental (Lab)
Stocks initiaux inclus dans les 500 unités communes : 12 outils, 16 vêtements, 6 meubles. Vente publique sur stock, puis contrebande si disponible et abordable. Réapprovisionnement extérieur tous les 7 jours, limité par la trésorerie, la capacité et un plafond par produit. Aucun réapprovisionnement extérieur en économie fermée. Prix expérimentaux : outil 10 (achat 5), vêtement 8 (achat 4), meuble 16 (achat 8), relique 30 (achat 15). Contrebande : prix double, coût extérieur respectif 3/2/5/10, prélèvement de la moitié de la marge brute pour achats citoyens en politique restreinte. Conservation monétaire vérifiée quotidiennement. Pas de production manufacturière locale ni chantier dans ce prototype ; marché public abstrait sans B19 obligatoire, importations instantanées au jour de caravane. Stock initial gratuit en tant que patrimoine initial, pas de création ultérieure de monnaie. Les prix et plafonds sont provisoires. Aucun portage Godot.


## Addendum v0.0.48 — décisions prioritaires
- Construction : uniquement ressources, aucun prélèvement forfaitaire en jetons aux trois niveaux pour le moment. Les coûts monétaires des niveaux supérieurs restent ouverts. Cette règle remplace les anciennes colonnes de frais de chantier.
- Consommation : objectif obligatoire de 70 % du revenu effectivement reçu, impôts compris, avec tentatives répétées sur les offres réelles. Toute impossibilité est mesurée, jamais compensée par une vente fictive. Les besoins secondaires bloquent les rêves mais pas les achats courants accessibles.
- Lab : économie circulaire fermée et ouverte uniquement. Audit quotidien et contrôle de conservation. Prototype actif B12/B11 : coûts matériels, embauche et production locale simplifiée. Pas de portage Godot.
- Paramètres expérimentaux : B12 25 bois/30 métal/35 pierre (GDD), B11 25/10/10 (proposition), construction instantanée, production nominale sans simulation de chantier ni usure. B11 produit un vêtement tous les deux jours ; B12 consomme 2 métal et 0,5 carburant par outil. Stocks initiaux matériels expérimentaux 75 bois, 65 métal, 60 pierre, 50 carburant.
- Limites : objectif de consommation mesuré au niveau du foyer, offre finie, repas premium encore plafonnés, pas de production de mobilier, pas de validation à long terme.

## Addendum v0.0.49a — décisions régionales
Une case est exclusivement normale ou spéciale. Scout: découverte et petite récolte; récolte sur case normale connue; fouille sur case spéciale connue. Priorités de ressources, reliquat réaffecté; stocks indépendants, régénération lente des renouvelables. Rapports datés vieillissants, estimations qualitatives uniquement, symbole discret si épuisée. Durée aller/retour et danger estimés. Commerce officiel uniquement avec B36; immigration spontanée 0–3/j, patrimoine moyen 10 jetons, rangs 30/35/20/10/5%, sans-abris si logements pleins. Benchmarks ouverts uniquement. Voir RELEASE_REPORT_v0.0.49a.md pour la distinction entre prototype livré et travaux restants.

## v0.0.49b — tranche Lab intégrée
Économie ouverte uniquement. Le B36 est absent au départ : aucune importation/exportation officielle. Immigration naturelle uniforme 0–3 adultes/jour, patrimoine 3–17 jetons, rangs 30/35/20/10/5. Logement populaire 50 places, haut 12; sans-abri sans loyer. Contrats régionaux avec réserve de rémunération, paiement au retour, une mission simultanée (limitation prototype), capacité 20 unités/personne, durée arrondie au jour. Scouts 10% de capacité. Stocks par case et régénération du module 49a. Pas de frais monétaires fictifs de préparation. Les matériaux bois/métal/pierre/carburant, nourriture, outils/vêtements et jetons sont raccordés; autres ressources comptées comme non modélisées, pas intégrées. Les cartes Python et Godot ne sont pas identiques. Les dangers ne produisent pas encore de blessures. Pas de construction de logements ni de B36 par le dirigeant expérimental; immigration adulte sans mortalité ni naissances; la stratégie de récolte est heuristique et les capacités vitales restent fixes. Godot inchangé dans cette tranche; portage et interface persistante à faire.

## v0.0.49c — Persistance régionale Godot (candidat)
La génération hexagonale existante est déplacée dans region_resources.gd et partagée avec la présentation. Les 217 cases ont des stocks persistants, un rapport séparé et une date de visite. Les sauvegardes anciennes sans région sont initialisées à partir de leur graine. Régénération quotidienne selon les coefficients du Lab. La fiche affiche les estimations textuelles, le danger rapporté et le trajet aller-retour indicatif (3 h par case et par sens), sans barres ni quantités exactes. Un symbole × indique un rapport d’épuisement encore pertinent. Les contrats, le retour des missions et l’immigration Godot restent à raccorder : aucun nouveau rapport ne peut encore être produit par une mission native. Aucun test Godot exécuté. Six tests Python régionaux existants réussis ; ils ne valident pas le portage GDScript.

## v0.0.49d — Contrats natifs (candidat)
Clic droit sur une case hors bastion : scout, ou récolte/fouille selon le type connu. Sélection multiple par boutons, équipe 1–6, budget réservé en centimes et versé au retour. Sélection automatique parmi adultes disponibles sans emploi ou employés B20, hors dirigeant. Un lancement quotidien par niveau B20; missions simultanées possibles. Durée provisoire 6 h par distance hexagonale aller-retour + 4/8/12 h selon mission. Récolte provisoire 20 unités par participant, scout 10 %, priorités 80/20 avec report du solde. Les stocks régionaux diminuent seulement des quantités acceptées au retour; les jetons proviennent du compte extérieur. Missions sauvegardées dans state.expeditions; absence du travail et des repas locaux pendant la mission. Pas encore de candidatures autonomes, provisions de voyage, blessures, rendement selon équipement ou affichage de liste des missions. Importations essentielles bloquées sans B36; loyers hauts reversés au Conseil. Aucun test Godot exécuté. Les six tests régionaux Python existants passent, sans valider le portage natif.

## v0.0.49e — Immigration naturelle
Godot : arrivée de 0 à 3 adultes par jour en bac à sable, graine déterministe par jour, foyers individuels, compétences 30/35/20/10/5, patrimoine 3–17 + rang − 1 jetons (rang indexé à zéro). Transfert depuis le compte extérieur, sans création globale. Les arrivants entrent par la porte et utilisent le recrutement et la réconciliation des logements existants. Sans logement, ils restent dehors et leur satisfaction résidentielle baisse. Le Lab reprend la formule de patrimoine et 48 places populaires pour le départ à 50. B41 non requis ; politiques migratoires et mobilité volontaire des foyers aisés non livrées. Godot non exécuté.


## v0.0.49f — Contrats calculés
Le budget libre est remplacé par effectif (1–6), rang scout privilégié, type et destination. Seuls les adultes disponibles du B20 et les sans-abris sans emploi sont éligibles. Le tarif dépend du rang réel, du danger rapporté et du type, jamais de la distance. Recommandation: équipe la moins chère atteignant 75 % de réussite si disponible. Réserve au départ, paiement au retour; en Godot les morts ne sont pas payés. Rendement de référence 75 % de capacité en cas de réussite, scout 10 % de ce rendement. Priorités conservées. Formules expérimentales; la rentabilité par valeur des ressources n'est pas encore calibrée. Lab: rang général utilisé comme proxy, une mission simultanée, pas de mortalité; Godot: risque expérimental de décès de 20 % par membre lors d'un échec. Pas de test Godot. Tests Python 15/15; 20 simulations ouvertes J30/J50, sans B36.


# v0.0.49g — Contrats et rentabilité (candidat)

- B20 : bouton de création, passage à la carte mondiale, sélection de destination au clic gauche ; bouton mondial et raccourci clic droit conservé. Formulaire modal après sélection, non panneau permanent. Affichage du coût, de la chance, du danger rapporté, de la durée et de la valeur estimée du butin. Aucun chiffre exact de réserve affiché.
- Catalogue partagé expedition_values.json : valeurs de référence provisoires (pas de recettes monétaires garanties). Rémunération expérimentale ceil((2+rang)*(1+danger*0.1)*facteur mission). Distance exclue du tarif.
- Recommandation : équipe disponible, chance >=75%, valeur du chargement à 75% strictement supérieure au coût pour récolte/fouille. Estimation limitée au dernier rapport, priorité 80/20 et réaffectation. Scout exempt. Si aucune équipe admissible, avertissement et choix manuel possible. Eau/lac peuvent ne pas être rentables même à stock plein. Ne garantit pas une marge en moyenne après échecs, ni après stockage/vente.
- Lab : 540 combinaisons terrain/rang/effectif, tests ciblés 18 réussis. Aucun benchmark macro ni test Godot. Le Lab conserve ses approximations précédentes (une mission simultanée, absence de mortalité). Valeurs à calibrer davantage.


## v0.0.49k — Terrains brûlés
Les cases brûlées sont pauvres : Burned Plains = 5 bois, 40 pierre ; Burned Forest = 60 bois, 10 Rondes. Aucun nouveau type de ressource ajouté. Régénération : 10 % du coefficient ordinaire, appliqué à la capacité réduite ; pierre non renouvelable. Danger inchangé. Les estimations Godot utilisent une référence cinq fois supérieure à la capacité brûlée afin de ne pas afficher une petite réserve intacte comme abondante. Les anciennes sauvegardes sont plafonnées une seule fois, sans recréer de ressources ni rafraîchir la date des rapports. Le filtre de rentabilité existant reste applicable ; aucune garantie de rentabilité pour ces terrains. Tests Python ciblés : 17 réussis ; pas de benchmark global ni de test Godot.


## v0.0.49l — Recrutement des expéditions (arbitrage remplaçant v0.0.49f)
Tous les adultes sans emploi sont éligibles, logés ou non, ainsi que les explorateurs employés au B20. Godot conserve les exclusions : dirigeant, mineurs, morts, absents, santé inférieure à 60, employés ailleurs. Maximum six et disponibilité réelle; aucune condition de logement. Le panneau affiche le vivier total, les professionnels, les sans-emploi et la taille maximale. Le Lab conserve ses approximations de population et une mission simultanée.


### v0.0.49m — Disponibilité immédiate des explorateurs
Le lancement réserve immédiatement les participants. Le vivier exclut à la fois les citoyens absents et tous les identifiants des missions actives. Les participants ne sont plus dessinés dans le bastion et leur ancien trajet est effacé. Le HUD est rafraîchi dès validation, même en pause. Le retour des survivants rétablit leur présence; les décès ne libèrent pas de candidat vivant. Pas de modification des tarifs. Le départ est représenté par une disparition immédiate, sans animation de marche vers la porte. Validation statique uniquement côté Godot.

## v0.0.49n — Résolution des expéditions (candidat)
Six résultats : exceptionnelle, réussite, partielle, faible, échec, catastrophe. Le seuil annoncé de réussite couvre les deux premiers. Les probabilités de blessures et décès sont distinctes du remplissage et modulées par le danger réel. Blessure : -25 santé. Expérience exploration des survivants : 4/8/12 heures selon scout/récolte/fouille. Paiement des survivants, remboursement du reliquat. Les découvertes restent limitées aux stocks existants (jetons et équipements inclus); pas de nouveau catalogue de reliques ou plans. Tarifs inchangés. Le benchmark isolé utilise 500 viviers par terrain et stratégie, rangs 30/35/20/10/5, cases intactes; la stratégie prudente ne part pas sans recommandation. Valeur brute théorique, pas recettes. Les zones brûlées restent parfois rentables malgré leurs faibles réserves; épuisement longitudinal à tester. Le Lab reste journalier, une mission simultanée; décès retirés du vivier mais pas encore de la consommation démographique, blessures sans récupération modélisée. Pas de validation Godot ni de benchmark global de viabilité.


## Addendum v0.0.49o — corrections longitudinales du Lab
- Les décès en expédition retirent le résident du foyer, de la population, des emplois et des aspirations. Identifiants monotones, sans réutilisation. Le patrimoine du dernier membre est transféré à un autre foyer (héritier provisoire), ou au Conseil en dernier recours.
- Convalescence expérimentale : +1 santé/jour hors mission, seuil de disponibilité 60. Les morts ne récupèrent pas.
- Production vitale calculée sur les postes réellement occupés, santé et présence; remplacement des postes vitaux vacants au retour des missions.
- Tests d'épuisement des zones brûlées et de non-recommandation sur stock vide. Aucun changement de tarif ni de catalogue de butin.
- 60 simulations ouvertes, 10 graines, J30/J50/J180, avec/sans industrie expérimentale; pas de commerce officiel sans B36. Résultats dans results_v049o.csv.
- Limites : une mission simultanée dans le Lab, mortalité alimentaire non simulée, production industrielle simplifiée, pas de nouveaux plans ou reliques, pas de test Godot. Le dirigeant actif ne construit pas encore de logements ou de nouvelles infrastructures vitales.


## Addendum v0.0.49p — consommation et stockage
Les besoins sont traités par priorité, mais une indisponibilité ne bloque pas les achats suivants. Le seuil de 70 % des revenus reste obligatoire comme objectif de tentatives, sans vente fictive. Le Lab mesure les écarts au niveau du foyer. Les repas et l’eau sont attribués par foyer dans la limite de l’offre; une pénurie réduit l’opinion. Le stockage commun est calculé à partir des stocks réels; la transformation précède l’écrêtement de la nourriture brute. Les retours alimentent les stocks de matériaux, les marchandises, l’eau brute ou la trésorerie; les surplus non admis sont comptabilisés séparément. Tribut de 20 jetons tous les 30 jours maintenu si payable. Tests en économie ouverte exclusivement. Le Lab reste un prototype: certaines ressources conservées ne disposent pas encore de recettes, la filtration et les services restent simplifiés, le portage des aspirations dans Godot reste à faire.

## v0.0.49q — Stockage et reconnaissance préventive
- Stockage naturel commun : 1000 unités. Quotas maximaux par ressource, total 100 %, enregistrés dans l’état Godot. Eau, repas et insectes conservent leurs limites séparées. Les stocks existants au-dessus d’un quota sont conservés, mais les nouveaux apports sont bloqués.
- Les récoltes excédentaires sont perdues et déduites de la case ; le rapport Godot conserve les pertes séparément du butin admis.
- Economy : dialogue de répartition, validation à 100 %, avertissement conservateur avant départ pour les ressources prioritaires.
- Lab : sélection selon les déficits et les catégories du dernier rapport, nourriture prioritaire, scouts préventifs tous les quatre retours si possible, reconnaissance des cases anciennes. Une mission simultanée reste la limite du Lab.
- Limites : quotas du Lab fixes, biens mobilier/reliques du prototype hors catalogue Godot comptés dans le volume global ; industrie active et importations non entièrement raccordées aux quotas. Le dirigeant ne construit pas encore automatiquement les infrastructures vitales. Aucun test Godot.
- 15 tests Python ciblés réussis ; 30 simulations ouvertes, 10 graines à J30/J50/J180, sans B36. Résultats CSV inclus.
