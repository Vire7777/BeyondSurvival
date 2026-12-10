# Economic Lab v0.7 — protection budgétaire expérimentale
Réserve de trois jours de masse salariale essentielle pour les importations officielles et achats au marché noir. Alerte sous sept jours de masse salariale essentielle; priorité de recrutement et report des postes publics non essentiels. Comptabilité hebdomadaire mafieuse après entretien, avant investissements; cotisations incluses. Aucun changement de salaires ou prix. 30 simulations, une graine par configuration; 16 tests existants réussis. Le catalogue supplémentaire et la redistribution approfondie ne sont pas implémentés. Les résultats ne constituent pas une validation statistique. Les réserves sont des hypothèses expérimentales. Les prêts existants restent inchangés. Le paramètre budget_guard=False désactive la protection budgétaire, mais pas la correction comptable.


**Note du 9 décembre 2026 :** voir `SYNCHRONISATION_GODOT_v0.0.38.md` pour les divergences et le plan de convergence. Les résultats v0.7 sont historiques.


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
