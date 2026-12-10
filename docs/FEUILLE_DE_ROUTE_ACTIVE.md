# SOUPIR — feuille de route active v0.0.39

## Feuille de route active — 9 décembre 2026

1. Production et ressources — en cours : recettes, présence, maîtrise, stockage déjà intégrés ; entretien, approvisionnement industriel provisoire, forge configurables intégrés en v0.0.39. Reste : viabilité du démarrage, usure des équipements, réparation véhicules et services. Prochain lot proposé : diagnostic et stabilité des chaînes vitales.
2. Vie des habitants — consommation, achats, vêtements, mobilier, santé, patrimoine, emploi, salaires, éducation, satisfaction.
3. Construction et urbanisme — coûts, chantiers, améliorations, financement public/privé, projets autonomes.
4. Expéditions — recrutement indirect, enveloppes, équipement, compétences, fouilles, Rondes, risques et découvertes.
5. Politique et contre-pouvoirs — Conseil, lois (dont spécialisation), élections, religions, mafia, justice, révoltes et destitution.
6. Recherche et développement — technologies, inventions, bâtiments et améliorations.
7. Monde extérieur — bastions, diplomatie, commerce, caravanes, migrations, Brûleurs.
8. Bac à sable complet — événements, équilibre, stratégies viables, défaite ; scénarios ensuite.

[P] Ordre de travail révisable, non calendrier promis ; intégrer les conséquences politiques dès les tranches économiques. Benchmarks Godot : 60/120/250 habitants à J50/J180/J365, plusieurs graines, stocks, flux, finances publiques/privées, mortalité, pénuries, emplois, organisations et performance. Comparer au Lab à paramètres identiques ; ne pas confondre résultats Python et résultats Godot. Le Lab v0.7 signale une fragilité des petits bastions ; diagnostic à reproduire. Aucun nouveau benchmark exécuté dans cette mise à jour documentaire.

[V] Livraison directe ChatGPT–Vivien, ZIP différentiel à la racine du projet, base/cible explicites, liste des suppressions si nécessaire. Chaque livraison actualise les documents concernés et le rapport de version, en distinguant règles validées, code réel, propositions et tests exécutés. Ne pas écraser le canon des romans ou les audits historiques.


## Addendum actif — v0.0.39 (9 décembre 2026)

[I] Entretien journalier des 45 familles et trois niveaux, pièces R15 réelles et main-d’œuvre B15 présente, priorité aux bâtiments vitaux ; état du bâti pondère les recettes. Forge B12 : répartition outils/armes/armures totalisant 100 %, selon les recettes Lab. Achats industriels limités, payés et différés de deux jours, avec réserve salariale essentielle et cargaisons persistantes ; désactivation des nouvelles commandes par le dirigeant. Voir `RELEASE_REPORT_v0.0.39.md` pour règles techniques et paramètres provisoires (50/50 atelier, vitesse d'entretien, stock extérieur, prix). Ne pas assimiler production, état et capacité théorique à la disponibilité de tous les services. Réparations B16, équipements/usure B38, expéditions et véritables échanges régionaux restent différés.

QA : 73/73 tests principaux et six smoke réussis. Diagnostic sans intervention : neuf départs (50/75/100 habitants, trois graines) s'effondrent entre J15 et J20, aux mêmes dates que v0.0.38, sans import industriel réel. Pas d'équilibrage long validé. Prochaine tranche proposée : rendre le démarrage économiquement jouable avec stratégie de construction active, vérifier accès à eau/nourriture/stockage et financement, puis équipements et réparations. Ne pas imposer des bâtiments de départ supplémentaires sans arbitrage du créateur.

## Addendum v0.0.40 — candidat
[I, non exécuté] Restauration des méthodes de stockage manquantes dans l'archive et ajout du benchmark natif à quatre plans. Voir RELEASE_REPORT_v0.0.40.md. [P] Phase viabilité : diagnostic J50, chaînes vitales, approvisionnement, financement et construction, validation multi-graines ; puis vie des habitants, industrie, urbanisme, expéditions, politique, recherche, monde extérieur, bac à sable et scénarios. Les constructions publiques restent gratuites pendant les essais : aucune validation économique globale avant coûts réels. Aucun changement des ouvertures ni des recettes. Les tailles actuelles 50/75/100 sont utilisées avant extension aux populations cibles 60/120/250. Aucun test Godot exécuté ici.


## Arbitrage v0.0.41 — 9 décembre 2026 (prioritaire sur les anciennes règles)
[V] Aucun bâtiment initial aléatoire. B01, B02, B03, B20 et fortifications conservés ; B06, B07, B09, B10 obligatoires. B08 et B15 facultatifs. Stockage commun naturel fixe dimensionné pour 100 habitants, indépendant de la population.
[I/P] Capacité de base 1 000 unités (1 000 000 milli-unités), hors eau et repas soumis aux limites existantes. B08 ajoute 800/1800/3500 unités ; B38 ajoute 250/600/1200. Niveaux initiaux provisoires B06/B07/B09/B10 : 50 habitants 1/2/2/2 ; 75 habitants 1/2/3/2 ; 100 habitants 1/2/3/3. Capacités nominales, non garanties en exploitation. Les sauvegardes existantes ne sont pas régénérées ; elles bénéficient de la capacité de base.
[O] Validation Godot et benchmark J50 à effectuer. Construction publique encore gratuite et instantanée : résultats actifs non représentatifs de la viabilité financière finale.


## Arbitrage actif v0.0.42 (prioritaire sur les valeurs historiques)
# v0.0.42 — Viabilité, candidat
Décisions : stockage sec commun fixe 500 unités, eau et portions séparées ; bâtiments initiaux N1 sauf logements populaires ; aucun B08/B15 initial. Répartition des meilleures compétences adultes 30/35/20/10/5, arrondi par plus forts restes, priorité aux ménages hauts existants. Recettes de repas à 0,5 kg. Capacités N1 B07 200 L/j, B10 120 repas/j (provisoires). Les expéditions restent un modèle expérimental Python, non implémentées dans le jeu. Mobilité sociale et qualité des repas restent à implémenter.
## Validation
20 tests Python réussis, dont 4 nouveaux. 360 simulations ciblées (10 graines, 3 horizons, 3 rendements, 4 configurations démographiques). Le module viability_v042.py lit les capacités du catalogue de production natif. Hypothèses : rendement constant 85,5 %, retours tous les 3 jours, 250 unités de stocks secs autres, 50 kg de nourriture initiale, 100 repas, 200 L, croissance exogène optionnelle de 0,1 personne/j. Aucun coût, recrutement, usure, mortalité ou pénurie d'intrants simulé ; ce n'est pas une validation économique intégrale. Le laboratoire historique reste inchangé. Pas de test Godot demandé. Les capacités et textes historiques de catalogue hors production restent à réconcilier.

### Addendum v0.0.43 — Viabilité (Lab uniquement)
Voir RELEASE_REPORT_v0.0.43.md. Les contrats d'expédition, la mobilité résidentielle et la qualité alimentaire sont expérimentés dans viability_v043.py. Priorité suivante : solvabilité publique, séparation des employeurs, intrants et débouchés. Ne pas considérer ces prototypes comme des fonctionnalités Godot livrées.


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

### v0.0.46 — Lab
Aspirations conditionnees par l'offre et le rang, expiration des reves finançables indisponibles, opinion du dirigeant et compteurs d'abandon. Prochaine priorite: approvisionnement reel des besoins secondaires et marche. Economies fermees et ouvertes uniquement.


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


## v0.0.49h — Interface régionale
En vue Monde, Buildings est désactivé. Le panneau Expédition à droite remplace la fiche régionale gauche et le dialogue modal. Un clic sur une case affiche les informations qualitatives, le contrat, la recommandation et le bouton de lancement. Les autres onglets de gestion restent accessibles et peuvent temporairement remplacer ce panneau. Aucun changement de règles économiques. Validation Godot à effectuer.


## v0.0.49i — Interface permanente et registre des expéditions

En vue Monde, le panneau Expedition reste visible à droite, sans fermeture. Buildings reste désactivé. Les autres panneaux de gestion ouverts à la demande occupent la gauche et ne remplacent pas le formulaire. Le bouton Expeditions est inséré entre Buildings et Economy dans toutes les vues. Il ouvre un registre défilable : missions actives (destination, équipe, retour estimé, rémunération réservée), puis rapports terminés du plus récent au plus ancien (date, destination, butin, réussite, survivants, rémunération réellement versée). Les anciens rapports restent lisibles sans inventer les champs absents. Les nouveaux rapports ne sont plus limités aux 50 derniers. Aucun changement de règles économiques ou du Lab.


## v0.0.49j — Registre des expéditions à deux onglets

Le registre accessible via Expeditions comporte deux onglets internes : En cours (par défaut) et Historique. Chaque onglet possède son propre défilement ; les titres restent visibles. Les rapports restent classés du plus récent au plus ancien. Le panneau permanent de préparation en vue Monde reste inchangé. Aucun changement de simulation, de sauvegarde ou du Lab. Validation statique uniquement ; rendu Godot à vérifier.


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


## v0.0.49r — règles et état
Voir RELEASE_REPORT_v0.0.49r.md. Paiement avant consommation, crédit sur fonds existants, donations publiques uniquement avec lieu de culte, construction matérielle selon besoins. Prototype Lab partiel; portage Godot limité au paiement.


## v0.0.49s — Développement actif expérimental
# v0.0.49s — Développement actif (Lab expérimental)
Construction et amélioration matérielles selon demande, capacités et personnel disponible. Production locale de bois, outils, vêtements et mobilier; transformation des Rondes; services culture et soins avec capacité. Coûts et recette mobilier provisoires. Aucun coût monétaire direct de construction. Eau brute désormais nécessaire à la filtration. 18 simulations ouvertes, 3 graines, J30/J50/J180, actif/passif. Conservation monétaire vérifiée quotidiennement. Résultats CSV joints. À J180 actif: trésorerie 187, population 49,67, impayés 25575,92. Non viable. Pas de portage Godot. Services et catalogue incomplets, maintenance et pharmacie non opérationnelles, affectation et remplacement du personnel simplifiés, quotas mobilier provisoires, une mission simultanée. Priorité: audit salarial, capacité et recettes par bâtiment, planification des matériaux et mortalité. 

## v0.0.49t — Priorités du dirigeant expérimental
Le Lab applique trois groupes stricts : besoins primaires (B02/B03/B06/B07/B09/B10/B17/B18), secondaires et logistique (B11/B12/B13/B14/B15/B08), puis autres services. Un besoin positif du groupe supérieur bloque les investissements inférieurs, même si les matériaux manquent. Les expéditions privilégient la nourriture puis les matériaux manquants du projet, en conservant la reconnaissance préventive. Les logements aisés répondent à la demande solvable. Construction sans jetons, coûts matériels existants. Seuils et estimation des capacités nominales expérimentaux ; pas de nouveau portage Godot. Les services non simulés ne sont pas ajoutés.
Tests : 4/4 ciblés ; 12 simulations ouvertes, 3 graines, J30/J50/J180/J365. La mortalité et les impayés restent excessifs ; la hiérarchie stricte peut bloquer des infrastructures de soutien.

## v0.0.49u — consommation et salaires (prototype Lab)
- Les adultes employés et les explorateurs professionnels ou revenus ce jour peuvent réaliser plusieurs aspirations successives avec leur patrimoine. Après expiration du délai de 3 à 7 jours, le nouveau rêve est tenté immédiatement. Les chômeurs ne déclenchent pas d'achats secondaires ou tertiaires.
- Les revenus journaliers restent la base du seuil de 70 %, hors héritage et patrimoine initial. Le patrimoine est mutualisé par foyer ; les achats des adultes employés peuvent donc mobiliser le solde commun.
- Le salaire ordinaire est versé après production et achats primaires, avant les aspirations (approximation journalière de la fin de poste). Les expéditions restent payées au retour.
- Tests ouverts uniquement, sans création monétaire. Godot non modifié. La mortalité et les pénuries restent critiques ; ne pas considérer la trésorerie finale comme preuve de viabilité.

## v0.0.49v — Consommation et sorties monétaires (Lab)

Remplace les règles antérieures de patience : trois aspirations indisponibles distinctes au maximum par série, sans attente de 3 à 7 jours. Après trois échecs, -0,5 opinion et nouveaux tirages le lendemain. Un rêve disponible mais trop cher reste un objectif d'épargne. Après achat, nouveau rêve immédiatement. Les chômeurs restent limités aux besoins primaires.

Experts et supérieurs privilégient les repas améliorés, sans quota de 15 %. Le Lab utilise le stock commun de repas comme approximation de l'offre améliorée (recettes distinctes non modélisées), prix existants 1,75 et 0,75. Chaque troisième repas basique entraîne -0,5 opinion; trois repas améliorés consécutifs remettent le compteur basique à zéro.

Décès et départ : le patrimoine individuel sort définitivement de la masse monétaire, sans héritage ni transfert au Conseil. Dans le Lab, les comptes étant mutualisés, la part est approximée par cash du foyer / nombre de membres avant retrait. Les sorties death et emigration sont auditées séparément. La réservation des rémunérations non versées reste au Conseil. Godot non modifié.

## v0.0.49w — Individualisation expérimentale du Lab
Chaque résident possède un compte individuel (adaptateur Household à un seul membre); identifiant familial séparé, sans transfert automatique. Les achats vitaux sont traités dans un ordre aléatoire quotidien, sans priorité de richesse. Faim et soif sont suivies séparément; seuil cumulé de décès 100 conservé, récupération de 2 points par besoin satisfait. Les décès sont classés selon les compteurs actifs, non selon un diagnostic médical. L’élevage utilise l’eau brute; la cuisine réserve deux litres potables par résident avant production. Les refus sont ventilés entre stock épuisé et insolvabilité (stock testé en premier). Les prix et salaires sont inchangés. Limites: famille non opérationnelle comme unité résidentielle, enfants sans soutien automatique, ordre quotidien et non horaire, pas de portage Godot, pas de nouvelle stratégie de construction. Le benchmark montre une insolvabilité dominante à J30 et J50; priorité suivante: audit des revenus individuels et soutien explicite des enfants.

## v0.0.49x - Audit individuel
Audit quotidien des emplois, constructions nouvelles (hors ameliorations), deces faim/soif/mixtes et insolvabilite par statut. Soutien primaire des enfants par transfert de portefeuille familial, lien familial provisoire; aucun changement de prix ni de salaire. Benchmarks ouverts J180, trois graines.


## v0.0.49y — Règles actives (remplacent les règles antérieures contradictoires)

- Suppression du quota de consommation de 70 % et de ses achats forcés.
- Ordre : repas et eau, loyer, besoins secondaires, aspirations. Salaire en fin de travail.
- Vérifier disponibilité avant prix. Trois rêves indisponibles distincts : pénalité et reprise demain. Rêve disponible mais trop cher : conserver. Achat réussi : nouveau tirage immédiat, compteur remis à zéro, même si portefeuille vide.
- Réserve de dépenses vitales du lendemain : 2 jetons (repas basiques et eau) plus loyer, pour les achats secondaires et aspirations.
- Chômeurs : besoins primaires uniquement.
- Lab : trois simulations ouvertes J180, conservation monétaire vérifiée, stocks dans audit. Godot non modifié.

## v0.0.49z — Population initiale du benchmark
La configuration active du Lab remplace les 50 habitants par 20 adultes et 5 enfants : 12 salariés réguliers, 3 explorateurs professionnels et 5 adultes sans emploi. Un seul B02 niveau I et un B03 niveau I ; autres bâtiments initiaux inchangés. Conseil : 500 jetons ; patrimoine initial individuel 3–17 jetons ; stockage naturel 1000 ; immigration 0–3/jour. Les identifiants des enfants et immigrants sont distincts ; les liens familiaux restent provisoires (cinq enfants associés à cinq paires adultes). Aucun changement de salaire, prix, production ou consommation. Godot non modifié. Trois simulations ouvertes actives, graines 0–2, J180 ; audit J0 et quotidien avec décès en expédition. La mortalité reste élevée et nécessite un audit séparé.


## v0.0.50 — candidat
Population initiale 40 adultes et 10 enfants, 34 postes potentiels (dirigeant inclus), B02 I 38 places et B03 I 12. Capacites par niveau dans production.json et catalog.json. Production selon presence, competence, sante et intrants dans le Lab. Benchmark ouvert J180 defavorable; voir RAPPORT_v0.0.50.md pour resultats et limites. Pas de validation Godot.


## v0.0.51 — Compétences et salaires
40 adultes, 10 enfants, 1000 jetons. Trois domaines distincts par adulte, débutants initialement; 14 apprentis, 8 confirmés, 4 experts, 2 maîtres, chacun dans un seul des trois domaines. Affectation Lab par maximum global des heures de compétence; salaire du métier exercé, augmentations cumulées +1/+2/+3/+4. Godot: génération et salaires synchronisés, recrutement glouton existant à remplacer par optimisation exacte. Aucun test Godot.


## v0.0.51a — Stabilite professionnelle
Optimisation globale initiale a J0 uniquement. Ensuite, recrutement des adultes sans emploi uniquement, selon leur competence dans le poste vacant. Aucun transfert automatique des salaries, y compris vers les tours. Explorateurs titulaires et personnes en mission exclus du recrutement. Un poste perdu ou un licenciement rend le citoyen eligible selon les regles existantes. Les missions ponctuelles restent distinctes du recrutement. Godot conserve son appariement glouton initial, non valide en execution.

## v0.0.52a — port partiel des comptes individuels
Les comptes PNJ deviennent individuels dans Godot; le foyer est une agrégation. Les salaires, achats, loyers, dons et rémunérations d’expédition utilisent ces comptes. Les décès transfèrent le solde vers le compte extérieur. Les anciens comptes groupés sont répartis à parts égales (migration approximative, conservation des centimes). Le soutien aux enfants utilise provisoirement les adultes du même foyer, sans filiation explicite. Repas ordinaires: 0,75 jeton pour quatre quarts. Audit des entrées/sorties publiques et des sorties des PNJ, hors transferts internes.
Restent à porter: rêves, repas améliorés, fréquence exacte de consommation, démographie complète, optimisation globale J0, production et expéditions en parité complète. Aucun test Godot exécuté.

## v0.0.52b — Portage partiel des aspirations (Godot)

Ajout du module aspirations.gd : traits pondérés, rêves individuels persistants, trois indisponibilités distinctes avant abandon, conservation si trop cher, nouveau tirage immédiat après achat, réserve vitale et contribution provisoire aux enfants. Achats réels de vêtements, outils, repas améliorés et cadeaux entre PNJ ; aucun stock ou argent créé. Les cadeaux restent des transferts internes. Usure des biens suivie. Repas améliorés à 1,75 jeton pour experts et maîtres, sur le stock commun de portions, compteur de repas ordinaires et série de repas améliorés. Les achats d'aspiration sont inclus dans la clôture comptable quotidienne.

Limites : mobilier, reliques et offres de services des rêves restent indisponibles dans ce module tant que leurs capacités ne sont pas portées ; les visites existantes restent indépendantes. Opinion d'aspiration stockée séparément du soutien politique existant. Réserve familiale approximative ; consommation horaire, affectation globale, démographie et production non harmonisées. Aucun test Godot exécuté ; inspection statique seulement. Aucun changement du Lab.

## v0.0.52c — Synchronisation partielle Godot
A J0, affectation optimale globale par algorithme hongrois (maximum des heures de compétence dans les postes disponibles), après réservation du poste de dirigeant selon la règle existante. Les postes et citoyens fictifs de la matrice ne créent aucun emploi. Après J0, recrutement existant limité aux chômeurs, sans réaffectation automatique. Eau : deux tentatives quotidiennes à 8h et 18h, au prix existant de 0,25 jeton, pour les résidents présents. Les repas restent liés aux déplacements et aux horaires ; la mortalité horaire et l'ordre des achats ne sont pas encore identiques au Lab. Aucun changement de prix, de salaires ou du Lab. Aucun test Godot exécuté.


### v0.0.52d — mobilier et opinion (portage partiel)
Godot : mobilier R20, fabrication B13 avec 3 bois par meuble (rendement nominal du Lab /6), stock maximum 20, quota 2 % prélevé sur bois, achat 16 jetons et usure 180 jours. Les variations entières de l’opinion des aspirations affectent le soutien politique, avec reliquat fractionnaire. Services, démographie et expéditions restent à synchroniser. Aucun test Godot.

## v0.0.52e — Services (portage partiel)
Culture B32 et soins B17 : offres quotidiennes finies, calculées sur les heures de travail pondérées, capacité du niveau et état du bâtiment. Prix 3 et 2 jetons, recettes publiques comme dans le Lab, débit d'une place après paiement. Le soin aspiration ne modifie pas directement la santé, comme dans le module aspirations Python. Les sorties de patrimoine au décès ne sont plus classées comme dépenses des foyers. Les autres services, démographie et expéditions restent à synchroniser. Aucun test Godot ni changement Lab. Contrôle statique seulement.

## v0.0.52f — Démographie (portage partiel)
Immigration sandbox 0–3 adultes au début de chaque journée, y compris J1; financement par compte externe existant, patrimoine miroir corrigé. Liens parentaux persistants initialisés à partir du foyer d'origine (migration approximative des anciennes sauvegardes); soutien aux enfants par parents vivants présents. Emigration: compteurs quotidiens de privation du Lab, probabilité 3 % pour stress 45–99, hors dirigeant et expédition. Patrimoine sort vers compte externe, exclu des dépenses de consommation; postes libérés, foyers vides sans réservation de logement. Comptabilité clôturée après les flux de fin de journée. Limites: mortalité horaire Godot conservée, pas de parité du seuil 100, pas de naissance ni vieillissement ajoutés, compte externe fini, filiation approximative. Aucun test Godot, aucun changement Lab.

## v0.0.52g — Expéditions (portage partiel)
Correction du double paiement des scouts: pas de salaire journalier pour le métier scout ni pour les absents en mission. Candidats: titulaires B20 de tous les bâtiments et chômeurs uniquement. Rang de devis aligné sur les seuils Lab 80/200/360/560/800 heures. Escrow existant conservé, paiement survivants et remboursement du solde; rapport enrichi du budget réservé, remboursé, morts et pertes de stockage; affichage historique. Libération des postes des morts. Limites: cadence horaire et missions simultanées Godot conservées, fiscalité et santé non harmonisées, pas de nouveau commerce ni IA de construction. Aucun test Godot; vérification statique uniquement.

## v0.0.52h — Audit monétaire Godot (partiel)
Registre des transferts réels en centièmes, clôture quotidienne avec ouverture, recettes, dépenses, clôture et résidu. Salaires dus et payés distingués (Conseil et ensemble des employeurs), réservations, remboursements et rémunérations des expéditions séparés. Sorties des foyers hors transferts internes et décès/départs. Flux du compte extérieur et contrôle de conservation globale. Historique de 365 clôtures, détail des transactions du dernier jour et du jour courant. Les anciennes sauvegardes démarrent l'audit au solde et tick effectifs; première période éventuellement incomplète. Affichage dans le panneau économique et correction des flux personnels dans la fiche citoyen.
Limites : attribution par bâtiment uniquement lorsque le transfert fournit un identifiant; recettes non attribuées (notamment repas/eau) non ventilées. Les flux par bâtiment sont des transferts étiquetés, pas un compte de résultat complet. Aucun changement de comportement ni du Lab. Aucun test Godot; vérification statique uniquement.

## v0.0.52i — Production (portage partiel)
Godot : heures productives pondérées par compétence et santé, exclusion sous 60 de santé, rendement plafonné à la capacité nominale avant coefficient d’état. Les recettes restent limitées par les intrants et le stockage via Ledger. Affichage des heures effectives/nominales et du solde des flux monétaires attribués au bâtiment lors de la dernière clôture. Ce solde ne constitue pas un bénéfice complet : ventes communes non ventilées, intrants non valorisés. Les recettes physiques Godot (notamment eau et carburant) diffèrent encore du Lab; aucune modification de ces recettes ni du Lab dans ce patch. Aucun test Godot exécuté.

## v0.0.52j — Recettes vitales (portage partiel)
Filtration et cuisine sans carburant conformément au Lab actif. Elevage alimenté en eau brute (1 L / 4 kg, arrondi supérieur en litres entiers). Cuisine limitée au surplus après réserve de deux rations d’eau par résident présent et cible de deux repas par résident + 100 repas. Achat indivisible à la ration sélectionnée, paiement seulement si stock et fonds suffisants; attribution au lieu de consommation. Les horaires, capacités de stockage, arrondis entiers, recettes non vitales et secours clandestins restent distincts du Lab. Aucun test Godot ni benchmark exécuté. Contrôles statiques JSON sur trois niveaux uniquement.

## v0.0.52k — Production industrielle (portage partiel)
B11 : rendement de vêtements de base égal à capacité/12 aux trois niveaux. B13 : mobilier égal à capacité/6, avec exactement trois unités de bois par unité de mobilier (quantités nominales arrondies au millième). B12 : outils déjà conformes (2 métal et 0,5 carburant par outil). B14 : traitement des Rondes déjà conforme (0,5 nourriture, 0,25 cuir, 0,2 carburant par Ronde). Les productions natives supplémentaires (chasse, cuir, collecte locale, armes, armures, mécanique, pharmacie) sont conservées : le Lab actif ne les simule pas de façon équivalente. Pas de modification des capacités, salaires, prix ni du code Python. Les recettes sont dans le catalogue partagé, mais le Lab calcule ces rendements directement à partir des capacités inchangées. Contrôles statiques des ratios et des trois niveaux; aucun test Godot ni benchmark. La parité industrielle complète reste ouverte.

## v0.0.52l — Aspirations et besoins primaires (portage partiel)
La réserve des achats secondaires et rêves utilise les liens parentaux explicites, le loyer de chaque enfant et le nombre de parents employés présents, au lieu de tous les adultes du foyer. Le paiement complet du loyer est enregistré quotidiennement. Une pénalité d’opinion de 0,1 est appliquée aux adultes éligibles aux aspirations lorsque les deux repas, les deux boissons ou le loyer ne sont pas satisfaits, conformément au module Python. Les prix, salaires et préférences alimentaires sont inchangés. Le Lab permet encore aux experts de privilégier un repas amélioré au détriment de l’eau : aucune correction d’équilibrage unilatérale. Les services non portés, la mortalité horaire et la parité complète des réserves restent ouverts. Aucun test Godot ni benchmark exécuté.

## v0.0.52m — Mortalité (portage partiel)
Seuil quotidien du Lab actif : faim + soif >= 100; incréments par ration manquée 2 et 5, récupération de 2 si deux rations consommées. Décès classés hunger/thirst/mixed, expéditions séparées. La santé horaire reste un indicateur de productivité mais ne déclenche plus de décès autonome (plancher 1); cela supprime aussi la mortalité horaire par fatigue, non modélisée dans le Lab. Patrimoine transféré au compte extérieur, poste libéré, logement réconcilié au tick suivant. Compteurs individuels cumulatifs de pénurie/insolvabilité lors des tentatives publiques non satisfaites après secours clandestin. Les repas non tentés ne sont pas classés; ils comptent néanmoins dans le stress. Les opinions existantes restent inchangées. Les anciennes sauvegardes ne reconstituent pas les causes historiques. Aucun test Godot ni benchmark; contrôle statique uniquement. Lab inchangé.

## v0.0.52n — Diagnostic des aspirations (portage partiel)
Compteurs individuels persistants : tentatives indisponibles, jours bloqués par le budget, achats secondaires non satisfaits et dernier statut. La fiche citoyen affiche le rêve courant, les réalisations/abandons et ces compteurs ainsi que l’opinion liée aux aspirations. Les anciennes sauvegardes commencent les nouveaux compteurs à zéro. Aucun changement de prix, de probabilités, de pénalités ou du Lab. Les services non portés et la parité politique complète restent ouverts. Aucun test Godot exécuté; contrôle statique uniquement.

## v0.0.52o — Dons dans les aspirations (portage partiel)
Le rêve donation coûte 1 jeton et utilise le portefeuille individuel après réserve vitale. Les quatre religions publiques reçoivent le don sur leur compte propre uniquement si leur sanctuaire est ouvert ou si B23 est ouvert le jour de leur office. Racine patiente (faith 4) reçoit sur root sans bâtiment. Aucun don public pour les non-croyants. Le registre conserve le motif aspiration_donation et le bâtiment éventuel. Les dons de visite existants restent distincts; le rêve ne requiert pas une visite physique supplémentaire. Le Lab utilise un compte religion agrégé et une offre finie liée à assembly; cette adaptation Godot ne reproduit pas ce quota et ne constitue pas une parité complète. Bar, casino, loisirs, reliques et réserve restent à harmoniser. Aucun test Godot ni benchmark; contrôle statique uniquement. Lab inchangé.

## v0.0.52q — Importations commerciales et reliques (partiel)
Portage des imports publics hebdomadaires du Lab supply_v047 : outils 5, vêtements 4, mobilier 8, reliques 15 jetons, plafond de huit unités par produit, réserve de 30 jetons, B36 requis et ouvert. Achat de relique à 30 jetons avec retrait physique du stock. Nouveau R21, stock initial nul, capacité 8 unités; quota 1 % prélevé sur le bois, migration des quotas existants. Les imports vitaux existants restent prioritaires. Pas de modification du Lab. Le marché noir des biens durables, les exports dynamiques, les loisirs génériques et la construction autonome du B36 restent à faire. Aucun test Godot; vérification statique des JSON et du ZIP uniquement.


## v0.0.52r — Marché noir des biens durables (partiel)
Stocks mafieux séparés, maximum trois unités par produit, imports hebdomadaires avec B36 ouvert et B28 existant, réserve de 30 jetons. Coûts outils 3, vêtements 2, mobilier 5, reliques 10. Vente à deux fois le prix public, priorité au stock public, réserve vitale respectée. Stock mafieux inclus dans les limites physiques communes; transactions via Economy.transfer. Le contrôle mafieux inférieur à 2 est utilisé provisoirement comme équivalent du mode restricted du Lab (prélèvement de la moitié de la marge brute). Le stock clandestin n'est pas encore affiché séparément dans l'interface ni journalisé dans le registre matériel. Pas de test Godot; pas de changement du Lab.

## v0.0.52s — Satisfaction et opinion (partiel)
Les missions en cours ne subissent plus la clôture politique locale fondée sur des repas non pris au bastion. Le déficit alimentaire politique utilise les repas effectivement servis (deux attendus), et une ration nulle ne compte plus comme repas. Les jours de besoins vitaux insatisfaits des adultes employés sont suivis dans la fiche citoyen. Les rêves loisirs génériques et réserve restent explicitement indisponibles : le Lab actif ne fournit aucune offre correspondante. Aucun service fictif ni changement de prix. La formule politique générale de Godot reste distincte du Lab; les pénalités d’aspiration existantes sont conservées. Pas de test Godot ni de modification Python.

## v0.0.52t — synchronisation partielle
- Marché noir durable indépendant du B36 : `supply_v047.py:Supply.restock` et `game/simulation/economy.gd:import_black_retail`. Commerce public toujours soumis au B36. Réserves, prix et plafonds inchangés.
- `viability_v049b.py:run` : éviter la recherche de métier pour un logement sans poste; figer les dépenses avant retrait des morts et émigrants. Le registre TreasuryAccounts de la copie de travail n'est pas intégré (classification à vérifier).
- Contrôles : cinq tests unitaires test_supply_v047 réussis; compilation Python des deux modules réussie. Aucun test Godot, aucun benchmark de diagnostic (parité non achevée).
- Matrice restante : fiscalité (run / economy.gd : revenu glissant contre salaire payé), priorité salariale (run / economy.gd), horaires et arrondis (run / simulation.gd), quotas visites/rêves (aspirations.gd / aspirations_v048.py), production native (production.gd / run), missions simultanées (expeditions.gd / expeditions_v049b.py), opinion et conservation matérielle : non résolus. Migrations et registre matériel clandestin restent à vérifier. Ne pas considérer la parité complète.

## v0.0.52u — correctif syntaxique
Le retour Godot de Vivien signale une erreur de parsing dans aspirations.gd:14. Renommage des deux variables locales `trait` en `trait_key` et de leurs trois références (5 occurrences). Aucun changement de comportement, de données ou de sauvegarde. Contrôle textuel des identifiants dans les scripts GDScript : aucune autre déclaration ou boucle utilisant `trait` détectée. Aucun lancement ni test Godot ; compilation à confirmer localement. Synchronisation économique toujours partielle.

## v0.0.52v — Synchronisation partielle
Lab : taxe de 15 % sur salaires ordinaires réellement versés, arrondie au centime; revenu glissant réservé aux décisions de logement. Exclusion des achats et rêves en mission, protection de l'official contre l'émigration volontaire, champ diagnostic household_outflow hors cadeaux. Loyer en mission, employeurs, priorités salariales, quotas de visites, religion, production, missions simultanées et registres restent à harmoniser. Voir RAPPORT_v0.0.52v.md pour la matrice et les limites. Aucun test Godot, aucun benchmark de diagnostic. Ne pas considérer la synchronisation terminée.

## v0.0.52w — Paie et employeurs (synchronisation partielle)
Le Lab reprend la priorité salariale vitale de Godot, sa réserve de trois jours pour les salaires publics non essentiels et sa correspondance bâtiment/employeur. Comptes distincts sans création de monnaie; audit des soldes et salaires cumulés par employeur. Le loyer reste dû en mission. Les recettes culturelles publiques malgré la paie B32 privée, les dons religieux encore agrégés dans le Lab, les redistributions et les quotas de services restent à résoudre. Aucun changement de prix ou grille. Voir RAPPORT_v0.0.52w.md; 16 tests Python réussis, aucun test Godot ni benchmark de diagnostic.

## v0.0.52x — Recettes culturelles et dons
B32 finance sa trésorerie par ses recettes dans les deux moteurs. Le Lab distingue les affiliations individuelles et verse les dons aux comptes faith0–3 ou root selon sanctuaire/office B23 ou exception clandestine. Visites ordinaires, redistribution et quotas communs restent à porter; voir RAPPORT_v0.0.52x.md. Aucun changement de prix. 18 tests Python réussis; aucun test Godot ni benchmark.


## v0.0.52y — quotas de visites (partiel)
Visites payantes Godot après production (17–20h), quotas communs B30/B31 et capacité B43 issue du travail réel. Rotation B23 J1=foi0. Portage Lab des visites et redistribution encore ouverts. Voir RAPPORT_v0.0.52y.md. Aucun test Godot.


### v0.0.52z — Autorité économique (prime sur les sections antérieures)
B32, B03, B19 et autres bâtiments ordinaires : recettes et salaires du Conseil. B23 : 4/8/12 postes, chaque religion publique finance un quart de chaque salaire, sans compensation automatique du Conseil ni des autres cultes. Les dons vont au culte du visiteur pendant son office ou dans son sanctuaire. Racine patiente exclue de B23. Migration Godot des anciens soldes culture/logement/marché vers le Conseil, sans création monétaire. Lab : B23 optionnel désormais doté de postes. Visites ordinaires et redistribution Lab encore ouvertes.


### v0.0.53a — Foi et emploi religieux
Voir RAPPORT_v0.0.53a.md : impayes de la religion du travailleur, perte de foi proportionnelle, demission et recrutement reserve aux adeptes. Seuils provisoires; parite partielle, redistribution et conversions Lab encore ouvertes.


## v0.0.53b — B23
Recrutement quotidien par quotas confessionnels égaux, postes vacants sans adepte. Anciens sureffectifs conservés, plafond global au recrutement. Voir RAPPORT_v0.0.53b.md. Parité partielle.


## v0.0.53c — croyances multiples (portage partiel)
Cinq croyances indépendantes, employeur distinct, recrutement clerk 50/50, seuil 20%, perte proportionnelle aux impayés. Voir RAPPORT_v0.0.53c.md pour les limites et validations.


## Règles validées v0.0.53d
Voir docs/RAPPORT_v0.0.53d.md : production horaire individuelle, aspirations au coucher, services selon présence, rotations et foi indépendante des donations. Portage partiel, parité non validée.

### Suivi v0.0.53e
Production horaire : voir `docs/RAPPORT_v0.0.53e.md`. Portage partiel, horaires nominaux et condition non simulee dans le Lab; Godot utilise des lots de recette entiers exacts.

### v0.0.53f — rotations religieuses (partiel)
Les clerks publics sont repartis par religion et rang dans leur groupe sur trois plages de huit heures (0–8, 8–16, 16–24). Les autres metiers conservent 9–17. Godot distingue une plage de repos cyclique pour les clerks; le Lab ne simule que leur presence nominale. Le B23 est potentiellement ouvert 24 h/24, mais la presence par religion, les visites, les dons et les aspirations au coucher restent a synchroniser. Le Lab groupe encore les instances par type de batiment.

### v0.0.53g — culte et présence horaire
Une visite publique ordinaire nécessite un clerk de la religion concernée, présent au travail. Le B23 conserve la rotation quotidienne des cultes. Le gain de foi est indépendant du don : 0,02 × multiplicateur de maîtrise clerk, plafonné à 1. Le don facultatif vaut un jeton, avec probabilité égale à la croyance après interaction et sous réserve de liquidités. Les visites peuvent être proposées hors de la plage de loisirs payants habituelle, pendant le temps libre. Le Lab utilise les présences horaires agrégées et choisit le clerk le plus expérimenté disponible ; Godot vérifie la présence physique. Les aspirations de donation, la fréquence des tentatives, les réserves financières et les capacités de service restent à harmoniser. Godot non exécuté.

### v0.0.53h — aspirations religieuses
Un don public motivé par une aspiration exige un clerk disponible de la religion concernée. Le gain de foi dépend de sa maîtrise. La réalisation physique des aspirations et leur évaluation au coucher restent à implémenter.

## v0.0.53i — aspirations
La sélection des objectifs intervient au coucher, leur réalisation pendant le temps libre, sous réserve de liquidités et de services disponibles. Le Lab sépare les phases mais reste agrégé; Godot utilise les transitions de repos. Voir docs/RAPPORT_v0.0.53i.md pour les limites.

## v0.0.53j — déplacements des aspirations (partiel)
Godot : les aspirations de culture, soins, bar, casino et donation publique peuvent déclencher un déplacement vers un établissement pendant le temps libre. La transaction publique exige la présence dans le bâtiment ciblé. Les visites ordinaires sont réglées après le recalcul des capacités de service de l’heure, avant les aspirations. Les services non religieux partagent les places restantes. Les achats de biens et dons clandestins restent abstraits. Le Lab conserve son modèle agrégé ; aucune parité horaire démontrée. La sélection des destinations religieuses utilise encore la présence observée avant les déplacements de l’heure. Godot non exécuté.

## v0.0.53k — aspirations horaires du Lab (partiel)
Le Lab rejoue les 24 heures des aspirations après les achats essentiels et la paie agrégés. Sélection au coucher individuel, tentatives uniquement hors travail et sommeil, y compris pour les adultes sans emploi. Les capacités culture et soins sont dérivées de la production horaire du personnel ; les places entières non utilisées expirent à la fin de l’heure, les fractions sont conservées pendant la journée. Les donations publiques exigent un clerk de la religion concernée pendant l’heure de tentative. Les visites religieuses ordinaires restent agrégées et ne partagent pas encore de quota avec les aspirations. Les stocks, salaires et achats essentiels ne sont pas encore chronologiques ; aucun déplacement physique dans le Lab. Godot inchangé et non exécuté. Les autres services restent à harmoniser.

## v0.0.53l — capacités horaires partagées (partiel)
Les visites publiques ordinaires du Lab sont désormais traitées dans le replay horaire, avec un quota partagé avec les aspirations de donation. Godot utilise également un quota commun par établissement religieux. Convention provisoire : une interaction par établissement et par heure avec personnel présent, et rotation du B23 conservée. Le Lab agrège encore les établissements par type et religion. Les aspirations bar/casino du Lab utilisent les capacités horaires et la trésorerie mafieuse ; le casino applique une probabilité de gain de 47,5 %. Godot conserve les fractions de capacité des services non religieux et applique le seuil de condition de 75 %. Les visites ordinaires mafieuses du Lab, les commerces et la chronologie globale restent à harmoniser. Godot non exécuté. Huit tests Python de non-régression et simulation de dix jours réussis ; pas de test de parité dynamique Godot.

## v0.0.53m — visites ordinaires mafieuses (partiel)
Le Lab horaire ajoute les visites B30/B31/B43 entre 17 h et 21 h, avec un quota partagé avec les aspirations et une seule visite ordinaire réussie par citoyen et jour, culte compris. Le casino vérifie sa solvabilité avant chaque mise, effectue 1 à 4 tours et conserve la probabilité de gain de 47,5 %. Les traits français du Lab sont utilisés comme approximations des traits Godot (joueur, alcoolique, hédoniste, aventurier); le facteur de contrôle mafieux et la sélection concurrente des cultes ne sont pas encore identiques. Les portefeuilles du Lab restent mutualisés par foyer. Godot inchangé et non exécuté. Six tests ciblés réussis et simulation de dix jours réussie; celle-ci ne démontre pas la fréquentation effective de tous les bâtiments. Capacités commerciales et chronologie globale encore ouvertes.

## v0.0.53n — vente au détail horaire (partiel)
Les biens outil, vêtement, mobilier et relique nécessitent un créneau commercial et un stock réel. B36 (vendeur) et B28 (contrebandier) utilisent la capacité nominale divisée par huit heures et les effectifs nominaux, pondérée par la maîtrise; les fractions sont conservées. Les créneaux entiers non utilisés expirent. Les achats urgents et les aspirations partagent ces créneaux. Godot exige la présence physique au comptoir; le Lab utilise la présence horaire agrégée. Priorité au stock public : si le comptoir est fermé mais possède le bien, pas de repli clandestin automatique. Le Lab instancie B36/B28 lorsque les options de scénario correspondantes sont activées. Les capacités nominales de commande servent provisoirement de base aux ventes unitaires. Les imports, les besoins primaires, la construction autonome et la chronologie globale restent à harmoniser. Godot non exécuté. Dix tests Python ciblés réussis; deux simulations de dix jours exécutées (avec et sans commerce/mafia), sans preuve de parité complète.

### v0.0.53o — Export alimentaire
B36 : export hebdomadaire de 40 kg maximum de nourriture brute, par kg entier, au prix de 2 jetons/kg, en conservant 2 kg par habitant vivant. Godot vérifie la solvabilite externe et la fermeture du comptoir. Parite partielle ; voir RAPPORT_v0.0.53o.md.


### v0.0.53p — Exportations de matériaux (provisoire)
Le B36 exporte chaque semaine jusqu’à 40 unités entières de bois, métal, pierre et carburant, en plus du quota alimentaire. Réserve protégée : 80 % du quota de stockage de chaque ressource. Prix expérimentaux : 2/3/1/3 jetons par unité. Ordre fixe bois, métal, pierre, carburant. Le Lab utilise la politique de stockage par défaut, Godot la politique active et la solvabilité extérieure. Construction autonome du B36, protection des projets planifiés et présence du vendeur restent à intégrer. Godot non exécuté.

### v0.0.53q — Protection des projets et présence commerciale
Les exportations alimentaires et matérielles exigent au moins une heure de travail effective au B36 durant la journée de clôture (présence physique dans Godot, présence simulée dans le Lab). Le Lab protège le coût matériel complet du premier projet prioritaire bloqué par manque de matériaux, en prenant le maximum entre ce coût et la réserve de stockage de 80 %. La protection est recalculée chaque jour et annulée si un projet est réalisé. Godot ne dispose pas encore du planificateur autonome équivalent : aucune protection de projet Godot ajoutée. Construction autonome B36 et départ horaire réel des caravanes restent ouverts. Godot non exécuté. Tests Python ciblés : 10 réussis ; simulation active avec B36, 10 jours, graine 42 : 130 jetons exportés, 3 projets, 59 habitants finaux. Ce scénario ne démontre pas à lui seul la parité.

### v0.0.53r — Construction autonome du comptoir B36
Projet expérimental unique : potentiel hebdomadaire d’exportation >= 40 jetons, trésorerie >= 50 jetons, au moins un adulte disponible et apte, coût matériel 25 bois / 10 métal / 15 pierre. Le Lab soumet le projet aux priorités existantes et active le commerce après construction. Godot vérifie une parcelle accessible et débite le registre physique ; le projet est évalué à minuit en sandbox. Godot ne possède pas encore les priorités générales du Lab, ni sa réserve de projets ; le déclenchement reste donc partiellement synchronisé. Prix et seuils provisoires. Godot non exécuté. Deux simulations Lab de 30 jours (graines 1 et 42) n’ont pas construit le B36 : les autres besoins restent prioritaires. Les tests ciblés vérifient les règles, pas une construction effective en simulation.
