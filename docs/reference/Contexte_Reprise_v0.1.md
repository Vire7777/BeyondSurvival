# SOUPIR: Beyond Survival — contexte de reprise

**7 décembre 2026 · Handoff v0.1 · Créateur : Vivien René**

## 0. À lire avant toute autre chose

Ce document permet de poursuivre la conception de SOUPIR: Beyond Survival dans une nouvelle conversation sans refaire les discussions antérieures. Le projet est un **nouveau jeu de gestion en 2D isométrique**, distinct de The Bastion, de In Search of Haven et de l'ancien Beyond Survival 3D. Le nom reste SOUPIR: Beyond Survival. Il n'existe pas encore de prototype du nouveau jeu ; la phase de conception fonctionnelle est suffisamment avancée pour ouvrir la conception technique.

**Prochaine tâche : préparer le Technical Design Document (TDD) du nouveau Beyond Survival.** Le premier livrable jouable doit être un bac à sable généré, et non le scénario d'invasion initialement envisagé. Ne pas commencer à coder, installer de logiciels, acheter des ressources, modifier ou supprimer les anciens projets avant validation de la direction technique. Ne pas recommencer un audit complet des romans et jeux sauf besoin identifié.

### Documents de référence à joindre à la conversation

- `SOUPIR_Beyond_Survival_GDD_v0.2.md` : Game Design Document intégral, version du 7 décembre, référence fonctionnelle la plus récente ; inclut les arbitrages A–F, les catalogues et les tests proposés.
- `SOUPIR_Beyond_Survival_Fondation_v0.2.md` : dossier de fondation intégral, encyclopédie unifiée, audits, concordance, manifeste, décisions et architecture conditionnelle.
- Les dossiers modulaires homonymes dans le ZIP de reprise contiennent les documents séparés ; la Fondation inclut ses neuf annexes, dont la provenance, la concordance des romans, les index et les journaux de validation.

**Ordre de priorité :** décisions explicites les plus récentes du créateur, puis GDD v0.2 pour les règles et arbitrages actualisés, puis Fondation v0.2 pour le canon, les audits et les principes non modifiés. Les anciennes suggestions de v0.1, l'ancienne architecture 3D et les exemples numériques des maquettes ne sont pas des décisions. Dans le GDD : [V] = principe validé, [P] = proposition, [O] = question ouverte, [B/H/R/A] = provenance (The Bastion, Haven, romans, ancien Beyond). La filiation d'une mécanique ne signifie pas qu'elle est déjà implémentée dans le nouveau jeu. Le présent résumé ne transforme aucune proposition en validation.

## 1. Historique et raison du changement de direction

Le projet précédent de Beyond Survival tentait de réaliser une ville en 3D temps réel dans Godot, avec quartiers, personnages, caméra, animations, collisions et navigation. Malgré des progrès sur Vert-d'Acier, le coût des ressources, les temps de compilation, le streaming, les performances et la complexité artistique/technique sont devenus trop importants pour un développeur solo. L'abandon de cette direction est une décision de conception, pas une remise en cause de l'univers.

La nouvelle direction : vraie 2D isométrique (illusion de volume par sprites et tuiles, caméra fixe en orientation, pas de scène 3D temps réel). Réutiliser des données, sons, compositions, références et éventuellement des modèles pré-rendus hors ligne, uniquement si les droits le permettent. Ne pas porter l'ancien moteur ou ses scènes 3D en bloc. Godot 2D est un candidat raisonnable, mais le moteur du nouveau projet et son architecture ne sont pas encore validés. Tester les choix avec des prototypes légers et des mesures, pas avec des promesses de performances.

## 2. Canon commun et sources

Les trois romans SOUPIR, SOUPIR: The Bastion, SOUPIR: In Search of Haven et l'ancien Beyond Survival forment un seul univers. Aucune distinction de valeur canonique entre romans et jeux. Lorsqu'une contradiction véritable apparaît, la signaler à Vivien et ne pas inventer silencieusement une résolution.

The Bastion est la référence **pratique principale**, parce que c'est le jeu le plus complet. En extraire les métiers, compétences, doctrines, institutions, lois, lieux, économie, événements et missions. Adapter à une simulation de ville, ne pas recopier mécaniquement des règles RPG ou des coûts individuels. Haven fournit monde extérieur, terrains, dangers, expéditions, groupes, commerce, diplomatie, construction et autonomie. Les romans ancrent les peuples, croyances, histoire, environnement et enjeux. L'ancien Beyond apporte les références artistiques, architecturales et sonores ; éviter la reprise du runtime 3D.

Repères vérifiés dans la Fondation/GDD : The Bastion v0.3.72 candidat (Twine/SugarCube, 576 modules JS runtime, 38 identifiants de métiers, 32 compétences ; Conseil à sept et huit axes historiques ; quatre assemblées publiques et cellule clandestine ; expéditions, besoins, économie, mémoire et générations). L'audit antérieur a passé le validateur JS officiel ; le test ciblé a été interrompu après 69 PASS affichés et trois tests démographiques Brûleurs restreints ont passé. Cela ne certifie pas l'ensemble du jeu. La lecture directe du GDD a porté sur certains registres, et non sur toutes les fonctions. Les audits de Haven et de l'ancien Beyond sont principalement statiques. Voir les références exactes et limites dans les annexes et la partie 08 du GDD.

Les quatre croyances publiques existantes sont Le Cercle, Les Témoins de la Cendre, Les Auditeurs du Bourdon et La Fraternité de la Dernière Flamme. La Racine patiente est une cellule clandestine (cinquième croyance/réseau secret dans le cadre du jeu). Ne pas fusionner automatiquement la Maison des assemblées de The Bastion, les Assemblées libres de Haven, le Cercle du Saiman et la théocratie décrite dans le tome III. Les noms, doctrines et bâtiments proposés ont des statuts distincts. La cendre, le mycélium/Humus, le Bourdon, les Rondes, les insectes, les Brûleurs et la faune existante doivent structurer la simulation, non servir seulement de décor.

## 3. Identité, boucle de jeu et inspirations [V]

Le joueur incarne un dirigeant mortel d'un bastion **déjà existant**, dont il pilote la société, les infrastructures, l'économie, la politique et les relations extérieures. Il ne dirige pas directement chaque habitant. Les personnes et les organisations ont leurs intérêts propres, évaluent les opportunités, agissent, acceptent ou refusent, coopèrent ou se rebellent.

- Majesty : recrutement autonome par contrats et récompenses, objectifs plutôt qu'ordres individuels.
- Tropico : choix du passé et des traits du chef, conservation du pouvoir, lois et économie.
- Frostpunk : besoins, survie, dilemmes politiques sans choix moral automatiquement optimal.
- Republic: The Revolution : pouvoir, réseaux et influence.
- Norland : puissance dominante extérieure dont on peut s'affranchir (Brûleurs).
- Kairosoft et premiers Fallout : lisibilité, 2D isométrique, ville animée.
- Rebel Inc : inspiration concernant l'autonomie des organisations, pas une transposition obligatoire de son financement.

Le cœur du jeu est le cycle observer l'état du bastion → décider des politiques et investissements → ouvrir des contrats et des travaux → laisser le temps et les agents agir → traiter les résultats, demandes et événements → réajuster. Les périodes calmes doivent rester intéressantes : exploration, recherche, développement, commerce, relations politiques. Aucun système de points d'action arbitraires par jour pour constructions, missions ou gestion ; les contraintes naturelles sont ressources, espace, temps, personnes, sécurité et lois.

## 4. Mode de jeu, départ, victoire et défaite [V]

- **Bac à sable d'abord**, scénarios ensuite. Le moteur de simulation doit être intéressant sans script de campagne obligatoire. La Guerre annoncée (préparation à une invasion) reste un scénario ultérieur, pas le premier prototype.
- Les bastions sont générés aléatoirement avec identité, nom et organisation propres ; Vert-d'Acier n'est pas le départ imposé. Génération semi-procédurale par secteurs compatibles, taille et population variables selon le contexte. Les détails d'algorithme sont à choisir dans le TDD.
- Choix libre du background parmi ceux débloqués, même s'il est peu adapté à l'objectif. Pas de protagoniste imposé par défaut.
- Rester au pouvoir est la condition absolue : mort (vieillesse, maladie, assassinat, etc.) ou perte effective du pouvoir (élection perdue, destitution, révolution, coup d'État) = fin de partie définitive. Pas de dynastie jouable, pas de succession, pas de reconquête du pouvoir après la défaite.
- En bac à sable : survie maximale et/ou vaincre les Brûleurs ; possibilité de jeu libre, sous réserve de rester vivant et au pouvoir. Conditions d'arrêt et objectifs précis à spécifier. Les scénarios ont des objectifs mesurables : survivre une période, préparer une invasion, accumuler de la richesse publique, instaurer un bastion collectiviste, construire un empire mafieux, établir un temple/cathédrale et une puissance religieuse, etc. Les chemins restent libres. Aucun jugement moral binaire.
- Durée réelle à décider après essais. Vivien envisage plutôt environ trois heures pour un scénario, mais ne souhaite pas arrêter cette valeur avant d'avoir un jeu. Ne pas confondre temps réel et temps simulé.

## 5. Individus, besoins, représentation et temps [V]

Chaque habitant existe individuellement, avec identifiant, âge, métier, compétences, expérience, santé, patrimoine, opinions, convictions, affiliations, liens et satisfaction par domaine. La population initiale n'est pas obligatoirement 180 ; ce nombre, hérité de The Bastion (30 enfants, 20 adolescents, 130 adultes), est seulement un cas de test. Entrées, départs, morts et naissances doivent avoir un effet réel. Ne pas réduire les habitants à des cohortes statistiques ni promettre une simulation multigénérationnelle.

Besoins : nourriture, eau, logement, santé, sécurité, travail, loisirs, spiritualité, éducation, libertés, richesse et autres dimensions pertinentes (cf. GDD 01). Poids individuels différents selon valeurs et circonstances. Bonheur, soutien au dirigeant, adhésion au régime, peur et confiance ne sont pas interchangeables. Données agrégées calculées à partir des individus. Informations secrètes (convictions réelles, réseau criminel, culte clandestin) non omniscientes ; recensement, observation, rapports et enquêtes déterminent ce qui est connu.

Fiches textuelles sans photos ni portraits. Les petits sprites génériques de la ville peuvent représenter les habitants ; un générateur de portraits éventuel n'est pas une exigence. Ne pas faire dépendre la simulation des animations. Temps logique en heures/jours, pause et vitesses à prévoir : collecte de Rondes 1/2 à 1 journée selon distance, fouilles heures à plusieurs jours, constructions/défrichage plusieurs jours. Durée réelle et granularité technique restent à mesurer. La simulation ne doit pas recalculer tous les comportements à chaque image.

## 6. Pouvoir, factions et institutions [V]

Le Conseil est **consultatif** : les conseillers expriment leurs avis, la décision finale revient au dirigeant, sans vote de majorité obligatoire. S'opposer à un conseiller peut affecter sa satisfaction, son soutien et celui des personnes ou groupes qu'il représente. Il reste possible de perdre le pouvoir par d'autres mécanismes (élection, destitution, crise). La procédure exacte de destitution reste à définir. Les conseillers sont tirés au hasard, et les sièges vacants remplacés en fonction de la population, des personnes éligibles et de l'influence présente des groupes. Ils peuvent mourir, être remplacés, partir en mission, être assassinés dans le cadre de la fiction. L'option de les choisir au départ reste ouverte. Sept sièges issus de The Bastion constituent une référence, non un chiffre imposé sans discussion.

Groupes sociaux et organisations se recouvrent : ouvriers, bas/hauts quartiers, marchands, artisans, intellectuels, artistes, garde, explorateurs, pègre, religions, Conseil, etc. Une personne peut appartenir à plusieurs groupes. Les factions ont des intérêts, ressources, réseaux, influence et demandes, pas un alignement fixe universel. Élections dépendantes du régime ; le joueur peut les accepter, les annuler, éventuellement les rétablir. Un dirigeant populaire peut rester en place sans élections, mais les personnes attachées à ces institutions (notamment certains intellectuels) peuvent s'y opposer. Pas d'équivalence entre suppression d'élections et invulnérabilité politique. Les régimes émergent des lois et rapports de force, pas d'un unique bouton moral.

Le joueur fixe salaires, taxes, prix et rations ; portée sur le privé à déterminer selon les lois. Les décisions politiques principales apparaissent via des événements. Les lois peuvent avoir des effets matériels et politiques à court et long terme (ex. collecte des Rondes par des enfants : plus de collecteurs et avantages liés à leur légèreté, mais risque de pertes, effets sociaux et éducatifs). Les conséquences ne sont pas automatiquement positives parce qu'un rendement augmente.

## 7. Urbanisme, construction et économie [V]

Parcelles prédéfinies dans des secteurs. L'extension d'un bastion exige de dégager un secteur voisin (forêt, obstacles et dangers), le sécuriser et étendre les murailles avant de rendre ses parcelles constructibles. Exemple : trois parcelles initiales, quatre supplémentaires après expansion. Une parcelle peut accueillir un quartier résidentiel (25 logements populaires ou cinq logements aisés, nombres illustratifs) ou une infrastructure spécifique (restaurant, casino, caserne, etc.). Les bâtiments évoluent par niveaux selon technologies, matériaux, travaux et autres prérequis. Une faction peut exiger une cathédrale une fois le développement débloqué, avec délai maximal ; non-respect = conséquences politiques.

Organisations et population peuvent proposer et réaliser leurs propres constructions. Ex. la pègre souhaite un casino : autoriser et la laisser choisir, imposer l'emplacement, négocier des conditions ou refuser. Les relations varient. Avec autonomie suffisante, des organisations peuvent construire sans autorisation ; un culte peut améliorer la soupe populaire ou imposer une installation de répression selon son pouvoir et les règles. Le joueur n'a pas à financer tous leurs projets. L'autonomie dépend du régime et du rapport de force.

Environ quinze ressources principales ; le GDD en retient seize : bois, métal, pierre, carburant, nourriture, eau, insectes, mycélium, textiles, médicaments, outils, armes, armures, véhicules, pièces, jetons. Rondes et insectes centraux dans l'alimentation ; Rondes brutes potentiellement sous-stock, insectes séparés, transformation sans double comptage. Population et travail suivis séparément. Ne pas banaliser l'agriculture conventionnelle dans le monde de SOUPIR ; exceptions attestées possibles (Jardin, racines protégées). Eau de mycélium distincte de l'eau potable. Stocks et finances publics distincts du privé. Comptabilité cohérente des réservations, transferts, achats, salaires, production, pertes et consommation. La rémunération doit avoir un sens dans l'économie. Les recettes, niveaux, prix et seuils exacts restent à équilibrer.

## 8. Missions, armée, recrutement et découvertes [V]

Recrutement indirect pour collecte, fouilles, exploration, commerce, secours et missions militaires. Un contrat indique objectif, destination, budget maximal TOTAL, préférence de qualification (tous niveaux, amateurs, confirmés, experts, vétérans), éventuellement effectif maximal. Agents autonomes : besoin d'argent, risque, santé, disponibilité, équipement, famille, compétences et rémunération attendue. La préférence doit affecter **la composition ET le nombre** et pas simplement un filtre identique. Un candidat désespéré accepte parfois un risque trop élevé ; un vétéran demande davantage. Un groupe d'amateurs peut être plus nombreux mais fragile ; les survivants gagnent de l'expérience.

Exemple de Vivien à enveloppe de 120 jetons (chiffres illustratifs, pas une sortie garantie) : préférence vétérans = 0 amateurs, 1 confirmé, 2 experts, 3 vétérans (6) ; préférence amateurs = 10 amateurs, 5 confirmés, 1 expert, 0 vétéran (16) sans plafond. Avec un maximum de six, une équipe amateur peut ne coûter qu'environ 70 jetons. Le budget inutilisé reste au commanditaire ; ne pas payer 120 à chacun. Distinguer candidature, sélection, réservation de ressources et résultat. Éviter les contrats dupliqués, les personnes engagées à deux endroits et les doubles versements.

**Arbitrage du 7 décembre : paiement au retour.** Politique juste : part des personnes mortes versée à leurs familles. Politique moyenne : part des morts redistribuée aux survivants. Politique dure : chaque survivant touche sa part, les morts ne sont pas payés. Exemple six participants à 20, deux morts : juste 80 survivants + 40 familles ; moyenne 120 survivants ; dure 80 survivants, 40 non dépensés. Cas sans survivants/famille, disparus, changement de loi en cours de contrat : ouverts. La règle applicable doit être prévisible et testable ; proposition technique à préciser.

**Arbitrage du 7 décembre :** les découvertes de missions publiques appartiennent intégralement au Conseil par défaut. Une dissimulation peut déclencher une chaîne d'événements : sanction, clémence avec risque de récidive, ou légalisation d'une part privée pour toutes les expéditions (moins de ressources publiques, volontaires davantage motivés). Taux de partage non fixé. Ne pas autoriser par défaut un butin privé sans cette réforme.

Monde extérieur : explorer, découvrir autres bastions, commercer, piller, diplomatie, relations régionales ; conquête/occupation territoriale complète non exigée. Brûleurs : puissance dominante au départ, tribut, pressions et exigences ; collaboration, négociation, résistance et affranchissement possibles. Ennemi ultime possible, pas obligation de les combattre dans tous les scénarios. Ne pas inventer de nouvelles espèces ni mécanismes canoniques sans consulter le corpus.

## 9. Recherche, chef, événements et rejouabilité [V]

Quatre sources de progression : recherche financée dans différents secteurs, découvertes lors de fouilles ou autres activités, inventions organiques issues d'une population et de ses compétences (soutien et bonheur favorables), investissements dans les factions. Ex. soutien à une église débloque sa cathédrale, qu'elle peut ensuite demander. Déblocage ne signifie pas construction gratuite ; les développements et bâtiments propres à chaque faction donnent des trajectoires différentes.

Création du dirigeant : identité, background et traits donnant des avantages divers (collecte, sécurité, commerce, chance, découvertes, relations). Pas de contrepartie obligatoire à chaque avantage. Anciens cueilleur de Rondes, explorateur, artisan et conseiller peuvent avoir de petits bonus seulement. Ex. cueilleur +5 % rendement/sécurité ; ancien lieutenant de la pègre +15 % relations initiales avec celle-ci mais dégradation plus forte quand il refuse ses demandes (les valeurs sont illustratives). Les passés puissants peuvent créer des attentes ; aucun choix du passé ne retire automatiquement la liberté d'agir. Certains backgrounds sont verrouillés puis débloqués au fil des parties, donnant surtout de nouvelles missions, histoires, relations et événements, non une simple progression de puissance. Les détails du budget de traits et conditions de déblocage restent ouverts.

Événements : grand pool aléatoire **conditionnel**, dépendant de l'état du bastion et de l'historique. Exemple événement 24 permet au 53 d'entrer dans le pool, éventuellement selon le choix fait ; ce n'est pas un déclenchement immédiat automatique. Délais, prérequis, répétitions, incompatibilités et conséquences à formaliser. Événements de scénario possibles ultérieurement. Difficulté par conditions initiales, intensité de menaces, risques, ressources, stabilité et crises, pas seulement un multiplicateur de production. Les catalogues du GDD proposent déjà 44 bâtiments, 37 développements, 28 backgrounds, 38 métiers, 32 compétences, 16 catégories de ressources, 24 axes politiques, 70 situations, 25 missions, 16 entrées de scénarios/bac à sable et 31 tests fonctionnels. C'est un inventaire de design, pas un périmètre obligatoire pour le premier prototype.

## 10. Les trois vues [V]

1. Carte du monde connu : autres bastions, montagnes, lieux de collecte, ruines, routes, dangers, découvertes et expéditions ; brouillard/information partielle.
2. Vue stratégique du bastion : secteurs, parcelles, bâtiments importants, murailles, informations et calques thématiques (politique, économie, sécurité, santé, religions...).
3. Vue isométrique rapprochée du bastion vivant : habitants en déplacement, activités, lieux et animations génériques.

Une seule simulation et un état de référence. Les vues présentent différents niveaux de détail, ne constituent pas trois simulations. La carte stratégique et rapprochée peuvent partager une carte de secteurs et des identifiants. Générer les formes en assemblant des modèles compatibles, plutôt que réintroduire les problèmes de navigation et de rendu 3D. Les décisions exactes de graphismes, génération et rendu sont à prototyper.

## 11. Questions ouvertes à respecter

Ne pas demander à nouveau les six arbitrages A–F du 7 décembre : bastions aléatoires ; bac à sable avant scénarios ; Conseil consultatif ; paiement au retour avec trois politiques ; découvertes publiques par défaut et réforme possible ; durée réelle à tester, préférence ~3 h.

Restent notamment : moteur/version, langage et architecture ; échelle maximale réaliste de simulation ; représentation exacte des routes et parcelles ; granularité temporelle, vitesses, ordonnancement, sauvegarde et reproductibilité ; procédure de destitution ; sélection facultative des conseillers au départ ; points de traits ; détail du contrôle de l'économie privée ; sous-stock Rondes vs compteur indépendant ; politique de paiement sans survivant/famille, disparus et changement de loi ; fraction de partage des découvertes ; conditions et seuils de déblocage, victoire et difficulté. Les chiffres de coûts, recettes, salaires, effectifs, délais et probabilités doivent être ajustés en test. Soumettre au créateur les contradictions du canon et les véritables choix qui changent l'expérience ; proposer des solutions provisoires réversibles pour les détails techniques.

## 12. Prochain livrable : TDD (à construire dans la nouvelle conversation)

Le TDD doit traduire le GDD v0.2 en architecture réalisable pour un développeur solo, avant une première directive de programmation. Il est attendu comme document distinct, pas comme réécriture du GDD.

Questions techniques à traiter :

- Comparer brièvement les moteurs pertinents et justifier une recommandation (Godot 2D candidat, pas validé). Vérifier versions, licences et compatibilité réelles si nécessaires. Pas d'architecture excessivement sophistiquée ou de dépendance payante imposée.
- Distinguer modèle de données, simulation, actions du joueur, résolution d'événements, persistance, présentation. Décrire le flux de commande et les invariants. Choisir un modèle simple, mesurable et testable, sans imposer ECS, multithreading ou réseau sans besoin démontré.
- Temps indépendant du rendu, simulation reproductible avec graines RNG, planification des tâches et des missions, agrégats dérivés. Définir ordonnanceur et règles de résolution simultanée. Une personne ne peut être engagée à deux endroits, une unité de stock ou de monnaie ne peut être dépensée deux fois. Séparer inventaire physique, trésorerie et réservations.
- Modèles de données des habitants, ménages, factions, dirigeants, conseillers, professions, compétences, besoins, contrats, secteurs, parcelles, bâtiments, ressources, technologie, politique, événements, historique et progression interparties ; schémas/versionnement et références stables. Catalogue de contenu piloté par données, validation automatique des dépendances et traductions, source de vérité unique. Reprendre données et concepts de The Bastion sans coupler runtime Twine au nouveau moteur.
- Génération semi-procédurale déterministe du bastion et du monde ; connectivité, sécurité, expansion et critères de génération valide. Rendu 2D, sprites réutilisables, navigation et niveaux de détail. Pas de portraits ni de 3D temps réel dans le premier périmètre.
- Sauvegardes versionnées, restauration de l'état et des RNG, migrations, tests de reprise d'une mission, paiement unique, fin de partie, déblocages du profil, état du joueur visible vs vérité interne. Les événements doivent persister et conserver leurs prérequis. Journaux de simulation utiles au débogage.
- Stratégie QA et performance avec tests headless ou équivalents, mesures de temps de simulation et de rendu, mémoire, taille des sauvegardes, génération ; commencer par des données représentatives, ne pas annoncer un nombre maximal d'habitants non testé. Éviter import massif de ressources, dépendances lourdes et optimisation prématurée. Exposer les risques et les choix réversibles.
- Définir un **petit bac à sable jouable de bout en bout** comme objectif du prototype. Proposition de tranches verticales : calendrier + habitants + stocks/production/consommation ; secteurs et constructions ; un contrat autonome qui part et revient ; faction/conseiller/événement et conséquences ; monde extérieur simple ; interface de gestion et rendu 2D minimal. Intégrer tôt une tranche jouable et des tests, plutôt que finir tous les catalogues avant tout essai. Les 70 événements et 44 bâtiments ne sont pas nécessaires dès le début. Les scénarios et l'enrichissement graphique viennent après un bac à sable stable.
- Livrables, étapes courtes avec critères d'acceptation, procédures de versionnement et de retour arrière. Après validation du TDD, proposer une première directive numérotée, prête à copier dans Codex si Vivien choisit ce mode de collaboration. Le chemin du nouveau projet, le dépôt, la version de moteur et les choix d'outil/modèle doivent être confirmés avant exécution. Ne jamais supposer un accès au PC local de Vivien. Ne pas inventer des mesures de performance, tests, fichiers, actions ou commits.

## 13. Mode de collaboration

Discussion et documents en français. Préserver les termes SOUPIR et les identifiants de catalogue utiles. Vivien valide les choix structurants, et souhaite que le concepteur s'appuie sur le corpus plutôt que lui pose chaque question secondaire. Distinguer explicitement constat, décision, proposition, test, hypothèse et résultat. Éviter de rouvrir les décisions validées. Préférer une solution simple à implémenter, mais ne pas simplifier au point de détruire la simulation individuelle, les rapports de force et l'autonomie.

L'ancienne collaboration utilisait ChatGPT pour concevoir et rédiger des directives, Codex Desktop pour intervenir dans le projet local ; le nouveau projet devra avoir un dossier et une architecture clairement séparés de l'ancien 3D. Si ce fonctionnement est repris, fournir des directives uniques et numérotées, objectifs, périmètre, vérifications et rapport attendu ; recommander un niveau de modèle seulement d'après les options réellement disponibles, sans promesse de quotas ou de capacités non vérifiées. Garder les anciennes sources en lecture seule.

## 14. Corpus original (non inclus dans le ZIP de reprise)

Le dossier de reprise contient les documents de conception et les annexes d'audit, pas les gros fichiers des jeux, les trois manuscrits ni tous les assets. Les références suivantes identifient les sources si une vérification détaillée est nécessaire :

- `SOUPIR_The_Bastion_src_v0.3.72_CANDIDAT.zip`
- `Soupir_In_Search_Of_Haven_FULL_v0.0.160(1).zip`
- `SOUPIR_BESTIAIRE_HAVEN_v0.0.160_DOSSIER.zip`
- `Soupir - Edition.docx`, `SOUPIR - T2 - Edition.docx`, `Soupir III - Edition.docx`
- `SOUPIR_Beyond_Survival_v0.0.23.zip`, `SOUPIR_Vert_Acier_v0.0.31_Streaming_Secteurs.zip`, `SOUPIR_Beyond_Survival_Contexte_v0.5.md`
- `SOUPIR_CANON_POLITIQUE_TOMES_1_2_3.md`

Les fichiers sources sont référencés dans le manifeste et les index de la Fondation. Ne pas supposer qu'un assistant dans une nouvelle conversation y a automatiquement accès ; les rechercher dans la bibliothèque ou demander l'archive pertinente si nécessaire. Pour préparer le TDD, la Fondation et le GDD suffisent comme point de départ. Le corpus brut sera nécessaire pour une extraction ou vérification précise des systèmes réutilisés.

**Instruction de reprise :** lire ce document en priorité, consulter le GDD v0.2 et la Fondation v0.2 joints, puis proposer et rédiger le TDD du nouveau jeu. Ne pas faire repartir la discussion sur les anciennes options, ne pas commencer la programmation sans validation technique. Le projet n'a pas encore de code nouveau ni de TDD validé.
