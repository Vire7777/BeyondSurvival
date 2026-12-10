# SOUPIR: Beyond Survival
## Game Design Document — v0.2

**Mise à jour active — 9 décembre 2026, base jouable v0.0.39.** Les sections historiques ci-dessous sont conservées pour leur provenance. Les arbitrages récents en fin de document priment sur toute formulation antérieure incompatible. [I] = implémenté dans la base inspectée ; [V] = décision validée ; [P] = proposition ou réglage provisoire ; [O] = question ouverte. Une règle [I] ne constitue pas une preuve d’équilibrage.


**7 décembre 2026 · Conception fonctionnelle · Auteur du projet : Vivien René**

Ce document complète le dossier de fondation v0.2. Il transforme ses 34 orientations validées en propositions de règles, de catalogues et de scénarios suffisamment détaillées pour organiser la production. Il ne constitue pas un ordre de programmation. Aucun code des jeux SOUPIR n'a été modifié.

### Contrat de lecture

- **[V]** : principe explicitement validé par le créateur (registre D01–D34 de la Fondation v0.2 et arbitrages A–F du 7 décembre, consignés en partie 07).
- **[B]** : contenu ou mécanisme attesté dans The Bastion v0.3.72 candidat ; **[H]** dans Haven v0.0.160 ; **[R]** dans les romans ; **[A]** dans l'ancien Beyond Survival.
- **[P]** : proposition spécifique au nouveau jeu, y compris les chiffres, les noms de nouveaux bâtiments, les seuils et les nouvelles ramifications. Une référence [B/H/R/A] indique une filiation, non l'existence de la règle nouvelle dans l'ancien jeu.
- **[O]** : arbitrage ouvert. Par défaut, les chapitres ci-dessous constituent des propositions [P], sauf indication explicite.

The Bastion est la référence pratique principale parce qu'il est le jeu le plus complet. Les jeux et les romans restent également légitimes dans l'univers : en cas de contradiction de canon, demander à l'auteur. Les recettes et valeurs des anciens jeux, équilibrées pour un individu ou un petit groupe, ne sont pas automatiquement transférables à une ville.

### Organisation

| Partie | Contenu |
|---|---|
| 01 — Contrat de jeu | Boucle, joueur, calendrier, règles de victoire et d'échec, population |
| 02 — Factions et politique | Organisations, cinq croyances, Conseil, lois, demandes et élections |
| 03 — Économie et bâtiments | Ressources, stocks, propriété, urbanisme, catalogue, production |
| 04 — Métiers et expéditions | Registres issus de The Bastion, qualifications, recrutement et extérieur |
| 05 — Recherche et dirigeant | Technologies, déblocages des factions, backgrounds et traits |
| 06 — Événements et scénarios | Catalogue de situations, chaînes, missions, difficulté et bac à sable pilote |
| 07 — Interfaces et production | Trois vues, données, architecture conditionnelle, tests et arbitrages |
| 08 — Sources | Registre de provenance et méthode |

### Le jeu en une phrase

Diriger un bastion dans le monde de SOUPIR, protéger sa population ou l'exploiter, arbitrer les intérêts de ses puissances rivales et poursuivre ses propres ambitions en bac à sable ou accomplir une mission, sans perdre le pouvoir ni la vie.

**Priorité de production :** réaliser d'abord un bac à sable jouable avec bastion généré, sans échéance obligatoire de scénario, avec économie, population, Conseil, contrats, événements et expansion. Le catalogue complet est un objectif de conception, pas le périmètre d'une première livraison. Les identifiants sont stables à l'échelle de ce document mais restent des identifiants de design, pas des API définitives.

### Mise à jour v0.2 — arbitrages A–F [V]

Les bastions sont générés aléatoirement ; le bac à sable précède les scénarios. Le Conseil conseille et le chef tranche. Paiement au retour et traitement des parts des morts par politique ; découvertes publiques intégralement publiques par défaut, partage privé uniquement après réforme. Durée réelle à déterminer en jeu, environ trois heures comme préférence indicative pour les scénarios. Les modalités non décidées restent [P] ou [O]. Voir le registre 07 §7.

---

# 01 — Contrat de jeu et simulation

## 1. Identité et limites [V]

Jeu de gestion politique, économique et sociale en bac à sable et à scénarios, en **2D isométrique**. Le dirigeant est une personne mortelle, président ou chef de l'exécutif du bastion. Le joueur ne déplace ni le dirigeant ni ses habitants individuellement. Les objectifs, rémunérations, institutions, lois et aménagements modifient les décisions d'agents autonomes. Aucun point d'action quotidien arbitraire pour gérer des bâtiments ou lancer des contrats. Les contraintes proviennent des finances, du travail, du calendrier, de la sécurité, de l'espace et du pouvoir réel.

Le chef peut gouverner avec des électeurs, le Conseil, des notables, une religion, la garde ou des réseaux clandestins. La finalité première demeure de rester au pouvoir. La survie matérielle est une condition nécessaire mais pas une victoire automatique. L'échec peut être politique même en période d'abondance ; une société injuste peut remplir un objectif de scénario. Pas de score moral binaire.

**Inspirations :** Majesty pour l'autonomie et la rémunération des volontaires ; Tropico pour la création du chef et sa conservation du pouvoir ; Frostpunk pour la pression collective ; Republic: The Revolution pour les rapports de force ; Norland pour le pouvoir extérieur ; Kairosoft et les premiers Fallout pour la représentation. Rebel Inc a inspiré la liberté des organisations, pas un modèle obligatoire de subvention. L'univers et les sources sont SOUPIR.

## 2. Boucle d'une session [P]

1. Choisir le bac à sable (premier mode à développer), puis, lorsqu’ils seront disponibles, un scénario ; difficulté, paramètres de génération du bastion, graine, background disponible, identité et traits. Le bastion a une identité générée, non un lieu canonique imposé [V]. Choix initial des conseillers : option à arbitrer.
2. Lire l'état initial : conditions de victoire, santé du chef, pression extérieure, opinion, trésorerie et jours de vivres/eau, secteurs, professions et institutions.
3. Fixer les paramètres de gestion et publier les contrats : budget, préférence de qualification, effectif maximal éventuel, destination, matériel et conditions annoncées de rémunération au retour et de propriété des résultats selon les politiques en vigueur.
4. Décider d'investissements, de nouvelles infrastructures, de travaux d'extension, de recherche et de négociations. Les travaux durent ; l'argent engagé n'est pas réutilisable en attendant.
5. Faire avancer le temps. Les habitants travaillent, consomment, se soignent, s'organisent, candidatent, partent et reviennent. Des factions proposent ou réalisent des projets.
6. Répondre aux événements, demandes et échéances. Lire les rapports (parfois incomplets), réviser les budgets, soutenir ou contrarier les institutions. Recommencer à partir du nouvel état.
7. Victoire si les conditions explicites sont remplies et le chef demeure vivant au pouvoir ; défaite si mort, perte effective du pouvoir, destruction du bastion ou condition d'échec du scénario. Aucun successeur jouable. En bac à sable, continuer après un objectif si le joueur le souhaite et si le chef reste en poste.

Le jeu doit fonctionner sans crise artificielle permanente. Les périodes calmes permettent d'étendre le territoire, améliorer les services, accumuler les compétences, rechercher, découvrir des voisins et préparer les futures échéances.

## 3. Échelle, temps et difficulté

[V] Population de départ variable. Une référence de 180 habitants (30 enfants, 20 adolescents, 130 adultes dans The Bastion [B], `50-npc/58-burner-population-200.js`) sert de cas de test, pas de quota ni de minimum universel. Le nombre varie avec arrivées, décès et départs ; la natalité et le vieillissement sont suivis sans imposer une campagne multigénérationnelle.

[P] Échelle initiale proposée : petits bastions 60–100, moyen 150–250, grands à mesurer après prototype. Pas de limite de 2 000 promise. Calendrier en jours et heures, pause libre, vitesses x1/x2/x4. Base de test : 1 jour simulé en 90 secondes à x1, donc 45 jours en 67,5 minutes sans pause ; la durée réelle dépend de la lecture des événements et des accélérations. [V] Aucune durée réelle cible définitive ; mesurer en jouant au bac à sable. Pour les futurs scénarios, une durée d’environ trois heures correspond à la préférence indicative du créateur, sans durée imposée. Les 45 jours ci-dessus constituent uniquement une illustration de conversion du temps, non une limite du bac à sable. Le calendrier du monde n'est pas une date canonique fixée.

Une heure logique peut être le pas initial ; les trajets se calculent en heures, le bilan du travail par poste et la consommation au moins par jour. Une alerte urgente suspend l'accélération si option activée. Les délais ne s'écoulent pas durant la pause. La fréquence des événements est limitée pour laisser jouer, pas pour masquer une crise urgente.

| Activité | Ordre de grandeur simulé [V/P] |
|---|---|
| Rondes proches / éloignées | 1/2 journée / 1 journée, davantage selon trajet ou incident |
| Bois, chasse et eau extérieure | quelques heures à 1 jour |
| Fouilles, reconnaissance | heures à plusieurs jours |
| Convoi, secours, mission militaire | plusieurs jours selon distance et préparation |
| Bâtiment / défrichage | plusieurs jours, travail cumulé |
| Enceinte ou grande infrastructure | plusieurs jours à semaines |
| Recherche | jours ou semaines, progrès observables |

## 4. Habitants : individus, pas de figurants inventés

[V] Chaque résident a une fiche de données sans portrait. Les sprites génériques de la ville représentent de vrais agents ; le rendu n'est jamais la source de vérité. Les statistiques agrégées se calculent à partir des individus, et non l'inverse. Les informations secrètes ne sont pas affichées sans raison. [B] `50-npc/` propose déjà identité persistante, horaires, emploi, relations, mémoire, économie, opinions et générations.

### 4.1 Modèle de fiche [P]

| Champ | Règle de simulation | Visible |
|---|---|---|
| Identité, âge, statut, ménage | identifiant stable ; naissance, décès, départ | registre connu, si recensé |
| Emploi, employeur, salaire, lieu | un emploi principal, missions temporaires exclusives | généralement oui |
| Compétences, expérience, qualification | 32 compétences héritées ; évaluation par mission | niveau connu ou estimé |
| Santé, fatigue, blessures, besoins | influencent travail, choix et risque | observé ou médicalement connu |
| Patrimoine et revenu | argent, biens, revenus, dettes, personnes à charge | partiel, selon recensement et fiscalité |
| Convictions politiques | axes économiques, civiques, sécuritaires, religieux, Brûleurs | déclaration/estimation, pas pensée exacte |
| Adhésion | groupes visibles, affiliations cachées, dépendances | selon connaissance du joueur |
| Satisfaction | besoins par sujet, global pondéré | enquête/estimation |
| Soutien, peur, confiance | distincts, mémoire des décisions et promesses | estimation |
| Relations | ménage, proches, employeur et quelques liens significatifs | partiel |
| Activité | travail, repas, repos, soin, mission, absence, loisir, réunion | connue si observée |

Les identifiants de source de métiers et compétences sont recensés dans la partie 04. Les niveaux de compétence peuvent être des valeurs 0–100 avec apprentissage ; un rang de mission est dérivé, jamais un rang social imposé. L'expérience d'expédition est distincte du savoir technique.

### 4.2 Besoins [V/P]

| Besoin | Causes observables et conséquences |
|---|---|
| Alimentation | quantité, qualité, accessibilité, prix, rations ; faim puis santé et productivité |
| Eau | quantité potable, distance et disponibilité ; soif, risques sanitaires |
| Logement | place, qualité, surpeuplement, coût, chaleur ; fatigue et tension |
| Santé | prévention, soins, attente, médicaments ; absence et risque de décès |
| Sécurité | accidents, violences, menaces, présence de la garde ; peur, fuite ou demande de protection |
| Loisirs et culture | accès aux lieux, temps libre, coût ; bien-être et sociabilité |
| Spiritualité | liberté de culte, pratiques, appartenance et accès aux services |
| Éducation | accès, temps et apprentissage ; compétences à moyen terme |
| Travail | emploi, rémunération, horaires, danger et possibilité de changer |
| Libertés | justice, expression, élections, autonomie, associations, respect de convictions |
| Richesse | pouvoir d'achat, dettes, épargne, comparaison sociale et sécurité matérielle |

Exemple de formule : satisfaction globale = moyenne pondérée des 11 besoins ; poids propres au résident, normalisés, pouvant évoluer selon événements. Une personne affamée ne peut pas être totalement compensée par des loisirs : des besoins critiques déclenchent des effets physiques indépendants du score. Les poids ne sont pas dictés par la seule faction. Un garde peut tenir aux libertés ; un riche peut souhaiter une société collectiviste.

### 4.3 Décisions autonomes

L'agent évalue seulement les choix réellement disponibles : continuer son travail, chercher un emploi, acheter, solliciter aide, se soigner, candidater à une mission, adhérer à une organisation, participer à une action politique ou partir. Une priorité d'urgence (santé, faim, danger) peut interrompre son planning. Le choix dépend de l'utilité attendue, du revenu, des personnes à charge, de ses traits, du risque perçu et de ses convictions. Éviter les oscillations quotidiennes emploi/culte en introduisant inertie et coûts de transition. Une mission réservée interdit un deuxième engagement incompatible.

Chaque événement important crée une mémoire : source, décision, personnes touchées, intensité, date. La perte d'un proche, la non-tenue d'une promesse, un licenciement ou une ration supplémentaire ne changent pas toute la population de façon uniforme. Les liens personnels sont limités à des relations significatives pour éviter un graphe quadratique. L'interface explique les changements de satisfaction les plus importants.

### 4.4 Enfants et travail

La politique du travail peut autoriser, limiter ou imposer le travail des jeunes, dans la fiction. Exemple validé : la faible masse corporelle peut améliorer certains aspects de la collecte des Rondes, mais jamais supprimer le danger. Un gain de rendement immédiat s'accompagne de risques pour la santé, la scolarité, les familles, la relève et la légitimité. La garde et les acteurs privés peuvent réagir ; les lois ne rendent pas instantanément disponibles tous les enfants. Toute représentation de l'exploitation reste sobre et centrée sur ses conséquences ; les contenus sexuels et le travail du sexe sont strictement réservés aux adultes, sans scènes explicites. Les règles exactes d'âge et de participation seront cohérentes avec les différences entre professions et sources.

## 5. Perception et fin de partie

Le moteur distingue fait réel, rapport officiel, rumeur, témoignage, conviction et estimation. L'influence de la pègre, les croyances clandestines, les complots et la richesse privée ne sont pas omniscients. Un rapport comporte source, date et degré de fiabilité. L'historique visible permet de comprendre une défaite sans nécessairement révéler tout ce qui était secret durant la partie.

Les états de fin sont exclusifs. À la fin d'un pas logique, constater d'abord la mort ou la perte effective du pouvoir et les échecs obligatoires, puis vérifier la victoire ; un chef mort pendant l'accomplissement de l'objectif n'est pas victorieux. [O] Priorité exacte des cas simultanés à confirmer. Une opposition, une motion non aboutie ou une rumeur de coup d'État ne constituent pas une perte effective. Le bilan conserve chronologie, objectifs, causes, pertes, état social, dette, bilan de politique et déblocages ; il n'oblige pas à recommencer pour apprendre ce qui s'est passé.

---

# 02 — Factions, pouvoirs, Conseil et lois

## 1. La société n'est pas partitionnée en blocs

[V] Une personne peut être ouvrière, habitante des bas quartiers, croyante, membre de la garde ou liée à la pègre. Une organisation possède des membres et des dirigeants ; un groupe social est une catégorie de personnes dont les opinions peuvent converger sans organisation formelle ; un partenaire extérieur est un acteur politique distinct. Le Conseil n'est pas l'ensemble de la population.

[P] Une organisation utilise : identifiant, membres, chef(s), actifs, trésorerie, bâtiments, capacités, doctrine, soutien, confiance, influence, visibilité, niveau de relation au dirigeant, demandes actives, promesses, conflits et réseau extérieur. L'influence dérive de la richesse, du nombre et de l'engagement des membres, de la capacité de contrainte, de la représentation et de la maîtrise de services. Le soutien populaire et le pouvoir ne sont donc pas la même chose. Un petit groupe riche peut imposer une négociation. Pas de somme des adhésions religieuses et politiques censée faire 100 % : afficher recouvrements et unités.

### 1.1 Groupes sociaux et organisations intérieures

Les avantages, revendications et comportements ci-dessous sont des adaptations, pas des descriptions canoniques exhaustives.

| ID | Acteur | Nature / origine | Intérêts et levier | Initiatives / déblocages proposés |
|---|---|---|---|---|
| F01 | Bas quartiers / classes populaires | groupe [B] | nourriture, prix, logement, protection, travail ; poids démographique | coopératives, cantine, pétitions, grève |
| F02 | Hauts quartiers / aisés | groupe [B] | propriété, stabilité, distinction, patrimoine ; capital et contacts | logements aisés, services privés, crédit |
| F03 | Marchands | réseau professionnel [B] | liberté des échanges, marges, routes sûres ; biens et jetons | marché avancé, comptoir, crédit |
| F04 | Artisans et industriels | réseau professionnel [B] | outils, stocks, débouchés, salaires ; production | forge/atelier avancé, manufacture |
| F05 | Travailleurs et ouvriers | groupe [B] | rémunération, sécurité, temps, conditions de travail | association, coopérative, cantine |
| F06 | Garde | institution [B] | équipement, solde, justice, contrôle des accès ; force | caserne, école de garde, secours |
| F07 | Pègre | réseau [B] | revenus, protection, impunité, contrôle d'activités ; argent et dépendances | B28, B30, B31, B43 et B45 ; marché parallèle, crédit clandestin |
| F08 | Explorateurs et collecteurs | réseau professionnel [B] | récompenses, soins, équipement, connaissances ; accès à l'extérieur | cour avancée, cartographie, formation |
| F09 | Intellectuels et soignants | groupes à distinguer [P/B] | archives, études, libertés / santé et accès aux soins | bibliothèque, école, laboratoire, dispensaire |
| F10 | Artistes | groupe professionnel [B] | liberté d'expression, ressources, publics | atelier collectif, lieu culturel |
| F11–F15 | Croyances publiques et cachée | organisations [B/R] | voir ci-dessous | selon doctrine et ressources |
| F16 | Conseil | institution [B] | continuité, légitimité, gouvernement, budget ; avis et administration | archives, administration, enquêtes |

F01/F02/F05 sont des catégories, pas automatiquement des associations dotées d'argent. Pour construire, il faut qu'une association, un propriétaire ou une institution réelle porte le projet. Les personnes d'une faction ne sont jamais présumées unanimement d'accord. [P] Dans le premier bac à sable, activer les systèmes communs, puis introduire les organisations les plus complexes par événements plutôt que rendre tous les réseaux immédiatement jouables.

## 2. Croyances : catalogue ancré dans les textes

[B] `84-assembly-house/01-assembly-house-texts-fr.js:42–61, 75–170, 172–251` contient les quatre assemblées publiques et la Racine patiente. Le Cercle existe également dans le tome II ; la théocratie décrite dans le tome III n'est pas automatiquement la même institution. Les constructions proposées ci-dessous ne prétendent pas exister déjà dans le canon.

| ID / nom | Doctrine attestée | Politique et demandes proposées [P] | Progression proposée [P] |
|---|---|---|---|
| F11 Le Cercle (`circle`) | communion avec l'Humus, partage, Offerts ; rapport ambivalent à la liberté individuelle | aide alimentaire, accès à l'Humus, résistance à certaines destructions, liberté des rites | salle de rites → temple communautaire → sanctuaire ; cuisines et entraide |
| F12 Les Témoins de la Cendre (`ashWitnesses`) | mémoire des morts et disparus, vérité des témoignages et registres | dossiers des disparus, funérailles, transparence, enquête sur abus | salle de mémoire → mémorial → archives de la Cendre |
| F13 Les Auditeurs du Bourdon (`humListeners`) | attention aux vibrations, observation prudente, résonateurs, avertissements possibles | financer l'observation, ne pas confondre présage et preuve, sécuriser les collectes | salle d'écoute → observatoire du Bourdon → réseau d'observation |
| F14 La Fraternité de la Dernière Flamme (`lastFlame`) | feu et combustible sacrés, discipline et protection face au monde hostile, proximité historique de certains anciens Brûleurs | réserves de carburant, défense, rites, politique envers le mycélium | chapelle de la Flamme → temple → cathédrale ; garde des réserves |
| F15 La Racine patiente (`patientRoot`) | réseau secret, projet de disparition de l'humanité au profit du mycélium, sabotage et recrutement clandestin | protection de ses activités, silence, influence sur services ; risque d'effondrement | réseau transversal sans bâtiment propre ; contenus et événements secrets, pas de bonus public par défaut |

Ces doctrines créent des préférences, pas des obligations universelles pour chaque croyant. Les Témoins peuvent défendre un disparu même si son groupe est impopulaire ; les Auditeurs peuvent contester une fausse interprétation du Bourdon ; les partisans de la Dernière Flamme ne sont pas tous collaborateurs des Brûleurs. La Racine patiente est cachée à l'interface tant que non découverte, y compris sa présence effective. Distinguer sa cellule des autres croyances ; aucune culpabilité automatique d'un membre du Cercle.

### 2.1 Religion et pouvoir

La fréquentation d'un lieu, l'aide obtenue, les liens familiaux, l'éducation et les réponses aux crises influencent la conversion. Un bâtiment religieux accroît la capacité d'organisation, pas un pourcentage fixe de croyants gagné magiquement. Une population peut être indifférente ou changer d'avis. Les croyances privées et les déclarations publiques diffèrent sous coercition. Les lois peuvent protéger toutes les religions, autoriser certains cultes, favoriser une religion ou restreindre les institutions. Les conséquences passent par les personnes, les droits et l'influence.

## 3. Réseaux extérieurs

[H] `campaign/haven_rules.gd`, `campaign/campaign.gd` : Conseils des bastions, Assemblées libres, Passeurs, Brûleurs. Ils ont des relations, rivalités et contrats. Un chef de bastion ne parle pas automatiquement pour tous les membres de son courant.

| ID | Acteur | Offres et tensions [P] |
|---|---|---|
| X01 | Autres Conseils | commerce, secours, pactes, prix, frontières, compétition, pillage possible |
| X02 | Assemblées libres | accueil, partage, fuyards, entraide ; tensions avec les régimes coercitifs |
| X03 | Passeurs | itinéraires, transport, contacts, information ; engagements et contreparties |
| X04 | Brûleurs | pouvoir supérieur initial, demandes de tribut, pressions, protection ou menace ; émancipation possible |
| X05 | Groupes isolés et convois | négociation locale, risques, marchandises, demande d'accueil |

Les Brûleurs sont une puissance structurante [R/B/H/V]. Conserver dans la fiction les demandes, listes de personnes, dates, escortes, recours et répercussions des départs. Le joueur ne choisit pas librement les exigences de cette puissance. La domination peut évoluer entre soumission, arrangement, négociation, résistance et indépendance ; ces états ne forment pas une progression irréversible. L'émancipation ne signifie pas la disparition de tous les Brûleurs. Les pactes, demandes et représailles sont suivis par interlocuteur, pas seulement par faction. L'occupation durable des bastions voisins n'est pas requise ; l'invasion et le pillage sont abstraits par missions, conséquences et pertes, sans combat contrôlé.

## 4. Demandes et autonomie

[V] Une organisation peut proposer d'investir dans un bâtiment, ou agir sans autorisation selon les lois et le rapport de force. Elle peut aussi demander au dirigeant de payer ou construire un bâtiment débloqué, avec délai. La faveur peut être donnée sans financement public, avec une contrepartie politique et spatiale.

Structure de demande : demandeur, projet, parcelles compatibles, qui finance et possédera, matériel, conditions, échéance éventuelle, promesse acceptée, conséquences de refus et de non-respect, alternatives. Distinction essentielle : autoriser un casino financé par F07 n'est pas promettre de le payer.

| Décision | Conséquence attendue |
|---|---|
| Autoriser sans imposer de parcelle | organisation choisit parmi droits disponibles ; autonomie et relation améliorées |
| Autoriser et imposer un emplacement | contrôle urbain conservé ; coût politique selon emplacement et négociation |
| Autoriser sous conditions | quotas, accès, taxes ou calendrier ; possibilité de refus du porteur |
| Refuser | relation et confiance affectées, projet retiré ou initiative illégale si possible |
| Promettre une construction publique avant une date | réservation de ressources si choisie ; suivi de la promesse, conséquences en cas d'échec |

Exemple : le soutien à F14 débloque la cathédrale. La Fraternité peut demander qu'elle soit achevée sous 20 jours. Le dirigeant peut accepter, négocier un délai, refuser ou proposer une chapelle. L'achèvement exige les ressources, les travailleurs et une parcelle comme tout bâtiment. Si la promesse échoue, l'effet dépend de la cause, de la confiance préalable et de l'importance du projet. Les demandes ne doivent pas apparaître lorsque leur prérequis n'existe pas (sauf demande explicite de recherche ou d'extension). Une demande incompatible avec une autre peut être un dilemme visible.

## 5. Conseil et institutions

[B] Conseil à sept, revue à 90 jours (pas une expiration de siège) et huit axes dans `83-council-house/50-council-house-events.js:539–550`. [V] Le nouveau jeu conserve un dirigeant au pouvoir et des conseillers réels tirés au hasard, remplacés après vacance par un tirage pondéré selon la composition et l'influence contemporaines. Assassinat, vieillesse, maladie, mission ou départ peuvent créer une vacance. Le joueur ne choisit pas automatiquement le successeur. Choix initial de conseillers : option à décider.

[P] Conseil de référence : chef + six sièges. Éligibilité des adultes résidents disponibles ; représentation émergente et non sièges réservés par faction. Poids du candidat = base d'éligibilité × réputation publique × représentation sociale × réseau/influence, avec normalisation et correction des recouvrements. Chaque conseiller conserve ses caractéristiques individuelles, ses réseaux, intérêts et promesses. Un mafieux peut cacher son appartenance. Quand un conseiller meurt, l'historique du siège reste ; un remplaçant n'hérite pas automatiquement de ses alliances. Un joueur qui élimine un rival risque de renforcer l'organisation de celui-ci ou d'être tenu responsable.

[V] Conseil consultatif : les conseillers donnent leurs avis sur les décisions politiques importantes, mais la décision finale appartient au dirigeant. Une majorité contraire n'empêche pas l'adoption d'une loi. Un conseiller contrarié et les personnes dont il porte les intérêts peuvent perdre confiance ou soutien ; les habitants réagissent aussi selon leurs propres opinions, pas par obéissance automatique à leur représentant. L'avis n'est donc ni un veto ni un vote législatif obligatoire. Le joueur peut tenir compte des objections, réviser son choix ou passer outre. Les élections dépendent toujours du régime ; destitution et autres pertes effectives du pouvoir restent possibles. Distinguer consultation, vacances, élections et procédure de destitution (modalités exactes [O]).

[P] Pour les décisions majeures, l'interface présente la position de chaque conseiller, ses motifs connus et les groupes susceptibles de réagir. Enregistrer recommandation, choix du dirigeant, écart et importance de l'enjeu. L'intensité du mécontentement varie selon l'opposition, la confiance et les conséquences, avec mémoire des désaccords ; éviter un malus fixe universel ou un double comptage conseiller/faction/habitant. Une loi contestée peut être adoptée mais mal appliquée : capacité réelle des agents d'exécution, opposition, négociations et rapports de force. Une coalition peut chercher à destituer le chef sans disposer d'un veto sur ses décisions ordinaires.

## 6. Catalogue de politiques

Les huit premières lignes reprennent exactement les axes et positions de [B], libellés traduits. Les conséquences sont des propositions. Les suivantes sont des extensions, à tester progressivement ; L23 et L24 décrivent les politiques d’expédition validées par le créateur. Une décision modifie des droits, coûts, actes autorisés et comportements ; elle ne se résume pas à +5 bonheur.

| ID | Axe | Positions possibles | Conséquences et conflit |
|---|---|---|---|
| L01 | Justice | punitive / équilibrée / clémente | sanctions, recours, confiance, charge de la garde |
| L02 | Ressources | réserves / équilibrées / partagées | distribution publique, famine, confiance, réserve de crise |
| L03 | Commerce | taxé / réglementé / libre | prix, recettes, activité marchande, pénuries |
| L04 | Frontières | fermées / permis / ouvertes | arrivées, commerce, contrôles, risques et familles |
| L05 | Brûleurs | soumission / prudence / résistance | demandes extérieures, peur, autonomie, représailles |
| L06 | Travail | strict / standard / protégé | horaires, rémunération, accidents, disponibilité |
| L07 | Expéditions | prudentes / équilibrées / agressives | missions autorisées, préparation, rendement et risque |
| L08 | Contrebande | répression / tolérance / laisser-faire | contrôle, marchés clandestins, recettes, confiance |
| L09 | Propriété | publique / mixte / privée dominante | construction, stocks, revenus, expropriation/compensation |
| L10 | Urbanisme | autorisation / zones réglementées / libre | contrôle des parcelles, initiative et tensions |
| L11 | Élections | régulières / suspendues / supprimées | légitimité électorale, opposants, risque extra-institutionnel |
| L12 | Exécutif | consultatif / pouvoirs d'urgence / concentré | obligations de consultation, durée, contrôle et contre-pouvoirs ; décision finale au chef [V] |
| L13 | Religions | libres / favorisées / restreintes | lieux, financement, pratiques publiques, clandestinité |
| L14 | Éducation | facultative / accessible / obligatoire selon âge | emploi, compétences, familles et coût |
| L15 | Travail des jeunes | interdit / apprentissage / autorisé / imposé | rendement, formation, familles, risque physique |
| L16 | Soins | payants / subventionnés / universels | attente, accès, budget, santé |
| L17 | Sécurité | civile / renforcée / militarisée | contrôle, coûts, libertés et peur |
| L18 | Information | ouverte / contrôlée / répressive | accès aux rapports, rumeurs, confiance, opposition |
| L19 | Association | libre / autorisée / restreinte | capacité d'organisation, demandes, grèves, clandestinité |
| L20 | Répartition du logement | marché / allocation mixte / publique | loyers, accès et privilèges |
| L21 | Fiscalité | proportionnelle / progressive / exemption ciblée | budget, pouvoir d'achat, activité privée |
| L22 | Mobilisation | volontaire / réserves / réquisition | travail, défense, consentement et opposition |
| L23 | Rémunération après décès en expédition [V] | juste / moyenne / dure | part des morts versée aux familles / redistribuée aux survivants / non versée ; voir 04 §2.4 |
| L24 | Propriété des découvertes publiques [V] | intégralement publique / partage privé autorisé | part publique réelle ; le partage général améliore l’attractivité des contrats, réduit les ressources publiques ; modalités de déblocage par événement, voir 04 §2.5 |

Les réglages chiffrés (salaires, taxes, prix, rations) sont distincts des lois ; la loi détermine sur qui et comment le réglage s'applique. Par exemple, prix maximum imposé aux commerçants ne force pas la production à rester rentable. Une politique de collectivisation prend effet après transfert des biens et réorganisation, pas par conversion instantanée du patrimoine. Une politique de réquisition peut être contestée ou contournée. Les conséquences sensibles sont représentées sans détail opérationnel de violence.

### 6.1 Conservation du pouvoir

[V] Perdre une élection, être destitué, mourir, subir un coup d'État victorieux ou une révolution victorieuse = défaite. [P] Popularité personnelle, soutien au régime, satisfaction matérielle, peur et capacité des opposants sont évaluées séparément. Élection : intention de vote fondée sur intérêts, promesses, confiance, convictions ; l'abstention et les droits électoraux dépendent du régime. Annuler les élections peut être accepté par une majorité satisfaite et rejeté par les intellectuels ou les défenseurs des droits ; une telle annulation n'annule pas les autres modes de perte du pouvoir.

Les formes de régime émergent des lois, de la distribution des ressources et du pouvoir de fait. « Collectiviste », « oligarchique », « théocratique », « mafieux » ou « militaire » sont des descriptions mesurables, pas des classes qui changent tous les habitants d'un coup. Un régime hybride est possible. Des événements ouvrent des réformes, enquêtes, coalitions, motions et crises ; aucune barre de popularité globale ne suffit à calculer la loyauté.

---

# 03 — Économie, ressources, urbanisme et bâtiments

## 1. Une économie réelle à l'échelle du bastion

[V] Les stocks publics et privés, les revenus, les rations, les salaires, les prix et les taxes ont un rôle dans la simulation. La richesse privée ne peut pas être dépensée comme un budget public. Le joueur peut régler salaires, taxes, prix et rations, avec portée définie par les lois. [B] The Bastion possède des carrières rémunérées, des marchés, des réserves, des ateliers, des stocks personnels et des circuits clandestins (`40-world/27-dirty-economy-system.js`, `50-npc/45-npc-personal-economy.js`, districts 45–49, 81–82). [H] Haven contient 17 ressources de terrain et 16 types de construction.

[P] Tout bien appartient à un compte : trésorerie publique, ménage, organisation, commerce, entrepôt public/privé, chargement de mission, stock réservé pour chantier. Chaque opération matérielle est un transfert ou une transformation explicite ; chaque opération financière a un payeur, un bénéficiaire et un motif. Le rapport économique distingue les quantités disponibles, réservées, en transit, perdues et détenues par les privés. Le stock global est dérivé, jamais un deuxième inventaire. Les recettes publiques viennent des taxes, ventes, services, commerce et accords ; dépenses : salaires, achats, contrats, recherches, soins, entretien, tributs, chantiers. Les loyers et prix privés transfèrent de la richesse entre acteurs.

[V] Les découvertes matérielles d’une expédition financée par le Conseil alimentent par défaut ses propres stocks, distincts des patrimoines individuels. Une réforme générale du partage peut transférer une fraction au groupe ; la part restante seule rejoint le compte public. La rémunération est réservée au recrutement, versée au retour selon la politique L23, et non déduite arbitrairement des découvertes. Ne jamais comptabiliser un bien dissimulé comme livré : tout transfert privé, confiscation et restitution doit être traçable (04 §2.4–2.5).

## 2. Catalogue des seize catégories principales

La liste des catégories suit la Fondation v0.2 [V], avec révision des ressources ci-dessous. Les sous-types ci-dessous sont une proposition de classement. Les unités sont abstraites et spécifiques à la catégorie ; ne pas assimiler une unité de métal à un kilogramme ou à une ration. Les valeurs d'équilibrage restent à mesurer.

| ID | Catégorie | Unité de jeu / sous-types | Sources principales | Utilisations |
|---|---|---|---|---|
| R01 | Bois | unité de matériau ; brut, scié | collecte, commerce, scierie | construction, outils, chaleur |
| R02 | Métal | unité ; ferraille, métal préparé | fouilles, mine éventuelle, forge | outils, fortification, armures |
| R03 | Pierre | unité ; pierre/argile classée en matériau minéral | carrière, déblai, commerce | logements, enceintes, ouvrages |
| R04 | Carburant | unité énergétique ; bois converti/charbon, huiles selon procédé | collecte, commerce, transformation | chauffage, forge, véhicules, rites |
| R05 | Nourriture | portions comestibles ou équivalents après préparation ; Rondes brutes, chasse, farine, rations suivies en sous-stocks | collecte, cuisine, conservation | repas, provisions, aide, rémunération en nature |
| R06 | Eau | portion d'eau potable, eau brute à purifier séparée | collecte, source, citerne filtrante | boisson, soins, cuisine, élevage |
| R07 | Retiré (ancien stock Insectes) | identifiant réservé, pas de stock indépendant | — | — |
| R08 | Mycélium | unité de biomasse, plaques préparées | collecte, manufacture, presses | matériaux, connaissances, substances spécifiques |
| R09 | Textiles | unité ; tissu, fibres, peaux | fouilles, atelier, commerce | vêtements, literie, équipement |
| R10 | Médicaments | doses ; remèdes, médicaments anciens | pharmacie, fouilles, commerce | soins et prévention |
| R11 | Outils | unités utilisables, état | atelier, forge, fouilles | productivité, réparation, chantier |
| R12 | Armes | équipement, état | forge, atelier, fouilles, commerce | garde et missions autorisées |
| R13 | Armures | équipement, état | atelier, forge | protection des volontaires |
| R14 | Véhicules | véhicules en état, immobilisés ou réservés | récupération, mécanique, commerce | convois, transport, évacuation |
| R15 | Pièces | unité de composants mécaniques | fouilles, démontage, atelier | entretien, pompes, véhicules |
| R16 | Jetons | monnaie entière | transfert, échanges, fiscalité | rémunérations, dépenses et dette |

**Règles de classification :** les Rondes sont une ressource centrale de nourriture et matière selon recette ; leur stock brut peut être affiché séparément sous R05 sans être additionné aux portions disponibles. B09 produit directement R05 ; aucun stock indépendant d’insectes. Le mycélium brut et les plaques ne sont pas interchangeables ; l'eau de mycélium, substance particulière attestée [B/R], n'est jamais R06 potable. Les rares plantes ou racines cultivées sous protection (le Jardin du tome III, jardin de racines de Haven) sont possibles dans des scénarios ou technologies spécifiques, pas comme agriculture banale de fruits et légumes. Pas de compteurs indépendants pour chaque objet de The Bastion au départ : un registre de sous-types permet une future expansion. Population, effectif au travail et temps de travail ne sont pas des stocks consommables.

## 3. Flux et chaînes de production

| Chaîne | Entrée | Transformation / bâtiment | Sortie / usage | Contrainte |
|---|---|---|---|---|
| Rondes | mission et temps | B14 | viande, cuir, carburant | distance, danger, pertes |
| Insectes | eau, travail, éventuellement aliments | B09 | R05 : 40/90/160 kg par jour | reproduction, hygiène, eau |
| Bois | collecte extérieure, R01 brut | B13 | R01 scié | travail, outils |
| Métal | ferraille R02 | B12 | métal préparé, R11/R12 selon ordre | carburant, compétence |
| Mycélium | collecte locale et Rondes facultatives | B14 | eau de mycélium, cuir, carburant, viande de Ronde si apport | travail, disponibilité |
| Eau | source/collecte R06 brute | B06/B07 | R06 potable | filtration, capacité |
| Chasse et cuir | chasse locale, cuir facultatif | B11 | nourriture et vêtements ; bonus vêtements avec cuir | capacité, travail, stock de cuir |
| Textiles | R09 brut | B15 | équipement, R09 préparé | artisan, outils |
| Mécanique | R02, R15, R11 | B16 | réparation R14, machines et pièces | carburant, pièces, mécanicien |
| Médecine | R10, eau, personnel | B17/B18 | soins, médicaments selon recherche | capacité, accès |
| Construction | R01, R02, R03, R11, travail | chantier | bâtiment achevé | parcelle, durée, matériaux, lois |
| Culture et cultes | temps, lieu, personnel, fournitures | B23–B32 | services, adhésion, bonheur, information | accès, doctrine, budget |

Un bâtiment ne produit pas sans entrées. Le rendement peut être calculé comme capacité nominale × occupation des postes × compétence × santé/état de l'équipement × disponibilité des intrants, avec plafonnement par le stock réellement consommable. Éviter de multiplier deux fois l'effet de la compétence. Arrondir les portions selon une règle commune ; réserver les intrants avant production, conserver les fractions si nécessaire. Les travaux publics ont également des postes ; un ouvrier ne peut être simultanément en mission et sur un chantier. Les emplois privés sont rémunérés par leur propriétaire, pas toujours par le Conseil.

### 3.1 Services, achats et pénurie

Chaque ménage reçoit ou acquiert de quoi consommer selon les règles de distribution. Rations publiques : priorité définie, quota par personne et stock réel ; si manque, appliquer une règle explicite de partage/priorité et enregistrer le manque. Marché : offre, demande, disponibilité, pouvoir d'achat, prix plafonné ou libre. Un prix maximum ne crée pas de marchandises. L'accès aux soins dépend de la capacité en créneaux, des médicaments et du mode de paiement ; l'argent seul ne guérit pas une personne. La nourriture vieillit ; détérioration plus lente dans un entrepôt adapté, perte comptabilisée. La consommation de combustible pour chaleur, ateliers et véhicules concurrence les réserves de crise.

Le panneau économique affiche au minimum : stock public libre, total connu, production/consommation par jour, capacité, jours de réserve estimés, flux des missions et engagements. Un taux d'impôt ne peut pas créer un revenu absent. Les achats de l'État sont payés aux fournisseurs. Il est possible de produire de la richesse publique tout en appauvrissant la population ; le scénario et la politique en tiennent compte.

## 4. Urbanisme par secteurs et parcelles [V]

Le bastion est un espace protégé et fini. Chaque secteur est un module de carte avec voies, points de raccordement, limites, terrains, risques, nombre de parcelles et éventuels bâtiments existants. Un petit bastion peut posséder 3 parcelles au départ ; une extension peut ouvrir 4 nouvelles parcelles. Les bastions plus développés utilisent d'autres configurations.

Cycle d'extension : découvrir/reconnaître le secteur adjacent → décider de l'annexion → débroussailler/déblayer et traiter le danger via contrat ou travail → payer et réaliser l'enceinte/porte → relier au réseau de chemins → ouvrir les parcelles. Enceinte extérieure achevée avant désactivation de l'ancienne séparation ; aucune route ouverte involontairement. Le bois ou la pierre issus du déblai entrent dans le stock du porteur après travail, pas automatiquement à l'achat du secteur. Les travaux en dehors des murs comportent un risque et peuvent être interrompus. L'extension doit être adjacente, compatible topologiquement et protégée.

Une parcelle accueille un bâtiment ou un bloc de logements. Exemple validé : 25 logements populaires ou 5 hauts par parcelle. [P] Les capacités sont des logements/ménages, pas automatiquement des personnes. L'attribution d'une place respecte taille du ménage et politique. Les voies, enceintes et portes sont une couche de secteur et ne consomment pas systématiquement une parcelle de bâtiment. Les bâtiments au niveau supérieur conservent leur parcelle sauf besoin explicite d'une deuxième place ou d'un autre secteur ; signaler le besoin avant engagement. Les logements collectifs, les bâtiments clés et l'extension doivent entrer dans le nombre de parcelles réel, jamais être superposés.

### 4.1 Propriété et construction

Chaque parcelle a propriétaire/autorité, état, type de bâtiment autorisé, occupant, droits d'accès, projet éventuel. Le coût d'opportunité d'une parcelle est politique. Un acteur qui propose un casino ou une église peut financer le chantier ou demander des fonds publics ; l'acceptation n'est pas forcément une subvention. L'État peut choisir un emplacement, imposer des conditions ou laisser le porteur décider. Avec une liberté étendue, les organisations peuvent construire sans demander l'autorisation sur les parcelles auxquelles elles ont accès. Le contrôle des droits et ressources s'applique aussi aux constructions clandestines : aucun bâtiment ne surgit gratuitement.

Amélioration : niveau suivant débloqué par technologie, faction ou événement, coût et travailleurs réservés, travaux pendant lesquels la capacité peut baisser, puis augmentation de capacité/qualité. Démolition, reconstruction, vente, privatisation et nationalisation ont des coûts, droits, conséquences et perte temporaire de service. Une infrastructure dangereuse ou dégradée doit être réparée. Une faction peut donner un délai pour achever un bâtiment après déblocage, pas seulement le rechercher.

## 5. Catalogue de bâtiments

**Lecture :** [B] indique un lieu/fonction de The Bastion ; [H] un équivalent de Haven ; [P] une proposition nouvelle. Tous les noms de niveaux, recettes, capacités et mécanismes de Beyond Survival restent [P]. N1–N3 ne sont pas obligatoires pour tous les bâtiments. Codes de recherche Txx et factions Fxx détaillés dans les parties 02 et 05. « Départ » signifie candidat au bac à sable pilote, pas présence dans tous les bastions. Les 13 pôles de The Bastion/ancien Beyond sont couverts (porte/caserne, cour d'expéditions, infirmerie, marché, insectes, mycélium, entrepôts, forge/ateliers, restaurant, bas, Conseil, assemblées, haut).

| ID | Bâtiment / niveaux proposés | Fonction et personnel | Intrants majeurs / prérequis N2+ | Priorité / source |
|---|---|---|---|---|
| B01 | Maison du Conseil → administration → siège élargi | unique et indestructible ; siège du Conseil, consultation individuelle des conseillers, registres, projets, secrétaires | R01/R02/R03 ; T23 | départ [B] |
| B02 | Logements populaires → bloc rénové → habitat salubre | 25 logements N1, capacité/qualité évolutives | R01/R03, eau/chaleur ; T04/T05 | départ [B] |
| B03 | Logements aisés → maisons confortables → résidence | 5 logements N1, qualité, loyers | R01/R02/R03/R09 ; T05 | départ [B] |
| B04 | Porte / poste d'entrée → porte renforcée | admissions, contrôle, gardes, accès | R01/R02/R03 ; T18 ; couche secteur | départ [B/H] |
| B05 | Enceinte → murs renforcés → enceinte avancée | protection secteur, entretien | R01/R02/R03, travail ; T18/T19 ; couche secteur | départ [B/H] |
| B06 | Point d'eau → citerne → réseau de citernes | Collecte et stockage d’eau brute ; hygiène et approvisionnement de B07 | R03/R15 ; T01 | [V] |
| B07 | Filtration → station de purification | Transformation de l’eau brute en eau potable | eau brute, outils, pièces ; T01/T02 | [V] |
| B08 | Réserve → entrepôt → dépôt spécialisé | stockage, manutention, inventaire | R01/R02/R03 ; T03 | départ [B/H] |
| B09 | Couvées d’insectes → manufacture → complexe | nourriture directe : 40/90/160 kg par jour | eau, travail ; T06/T07 | [V] |
| B10 | Cuisine commune → restaurant commun → grande cuisine | prépare et distribue les repas | R05/R06/R04 ; T08 | [V] |
| B11 | Drying Racks → atelier de chasse et cuir → atelier développé | chasse locale : nourriture et vêtements ; surplus de vêtements avec cuir | cuir, travail, outils | [V] |
| B12 | Forge → forge améliorée → manufacture métallurgique | outils, armes, armures ; répartition réglable en pourcentages | R02/R04/R11 ; T10/T20 | [V] |
| B13 | Atelier bois → scierie → scierie avancée | Bûcherons envoyés dans les environs pour récolter du bois ; rendement croissant | R01/R11 ; T09 | [V] |
| B14 | Mycelium Works → manufacture → presses avancées | collecte locale ; eau de mycélium, cuir, carburant ; transformation des Rondes | Rondes facultatives, travail | [V] |
| B15 | Atelier polyvalent → textile / artisanat avancé | Faible fabrication de pièces mécaniques ; entretien des bâtiments conditionné au stock de pièces ; expéditions essentielles en complément | métal, outils, pièces mécaniques ; recettes à équilibrer | [V] |
| B16 | Atelier de réparation → garage → centre mécanique | Réparation et fabrication de véhicules ; utilisation des véhicules dans les expéditions | R02/R15/R04 ; T14/T15 | [V] |
| B17 | Dispensaire → infirmerie → hôpital | soins, triage, quarantaine ; médecins, aides | R10/R06/R09 ; T16 | départ [B/H] |
| B18 | Pharmacie → atelier de remèdes → laboratoire médical | Fabrication de médicaments à partir de plantes récoltées localement en faible quantité, bois, mycélium et eau de mycélium | bois, mycélium, eau de mycélium, plantes locales ; T17 | [V] |
| B19 | Marché → halle → marché régional | étals, échanges ; vendeurs, porteurs | R01/R03 ; T24/F03 | départ [B] |
| B20 | Cour des expéditions → dépôt de mission → relais logistique | 1/2/3 lancements par jour ; plusieurs bâtiments cumulables | volontaires, équipement, budget | [V] |
| B21 | Caserne → caserne renforcée → centre de commandement | entraînement, garde, missions | R12/R13/R06/R05 ; T19/F06 | départ [B] |
| B22 | Tour de guet → poste d'observation | observation, alerte, gardes | R01/R02 ; T18 | tôt [H] |
| B23 | Maison des assemblées → salles supplémentaires | Maison du peuple : cultes publics, cérémonies et rassemblements communautaires ; les religions suffisamment influentes peuvent demander leur propre édifice (B24–B27) par événement. | R01/R03 ; T28 | [V] |
| B24 | Salle du Cercle → temple → sanctuaire | Entraide, solidarité, réduction des tensions et augmentation du nombre de fidèles | F11/T29, R01/R03/R05 | [V] |
| B25 | Salle de mémoire → mémorial → archives de la Cendre | soutien psychologique après décès et catastrophes | F12/T30, R01/R03 | [V] |
| B26 | Salle d’écoute → observatoire du Bourdon → réseau d’observation | religion et communications radio extérieures | personnel de la religion, F13/T31 | [V] |
| B27 | Chapelle de la Flamme → temple → cathédrale | Courage, discipline, ferveur et augmentation du nombre de fidèles | F14/T32, R03/R02/R04 | [V] |
| B28 | Repaire des contrebandiers → cache organisée → réseau de contrebande | marché noir, contrebandiers | F07, événement uniquement | selon influence [V] |
| B29 | Cantine associative → cuisine solidaire | Repas gratuits sans recettes ; nombre de repas distribués réglable par le dirigeant | F01/F05/F11, R05/R06 | [V] |
| B30 | Tripot → casino → grand casino | jeux, emplois, recettes et risques sociaux | F07/T33, R01/R02, capital privé, événement uniquement | tôt [B/P] |
| B31 | Bar → établissement de loisirs → grand bar | alcool, sociabilité, emprise mafieuse | F07, événement uniquement | [V] |
| B32 | Atelier artistique → maison culturelle | Création artistique, bonheur, culture et revenus liés aux artistes | F10/T34, R01/R09 | [V] |
| B33 | École → centre de formation → école supérieure | Éducation des enfants, formation professionnelle des adultes et légère contribution scientifique | T25/T26, R01/R03 | [V] |
| B34 | Bibliothèque / archives → centre de savoir | Développement intellectuel, compétences et contribution scientifique | F09/T25, R01/R03 | [V] |
| B35 | Laboratoire → institut de recherche | Recherche et déblocage de technologies | T26/T27, R15/R11 | [V] |
| B36 | Comptoir → entrepôt commercial → comptoir régional | unique ; quantité maximale par commande croissante, caravanes aléatoires | bastions découverts, fonds | [V] |
| B37 | Réseau de crédit → institution financière | dépôts et prêts publics avec intérêts ; modalités à arbitrer | jetons réels | [P] |
| B38 | Coopérative → dépôt coopératif → centre de réserve | Stockage cumulable ; réduction d’usure non cumulable, seul le meilleur niveau compte | personnel, matériaux | [V] |
| B39 | Jardin protégé de racines | Production alimentaire complémentaire inférieure à B09 au même niveau ; amélioration légère du contentement lors des repas à la cantine, croissante avec le niveau | T37, terrain compatible, R06 | [V] |
| B40 | Lieu de justice → cour / lieu de détention | Justice, jugement des criminels et sanctions | B01/B21, R01/R03 | [V] |
| B41 | Relais des Passeurs | régulation de l’immigration et de l’émigration, quotas | politique migratoire | [V] |
| B42 | Place publique / espace civique | Rencontres, discours, manifestations, événements et augmentation du bonheur | R01/R03 ; voie/espace commun | [V] |
| B43 | Maison de passe → établissement développé → grande maison de passe | prostitution adulte, satisfaction et opposition morale | F07, événement uniquement | selon influence [V] |
| B44 | Potence / lieu de sanction publique | Exécutions publiques, intimidation et réactions négatives selon les convictions | loi et pouvoir de fait, demande possible | [V] |

| B45 | Maison du parrain → résidence → quartier général | soutien mafieux, emprise, prêts coûteux au Conseil | F07, événement ; 3 des 4 autres établissements | [V] |

Les lieux clandestins peuvent être des usages d'un bâtiment existant, non une parcelle visible de façon omnisciente. Un poste de soin, atelier ou cuisine peut être intégré à un pôle existant en scénario compact, mais les capacités et coûts restent attribués. Les niveaux 2–3 ne créent pas un nouveau service sans personnel ni recherche. Les bâtiments de l'ancien Beyond (références urbaines [A]) sont une bibliothèque de formes et ambiance, non des scènes 3D à importer. Prioriser 13 pôles, variantes et icônes fonctionnelles avant les 45 entrées complètes.


### 5 — Complément validé : les cinq bâtiments de la pègre (F07)

B28, B30, B31, B43 et B45 sont uniques par bastion, à trois niveaux. Le Conseil ne peut pas les construire directement. La pègre finance et propose ou impose leur création par événement, selon son influence, ses ressources et les parcelles disponibles. Le dirigeant peut autoriser, refuser, négocier ou céder à la pression. Les agrandissements relèvent du même principe.

- B28 — Marché noir : le Conseil peut acheter des matériaux rares ou indisponibles ailleurs, à des prix exorbitants, avec livraison fiable depuis les stocks disponibles. Les transactions enrichissent la pègre ; l'activité accroît progressivement criminalité et influence.
- B30 — Jeux d'argent : le dirigeant peut engager les fonds de la ville, gagner ou perdre réellement les sommes mises en jeu. Les gains et pertes affectent le trésor, sans création fictive de fonds.
- B43 — Maison de passe : services sexuels entre adultes ; améliore le bonheur de certains habitants, notamment des hommes et de certaines femmes, et dégrade l'appréciation du dirigeant chez certains religieux ou intellectuels. Effets selon préférences individuelles, sans automatisme universel.
- B31 — Bar : alcool à approvisionnement abstrait, places limitées, sociabilité et bonheur, risques sociaux.
- B45 — Maison du parrain : le Conseil peut emprunter auprès de la pègre à des intérêts très élevés ; forte hausse de l'appréciation du dirigeant par la pègre, mais forte augmentation de son emprise sur le bastion.

Chaque bâtiment augmente l'influence mafieuse, davantage aux niveaux supérieurs. Le plafond de leur emprise structurelle cumulée est fixé à 80 % : une résistance politique, religieuse ou populaire subsiste toujours. Cette emprise ne se confond ni avec la criminalité ni avec l'appréciation du dirigeant par la pègre. Grille proposée à équilibrer (points de pourcentage ; plafond de 80 % validé) :

| Bâtiment | Niveau 1 | Niveau 2 | Niveau 3 |
|---|---:|---:|---:|
| B28 | 3 | 8 | 15 |
| B30 | 3 | 8 | 15 |
| B31 | Bar → établissement de loisirs → grand bar | alcool, sociabilité, emprise mafieuse | F07, événement uniquement | [V] |
| B43 | 3 | 8 | 15 |
| B45 | Maison du parrain → résidence → quartier général | soutien mafieux, emprise, prêts coûteux au Conseil | F07, événement ; 3 des 4 autres établissements | [V] |
| Total | 16 | 41 | 80 |

Un bâtiment absent contribue zéro. Le B45 ne peut faire l'objet d'un événement de construction que si au moins trois des quatre bâtiments B28, B30, B31 et B43 existent simultanément, chacun au niveau 1 ou supérieur. Leur ordre de création est libre. Cette condition est vérifiée lors de la construction, non comme condition de maintien : la disparition ultérieure de l'un des établissements ne détruit pas automatiquement le B45, mais réduit l'emprise cumulée. Prix, probabilités et effets temporels restent à équilibrer. La fermeture relève de décisions politiques ou d'opérations de la Garde, non de la démolition publique ordinaire.

La Racine patiente (F15) ne possède aucun bâtiment propre : réseau clandestin transversal, événements et découverte de membres, sans temple ni parcelle dédiée.

## 6. Valeurs pilote, non définitives

Proposition d'unité : une ration et une portion d'eau par personne et jour (ajustements individuels possibles). Pour 120 habitants, besoin nominal 120 rations et 120 eaux/jour. B09 produit directement 40/90/160 kg de nourriture par jour à plein rendement. B10 prépare les repas ; la conversion kg/ration et les besoins en eau restent à équilibrer.

Exemple de coûts de test (R01 bois / R02 métal / R03 pierre / R16 jetons ; le travail est en journées-personnes, frais et salaires explicités au moment de validation économique) :

| Projet | Bois | Métal | Pierre | Jetons hors salaires | Travail |
|---|---:|---:|---:|---:|---:|
| Extension de 4 parcelles, déblai + enceinte | 120 | 30 | 160 | 70 | 80 |
| B02 logement populaire N1 | 70 | 10 | 50 | 25 | 24 |
| B06 citerne N1 | 20 | 12 | 45 | 20 | 15 |
| B09 insectes N1 | 35 | 10 | 15 | 30 | 24 |
| B12 forge N1 | 25 | 30 | 35 | 35 | 30 |
| B17 dispensaire N1 | 35 | 10 | 25 | 25 | 20 |
| B27 temple → cathédrale | 110 | 40 | 180 | 120 | 100 |
| B30 tripot → casino | 60 | 15 | 30 | 60 | 30 |

Ces chiffres sont des bancs d'essai, pas une économie déjà équilibrée. Les salaires de chantier sont des transferts supplémentaires ; les ressources nécessaires au fonctionnement sont distinctes. Un délai de construction dépend des travailleurs disponibles : 24 journées-personnes peuvent prendre 4 jours avec six travailleurs efficaces ou 12 jours avec deux, hors interruptions. Tester les réserves et la possibilité de finir un chantier avant une échéance.

---

# 04 — Métiers, compétences, missions et monde extérieur

## 1. Registres issus de The Bastion

Les 38 occupations de `50-npc/00-npc-data.js` et les 32 compétences de `20-character/00-character-data.js` sont reprises comme référentiel de départ [B]. Les âges, salaires et horaires de The Bastion sont des paramètres historiques, pas des lois universelles. Un métier décrit une activité ; les compétences sont des capacités transversales ; un ancien métier décrit le passé du dirigeant ; une faction décrit une appartenance ou relation. Ne jamais confondre ces quatre objets. Le tableau associe les occupations existantes à des fonctions de gestion [P].

| ID source [B] | Métier / état | Emploi et compétence dominante [P] |
|---|---|---|
| guard | Garde | B04/B21 ; combat, observation |
| clerk | Employé administratif | B01 ; raisonnement, apprentissage |
| scout | Éclaireur | B20, M04 ; navigation, observation |
| scavenger | Fouilleur | B20, M03 ; fouille, estimation |
| hunter | Chasseur | B20, M02 ; collecte, survie |
| rondeRunner | Cueilleur de Rondes | M01 ; mycologie, agilité, survie |
| driver | Conducteur | B20, convois ; mécanique, navigation |
| medic | Médecin / soignant | B17 ; médecine |
| pharmacist | Pharmacien | B18 ; pharmacologie |
| orderly | Aide-soignant | B17 ; médecine, empathie |
| vendor | Vendeur | B19 ; commerce |
| courier | Coursier | B19/B20 ; navigation, endurance |
| artist | Artiste | B32/B42 ; empathie, raisonnement |
| insectKeeper | Éleveur d'insectes | B09 ; collecte, conservation |
| repairer | Réparateur | B12/B15/B16 ; artisanat, mécanique |
| myceliumWorker | Ouvrier du mycélium | B14 ; mycologie |
| rondeCutter | Coupeur de Rondes | B14 ou B10 selon recette ; mycologie, artisanat |
| chemist | Chimiste | B14/B18/B35 ; pharmacologie, raisonnement |
| porter | Porteur | B08, chantiers ; force, endurance |
| storekeeper | Magasinier | B08 ; estimation, raisonnement |
| blacksmith | Forgeron | B12 ; métallurgie |
| mechanic | Mécanicien | B16 ; mécanique |
| cook | Cuisinier | B10/B11 ; cuisine, conservation |
| server | Serveur | B10/B31 ; commerce, empathie |
| dealer | Revendeur | marchés autorisés ou clandestins ; commerce, réseau |
| escort | Travail du sexe adulte | activité privée, selon lois ; uniquement adultes, traitement non explicite |
| smuggler | Contrebandier | réseaux privés ; navigation, discrétion |
| fence | Receleur | réseaux privés ; estimation, commerce |
| adviser | Conseiller | B01 ; persuasion, raisonnement |
| secretary | Secrétaire | B01 ; apprentissage, raisonnement |
| official | Officiel | B01 ; administration, éloquence |
| priest | Prêtre | B23–B27 ; éloquence, empathie |
| preacher | Prédicateur | B23–B27 ; persuasion, éloquence |
| caretaker | Gardien / entretien | B23, bâtiments publics ; artisanat |
| servant | Domestique | ménages et B03/B43 ; entretien et services |
| unemployed | Sans emploi | état, pas un poste ; recherche de travail |
| apprentice | Apprenti | formation, atelier/école ; statut selon loi et âge |
| child | Enfant | statut, besoins et apprentissage ; travail selon lois et règles d'âge |

Nouveaux rôles candidats [P] : ouvrier de chantier, bûcheron, enseignant, chercheur, responsable d'exploitation, marchand de convoi, chef militaire. Ce sont d'abord des tâches spécialisées qui peuvent être tenues par des occupations existantes ; ajouter un identifiant uniquement s'il introduit un comportement utile. La qualification ne découle pas de la profession : un forgeron expert n'est pas forcément un vétéran militaire.

### 1.1 Compétences, toutes les 32 entrées [B]

Les noms français ci-dessous sont des libellés de travail. Aucun système n'a besoin de calculer les 32 valeurs à chaque tick. Une mission ou un emploi sélectionne seulement les compétences pertinentes.

| Domaine de source | Identifiants et libellés | Usage en gestion [P] |
|---|---|---|
| Physique (5) | `strength` force ; `endurance` endurance ; `agility` agilité ; `combat` combat ; `stealth` discrétion | travail, transport, défense, missions |
| Survie (5) | `survival` survie ; `navigation` navigation ; `scavenging` fouille ; `trapping` piégeage et collecte ; `fireHandling` maîtrise du feu | extérieur, repérage, récupération, sécurité |
| Pratique (7) | `cooking` cuisine ; `preservation` conservation ; `medicine` médecine ; `mycology` mycologie ; `metalworking` métallurgie ; `crafting` artisanat ; `mechanics` mécanique | ateliers, nourriture, soins, chantiers |
| Mentale/sociale (15) | `learning` apprentissage ; `reasoning` raisonnement ; `observation` observation ; `instinct` instinct ; `persuasion` persuasion ; `empathy` empathie ; `intimidation` intimidation ; `deception` tromperie ; `willpower` volonté ; `composure` sang-froid ; `oratory` éloquence ; `streetwise` connaissance des réseaux ; `appraisal` estimation ; `commerce` commerce ; `pharmacology` pharmacologie | recherche, politique, commerce, soins, enquêtes et rapports |

Progression : le travail et les missions effectuées entraînent les compétences utilisées, l'apprentissage accélère la progression, les blessures peuvent la limiter. Un vétéran doit posséder expérience ET compétences pertinentes ; des seuils de test 0–39 / 40–64 / 65–84 / 85+ avec nombre de missions réussies à calibrer. Le rang est évalué par type de mission, pas par richesse. L'école, l'apprentissage et l'entraînement produisent de la capacité future au prix du temps de travail actuel.

## 2. Contrats, pas de contrôle direct [V]

Un contrat est une mission avec commanditaire, objectif, lieu, enveloppe maximale, qualification(s) préférée(s), limite d'effectif facultative, date d'ouverture, délai, matériel fourni, politique de propriété du résultat et conditions de rémunération au retour, annoncées avant engagement. Il peut être public, privé, religieux ou clandestin. La garde et les expéditions utilisent le même mécanisme d'engagement autonome ; un service permanent (garde salariée) est différent d'un contrat temporaire. Pas d'ordre individuel à chaque soldat. Le commanditaire peut publier un objectif, une préférence et des contraintes, et éventuellement autoriser départ incomplet ou retarder la mission.

### 2.1 Candidature puis composition

1. Filtrer les résidents disponibles, aptes selon mission, lois et santé ; pas de double réservation. Une compétence faible n'est pas automatiquement éliminatoire si le risque est autorisé.
2. Chaque candidat évalue la mission : durée, danger perçu, alternative salariale, équipement, famille, patrimoine, besoin d'argent, traits, convictions, relation au commanditaire. Il peut refuser ou proposer un prix. Les offres individuelles sont variables, non un salaire uniforme par personne.
3. La préférence annoncée rend l'appel plus attrayant pour la catégorie ciblée et influence la sélection. Une forte rémunération peut attirer les vétérans, mais leur nombre réel et leurs attentes les limitent. Des amateurs désespérés peuvent accepter des rémunérations plus basses et des risques plus grands.
4. Constituer une équipe selon objectif et préférence, sans dépasser le budget ni la limite de taille. Le responsable de recrutement sélectionne autonomement parmi les offres ; sa compétence et ses intérêts peuvent influencer la qualité, sans inventer des candidats.
5. Réserver simultanément argent, matériel et personnes. Préparer, partir si critères satisfaits, ou attendre/annuler. Ne pas facturer un volontaire non retenu. Afficher l'effectif prévu et le coût réservé, puis le réel quand connu.
6. Résoudre trajet, travail, événements, retour, pertes, blessures, livraison, éventuelle dissimulation et paiement au retour selon les politiques applicables. Les survivants reprennent leurs activités ; les absents et morts restent identifiables dans le registre. Aucun volontaire ne réapparaît magiquement.

Une préférence n'est pas une exigence absolue. Un niveau minimum strict est une option proposée, distincte du niveau privilégié ; préférer des vétérans sans candidats vétérans peut produire une équipe plus faible, si les conditions le permettent. L'interface affiche les raisons des candidatures faibles et les limites de l'information.

### 2.2 Exemple d'enveloppe (corrige les maquettes antérieures)

Exemple illustratif : 120 jetons **au total**, pas 120 par personne. Effectif illimité au sens absence de plafond choisi ; il existe évidemment un nombre réel de résidents et des besoins matériels.

| Qualification | Préférence vétérans | Préférence amateurs |
|---|---:|---:|
| Amateurs | 0 | 10 |
| Confirmés | 1 | 5 |
| Experts | 2 | 1 |
| Vétérans | 3 | 0 |
| Total | 6 | 16 |
| Exemple de coût par rang | 1×9 + 2×15 + 3×27 = 120 | 10×6 + 5×9 + 1×15 = 120 |

Ces chiffres, fournis comme intention de gameplay, sont réalisables avec une population et des offres compatibles ; ils ne sont pas un résultat garanti de chaque recrutement. Avec une limite de six, une équipe amateur peut coûter nettement moins que l'enveloppe : six candidats à 6 jetons coûtent 36 ; six offres individuelles à 10, 11, 11, 12, 12 et 14 coûtent 70 dans une autre configuration. Le budget inutilisé reste libre (ou libéré de la réservation). Une équipe nombreuse consomme davantage de provisions et peut exposer davantage de personnes au risque, même avec le même budget de récompense. Les provisions et équipements peuvent être payés en sus ; l'interface montre le coût complet.

**À tester :** mêmes candidats et enveloppe 120, changer uniquement la préférence doit changer la composition. Augmenter le budget ne doit pas créer des vétérans inexistants ; imposer une limite ne doit pas obliger à dépenser le reste. Le recrutement n'est pas un achat automatique d'une équipe parfaite.

### 2.3 Formule de travail proposée

Estimation individuelle d'attractivité = avantage financier attendu + motivation personnelle/factionnelle − coût de temps − danger perçu − manque de matériel − coût familial. Le prix minimal demandé est influencé par la durée, la qualification, le danger et le besoin d'argent. Les candidats répondent si l'attractivité est suffisante, avec variance déterministe par graine. Le recruteur attribue une priorité selon préférence, pertinence des compétences, besoin de rôles, coût et personnalité. Prévoir des candidatures moins idéales, mais jamais un dépassement involontaire du budget. Algorithme à prototyper : allocation progressive et sélection pondérée, pas simple tri du coût ni simple filtre de niveau. Évaluer les résultats sur au moins 100 graines avant gel des barèmes.

### 2.4 Rémunération au retour et décès [V]

L’enveloppe maximale reste un plafond : chaque volontaire retenu reçoit une part convenue individuellement. À l’engagement, réserver la somme des parts sans la verser ; régler les survivants à leur retour. La politique L23 détermine ce qui advient des parts des membres morts pendant l’expédition. Les termes juste, moyenne et dure sont ceux proposés par le créateur, non une évaluation morale universelle.

| Politique | Survivants | Parts des morts | Dépense publique |
|---|---|---|---|
| Juste | chacun sa part convenue | versées aux familles | total des parts si tous les bénéficiaires sont identifiés |
| Moyenne | chacun sa part + redistribution des parts des morts | redistribuées aux survivants | total des parts s’il existe des survivants |
| Dure | chacun sa part convenue | non payées ; réserve correspondante libérée | seules les parts des survivants |

**Exemple [P], quatre membres :** parts convenues 20, 25, 30 et 45, total 120 ; les membres à 25 et 30 meurent. En politique juste, survivants 20 et 45, familles 25 et 30 ; dépense 120. En politique moyenne, exemple de partage à parts égales : 47 et 73 (55 redistribués, arrondi d’un jeton expliqué), dépense 120. En politique dure, survivants 20 et 45, familles 0 ; dépense 65 et 55 libérés. Le mode précis de redistribution (égal ou proportionnel), l'absence de famille, les disparus et l'expédition sans survivant restent [O] ; aucune somme ne doit être créée ou versée deux fois.

[P] Conserver un instantané des règles lors de l’engagement afin de ne pas modifier rétroactivement une promesse. Une évolution politique s’applique aux nouveaux contrats, sauf événement explicite de renégociation. En cas de retour échelonné, réserver jusqu’à confirmation du sort des absents et clôture des parts à répartir ; définir le traitement du retour incomplet, du rappel et de l’annulation par test. Les candidats évaluent le paiement attendu, le danger et la protection des proches : une politique dure peut être moins attractive pour ceux qui ont une famille, une politique moyenne peut attirer différemment selon les traits ; aucune réaction uniforme n’est garantie. Séparer récompense, frais de mission et biens découverts. Annulation avant départ : libérer les réservations moins coûts déjà encourus.

### 2.5 Propriété des découvertes et fraude [V]

Toute découverte matérielle d’une expédition financée par le Conseil appartient au Conseil par défaut (L24). Le rapport décrit les biens trouvés, consommés ou perdus pendant le trajet et effectivement livrés ; le registre réel distingue également les biens dissimulés, inconnus du joueur tant qu’aucun indice ne les révèle. Les connaissances rejoignent le registre public selon les découvertes effectivement communiquées. Pas de partage privé systématique, ni de choix de partage indépendant pour chaque contrat public.

La tentation de conserver des biens peut produire un événement au retour (E077), selon opportunité, besoin d’argent, traits, loyauté et contrôle. Le joueur peut sanctionner selon la justice, se montrer clément et avertir (une récidive peut déclencher E078), ou légaliser une part privée pour **toutes les expéditions publiques** à l’avenir (E079). La réforme réduit la part de ressources livrée au Conseil, mais augmente l’intérêt de s’engager. Le taux de partage, les biens éventuellement exclus, le traitement du lot saisi et le passage inverse à la propriété intégrale restent [P/O]. Les récompenses convenues restent distinctes du partage des biens. Le moteur journalise les transferts, et ne crée jamais une copie des découvertes.

[P] Exemple : 100 unités de métal récupérées, dont 10 cachées. Le Conseil reçoit 90 avant enquête ; si la dissimulation est découverte et les 10 restituées, il reçoit 100 au total. Après réforme, une part privée illustrative de 20 % laisserait 80 unités publiques et 20 aux volontaires pour une nouvelle mission de même rendement, sans duplication. Les contrats d’acteurs privés relèvent de leur propre propriété et des lois générales ; leur régime exact reste à définir.

## 3. Catalogue des missions

[B] Huit manifests de The Bastion (`85-expedition-yard/10-expedition-yard-data.js:39–88`) sont repris dans M01–M04, M07–M10. [H] ressources, terrains, patrouilles, contrats et construction inspirent les autres. Temps et récompenses à recalibrer selon distance ; le risque est une estimation, pas une certitude.

| ID | Mission / source | Objectif et résultat | Compétences prioritaires | Durée indicative |
|---|---|---|---|---|
| M01 | Collecte de Rondes (`rondeHarvest`) [B] | Rondes brutes, informations, risque de blessure/perte | mycologie, agilité, survie | 0,5–1 j proche, plus si loin |
| M02 | Chasse (`huntingParty`) [B] | nourriture, peaux, rencontre faune | piégeage, survie, observation | 0,5–2 j |
| M03 | Fouille (`salvageSweep`) [B] | métal, pièces, textiles, objets et plans | fouille, estimation, navigation | 1–3 j |
| M04 | Reconnaissance (`scoutRecon`) [B] | nouvelles tuiles, dangers, sites, mise à jour des rapports | observation, navigation, discrétion | 0,5–3 j |
| M05 | Collecte de bois [H] | R01, déblai éventuel | artisanat, collecte, force | 0,5–1 j |
| M06 | Pierre et récupération minérale [H] | R03, R02 selon site | force, fouille, survie | 0,5–2 j |
| M07 | Caravane marchande (`merchantCaravan`) [B] | vente/achat selon contrat, relations | commerce, estimation, navigation | 2–5 j |
| M08 | Ravitaillement (`supplyRun`) [B] | livraison, retour de matériel | navigation, mécanique, conservation | 1–3 j |
| M09 | Convoi d'aide (`aidConvoy`) [B] | secours, relations, livraisons | médecine, empathie, navigation | 1–4 j |
| M10 | Convoi de tribut (`burnerTribute`) [B] | exécution d'une demande, rapport et conséquences sociales | volonté, navigation, négociation | 1–3 j |
| M11 | Collecte d'eau [H] | R06 brute, information sur source | survie, navigation | heures–1 j |
| M12 | Collecte d'insectes [H] | nourriture ou apports à B09 (à équilibrer) | collecte, observation | heures–1 j |
| M13 | Récupération de mycélium [B/H] | R08, connaissances | mycologie, artisanat, survie | 0,5–2 j |
| M14 | Recherche de survivants [P/R] | personnes retrouvées, information, aide | observation, survie, médecine | 1–3 j |
| M15 | Escorte [B/H] | protection de groupe ou convoi | combat, navigation, sang-froid | durée du convoi |
| M16 | Défrichage d'un secteur [V] | travail cumulé, ressources récupérées | force, artisanat, survie | plusieurs j |
| M17 | Sécurisation d'un secteur [V] | réduire danger, permettre chantier | observation, survie, garde | plusieurs j |
| M18 | Patrouille extérieure [H/P] | information, prévention et présence | observation, navigation, combat | heures–2 j |
| M19 | Défense du bastion [V] | protection des habitants et ouvrages | garde, combat, coordination | durée de la crise |
| M20 | Confrontation aux Brûleurs [V] | résultat militaire abstrait, indépendance éventuelle selon scénario | expérience, logistique, équipement | selon mission |
| M21 | Pillage d'un autre bastion [V] | biens récupérés, pertes, représailles et réputation | logistique, combat, navigation | plusieurs j |
| M22 | Délégation diplomatique [H/P] | pacte, négociation, échec possible | commerce, persuasion, éloquence | plusieurs j |
| M23 | Récupération de véhicule [B/H/P] | véhicule, pièces, panne ou perte | mécanique, fouille, navigation | 1–4 j |
| M24 | Exploration scientifique [P] | savoir, échantillons, découverte | raisonnement, mycologie, observation | 1–4 j |
| M25 | Réparation d'infrastructure extérieure [P] | remettre un relais ou une route en service | artisanat, mécanique | plusieurs j |

Les expéditions sont des équipes matérialisées sur la carte extérieure et par des départs/retours visibles. Résultats possibles : succès complet, partiel, échec, retrait, retard, blessés, morts, captifs/disparus, découvertes, ressources ou informations. Ne pas réduire toutes les missions à la mortalité ni garantir le succès par achat d'un équipement. Une équipe de vétérans n'est pas invulnérable ; une équipe amateur peut réussir et apprendre. La mission produit un rapport, avec personnes et stocks exacts ou estimation en cas de disparition. Les combats sont résolus automatiquement à un niveau stratégique, sans mini-jeu, ni instructions tactiques réalistes détaillées.

## 4. Carte extérieure et dangers

[H] dix biomes de référence : plaines, collines, forêt, forêt dense, marais, montagne, plaines brûlées, forêt brûlée, bastion, eau. Les 17 ressources de terrain de Haven sont classées dans les catégories R01–R16, avec sous-types et origine ; un site de Rondes est distinct d'une réserve de nourriture déjà récoltée. Les noms de créatures et les dangers sont repris du bestiaire existant (Fondation v0.2, 01 et 03) : ne pas inventer d'espèces pour combler les cases. Destruction de la nature, pression de récolte, météo et dangers peuvent affecter la disponibilité d'un site ; rien ne garantit une ressource infinie.

La vue monde affiche seulement ce qui est connu : terrain exploré, routes, distance en heures/jours, sites, ressources estimées, activité des groupes et partenaires, date du dernier rapport. Une carte hexagonale inspirée de Haven est proposée. Les patrouilles et bastions voisins ont activité, stocks et relations simplifiés ; ils ne requièrent pas une simulation complète de tous leurs habitants. Une découverte déverrouille un objectif de collecte, de commerce ou de négociation. Les routes et informations peuvent devenir obsolètes. Les Brûleurs ont leur propre calendrier et contraintes ; leur pression ne disparaît pas parce que la vue est fermée.

---

# 05 — Recherche, innovations et création du dirigeant

## 1. Quatre voies du progrès [V]

La progression n'est pas un arbre unique indépendant de la société. Une connaissance peut être découverte en fouilles, obtenue au hasard d'une rencontre, recherchée par financement ciblé, développée organiquement ou apportée par une faction. Un déblocage permet une action, ne livre pas gratuitement l'infrastructure. Le contenu propre aux factions donne une conséquence matérielle aux orientations politiques.

[P] Chaque technologie possède un identifiant, domaine, prérequis, voies d'obtention possibles, capacité requise, progrès, coût, effet et provenance. Le joueur choisit des domaines à financer, plutôt qu'une simple succession universelle d'améliorations. Dans un domaine, les projets accessibles sont déterminés par les connaissances, travailleurs et besoins. Une découverte extérieure peut débloquer un projet ou réduire son coût ; elle ne permet pas de reproduire un objet ancien sans compréhension ni matériaux. Certaines techniques sont disponibles au début, d'autres propres au scénario. Les connaissances d'une partie ne sont pas héritées physiquement dans la suivante.

### 1.1 Recherche financée

Budget par domaine et jour, spécialistes, temps de travail, lieux, matériel. Le budget rémunère et acquiert de vrais intrants ; une recherche sans équipe ne progresse pas. Un laboratoire améliore la capacité mais n'est pas nécessaire pour toute invention artisanale. Progrès proposé : temps qualifié × capacité des lieux × ressources disponibles × multiplicateur de collaboration ; objectif mesurable. Une pause libère les travailleurs à l'étape suivante et conserve le progrès acquis. Le financement a un rendement décroissant si les personnes et les outils manquent. Un gouvernement en crise peut sacrifier la recherche pour le ravitaillement.

### 1.2 Découverte, innovation, faction

- Fouilles : plans, objets, livres, observations ; rapport de M03/M24, possibilité de recherche complémentaire.
- Innovation organique : emploi qualifié, temps disponible, besoins concrets, bonheur, confiance et environnement propice ; une population heureuse peut proposer un développement sans ligne de financement dédiée. Le hasard est pondéré, non une récompense systématique de popularité.
- Soutien aux factions : relation durable, argent réellement investi, influence, compétences et projets. Une faction peut initier une innovation, demander un bâtiment débloqué, éventuellement limiter l'accès à son savoir. Pour les cultes, les « technologies » sont souvent des capacités d'organisation et de construction, pas des vérités scientifiques. Une connaissance découverte ne s'efface pas en cas de dispute ; une organisation peut en revanche retirer ses services et son financement.

## 2. Catalogue des 37 développements

Les filiations renvoient à des métiers, lieux, ressources et phénomènes existants. Les noms, prérequis et effets de Beyond Survival sont proposés [P]. Les prérequis en identifiants sont indicatifs ; vérifier qu'aucune boucle n'exige un bâtiment qu'elle est censée débloquer. Les domaines de départ sont au moins alimentation/eau, industrie, santé, extérieur, défense et institutions ; les autres peuvent être ajoutés par événements.

| ID | Développement | Domaine / voie | Préconditions proposées | Déblocage ou effet |
|---|---|---|---|---|
| T01 | Citerne et filtration | survie [H], recherche | savoir-faire de base, artisan | B06/B07 ; eau potable |
| T02 | Hygiène de l'eau | santé, recherche organique | T01, soignants | moins de contaminations, amélioration B07 |
| T03 | Réserves et conservation | alimentation [B/H], recherche/fouilles | magasinier, cuisine | B08/B11, moins de pertes |
| T04 | Habitat salubre | social, recherche/innovation | artisans, hygiène | B02 rénové, moins de surpeuplement et froid |
| T05 | Techniques de construction | industrie [H], recherche | artisanat, R01/R03 | niveaux B02/B03, chantier plus efficace |
| T06 | Élevage d'insectes | alimentation [B/H] | éleveur, eau, travail | B09 N1 |
| T07 | Élevage amélioré | alimentation, recherche | T06, observation | B09 N2+, rendement/contrôle sanitaire |
| T08 | Préparation des Rondes et insectes | alimentation [B] | cuisine, matière disponible | B10/B11, conversion et qualité |
| T09 | Travail du bois | industrie, artisan/plan | outils, artisan | B13/B15 améliorés |
| T10 | Métallurgie | industrie [B], recherche | forge N1 ou savoir d'un forgeron | B12 N2, métal et outils |
| T11 | Traitement du mycélium | mycélium [B/R] | ouvrier, connaissance | B14 N1, plaques |
| T12 | Presses et contrôle des procédés | mycélium [B], recherche | T11, mécanique | B14 N2+, rendement et sécurité |
| T13 | Textiles et équipement | industrie [B/H], fouilles/recherche | artisan, R09 | B15 avancé, protections |
| T14 | Mécanique de récupération | industrie [B], fouilles | mécanicien, R15 | B16 N1, réparation |
| T15 | Transport motorisé | extérieur [B/H] | T14, carburant, véhicule récupéré | B16 N2+, capacité de transport |
| T16 | Soins structurés | santé [B/H] | soignants, R10 | B17 N2+, capacité de soins |
| T17 | Pharmacologie appliquée | santé [B], recherche/fouilles | T16, pharmacien | B18 avancé, remèdes |
| T18 | Fortifications | défense [B/H] | T05 ou savoir d'artisan | B04/B05/B22 renforcés |
| T19 | Formation de la garde | défense, faction F06/recherche | garde et caserne N1 | B21 avancé, entraînement |
| T20 | Équipements de défense | défense [B], recherche | T10, outils | R12/R13, entretien amélioré |
| T21 | Cartographie | extérieur [H], reconnaissance | éclaireurs, M04 | rapports, routes et B20 avancé |
| T22 | Logistique des convois | extérieur [H/B], Passeurs/marchands | T21, partenaires ou expérience | B20/B41, transport et coordination |
| T23 | Registres administratifs | social [B], recherche | Conseil N1, employés | B01 amélioré, rapports fiables |
| T24 | Organisation des échanges | commerce [B/H], F03 | marché, marchands | B19/B36 avancés |
| T25 | Transmission du savoir | social [B], F09/innovation | livres, apprentissage | B33/B34 N1 |
| T26 | Formation spécialisée | social, F09/recherche | T25, enseignants | B33 amélioré, spécialistes |
| T27 | Recherche structurée | savoir, recherche | T25, chercheurs, outils | B35, meilleure capacité de recherche |
| T28 | Organisation des assemblées | social/religions [B] | associations, lieu de réunion | B23, demandes et capacité de réunion |
| T29 | Institutions communautaires du Cercle | F11 [B/R] | T28, relation et porteur | B24 ; entraide et rites |
| T30 | Conservation des témoignages | F12 [B] | T28, registres | B25 ; mémoire, fiabilité des informations |
| T31 | Observation du Bourdon | F13 [B] | T28, instruments, observateurs | B26 ; rapports de danger, jamais certitude |
| T32 | Architecture sacrée de la Flamme | F14 [B] | T28, T05, appui du culte | B27 niveaux ; demande de cathédrale possible |
| T33 | Organisation des jeux | F07 [B] | réseau, fonds et autorisation ou clandestinité | B30 avancé, recettes et risques sociaux |
| T34 | Institutions culturelles | F10 [B] | artistes, lieu, appui | B32 avancé, culture |
| T35 | Réseaux de crédit | F03 [P] | T24, réserves privées | B37 ; prêts, intérêts, défauts |
| T36 | Gestion des réserves et entretien | F05 [P] | artisans et organisation | B38, stockage et réduction de l’usure |
| T37 | Culture protégée de racines | alimentation [H/R], découverte/expérimentation | eau, terrain, savoir rare | B39, production limitée |

Le pilote ne doit pas nécessiter de simuler toutes les technologies. T01/T03/T05/T06/T08/T10/T16/T18/T21/T23/T28 suffisent à construire le noyau ; T07, T19, T31 et T32 ou T33 permettent de vérifier recherche, innovation et progression factionnelle. Vérifier que les bâtiments de départ ont les connaissances correspondantes déjà acquises et que leurs améliorations restent atteignables.

## 3. Création du dirigeant [V]

Le joueur choisit son background disponible pour chaque scénario, même si ce choix complique l'objectif. Le chef a un nom, âge, identité, passé, traits et santé ; pas de portrait nécessaire. Une personne mortelle, dont la santé et le risque politique comptent. Pas d'avatar à déplacer. Le choix du passé influence les relations initiales, certaines probabilités, certains rendements, obligations et événements. Les modifications de rendement ne doivent pas être appliquées deux fois via compétence et bonus.

The Bastion possède des métiers antérieurs, neuf backgrounds et des traits à points (`20-character/00-character-data.js`). Le GDD conserve les concepts et noms, en changeant les effets pour un gouvernant. Les anciens métiers et backgrounds ne sont pas automatiquement des choix cumulables : pour simplifier le pilote, une origine principale et des traits ; la combinaison origine sociale / profession / histoire personnelle est une option ultérieure.

### 3.1 Catalogue de 28 backgrounds proposés

Les valeurs chiffrées ne sont pas équilibrées ; seules les orientations [V] le sont. Les métiers ordinaires sont disponibles sans obligation systématique. Les backgrounds influents peuvent créer des attentes ; les secrets restent verrouillés. Ne pas exiger une condition de déblocage pour tous les choix intéressants. Les objectifs proposés pour déblocage sont évalués à l'échelle du profil du joueur après la partie, même lors de certaines défaites.

| ID | Passé | Accès proposé | Avantage / particularité | Obligation ou histoire éventuelle |
|---|---|---|---|---|
| BG01 | Ancien cueilleur de Rondes [B/V] | départ | +5 % rendement, sécurité de collecte améliorée | aucune contrepartie imposée |
| BG02 | Explorateur [B/V] | départ | +5 % chances relatives de découverte | aucune |
| BG03 | Fouilleur [B] | départ | +5 % récupération | aucune |
| BG04 | Artisan [B/V] | départ | +5 % productivité d'ateliers | aucune |
| BG05 | Ancien conseiller [B/V] | départ | +5 % efficacité administrative | aucune |
| BG06 | Médecin [B] | départ | +5 % capacité de soin | aucune |
| BG07 | Ouvrier [B] | départ | +5 % vitesse des chantiers | aucune |
| BG08 | Artiste [B] | départ | +5 % efficacité des initiatives culturelles | aucune |
| BG09 | Éleveur d'insectes [B] | départ | +5 % production d'insectes | aucune |
| BG10 | Marchand [B/P] | départ | +5 % avantage commercial relatif | aucune |
| BG11 | Ancien garde [B] | départ | +5 % efficacité des services de garde | aucune |
| BG12 | Mécanicien [B] | départ | +5 % efficacité de réparation | aucune |
| BG13 | Ouvrier du mycélium [B] | départ | +5 % capacité de traitement | aucune |
| BG14 | Cuisinier/conservateur [B] | départ | +5 % efficacité de cuisine | aucune |
| BG15 | Ancien errant (`drifter`) [B] | départ | petit avantage d'adaptation et d'apprentissage | aucune |
| BG16 | Ancien lieutenant de la pègre [V/P] | influence F07 forte lors d'une partie | +15 points de relation initiale (échelle à confirmer), contacts | dégradation renforcée si attentes refusées, chaînes de dettes |
| BG17 | Riche propriétaire [P] | objectif économique | patrimoine initial et réseau F02 | attentes de protection des intérêts |
| BG18 | Ancien commandant [P] | objectif militaire | relation F06, efficacité de mobilisation | pression de la garde |
| BG19 | Dignitaire religieux [P/B] | objectif religieux | relation renforcée avec un culte choisi | attentes de ce culte, demandes |
| BG20 | Ancien Brûleur (`formerBurner`) [B] | relations ou crise des Brûleurs | connaissances et anciens contacts | passé compromettant, histoires de loyauté |
| BG21 | Ancien captif (`formerCaptive`) [B] | réussite/événement de libération | connaissance de la domination, résistance | histoires de retrouvailles et mémoire |
| BG22 | Membre du Cercle (`circleMember`) [B] | soutenir le Cercle | réseau F11, compréhension de sa doctrine | liens et obligations communautaires |
| BG23 | Fanatique fongique (`fungalFanatic`) [B] | découvrir la Racine patiente | accès à événements clandestins | secret, danger politique et conflit d'objectifs |
| BG24 | Exilé (`exile`) [B] | être destitué/banni selon événement | connaissance de l'extérieur | anciennes relations, histoire d'exil |
| BG25 | Citoyen d'un autre bastion (`anotherBastion`) [B] | découvrir et commercer avec des voisins | contact extérieur initial | ancien foyer, conflits de loyauté |
| BG26 | Survivant extérieur (`beyondWalls`) [B] | survivre ou perdre un bastion dans certaines crises | meilleure connaissance de la survie | événements de refuge et de mémoire |
| BG27 | Ancien bandit (`bandit`) [B] | rencontrer ou négocier avec des groupes extérieurs | réseaux extérieurs, expérience | méfiance, anciennes relations |
| BG28 | Enfant des bas quartiers (`underclass`) [B] | départ ou progression sociale | proximité des milieux populaires et informels | faible bonus, pas de dette obligatoire |

BG01 et BG16 reprennent les exemples du créateur ; « +5 % sécurité » doit être défini comme réduction relative du risque plutôt que 5 points absolus, faute de précision [O]. BG16 relation +15 % ou +15 points à trancher après choix d'échelle ; éviter une progression qui oblige à débloquer les backgrounds uniquement par victoire. BG23 reste secret dans le menu avant découverte (nom masqué) et peut proposer des objectifs incompatibles avec une victoire facile, sans modifier la règle de survie du dirigeant. Tous les backgrounds sont jouables sans scénario imposé, dès qu'ils sont disponibles ; ne pas fermer un choix parce qu'il est politiquement défavorable. Une éventuelle contradiction chronologique du canon devra être soumise au créateur, plutôt que restreindre le choix sans validation.

### 3.2 Traits du chef [P]

Un système à points est une proposition, non une décision explicite. Les qualités et défauts ne sont pas des obligations pour les backgrounds ordinaires. Les traits de The Bastion servent de point de départ ; certains effets physiques deviennent des effets de santé et non des bonus globaux absurdes. Échelle de test : 4 points de sélection, traits positifs 1–3, défauts pouvant rendre 1–2 points, plafond de défauts ; interdire les contradictions évidentes. L'âge modifie santé et expérience de manière graduelle, pas un score moral.

| ID | Trait | Coût de test | Effet proposé |
|---|---|---:|---|
| TR01 | Charismatique | 2 | efficacité des prises de parole |
| TR02 | Chanceux | 2 | certains tirages favorables plafonnés, pas toutes les crises |
| TR03 | Inventif | 2 | recherche et propositions d'innovations |
| TR04 | Diplomate | 2 | négociation et compromis |
| TR05 | Économe | 1 | coûts administratifs réduits, sans créer de ressources |
| TR06 | Empathique | 1 | compréhension des besoins et médiation |
| TR07 | Volontaire | 2 | résistance aux pressions personnelles |
| TR08 | Robuste | 1 | résilience personnelle aux maladies/blessures |
| TR09 | Curieux | 1 | accès/poids de certains événements de découverte |
| TR10 | Artistique | 1 | initiatives culturelles |
| TR11 | Impatient | -1 | compromis et relations plus difficiles |
| TR12 | Maladif | -2 | risque de maladie du chef |
| TR13 | Méfiant | 0 | vigilance mais relations initiales plus difficiles selon contexte |
| TR14 | Superstitieux | 0 | lecture des événements et affinités religieuses |
| TR15 | Ambitieux | 0 | offres et attentes personnelles, pas bonus systématique |
| TR16 | Opportuniste | 0 | tentations de compromission et relations variables |

Traits possibles en cours de partie : affaibli, méfiant après complot, reconnu pour résistance, réputation de corruptible. Distinguer traits réels et réputation publique. Les expériences modifient surtout la confiance, les relations, la santé et la chronique ; une action isolée ne transforme pas instantanément toute la personnalité. Le chef peut rompre avec son passé au prix de conséquences, sans choix narratif forcé.

### 3.3 Progression interparties

Le profil mémorise les accomplissements, défaites significatives, backgrounds disponibles, scénarios débloqués, encyclopédie et fins découvertes. Les ressources, relations, technologies matérielles et habitants ne sont pas transférés d'une partie à l'autre. Déblocages narratifs plutôt que puissance croissante. Les conditions publiques peuvent être indiquées dans le menu, tandis que les secrets restent anonymes. Une partie échouée peut ouvrir une nouvelle perspective : destitution → ancien exilé, perte liée aux Brûleurs → survivant/captif selon faits, révélation de la Racine → background caché. Vérifier que chaque condition est réellement possible et ne requiert pas une succession après défaite.

---

# 06 — Événements, scénarios, difficulté et progression

## 1. Un directeur d'événements conditionnels [V]

L'inspiration directe est The Bastion : situations contextuelles, histoires à ramifications, mémoires et conséquences sociales (`40-world/35-context-events-system.js`, `37-everyday-context-events.js`, `38-story-event-arcs.js`, `88-living-stories/`, modules des districts). Les textes et les choix suivants sont des fiches de design nouvelles [P], inspirées de ces systèmes, et non une transcription exhaustive des événements existants. Certains événements sont découverts à l'extérieur ; les événements urgents peuvent être déterminés par le scénario. Les autres sont tirés d'un pool conditionnel. Un précédent peut débloquer de nouveaux événements, sans garantir leur tirage.

Un événement contient : ID stable, titre, catégorie, lieu, acteurs éligibles, prérequis (conditions, connaissance, antécédents et choix), exclusions, poids, répétabilité, délai de réapparition, date limite le cas échéant, variantes de contexte, options, coûts, effets directs, effets différés, mémoires, liens vers événements successeurs. Tous les coûts et effets doivent passer par les mêmes systèmes que les actions normales. Un événement n'invente pas un objet payé, une parcelle ou un habitant disponible. Une demande de faction devient un engagement suivi si le joueur l'accepte. Le joueur doit pouvoir retrouver ses engagements et leurs échéances.

### 1.1 Sélection

1. Évaluer les conditions sur l'état courant à une cadence définie ; éliminer les événements incompatibles, acteurs absents/morts, prédécesseurs non rencontrés, doublons et délais non écoulés.
2. Insérer les urgences réellement dues : expiration de demande, date annoncée, résultat de mission, seuil physique critique. Une urgence ne dépend pas d'un tirage qui pourrait ne jamais arriver.
3. Pour les autres, pondérer le pool selon situation, contexte, antécédents, traits du chef, pression, nouveauté et difficulté. Une graine aléatoire sauvegardée permet de reproduire les tests.
4. Tirer un nombre raisonnable d'événements non urgents. Proposition pilote : 0–2 décisions importantes par jour, avec une limite de situations simultanément ouvertes. Les alertes physiques et messages courts sont distincts des dilemmes politiques ; ne pas transformer chaque rapport en fenêtre modale.
5. Résoudre, enregistrer choix et effets, déclencher un nouvel état. Les suites ne sont éligibles qu'une fois leurs conditions remplies. Les conséquences peuvent être positives, négatives ou ambiguës selon les acteurs et le moment.

Un événement qui décrit un accident peut le constater ou le créer par un tirage explicite ; ne pas appliquer à la fois un accident simulé ET un accident narratif pour la même cause. Aucun événement de sabotage ne doit révéler automatiquement l'identité de son auteur au joueur. Les consultations, décisions du chef, élections et destitutions passent par les règles institutionnelles. Pas de « game over » arbitraire sans cause dans l'état du jeu, hors défaite explicite de scénario.

## 2. Catalogue initial de situations

**Lecture :** condition nécessaire, non suffisante sauf événement d'échéance ; options résumées, valeurs non définitives. Les conséquences doivent être mesurables dans les états, pas seulement dans le texte. Les événements peuvent être adaptés en variantes et non recopiés mot à mot. Le catalogue ne constitue pas un nombre promis d'événements finaux.

### 2.1 Survie, travail, soins et économie

| ID | Situation | Éligibilité / précédent | Choix et conséquences possibles |
|---|---|---|---|
| E001 | Réserves sous tension | jours de nourriture faibles | augmenter contrats, modifier rations, acheter ; coût et risque |
| E002 | Pénurie d'eau | stock/eau accessible sous seuil | priorité aux ménages/soins/production, urgence de collecte |
| E003 | Insectes malades | incident B09, pertes constatées | arrêter/inspecter, traiter, accepter baisse de production |
| E004 | Une Ronde perdue | résultat M01 négatif | indemniser, enquêter, renforcer sécurité ; mémoire des proches |
| E005 | Retour inattendu | M01 ou M03 en retard puis retour | soins, rapport, récompense ; révision des informations |
| E006 | Prix qui s'envolent | offre insuffisante et prix haut | plafond, importation, aide ciblée ; marge, disponibilité |
| E007 | Familles sans logement | places insuffisantes | allocation, extension, temporaire ; tensions et dépenses |
| E008 | Travail dangereux | accident grave, L06/L15 | enquête, protection, maintien ; effet emploi et confiance |
| E009 | Pétition salariale | salaires/pouvoir d'achat faibles | négocier, augmenter, refuser ; grève possible |
| E010 | Grève | E009 non résolu, organisation et mécontentement | négociation, concession, sanctions ; capacité de production |
| E011 | Un médecin absent | B17 manque de personnel | recrutement, formation, soutien temporaire ; capacité de soins |
| E012 | Maladie collective | cas réels au-delà du seuil | prévention, quarantaine, soins ; coûts, confiance, travail |
| E013 | Marché sans marchandises | stock privé faible | accès aux importations, subvention, intervention ; coût réel |
| E014 | Une invention d'atelier | compétence, besoin et innovation organique | financer prototype, laisser initiative, refuser ; projet débloqué |
| E015 | Débat sur le travail des jeunes | pénurie de main-d'œuvre / récolte, L15 | préserver école, modifier loi, solutions alternatives ; risque et opposition |
| E016 | Retour de blessés | rapport de mission avec blessés | soin, priorité, compensation ; capacité, confiance et expérience |
| E017 | Entrepôt dégradé | stock vieilli ou incident B08 | réparer, transférer, distribuer ; pertes comptabilisées |
| E018 | Un ouvrage à l'arrêt | manque de travailleurs/matériaux | suspendre, réaffecter, financer ; engagements conservés |
| E019 | Marchand en difficulté | entreprise solvabilité faible | prêt, aide, laisser fermer ; emploi, dette et influence |
| E020 | Un artiste propose une œuvre | F10 actif, parcelle ou espace | financement, lieu, refus ; culture et liberté |

### 2.2 Factions, urbanisme et institutions

| ID | Situation | Éligibilité / précédent | Choix et conséquences possibles |
|---|---|---|---|
| E021 | La cuisine des pauvres | F01/F05/F11 organisé, faim | autoriser cantine, cofinancer, refuser ; accès alimentaire réel |
| E022 | Un chantier des notables | F02, parcelle, fonds privés | logements aisés, emplacement, conditions ; logement/relations |
| E023 | La garde réclame une caserne | F06 et besoin d'infrastructure | autoriser, promettre, refuser ; échéance et capacité |
| E024 | Proposition de casino | F07, T33 ou projet de N1, parcelle possible | autoriser, fixer lieu, conditions ou refuser ; propriété et mémoire |
| E025 | Une association demande de l'espace | organisation active | salle commune, parcelle, calendrier ; liberté et concurrence |
| E026 | Une parcelle disputée | deux projets incompatibles | attribuer, négocier, extension ; arbitrage public/privé |
| E027 | Proposition d'études | F09, livres, travailleurs qualifiés | financer T25/T26, laisser initiative, refuser |
| E028 | Enquête sur des disparus | témoignages ou événement de tribut | ouvrir dossier, vérifier, reporter ; confiance/rapports |
| E029 | Un conseiller vacille | maladie, conflit ou faiblesse réelle | soutien, enquête, médiation ; la vacance n'est pas automatique |
| E030 | Un siège vacant | conseiller mort/départ effectif | remplacement selon règle ; changement de rapports de force |
| E031 | Un Conseil divisé | décision importante, avis divergents | écouter, réviser ou trancher contre les avis ; mécontentement des conseillers et groupes concernés |
| E032 | Une promesse oubliée | échéance non satisfaite | reconnaître, compenser, renégocier, nier ; mémoire et confiance |
| E033 | L'élection approche | L11 et calendrier | organiser, reporter/annuler si possible ; réactions distinctes |
| E034 | Annulation contestée | E033 avec annulation | rétablir, négocier, maintenir ; soutien au régime, opposition |
| E035 | Coalition d'opposition | soutien faible et groupes capables | négocier, répondre aux revendications, procédure ; motion éventuelle |
| E036 | Motion de destitution | E035 ou procédure institutionnelle valide | vote et médiation ; défaite uniquement si perte effective |
| E037 | Révolte | forte tension + organisation réelle | choix de réponse et conséquences sociales ; issue automatique selon état |
| E038 | La garde se divise | faible confiance, loyautés concurrentes | dialogue, changement de commandement selon règles ; risque de crise |
| E039 | Richesse suspecte | rapport/enquête sur corruption | transparence, enquête indépendante, rejet ; crédibilité et preuve |
| E040 | Le temple et la loi | F14, T32 découvert | demande B27 avec délai, négociation, refus ; chantier réel |
| E041 | Une dette envers le Cercle | F11 actif, aide fournie | soutien, contrepartie, refus ; réseau communautaire |
| E042 | Les noms de la Cendre | F12 et disparitions/décès | registres, mémorial, enquête ; mémoire et droits |
| E043 | Une vibration inhabituelle | F13 ou observation extérieure | observation, prudence, ignorer ; rapport incertain, pas prophétie certaine |
| E044 | La Flamme et les réserves | F14, carburant rare | allouer rites/protection, limiter, négocier ; concurrence matérielle |
| E045 | Une activité clandestine | incident ou témoignage plausible | investigation, protection des témoins, prudence ; identité non garantie |
| E046 | Indices de la Racine | E045 et preuves suffisantes | enquête, réponse institutionnelle, éventuellement choix secret ; déblocage BG23 si découverte établie |
| E047 | Une sanction publique exigée | organisation coercitive influente et loi compatible/contestée | refuser, modifier loi, autoriser ; peur, droits et opposition |
| E048 | Les habitants prennent l'initiative | loi d'urbanisme libre, organisation et moyens | projet autonome réellement financé ; notification et éventuelle réaction |
| E053 | Agrandissement du casino | E024 accepté, B30 actif, succès, capacité/déblocage | autorisation ou changement de conditions ; place et dette politique |
| E087 | Jeux clandestins | E024 refusé, F07 capable de contourner règle | enquête/contrôle, négociation, tolérance ; découverte non automatique |

### 2.3 Extérieur, exploration et Brûleurs

| ID | Situation | Éligibilité / précédent | Choix et conséquences possibles |
|---|---|---|---|
| E060 | Une route connue | découverte M04 | ouvrir contrats, informer marchands, attendre ; information datée |
| E061 | Des plans récupérés | M03, résultat de découverte | examiner, financer, échanger ; progrès Txx |
| E062 | Convoi en retard | échéance de retour dépassée | attendre, M14 de secours, demander information ; coût et anxiété |
| E063 | Des réfugiés à la porte | rencontre/arrivée réelle | accueillir, examiner, refuser selon L04 ; population et ressources |
| E064 | Offre commerciale | partenaire connu, stocks et route | accepter, négocier, refuser ; transfert lors de livraison |
| E065 | Dette envers les Passeurs | accord antérieur X03 | honorer, négocier, refuser ; accès aux itinéraires et confiance |
| E066 | Les Assemblées libres demandent secours | X02, crise réelle | M09, soutien limité, refus ; ressources et relations |
| E067 | Une liste est annoncée | demande réelle des Brûleurs | publication, recours, négociation ; délai et familles concernés |
| E068 | Recours d'une famille | E067, résident concerné | entendre, demander amendement, refuser ; décision non garantie |
| E069 | Le convoi doit partir | échéance E067 non résolue | exécuter, négocier, refuser ; état du tribut et pression |
| E070 | Les familles après le départ | M10 ou départ confirmé | soutien, information, mémoire ; réactions individuelles |
| E071 | Un arrangement proposé | contact X04, rapport de force | accord conditionnel, refus, renégociation ; tribut et autonomie |
| E072 | Défi à l'autorité | résistance et pouvoir/alliés suffisants ou situation de scénario | négociation, déclaration, repli ; conflit et indépendance éventuelle |
| E073 | Invasion annoncée | échéance scénarisée ou pression suffisante | préparation, diplomatie, évacuation partielle ; alerte de scénario |
| E074 | Issue de l'invasion | résolution de E073 | conséquences réelles de défense et accord ; succès/échec du scénario |
| E075 | Riposte d'un voisin | pillage M21 ou rupture réelle | négocier, compensation, préparation ; commerce et réputation |
| E076 | Nouveau refuge | extension/secteur sécurisé | ouvrir parcelles, allouer espace, maintenir en réserve ; coûts réels |
| E077 | Des trouvailles dissimulées | retour d’expédition publique et indices crédibles de fraude sous L24 intégrale | sanctionner ; avertir avec clémence ; légaliser un partage privé général ; preuve et restitution tracées |
| E078 | Ils ont recommencé | E077 avec avertissement, nouvelle dissimulation établie impliquant au moins un contrevenant averti | appliquer la sanction annoncée, rester clément, réformer L24 ; mémoire de la promesse et crédibilité |
| E079 | Une part pour ceux qui risquent leur vie | décision de partage dans E077/E078 et réforme L24 | fixer les modalités de la réforme, avis des conseillers ; moins de biens publics, attractivité accrue ; notification/conséquences, non second transfert |

**Exemple de chaîne :** E024 ouvre deux branches. Acceptation ne déclenche pas automatiquement E053 : il faut un établissement construit, viable, assez d'influence et la capacité d'agrandir. Refus ne crée pas automatiquement E087 : la pègre doit pouvoir financer et cacher l'activité. E087 peut rendre E045 éligible sans identifier les coupables. Si le joueur réprime tous les jeux, la disponibilité de projets change. Les événements doivent réagir à l'état actuel plutôt que rejouer une ancienne situation impossible.

**Exemple religieux :** T32 découvert → E040 tirable → promesse acceptée, délai 20 jours proposé → chantier B27 commencé et suivi → achèvement avant délai ou E032 en cas de non-respect. Une autre demande de F06 peut rivaliser pour la dernière parcelle et les mêmes matériaux. Une demande réussie augmente la confiance, mais n'impose pas une conversion instantanée.

**Exemple d’expédition :** E077 n’apparaît que si des biens ont réellement été dissimulés et qu’un indice existe. Un avertissement ouvre E078 uniquement si une nouvelle fraude est constatée ; pas de récidive inventée. L’option de partage dans E077/E078 ouvre la réforme générale L24 ; E079 formalise ou relate cette même réforme, sans la faire adopter deux fois. Les missions futures respectent la nouvelle propriété. Les réactions dépendent des intérêts des volontaires, des besoins publics et des conseillers.

## 3. Catalogue des scénarios

[V] Chaque partie est une mission avec un but, ou un bac à sable. Le background est choisi librement parmi ceux accessibles. Les titres, durées et seuils suivants sont des propositions [P]. Les conditions de victoire se calculent à partir de faits, pas de l'étiquette du régime ; chaque objectif important peut nécessiter un maintien pendant plusieurs jours. Un chef vivant au pouvoir est toujours requis. Les défis spéciaux peuvent être débloqués après certains accomplissements, sans enfermer le joueur dans une campagne linéaire.

| ID | Scénario | Situation et objectif de victoire proposés | Particularité / déblocage |
|---|---|---|---|
| S01 | La Guerre annoncée | préparer puis survivre à une invasion annoncée ; défense, réserves et maintien au pouvoir | scénario ultérieur ; BG18 possible |
| S02 | Les Jours de cendre | survivre 45 jours, population et réserves minimales à la fin | départ ; difficulté de ravitaillement |
| S03 | L'Âge des marchands | atteindre une richesse publique nette cible et la conserver 7 jours | BG17 ; la richesse privée n'est pas la trésorerie |
| S04 | Tous pour un | part majoritaire des actifs/production collective, accès aux besoins, maintien 7 jours | T36 ; décisions de propriété réelles |
| S05 | Le Conseil des ombres | établir un pouvoir mafieux durable via influence, revenus et représentation | BG16 ; conflits et légitimité |
| S06 | La Foi nouvelle | obtenir une grande institution religieuse, la construire, assurer activité et soutien sur une durée | BG19 ; culte choisi, pas conversion forcée obligatoire |
| S07 | Le Bastion des savants | débloquer plusieurs développements dans au moins trois domaines et les mettre en service | innovations, fouilles, recherche |
| S08 | Les Portes ouvertes | accueillir un quota de réfugiés, assurer leur logement et besoins pendant une période | frontières, intégration |
| S09 | La République | maintenir élections libres et seuil de soutien/participation après un scrutin, besoins minimaux | légitimité civique ; pas de victoire par simple loi |
| S10 | Le Poing de fer | régime exécutif concentré, stabilité et garde loyale pendant une durée | danger des coups d'État |
| S11 | Les Affamés | partir avec pénurie grave et atteindre autonomie alimentaire et réserve durable | amélioration de production et contrats |
| S12 | La Mort Blanche | gérer une manifestation du réseau mycélien et ses dangers environnementaux, protéger la population | libellé et cause à confronter au canon : ne pas assimiler automatiquement Mort Blanche à une maladie |
| S13 | Le Grand Désert | découvrir des sites et ouvrir des échanges réellement utilisés | BG02/BG25 ; exploration |
| S14 | Le Dernier Tribut | s'affranchir de l'autorité des Brûleurs selon condition diplomatique ou conflit | BG20/BG21 selon parcours |
| S15 | La Grande Alliance | conclure et honorer des pactes avec plusieurs voisins contre une menace | accords, rapports de force |
| S16 | Bac à sable | survie maximale, défaite/émancipation des Brûleurs ou objectif libre | premier mode à développer [V] ; paramètres de départ, pas de succession après la mort |

Les résultats doivent distinguer l'objectif du scénario des réalisations secondaires : une victoire collectiviste ne nécessite pas automatiquement d'être une démocratie, une réussite religieuse ne nécessite pas automatiquement de proscrire les autres cultes. L'interface donne les critères précis avant le départ. Une victoire n'efface pas les pertes ni les conséquences ; bilan de population, économie, choix, relations et réputation finale.

## 4. Bac à sable pilote : S16

[V] Le bac à sable est le premier mode à développer. Les bastions sont générés semi-procéduralement, avec nom propre et identité/histoire de départ cohérente ; Vert-d’Acier reste une référence visuelle et de contenu, pas le lieu imposé. L’époque canonique exacte reste ouverte. La population, la forme, les parcelles, les ressources, les infrastructures, les croyances et les rapports de force varient. Le joueur choisit son background disponible. Pas d’invasion scénarisée obligatoire ni de limite de temps arbitraire : la menace évolue avec la simulation et les événements. Rester vivant et au pouvoir est indispensable.

[P] Le profil ci-dessous, issu de l’ancien scénario pilote, devient une **configuration de test reproductible**, et non un bastion imposé à chaque joueur. Utiliser une graine fixe en test et plusieurs graines en recette ; générer les noms et histoires sans contredire le canon. Il faut d’abord vérifier l’économie et l’autonomie des habitants avant de multiplier les scénarios.

### 4.1 Départ

- 120 résidents de test : 20 enfants, 15 adolescents, 85 adultes (personnes âgées incluses dans les adultes) ; ménages générés, emplois, compétences, opinions et croyances individuelles. Pas de quota permanent.
- Conseil de sept (chef + six), conseillers tirés selon population. Conseil consultatif, dirigeant décide ; élections éventuelles selon régime à une échéance annoncée. La date de scrutin pilote reste un paramètre ; ne pas confondre avec la revue de 90 jours de The Bastion.
- 4 secteurs protégés, 14 parcelles (4+4+3+3), 12 occupées et deux libres. Porte, enceinte et voies hors quota. Deux blocs populaires B02 (50 logements), un bloc aisé B03 (5), Maison du Conseil B01, B06/B07 combinés en service d'eau, B08, B09, B10, B12, B17, B20, B21. Marché et assemblées en espaces communs provisoires liés à B01/B42, pas deux nouvelles parcelles cachées ; capacité réduite, B19/B23 constructibles. Certains services ont fonctions N1 et peuvent être regroupés pour le test ; répartition exacte à vérifier sur la carte.
- Secteur voisin : 4 parcelles, forêt/terrain encombré, coût de défrichage et d'enceinte. Autres secteurs à découvrir. Un site de Rondes proche, un site de bois, une ruine accessible, un voisin connu, un contact des Brûleurs. Autres tuiles cachées.
- Situation politique : garde exige moyens, marchands souhaitent routes sûres, population veut nourriture et logement, au moins deux cultes publics actifs, autres cultes présents ou minoritaires selon génération ; Racine cachée facultative selon graine. Pègre disposant d'un réseau, pas nécessairement d'un casino construit.

| Stock public initial indicatif | Quantité | Raison |
|---|---:|---|
| R05 portions consommables | 480 | 4 jours à 120 habitants, avant production et autres usages |
| R06 eau potable | 360 | 3 jours de boisson, hors industrie |
| R07 (retiré) | — | ancien stock non utilisé |
| R01 bois | 220 | chantiers et combustible selon conversion |
| R02 métal | 90 | forge et fortifications |
| R03 pierre | 240 | enceinte et bâtiments |
| R04 carburant | 100 | fonctionnement et réserve |
| R08 mycélium | 25 | projets et matériaux |
| R09 textiles | 40 | équipement et logement |
| R10 médicaments | 45 doses | soins de crise |
| R11 outils | 30 | travail et entretien |
| R12 armes / R13 armures | 20 / 12 | équipement abstrait, pas de détail de modèles |
| R14 véhicules / R15 pièces | 1 / 35 | logistique et réparations |
| R16 jetons | 1 800 | contrats, salaires et travaux ; ajuster après simulation |

Les patrimoines privés sont générés séparément. La cible de 80 portions quotidiennes par élevage et 40 par collectes/commerce doit être vérifiée avec eau, travail et transformation. Paramètre de test : une collecte proche réussie apporte 40 portions équivalentes après préparation ; valeur à équilibrer selon équipe et danger. Il faut modéliser les revenus récurrents, coûts de travail et consommation avant de conclure à la jouabilité ; 1 800 jetons ne sont pas un budget validé.

### 4.2 Boucle et jalons de test [P]

| Jalon de recette (pas une échéance imposée au joueur) | Systèmes à observer |
|---|---|
| Début | génération viable, nourriture/eau, emploi, trésorerie, Conseil consultatif |
| Premiers jours | collectes, paiement au retour, fouilles, rapports, premiers événements et demandes |
| Développement | production, recherche, construction et extension, décisions impopulaires et réactions |
| Progression libre | relations extérieures, dépendance aux Brûleurs, tribut, négociations, éventuelle résistance et conflit |

Le mode bac à sable offre survie maximale, confrontation/émancipation des Brûleurs ou objectif libre, selon la configuration. Les conditions de défaite restent la mort, la perte effective du pouvoir ou la destruction du bastion. Aucun successeur jouable. Un objectif atteint peut donner lieu à un bilan et à une poursuite facultative, sans imposer l'arrêt de toutes les parties. Pas de quota fixe de résidents, de réserve ni de jour final pour le mode libre.

### 4.3 Critères de jouabilité

Tester plusieurs graines, tailles et styles de gouvernement ; vérifier qu'une partie peut se développer sans scénario scripté, que pénuries, projets, factions et menaces génèrent des choix réels et que les rapports expliquent échecs et réussites. Vérifier la comptabilité des contrats et la cohérence de la ville à toutes les vitesses. Mesurer la durée réelle, sans figer de vitesse ou de nombre d'heures avant de jouer. Les objectifs de scénario seront construits à partir des états et actions du bac à sable une fois le cœur stable.

### 4.4 S01 — La Guerre annoncée (scénario ultérieur, proposition conservée)

Le concept de v0.1 reste disponible pour la phase scénarios, mais n'est plus le premier prototype : invasion annoncée avec échéance (ex. J40), préparation et résolution (ex. bilan J45). Conditions illustratives : chef vivant et en poste, bastion préservé, menace résolue conformément au scénario, survie de 80 % de la cohorte initiale et réserves de deux jours. Aucun de ces seuils n’est validé ; l’issue diplomatique éventuelle et les conditions exactes seront définies après le bac à sable. Les données de test §4.1 pourront servir de point de départ à une variante, sans imposer un bastion canonique.

## 5. Difficulté et progression

[V] Plusieurs difficultés modifient conditions initiales, dangers, pression des Brûleurs, fréquence de crises et stabilité politique. [P] Trois profils de test : indulgent (réserves plus confortables, pression plus lente), normal (référence), sévère (moins de stocks, routes moins sûres, exigences plus élevées). Préserver les mêmes lois physiques et politiques ; expliquer chaque différence. Des scénarios peuvent fixer des contraintes spécifiques, et le bac à sable autoriser des réglages individuels. Éviter les bonus invisibles qui annulent les compétences ou la logique des ressources. La difficulté ne donne pas de nouveaux habitants gratuits en cas de pertes.

Déblocages de profils et scénarios proposés dans la partie 05. Les conditions sont des objectifs internes stables ; une victoire, une expérience ou une défaite significative peuvent ouvrir une histoire. L'encyclopédie conserve les découvertes du joueur sans transférer des connaissances physiques au nouveau bastion. Le bilan ne récompense pas la simple répétition d'un exploit technique sans conséquence réelle.

---

# 07 — Interfaces, réalisation et validation

## 1. Trois vues, une seule simulation [V]

L'interface privilégie la lisibilité et la rapidité de décision. Les cartes ne sont pas trois jeux distincts : chaque vue interroge le même état. Il n'y a pas de caméra 3D, d'avatar contrôlé ou de simulation de collision 3D. La ville vivante est une représentation isométrique 2D ; le monde et la carte stratégique peuvent être des vues synthétiques. Le zoom n'altère ni l'horloge ni les positions logiques. Les sprites peuvent être génériques ; aucun portrait à générer par habitant. Les sons, silhouettes et ressources artistiques de The Bastion, Haven et ancien Beyond sont à examiner pour réutilisation autorisée, sans importer leur moteur ni leurs assets non licenciés.

### 1.1 Interface permanente

Barre supérieure : jour et heure, pause/vitesses, santé du dirigeant, trésorerie libre, réserves critiques en jours, population, alertes du Conseil, échéance principale si elle existe (aucune échéance de scénario obligatoire en bac à sable). Un bouton détail ouvre tous les R01–R16 ; ne pas afficher seize compteurs surchargés en permanence. Les chiffres indiquent unité, provenance et disponibilité. Exemple : nourriture 480 portions / 4 jours avant production ; ne pas afficher une valeur de réserve optimiste non expliquée. Panneau d'objectifs principal, engagements, journal et notifications. Une urgence peut mettre en pause automatiquement si option activée. Éviter les notifications redondantes et le clignotement constant.

| Vue | Éléments | Actions | Informations et calques |
|---|---|---|---|
| Monde connu | carte hexagonale proposée, terrains, sites, autres bastions, dangers, convois, inconnus | publier mission, sélectionner lieu, consulter routes et partenaire | durée estimée, dernière observation, rapport, réputation, mission en cours |
| Bastion stratégique | secteurs protégés, parcelles occupées/libres, enceinte, voies, services, extensions | construire, améliorer, choisir emplacement, autoriser projet, défricher | soutien politique, richesse, logement, religion connue, accès aux soins, travail, criminalité estimée |
| Bastion vivant | silhouettes et sprites, bâtiments, rues, habitants au travail, départs/retours | sélectionner bâtiment ou habitant, ouvrir fiches, observer | activité, occupation, état du service, détails contextuels ; pas de portraits ni contrôle direct |

Le panneau d'un secteur résume capacité de parcelles, population, services, propriétaire, dangers, accès et conditions d'extension. La vue rapprochée utilise les mêmes parcelles et mêmes agents ; un habitat de 25 logements peut être représenté par un seul bloc de sprites. Un agent absent en mission n'est pas simultanément visible au travail. Les animations peuvent être simplifiées lorsque la vue n'est pas active ; un trajet logique conserve son temps.

## 2. Panneaux fonctionnels

| Panneau | Fonction / champs minimaux | Commandes |
|---|---|---|
| Dirigeant | identité, background, traits, santé, popularité estimée, engagements | consulter chronique et effets, politiques accessibles |
| Conseil | sièges, avis motivés, groupes représentés, mandats et vacances, historique des désaccords | consulter les avis puis trancher ; pas de vote majoritaire obligatoire |
| Factions | organisations connues, relation, influence estimée, services, projets, engagements | soutien, demandes, autorisations, négociations |
| Population | registre, recherche, filtres métier, âge, santé, quartier, données connues | ouvrir fiche textuelle et expliquer les besoins |
| Économie | flux par jour, stocks publics/privés connus, recettes, dépenses, engagements, dette | salaires, taxes, prix, rations, achats, commerce |
| Construction | secteurs, parcelles, propriétaires, coûts, niveaux, travailleurs, délais | lancer/annuler/améliorer, autoriser projet, choisir emplacement |
| Missions | contrats proposés, candidatures, équipe, statut, ETA, budget et rapport | publier, modifier avant engagement, annuler/rappeler selon état |
| Recherche | domaines, financement, connaissances, prérequis, origines | investir, suspendre, accepter projet |
| Monde et diplomatie | interlocuteurs, accords, tribut, connaissances datées | négocier, ordonner missions autorisées |
| Journal et événements | chronique, preuves, demandes et échéances, choix antérieurs | filtrer et examiner conséquences |
| Objectifs | conditions de victoire/défaite et progression | consulter détails, terminer si règle le permet |

### 2.1 Fiche d'habitant, exemple textuel

Anton Varek (exemple fictif, pas un personnage fixé par le canon), 34 ans, bas quartier, cueilleur de Rondes confirmé. Santé 86 %, bonheur 58 %, patrimoine déclaré 48 jetons. Compétences : collecte 78, survie 65, combat 24. Besoins : alimentation 65, logement 40, sécurité 72, travail 48, libertés 80, spiritualité 45 ; autres sujets consultables. Orientation économique déclarée collectiviste ; soutien au dirigeant estimé 62 %, religion non renseignée, affiliations cachées inconnues. Activité : travail ; pas de mission en cours. Ces valeurs sont illustratives, pas des données d'un résident réel du jeu. Une infobulle précise la source des estimations et leur fraîcheur.

### 2.2 Fiche de mission

Destination et temps estimé ; objectif ; enveloppe de récompense ; frais et matériel ; préférence tous niveaux/amateurs/confirmés/experts/vétérans ; effectif maximal optionnel ; éventuel niveau strict ; date limite ; politiques L23 (parts des morts) et L24 (propriété des découvertes), conditions annoncées et règlement au retour. Afficher candidats par rang (estimation avant engagement), composition effective, coût réservé et reste disponible, ventilation du paiement final (survivants, familles, redistribution, réserve libérée), biens livrés/partagés/perdus selon rapports connus, rôle manquant, probabilité de réussite ou risque sous forme d'intervalle/qualificatif. Ne pas montrer des chances exactes si le site est mal connu. Statuts : proposée, recrutement, préparation, en route, travail, retour, terminée, retardée, annulée, perdue. Un contrat en cours ne peut pas être modifié comme s'il n'avait pas de participants ; les conditions sont versionnées.

### 2.3 Demande d'une organisation

Afficher : auteur, proposition, motif, propriétaire et financement, ressources, emplacement, deadline, acceptabilité politique estimée. Si une demande peut être satisfaite sans argent public, le préciser. Option de choisir un emplacement ouvre la carte des parcelles admissibles ; la confirmation finale présente la différence de relation et la disponibilité. Une promesse acceptée apparaît dans le registre des engagements avec temps restant, état du chantier, ressources manquantes et conséquences possibles. Une notification d'un projet autonome n'est pas un dialogue de permission si les lois permettent déjà son exécution.

## 3. Génération semi-procédurale [V/P]

Composer des modèles de secteurs dessinés manuellement avec connecteurs, chemins, parcelles, tailles, terrains et ports d'enceinte. La graine détermine assemblage, occupation initiale, ressources extérieures, habitants et rapports de force, sous contraintes du mode et du scénario éventuel. Le nom et l’histoire de départ du bastion sont générés de façon cohérente [V] ; conserver une graine reproductible. Éviter les affirmations canoniques sur un lieu ou personnage historique généré. Ne pas générer une ville qui n'a pas d'eau, pas d'accès ou une parcelle obligatoire inaccessible sauf si la pénurie constitue le défi voulu. Les secteurs peuvent partager des motifs visuels avec l'ancien Vert-d'Acier sans conserver les coordonnées ni la taille des modèles 3D. Générer d'abord la topologie puis les sprites. Garantir continuité des routes et de la protection, orientation de la grille, accessibilité des parcelles et possibilités d'extension. Le monde extérieur est généré sous contraintes de distances, sites accessibles, découvertes et menaces ; la topologie ne doit pas rendre un objectif impossible d'emblée.

## 4. Architecture conditionnelle et données

Le moteur reste [O]. Godot 2D est une option raisonnable compte tenu de Haven et des expériences antérieures ; aucune réécriture Godot n'est ordonnée ici. Une première simulation sans graphismes définitifs permet de choisir les structures sans se lier à une interface. Les données de The Bastion (Twine/JS) sont à extraire et adapter, pas à greffer au runtime de Godot. Ne pas réintroduire un énorme singleton mutable ou une copie de l'état par vue.

### 4.1 Domaines et contrats

| Domaine | Autorité sur les données | Échanges principaux |
|---|---|---|
| Temps / calendrier | date, heure, échéances, séquence de résolution | travail, besoins, missions, événements |
| Population | agents, ménages, emploi, santé, mémoire | travail, consommation, recrutement, politique |
| Ledger économique | comptes, stocks, réservations, transferts et recettes | production, chantiers, contrats, commerce |
| Urbanisme | secteurs, parcelles, chemins, ouvrages, accès | bâtiments, protection, propriété |
| Bâtiments / travail | postes, capacités, production, chantier et entretien | agents, ledger, recherche |
| Politique | institutions, lois, organisations, influence, engagements | avis, décisions du chef, actions autorisées, demandes, élections et fin |
| Recherche | connaissances, projets et prérequis | travail, ledger, déblocages |
| Missions / extérieur | contrats, équipes, lieux, risques, résultats | population, ledger, carte et rapports |
| Événements | pool, prérequis, décisions, chronique et délais | tous les domaines via commandes validées |
| Profil / scénario | objectifs, victoire/défaite, déblocages, configuration | état de jeu, sauvegarde |
| Présentation | caches d'affichage, interpolation des sprites, filtres | lecture seule de l'état et émission de commandes |

Chaque commande doit être validée par l'autorité compétente : coût, droit, parcelle, disponibilité. Une opération complexe peut être atomique (réserver l'argent, le matériel et les agents ou ne rien réserver). Les transactions se journalisent par ID stable. Les tables de définition séparent données de catalogue et instances réelles (B09 modèle ; bâtiment #42, propriétaire, niveau, état). Les IDs de ce GDD facilitent ce mapping sans imposer un format de stockage. Garder les règles et nombres de test paramétrables.

### 4.2 Ordonnancement proposé

À chaque pas : appliquer commandes validées → traiter échéances et réservations → avancer missions/chantier/horaires → résoudre production et transferts → consommation et santé → calculer perceptions, réactions et événements → contrôler institutions, fin et objectifs → publier instantané. Le travail journalier ne doit pas être dupliqué parce que le joueur change de vitesse ou ouvre une vue. Les événements urgents peuvent interrompre l'avancement entre pas. Le calendrier est logique, pas fondé sur les FPS. Le RNG de simulation est indépendant des animations et du tirage de noms visuels.

Sauvegarde : état unique, version du schéma, graine et état RNG, horloge, engagements, événements et données de scénario. Le profil de déblocages est distinct de la sauvegarde. Chargement valide références, migrations et invariants avant reprise ; aucune double rémunération d'une mission déjà résolue. Au moins une sauvegarde manuelle et automatique à des points sûrs ; nombre d'emplacements et mode de sauvegarde libre/ironman à arbitrer. Pas de suppression du projet The Bastion ni écrasement des anciens Beyond/Haven par le prototype.

### 4.3 Performance et ressources graphiques

Simulation par intervalles et tâches activées, listes indexées par emploi/lieu/faction, relations limitées, calculs incrémentaux. Ne pas simuler un trajet et une animation détaillée pour tous les résidents à toute distance. Tests à 60, 120, 180, 400 puis davantage selon résultats ; aucune promesse de milliers de PNJ avant mesure. Mesurer temps de simulation à x4, stabilité et mémoire séparément du FPS. Pas d'images de profil au MVP. Priorité graphique : sol, murs, routes, parcelles, une dizaine de silhouettes de bâtiments, sprites génériques de métiers et états, icônes de ressources, effets et sons sobres. Réutiliser les ressources sous licence confirmée ; garder provenance, crédits et conditions, ne pas redistribuer d'assets tiers dans le GDD. Aucun appel à un générateur de portraits en cours de jeu. Possibilité ultérieure de couches graphiques procédurales classiques si utile.

## 5. Périmètre de réalisation proposé

**Ce GDD est un document de conception, pas un ordre de développement.** L'ordre ci-dessous est une trajectoire après validation. Chaque étape doit être jouable ou testable et ne pas supprimer les autres projets.

| Étape | Livrable | Critère de passage | Hors périmètre à ce stade |
|---|---|---|---|
| 0 — Arbitrages | configuration de bac à sable, règles et valeurs de test, sources et nomenclature | A–F validés ; questions techniques nécessaires à la phase suivante | aucune programmation |
| 1 — Simulation minimale | temps, agents, stocks, travail, besoins, santé, contrats, rapports | tests de conservation et recrutement, partie reproductible | graphismes définitifs |
| 2 — Économie et urbanisme | secteurs, chantiers, parcelles, propriété, niveaux, eau/nourriture | extension complète, aucune duplication de stock | tous les bâtiments |
| 3 — Politique | Conseil, lois, élections, quelques organisations, demandes et événements | décision finale du chef malgré avis contraires, perte de pouvoir testable, demande avec échéance | toutes les ramifications |
| 4 — Monde et bac à sable | sites, carte, contrats, Brûleurs, génération S16 | plusieurs graines et stratégies évaluées, défaite compréhensible, développement libre | scénarios scénarisés, conquête, combat direct |
| 5 — Interface 2D | trois vues, fiches, panneaux, lisibilité, animations | lecture du même état et performances acceptables | portraits générés, 3D |
| 6 — Extension du contenu | factions, bâtiments, technologies, backgrounds, premiers scénarios sur le socle S16 | progression, équilibre et QA par lot | ajout massif non testé |

L'ordre peut être affiné après prototype ; la politique n'est pas une décoration après une simulation de production. Une version testable doit déjà montrer des choix politiques conséquents. Le périmètre minimal ne représente pas les 45 bâtiments, 37 développements et 70 événements comme tous obligatoires au premier lancement. Proposition : 12 bâtiments de départ, 8–12 recherches pertinentes, 5–7 missions, 12–20 événements représentatifs, 4–6 backgrounds ordinaires et 1 déblocable ; puis enrichissement.

## 6. Tests de conception avant validation de production

| ID | Test | Résultat attendu |
|---|---|---|
| QA01 | transfert et recette | stock entrant/sortant exact, aucun négatif ni double comptage insectes/rations |
| QA02 | pénurie eau/nourriture | besoins physiques affectés, réserves et distribution expliquées |
| QA03 | budget public et privé | aucune dépense du patrimoine privé sans transfert légal |
| QA04 | recrutement même budget, préférences différentes | compositions différentes ; 120 total, pas 120 par personne |
| QA05 | limite d'effectif et prix | taille plafonnée, reliquat libéré, budget jamais dépassé |
| QA06 | deux contrats simultanés | personne et matériel non réservés deux fois |
| QA07 | pertes de mission | personnes absentes/mortes conservées en historique, postes réellement vacants |
| QA08 | chantier | délai dépend du travail et des ressources ; annulation comptabilisée |
| QA09 | extension | parcelles bloquées jusqu'à sécurisation et nouvelle enceinte ; chemin continu |
| QA10 | demande privée | autorisation sans coût public automatique, propriétaire réel |
| QA11 | demande avec délai | acceptation, achèvement ou expiration exactement une fois |
| QA12 | lois et droits | projet/autonomie changent avec loi, résistances contextualisées |
| QA13 | faction et population | appartenance multiple sans double comptage de personnes |
| QA14 | Conseil | vacance, remplacement pondéré, membre mort ne donne plus d’avis |
| QA15 | élections | annulation peut changer opinions ; défaite uniquement si perte réelle du pouvoir |
| QA16 | défaite | mort ou destitution interrompt toute partie, pas de successeur |
| QA17 | événement dépendant | E053 inaccessible sans E024 accepté et B30 actif ; E087 seulement si conditions remplies |
| QA18 | connaissance et secrets | rapports datés, affiliation cachée non révélée gratuitement |
| QA19 | recherche | sans intrants/travail pas de progrès ; connaissance ne crée pas bâtiment |
| QA20 | sauvegarde et vitesse | rechargement et changements de vue ne dupliquent production ni tirages |
| QA21 | génération | mêmes graines reproductibles, accès, parcelles et protection valides |
| QA22 | victoire | critère scénario mesuré, chef vivant en poste, bilan cohérent |
| QA23 | profil | déblocage conforme, persiste ; stock et agents ne traversent pas les parties |
| QA24 | performance | mesures à plusieurs populations et vitesses, seuils après benchmark |
| QA25 | accessibilité | informations essentielles textuelles, pas exclusivement couleur, interface lisible |
| QA26 | avis unanimes contre une loi | chef peut adopter ; chaque conseiller opposé et habitants concernés réagissent selon opinions ; aucune majorité bloquante |
| QA27 | paiement au retour | pas d'avance ; sommes réservées ; trois politiques de décès testées avec parts inégales ; total exact et absence de doublon |
| QA28 | décès/disparition extrême | aucun survivant, aucun héritier connu, retour incomplet : traitement explicite à arbitrer ; pas de création d'argent |
| QA29 | propriété/dissimulation | par défaut tout résultat matériel public ; biens cachés réellement absents des stocks ; restitution ou partage sans double comptage |
| QA30 | récidive et réforme | E078 uniquement après avertissement et nouvelle fraude ; L24 s'applique aux futures missions publiques, revenus publics réduits et attractivité modifiée |
| QA31 | bac à sable initial | différentes graines donnent noms/histoires et cartes valides ; aucune échéance S01 imposée ; mort/destitution mettent fin à la partie |

Ces tests sont des critères de recette à implémenter, pas des tests déjà exécutés sur un jeu inexistant. La seule validation de ce GDD porte sur sa cohérence documentaire et la traçabilité des sources consultées.

## 7. Registre des arbitrages

### 7.1 Décisions du créateur — 7 décembre 2026 [V]

| Réf. précédente | Décision validée | Conséquence |
|---|---|---|
| A / P0-01 | Chaque bastion est aléatoire | Génération d’une identité et d’une carte ; Vert-d’Acier non imposé. Époque exacte encore ouverte. |
| B / P0-02 | Bac à sable d’abord, scénarios ensuite | S16 devient le mode pilote ; S01 conservé comme futur scénario. |
| C / P0-03 | Conseillers consultatifs ; chef décide | Pas de majorité législative obligatoire ; désaccords affectent conseillers et personnes représentées ; modalités de destitution ouvertes. |
| D / P0-04 | Paiement au retour ; trois politiques de décès | Juste = familles, moyenne = survivants, dure = parts des morts non payées. |
| E / P0-06 | Découvertes des expéditions publiques au Conseil par défaut | Fraude et récidive possibles ; clémence/sanction/réforme généralisée du partage privé. |
| F / P0-05 | Durée à voir une fois le jeu créé | Préférence indicative autour de 3 h pour les scénarios ; aucun calibrage ferme avant le test. |

### 7.2 Questions encore ouvertes [O]

Ne pas rouvrir les six arbitrages validés. Les questions restantes peuvent être résolues par tests et propositions, ou soumises au créateur lorsqu'elles changent substantiellement le gameplay.

| Priorité | Question | Proposition actuelle (non validée) |
|---|---|---|
| P1-01 | Conseillers initiaux : choix optionnel ou aléatoire obligatoire ? | option libre pour bac à sable et scénarios compatibles |
| P1-02 | Choix des traits avec budget de points ? | petit budget ; défauts facultatifs |
| P1-03 | Réglage des salaires/prix privés : contrôle légal direct ou effets indirects selon régime ? | public direct, privé selon les lois |
| P1-04 | Répartition nourriture : sous-stock Rondes au sein de nourriture ou compteur principal indépendant ? | sous-stock brut et compteur nourriture préparée, sans stock indépendant d’insectes |
| P1-05 | Conditions de victoire politiques : seuils relatifs et durée de maintien ? | objectifs mesurables, pas simple bascule de régime |
| P1-06 | Système de sauvegarde, niveau des difficultés et secret des déblocages ? | sauvegarde normale, trois difficultés paramétrables, secrets cachés |
| P1-07 | Ancien Brûleur, ancien captif et cellule cachée : conditions de déblocage précises ? | parcours narratifs différents, pas une simple échelle de bonus |
| P1-08 | Moteur, budget graphique et limites de population ? | tester d'abord le cœur sans dépendance de rendu ; Godot 2D candidat |

Les six P0 ont reçu une réponse ; les détails encore ouverts comprennent la procédure de destitution, le partage des parts en l’absence de survivants ou de famille, les disparus, le taux de partage L24 et les changements de politique pendant un contrat. Les valeurs d'équilibrage (coûts, recettes, poids, salaires, seuils et délais exacts) seront déterminées par tests, pas à la seule intuition. Le nom et la doctrine des quatre assemblées et de la cellule sont repris des sources, mais leurs bâtiments exclusifs et nouvelles lois restent des propositions du GDD. Les contradictions de canon doivent être remontées plutôt que résolues par invention.

---

# 08 — Sources, filiation et limites

## 1. Corpus de référence

Le document est un complément de la Fondation v0.2 (dossier 00–08, neuf annexes). Le registre D01–D34 est la source des principes validés ; il a été consulté pour ce GDD. Les références [B], [H], [R], [A] désignent des sources de contenu, pas des niveaux de canon. Le GDD ne remplace ni les audits ni les textes existants. La Fondation conserve notamment la concordance des 44 chapitres, l'inventaire des modules et les empreintes des fichiers sources.

| Source | Version / pièce | Emploi dans ce GDD |
|---|---|---|
| Fondation | `SOUPIR_Beyond_Survival_Fondation_v0.2.md` et dossier modulaire | décisions, concordance, audit et inventaire |
| The Bastion | `SOUPIR_The_Bastion_src_v0.3.72_CANDIDAT.zip` | occupations, compétences, backgrounds, doctrines, institutions, expéditions, économie, vie quotidienne |
| Haven | `Soupir_In_Search_Of_Haven_FULL_v0.0.160(1).zip` | audit 03 de la Fondation : monde, terrains, ressources, groupes, contrats, patrouilles, construction |
| Romans | `Soupir - Edition.docx`, `SOUPIR - T2 - Edition.docx`, `Soupir III - Edition.docx` | encyclopédie et concordance de la Fondation : environnement, Brûleurs, Cercle, Jardin, société et histoire |
| Ancien Beyond | `SOUPIR_Beyond_Survival_v0.0.23.zip`, patch v0.0.31, contexte v0.5 | audit 04 de la Fondation : identité et fonctions urbaines, ressources visuelles, expérience 3D |
| Bestiaire | `SOUPIR_BESTIAIRE_HAVEN_v0.0.160_DOSSIER.zip` | registre et références de la Fondation ; ne pas inventer d'espèces |

## 2. Vérifications directes effectuées sur The Bastion pour ce GDD

Les chemins suivants sont relatifs à `src/javascript/` dans l'archive. Les registres structurés ont été relus directement ; les autres groupes sont des références de l'audit v0.2, pas une affirmation de relecture de toutes leurs fonctions dans ce travail. L'extraction textuelle des registres est vérifiée par un contrôle de cohérence documentaire.

| Source | Éléments directement vérifiés | Transposition |
|---|---|---|
| `50-npc/00-npc-data.js` | 38 occupations, noms et traits, horaires et catégories | fiches et emploi ; catalogue 04 |
| `20-character/00-character-data.js` | 32 compétences, anciens métiers, 9 backgrounds, traits à coût | profils, compétences, BG de la partie 05 |
| `84-assembly-house/01-assembly-house-texts-fr.js:42–61, 75–170, 172–251` | noms des quatre assemblées, textes de rites et sermons, Racine patiente | F11–F15, doctrines et demandes |
| `84-assembly-house/10-assembly-house-data.js` | quatre identifiants publics, indices et cellule | affiliations et découverte cachée |
| `83-council-house/50-council-house-events.js:539–550` | sept sièges, revue à 90 jours, huit axes et positions | L01–L08, Conseil ; procédure nouvelle proposée |
| `85-expedition-yard/10-expedition-yard-data.js:39–88` | huit manifests, compétences, risques et durées | M01–M04 et M07–M10 ; nouvelles règles de contrat |
| `40-world/25-careers-registry.js` | liens asymétriques entre ancien métier et recrutement, emploi exclusif, rations | recrutement, emploi, rémunération en nature |

## 3. Filiations à partir des audits précédents

| Partie GDD | Références de la Fondation | Éléments repris ou adaptés |
|---|---|---|
| 01 Population | audit B sections 2–3 ; `50-npc/`, `35-survival/`, `60-social/` | personnes persistantes, mémoire, emplois et besoins ; nouvelle agrégation |
| 02 Politique | audit B sections 4–5 et 7 ; `83-council-house/`, `81-lower-district/`, `84-assembly-house/`, `50-npc/58-burner-population-200.js` ; audit H §3 | Conseil, pègre, assemblées, Brûleurs ; nouvelles consultations, demandes et droits |
| 03 Économie | audit B §6 ; districts 45–49, 70, 80–86 ; audit H §5 ; encyclopédie §4–5 | 13 pôles, chaînes et stocks ; 44 propositions de bâtiments |
| 04 Extérieur | audit B §8, audit H §2–4 et bestiaire | biomes, ressources, contrats, patrouilles, rapports ; nouvelles missions |
| 05 Recherche | encyclopédie §4–5 et audit B ; registres directement consultés | compétences, professions, identité ; développements et déblocages proposés |
| 06 Événements | audit B §7–8, `40-world/35-context-events-system.js`, `38-story-event-arcs.js`, `88-living-stories/`, audit H §7 | principe des histoires contextuelles ; catalogue et scénarios nouveaux |
| 07 Vues | audit H §1–2, audit ancien Beyond, manifeste v0.2 | carte extérieure et formes urbaines ; interface, simulation et QA nouvelles |

Les références à Majesty, Tropico, Frostpunk, Republic, Norland, Kairosoft, Fallout et Rebel Inc sont les inspirations de design déjà discutées avec le créateur. Ce document ne fait pas une étude externe exhaustive de ces jeux et ne revendique pas leur code ou leurs ressources. Les inspirations sont fonctionnelles ; aucun contenu graphique de ces jeux n'est distribué.

## 4. Points non vérifiés et portée de livraison

Le GDD v0.2 est une spécification de travail, non un audit intégral renouvelé des trois jeux et romans. Les audits précédents sont conservés sans réécriture. La lecture directe supplémentaire porte sur les registres explicitement listés. Aucun prototype n'a été exécuté, aucun test de jeu n'a été effectué pour cette version, aucun coût ou taux n'a été équilibré et aucune licence d'asset n'a été réévaluée. Les bâtiments exclusifs, événements, scénarios, technologies et calculs proposés ne sont pas déclarés canoniques avant arbitrage. Les 16 catégories, 45 bâtiments, 25 missions, 37 développements, 28 backgrounds, 24 axes et 70 situations sont des inventaires de conception ; ils ne représentent pas un engagement d'implémentation simultanée.

La principale difficulté reste l'intégration : les stocks doivent correspondre aux personnes, aux infrastructures, aux engagements et au temps réel de simulation ; les choix politiques doivent produire des effets visibles sans masquer les règles. Le bac à sable pilote doit être testé et équilibré avant la réalisation des scénarios et l’extension du catalogue. Voir 07 pour les arbitrages et critères de recette.

## 5. Provenance des arbitrages v0.2

Décisions A–F de Vivien René, 7 décembre 2026, retranscrites en 07 §7.1. Ces règles sont propres au nouveau jeu et ne sont pas présentées comme déjà implémentées dans The Bastion. L23–L24, E077–E079, exemples de comptes et critères QA26–QA31 constituent leur formalisation ; les paramètres et cas limites marqués [P/O] ne sont pas validés. Les sources et audits historiques sont inchangés. Cette mise à jour documentaire ne constitue ni une nouvelle inspection du code ni un test fonctionnel.

## Arbitrages économiques complémentaires — 8 décembre 2026

Ces règles priment sur les anciennes descriptions de prototype. Les coûts, rendements non fixés, unités et capacités intermédiaires restent à équilibrer.

- B09 : production directe de nourriture, 40/90/160 kg/jour ; pas de bâtiment de transformation intermédiaire ni de stock indépendant d’insectes. Les restaurants préparent les repas.
- B11 : chasse de petits animaux, faible production de nourriture et vêtements ; le cuir de champignon (équivalent au cuir normal) augmente fortement la production de vêtements sans changer la nourriture. Sans cuir, retour au rendement de base.
- B14 : récolte locale peu risquée de mycélium, faible production d’eau de mycélium, cuir et carburant. Les Rondes rapportées par les expéditions sont consommées pour augmenter fortement viande de Ronde, cuir et carburant ; aucun bonus d’eau de mycélium. Recettes et quantités à définir.
- B20 : chaque niveau autorise un lancement d’expédition par jour ; cumul entre bâtiments (deux N3 = six lancements). Types choisis par le dirigeant : fouille, aide, Rondes, découverte, etc. Les missions ramènent ressources et informations ; recrutement et équipement restent nécessaires.
- B36 : unique ; niveau détermine la quantité commandable, non le nombre de caravanes. Commerce avec les bastions découverts, ressources communes et prix raisonnables ; délai de plusieurs jours, aléas de route, retards et pertes possibles. Marché noir plus cher mais fiable, dans la limite du stock disponible.
- B41 : politique d’immigration et d’émigration, liberté ou restrictions et quotas quotidiens.
- B37 : piste de banque publique : dépôts des habitants, prêts financés par le Conseil et remboursement avec intérêts ; défauts possibles. Financement des bâtiments privés et paramètres à arbitrer.
- B38 : conservée comme bâtiment d’économies et de réserve ; ralentit la dégradation des outils, armes et armures, augmente la capacité de stockage de nourriture et autres stocks. Les niveaux renforcent ces effets ; stockage cumulable ; réduction d’usure non cumulable (meilleur niveau uniquement) ; coefficients à définir. Ne produit pas de ressources par elle-même.
- B12 : réglage en pourcentages du temps de production entre outils, armes et armures (total 100 %), recettes propres à chaque produit.
- B31 : bar mafieux, alcool à provenance opaque et stock abstrait non limitant ; places limitées. Pas de ressource alcool publique nécessaire pour cette activité.
- B25 : réduit les conséquences psychologiques des décès et catastrophes.
- B26 : fonction religieuse et communications radio ; dépendance à la présence d’Auditeurs du Bourdon. Seuil et exclusivité du personnel à arbitrer.
- B45 : le Conseil peut emprunter à la pègre à des intérêts très élevés ; dette et remboursement réels, taux et échéances à définir. Distinct du B37 où le Conseil prête aux habitants.
- Ressources : cuir, vêtements, Rondes brutes et eau de mycélium doivent être distingués dans les flux ; nomenclature finale et identifiants à valider avant le tableau des 135 configurations. L’eau de mycélium n’est pas de l’eau potable.


## Arbitrages complémentaires — économie et fonctions des bâtiments (8 décembre 2026)

Les décisions suivantes sont validées par le créateur et priment sur les descriptions antérieures. Les coefficients non explicitement fixés restent à équilibrer.

- **B06** : Collecte et stockage d’eau brute ; hygiène et approvisionnement de B07.
- **B07** : Transformation de l’eau brute en eau potable.
- **B13** : Bûcherons envoyés dans les environs pour récolter du bois ; rendement croissant.
- **B15** : Faible fabrication de pièces mécaniques ; entretien des bâtiments conditionné au stock de pièces ; expéditions essentielles en complément.
- **B16** : Réparation et fabrication de véhicules ; utilisation des véhicules dans les expéditions.
- **B18** : Fabrication de médicaments à partir de plantes récoltées localement en faible quantité, bois, mycélium et eau de mycélium.
- **B23** : Maison du peuple : cultes publics, cérémonies et rassemblements communautaires ; les religions suffisamment influentes peuvent demander leur propre édifice (B24–B27) par événement..
- **B24** : Entraide, solidarité, réduction des tensions et augmentation du nombre de fidèles.
- **B27** : Courage, discipline, ferveur et augmentation du nombre de fidèles.
- **B29** : Repas gratuits sans recettes ; nombre de repas distribués réglable par le dirigeant.
- **B32** : Création artistique, bonheur, culture et revenus liés aux artistes.
- **B33** : Éducation des enfants, formation professionnelle des adultes et légère contribution scientifique.
- **B34** : Développement intellectuel, compétences et contribution scientifique.
- **B35** : Recherche et déblocage de technologies.
- **B38** : Stockage cumulable ; réduction d’usure non cumulable, seul le meilleur niveau compte.
- **B39** : Production alimentaire complémentaire inférieure à B09 au même niveau ; amélioration légère du contentement lors des repas à la cantine, croissante avec le niveau.
- **B40** : Justice, jugement des criminels et sanctions.
- **B42** : Rencontres, discours, manifestations, événements et augmentation du bonheur.
- **B44** : Exécutions publiques, intimidation et réactions négatives selon les convictions.

### Précisions de simulation

- B18 : les plantes médicinales ne constituent pas un stock géré ; leur collecte locale est abstraite et limitée par jour. Les autres intrants sont consommés réellement.
- B15 : sans pièces disponibles, l’entretien ne peut pas être effectué. La production locale de pièces reste faible ; les fouilles et le commerce complètent les stocks.
- B39 : la nourriture produite rejoint le stock alimentaire commun ; le bonus de qualité au repas doit rester léger et dépendre de la disponibilité de cette production. Pas de nouveau stock obligatoire.
- B01 : unique et indestructible, cœur politique du bastion ; siège du Conseil, liste des conseillers et consultation individuelle de leurs avis. B23 est la Maison du peuple, distincte du Conseil. Les cultes publics peuvent y être pratiqués avant la création de leurs édifices dédiés. La Racine patiente ne possède aucun bâtiment propre.
- B38 : les capacités de stockage de chaque coopérative s’additionnent. La réduction d’usure des outils, armes et armures est celle du niveau le plus élevé présent, jamais la somme des bonus. Les valeurs 10/20/35 % et 250/600/1200 kg restent des propositions.
- B09 et B12 : production directe de nourriture (40/90/160 kg/jour) et répartition de la forge entre outils, armes et armures (100 % au total) confirmées.

### Nomenclature économique proposée pour le tableau d’équilibrage

19 catégories, dont 18 ressources matérielles et les jetons. R07 reste réservé (ancien stock d’insectes supprimé). Les identifiants historiques sont conservés ; R20 est proposé pour l’eau brute. La liste complète reste à valider.

| ID | Ressource | Unité proposée |
|---|---|---|
| R01 | Bois | unité |
| R02 | Métal | unité |
| R03 | Pierre | unité |
| R04 | Carburant | L |
| R05 | Nourriture | kg |
| R06 | Eau potable | L |
| R08 | Mycélium | kg |
| R09 | Vêtements | unité |
| R10 | Médicaments | dose |
| R11 | Outils | unité |
| R12 | Armes | unité |
| R13 | Armures | unité |
| R14 | Véhicules | unité |
| R15 | Pièces mécaniques | unité |
| R16 | Jetons | unité |
| R17 | Rondes | kg |
| R18 | Cuir | kg |
| R19 | Eau de mycélium | L |
| R20 | Eau brute | L |

B06 alimente le stock d’eau brute ; B07 le consomme pour produire l’eau potable. L’eau de mycélium reste distincte. Les insectes, l’alcool du bar et les plantes médicinales ne nécessitent pas de stocks publics distincts.

### Prochaine étape

Tableau économique des 45 bâtiments et de leurs trois niveaux : coûts de construction et d’amélioration, emplois, capacités, recettes, intrants, entretien et effets. Les besoins quotidiens et les chiffres non fixés sont délégués à la conception et restent à tester. Cette mise à jour est documentaire, sans modification du code.


# 09 — Arbitrages actifs v0.0.38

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

## Feuille de route active — 9 décembre 2026

1. Production et ressources — en cours : recettes, présence, maîtrise, stockage déjà intégrés ; entretien, usure, approvisionnement industriel, choix de fabrication, réparation et services restants. Prochain lot proposé v0.0.39 : Maintenance & Supply Chains.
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

### Addendum v0.0.46 — Aspirations accessibles
Tirage offre locale/catalogue general : debutant 100/0, apprenti 80/20, confirme 70/30, expert 60/40, maitre 40/60, maitre absolu 20/80. Le catalogue general inclut aussi les offres locales. Traits ponderent le choix. Priorite besoins primaires puis secondaires puis aspirations. Un reve finançable mais indisponible est abandonne apres 3 a 7 jours eligibles, avec perte de 0,5 point d'opinion du dirigeant (parametre experimental). Un nouveau reve est tire, sans reprendre immediatement le meme. Pas de penalite pour manque d'argent. Les aspirations courantes peuvent coexister avec le reve principal.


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
