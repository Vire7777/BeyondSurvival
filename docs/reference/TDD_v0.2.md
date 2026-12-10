# SOUPIR: Beyond Survival
## Technical Design Document — v0.2 (arbitrages A–D intégrés)

**Mise à jour active — 9 décembre 2026, base jouable v0.0.39.** Les sections historiques ci-dessous sont conservées pour leur provenance. Les arbitrages récents en fin de document priment sur toute formulation antérieure incompatible. [I] = implémenté dans la base inspectée ; [V] = décision validée ; [P] = proposition ou réglage provisoire ; [O] = question ouverte. Une règle [I] ne constitue pas une preuve d’équilibrage.


**7 décembre 2026 · Conception technique préalable au développement · Créateur : Vivien René**

**Statut : CONCEPTION TECHNIQUE — quatre arbitrages enregistrés le 7 décembre 2026.** Ce document ne constitue pas une autorisation de programmation. Aucun fichier source des anciens jeux n'a été modifié ; aucun prototype du nouveau jeu n'a été exécuté. Les seuils, paramètres, périmètres et autres choix d'architecture ci-dessous restent des propositions lorsqu'ils n'ont pas été explicitement validés.

### Registre des arbitrages de la v0.2

| Arbitrage | Décision du créateur | Traduction technique |
|---|---|---|
| A — Moteur [V] | Godot 4.7.2 Standard, GDScript, rendu exclusivement 2D | Version cible figée ; disponibilité locale à vérifier. GDScript typé et GL Compatibility restent les choix techniques recommandés. |
| B — Plateformes [V] | Le jeu doit être adaptable aux autres formats, notamment tablettes et téléphones | Proposition de production : PC d'abord, architecture indépendante du périphérique et UI adaptable dès la première tranche. Pas d'engagement de publication mobile simultanée. |
| C — Simulation régionale [V] | Individus dans le bastion du joueur ; simulation collective des bastions extérieurs | Communautés persistantes avec population agrégée, économie, politique, stocks et relations. Pas de simulation exhaustive de PNJ extérieurs. |
| D — Collaboration [V] | Vivien et ChatGPT travaillent directement ensemble | ChatGPT produit les fichiers et versions du jeu, Vivien les récupère et les teste localement si nécessaire. Pas de délégation à un autre assistant de programmation. Le dossier exact reste à confirmer ; ancien projet intact. |

Ces décisions complètent le GDD et la Fondation sans rouvrir leurs arbitrages. Les détails d'implémentation ajoutés dans cette révision sont des propositions réversibles.

## 0. Contrat de lecture et sources

Références actives : contexte de reprise v0.1, Fondation v0.2 (en particulier 05–08), GDD v0.2 (en particulier 01–07 et les arbitrages A–F de 07 §7.1). En cas de divergence, appliquer les décisions explicites les plus récentes puis le GDD ; les audits de la Fondation documentent le patrimoine, non une instruction de portage. La terminologie [V], [P], [O], [B/H/R/A] conserve son sens dans le GDD.

Le ZIP de reprise a été ouvert et sa vérification CRC n'a signalé aucune erreur. Le contexte, les documents de conception et les sections pertinentes des audits ont été consultés. Les sources originales des trois jeux, les manuscrits et leurs assets ne figurent pas dans ce dossier. Le présent TDD ne certifie donc ni leurs algorithmes précis, ni une réutilisation effective de leur code, ni les licences des ressources graphiques. Les références aux anciens jeux sont fondées sur les audits, les index et les extraits documentés ; le corpus brut devra être fourni au moment de l'extraction. Les anciennes validations ne sont pas des tests du nouveau jeu.

### Contraintes intangibles [V]

- Jeu de gestion politique, économique et sociale en vraie 2D isométrique ; bastion existant généré, population individuelle, chef mortel. Pas de succession jouable ; mort ou perte effective du pouvoir = défaite.
- Autonomie des habitants et organisations, Conseil consultatif, contrats à enveloppe totale, paiement au retour et trois politiques L23. Résultats matériels des expéditions publiques intégralement publics par défaut, partage privé uniquement après réforme L24.
- Trois vues d'un même monde, extension par secteurs et parcelles sécurisées, économie publique et privée cohérente, information partielle, Brûleurs comme puissance dominante initiale.
- Premier mode : S16, bac à sable généré. Les scénarios, dont S01, viennent ensuite. Aucun délai scénarisé imposé en mode libre. La durée réelle est à mesurer.
- Un seul univers SOUPIR. The Bastion est la référence pratique principale, sans priorité de canon sur les romans ou les autres jeux. Aucun nouveau fait canonique ajouté implicitement.

## 1. Pile technique (TD01)

| Option | Atouts pour ce projet | Coûts / limites |
|---|---|---|
| Godot 4.7.2 Standard + GDScript typé | 2D native, TileMapLayer, UI Control, outils sans fenêtre, expérience de Haven, licence MIT | Le CPU et la représentation des agents doivent être mesurés ; dépendance de version du RNG |
| Godot .NET / C# | Typage, outillage et possibilité d'optimiser des calculs lourds | Chaîne .NET supplémentaire, nouvelle discipline de build, moins de réemploi GDScript ; pas de gain présumé sans benchmark |
| Unity | Moteur et éditeur 2D établis, écosystème C# | Nouvelle pile, conditions de licence et processus de production distincts ; bénéfice non démontré ici |
| Defold | Moteur léger, 2D, Lua, gratuit | Apprentissage et réécriture, outils de gestion à reconstruire |
| Web/JavaScript (Twine ou moteur 2D dédié) | Excellente continuité avec les données JS et tests Node de The Bastion | Le runtime SugarCube est un moteur narratif ; une solution 2D dédiée demanderait de bâtir d'autres outils et interfaces |

**Décision [V] : Godot 4.7.2 Standard, GDScript, rendu 2D exclusivement.** Recommandations techniques [P] : GDScript typé, renderer GL Compatibility, jeu solo hors ligne. Version 4.7.2 stable publiée le 18 août 2026 ; 4.8 RC2 publiée le 4 décembre 2026 et non encore stable à la date de consultation. Figer la version exacte du moteur et de ses templates d'export ; changement seulement après tests de régression. Vérifier la disponibilité locale, les pilotes, la résolution cible et l'export Windows avant de la considérer comme acquise. Le renderer est un point de départ, pas une garantie de performance. Comparer à un autre renderer uniquement si un problème mesuré le justifie.

Adaptabilité PC, tablette et téléphone [V]. Windows PC en première cible de développement et de recette [P] ; la portabilité est intégrée dès la conception, sans imposer des exports mobiles simultanés. La simulation ne dépend ni de la résolution, ni du périphérique de saisie, ni des API d'un OS particulier. Utiliser des commandes d'interface communes pour la souris et le tactile, des layouts redimensionnables et une qualité de rendu ajustable. Linux, macOS, web, Android et iOS restent des cibles possibles à valider séparément selon leurs contraintes d'export et les appareils disponibles. Voir TD10 et TD14. Aucun serveur, service d'IA, moteur physique 3D, achat d'assets, système de plugins obligatoire, ECS ou multithreading au départ. C# ou extension native uniquement si le profilage d'un goulot réel justifie la migration isolée d'un module.

Sources externes consultées le 7 décembre 2026 :
- [Archive officielle Godot](https://godotengine.org/download/archive/) ; [politique de support](https://docs.godotengine.org/en/stable/about/release_policy.html) ; [4.8 RC2](https://godotengine.org/article/release-candidate-godot-4-8-rc-2/).
- [Licence MIT Godot](https://godotengine.org/license/) et [notices](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html).
- [TileMaps 4.7](https://docs.godotengine.org/en/4.7/tutorials/2d/using_tilemaps.html), [RNG 4.7](https://docs.godotengine.org/en/4.7/classes/class_randomnumbergenerator.html), [ligne de commande et headless](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html).
- [Defold](https://defold.com/) ; [Unity, conditions de licence et suppression du Runtime Fee](https://unity.com/blog/terms-update-runtime-fee-cancellation). Aucun comparatif de performances expérimental n'a été mené.

## 2. Architecture et responsabilités (TD02)

### 2.1 Architecture modulaire monolithique

Une instance de partie, un état de référence, une boucle logique. Les systèmes sont des classes GDScript typées ordinaires (RefCounted ou objets de données) et des fonctions de domaine, sans dépendance au SceneTree, à la caméra, aux animations ni aux signaux d'interface. Le moteur fournit les services techniques ; les règles de jeu ne dépendent pas du rendu.

Un orchestrateur `Simulation` possède l'état, l'horloge, le catalogue, les RNG et les services. Le jeu principal instancie cet orchestrateur ; le lanceur de tests en instancie un autre, sans scène visuelle. Un autoload éventuel sert seulement à la navigation d'application ou à la configuration ; pas de singleton GameState contenant toute la logique, comme le risque identifié dans l'audit de Haven. Pas de duplication d'état par vue. Pas d'event bus universel où chaque système peut modifier arbitrairement l'état.

| Module | Autorité / fonctions |
|---|---|
| Definitions / ContentRegistry | Définitions immuables validées ; identifiants, provenance, dépendances, traductions |
| SimulationState / Clock | État persistant, temps entier, séquence, RNG, identifiants d'instances |
| CommandDispatcher | Vérifie et route actions du joueur et intentions des systèmes ; opérations composées atomiques |
| AgentSystem | Personnes, ménages, activités, emploi, besoins, santé, mémoire, compétences, opinions |
| EconomyLedger | Comptes monétaires et stocks physiques, propriétaires, réservations, transferts, recettes, pertes |
| Work / ConstructionSystem | Postes, tâches, capacités, production, chantiers, entretien, accès, parcelles et enceintes |
| MissionSystem | Contrats, candidatures, engagements, équipes, trajets, résultats, clôture, règlement |
| Council / FactionSystem | Conseil, organisations, appartenances, lois, demandes, élections, rapports de force |
| RegionSystem | Hexagones, sites, ressources extérieures, interlocuteurs, patrouilles, Brûleurs, commerce |
| ResearchSystem | Projets, inventions, découvertes, prérequis, droits de construire |
| EventSystem | Éligibilité, choix, instances, échéances, effets typés, mémoire et suites |
| KnowledgeSystem | Rapports et faits connus/estimés ; projection d'information autorisée |
| GameRules / ScenarioSystem | S16, configuration, conditions terminales et objectifs facultatifs ; scénarios futurs |
| SaveSystem / ProfileSystem | Sauvegarde, migration, restauration, déblocages interparties |
| UI / View2D | Commandes, instantanés filtrés, animations, sélection et affichage ; aucun effet métier direct |

Dépendances : UI → commandes et lectures ; orchestrateur → domaines ; domaines → état et catalogues, avec opérations explicites via les services propriétaires. Le Ledger est seul à modifier les comptes, AgentSystem seul à valider engagements et statuts individuels, ConstructionSystem seul à changer l'occupation des parcelles. Le dispatcher coordonne la validation, puis l'application conjointe. Pas de réentrance : les effets secondaires deviennent des intentions à traiter dans une phase définie.

### 2.2 Flux de commande

Exemple « publier une collecte » : formulaire UI → commande identifiée (commanditaire, M01, site, plafond, préférence, effectif facultatif, fournitures) → contrôle de la règle, accès et compte → création de contrat → candidatures et sélection au tick prévu → réservation atomique du paiement, des personnes et du matériel → faits de domaine → mise à jour des rapports et de l'interface. Une action invalide renvoie un motif exploitable ; aucun changement partiel. Les commandes de gestion autorisées peuvent être enregistrées pendant la pause à une frontière de tick, sans consommer d'heure. Les intentions d'agents ne sont pas évaluées pendant la pause.

L'état reste structuré par domaines et sérialisable. Les index d'accès rapide (résidents par activité, bâtiment, employeur, organisation ; chantiers par secteur) sont dérivés et reconstruisibles. Les vues reçoivent des projections filtrées, pas de références mutables aux objets de simulation. Les statistiques agrégées sont dérivées et vérifiées en QA.

## 3. Horloge, ordonnancement et reproductibilité (TD03)

**Proposition : un tick = une heure simulée**, un entier monotone, jour/heure dérivés. Pause, x1, x2, x4 ; 90 secondes réelles/jour à x1 comme valeur de départ réversible du GDD. Un tick à x1 = 3,75 secondes, à x4 = 0,9375 seconde. Aucune durée de campagne validée. Un mode headless peut avancer N ticks sans délai réel. Le pilote de temps cumule le temps réel, traite des ticks entiers et limite le rattrapage par frame ; il ne saute pas de tick si la machine est lente. Les alertes urgentes peuvent interrompre l'avancement entre ticks. Les graphismes interpolent entre états publiés et se figent en pause.

Ordre proposé, une fois par tick :

1. Fermer le lot d'actions du joueur et appliquer les commandes en ordre de séquence ; prendre un instantané des règles applicables.
2. Traiter les échéances d'ouverture, de planification et de réservation ; agents et organisations émettent leurs intentions à leur cadence. Résoudre les conflits de disponibilité et de ressources selon priorités documentées puis ordre stable.
3. Avancer déplacements logiques, travail, préparation, missions, chantiers et météo. Les tâches terminées produisent des résultats candidats.
4. Résoudre intrants, production, livraisons, transactions, salaires et entretien par opérations atomiques. Une sortie d'atelier ne peut être utilisée que par une phase postérieure clairement définie.
5. Distribuer/consommer, résoudre accès à l'eau et aux soins, santé, blessures, pertes et démographie ; confirmer les décès avant toute décision institutionnelle et fixer les statuts définitifs des missions.
6. Résoudre clôtures de missions, versements dus, projets achevés ; évaluer les échéances de promesses après achèvement du travail dû à cette heure (achèvement à l'heure limite = tenu [P]).
7. Appliquer mémoires, opinions, connaissances, réactions de factions, avis, événements et décisions institutionnelles. Les événements déclenchés ne bouclent pas récursivement dans le même tick.
8. Vérifier l'état terminal : mort, perte effective du pouvoir, destruction/échec obligatoire avant objectifs/victoire [P]. Si terminal, figer le jeu, publier bilan ; sinon publier projections et point de sauvegarde sûr.

Cadences : activité et déplacements logiques à l'heure, urgences évaluées à l'heure et changements significatifs ; repas et soif à horaires définis, fatigue/travail selon durée ; salaires et bilan selon période ; changement d'emploi, adhésion, opinions et relations quotidiennement ou après événement ; élections et échéances à date précise. Les agrégats peuvent être recalculés quotidiennement, avec invalidation immédiate pour l'UI lors d'une opération importante. Pas de graphe social complet N×N, pas de pathfinding chaque frame. Définir les priorités de concurrence en catalogue/règle (engagement déjà contracté, urgence physique, droits d'accès, ordre stable), avec rotation déterministe pour ne pas favoriser systématiquement les petits identifiants.

### RNG

Une graine de partie et des flux indépendants nommés : génération, population, recrutement, missions, météo/écologie, politique, événements. Le flux visuel est indépendant et n'influence jamais le jeu. Dériver les graines secondaires par une fonction stable explicitement versionnée, trier les itérations sur les IDs, éviter horloge système et RNG global dans le domaine. Sauvegarder graine + état interne de chaque RNG, y compris les flux consommés lors d'un événement. Godot expose `RandomNumberGenerator.seed` et `state`, mais son algorithme est un détail d'implémentation : la reproductibilité est promise seulement pour la même version moteur, règles, contenu et séquence de commandes. Lors d'une mise à niveau, comparer les traces ; si le comportement change, conserver l'ancienne version ou migrer explicitement, sans prétendre garantir des replays identiques. Pour éviter la perte de précision JSON, sérialiser graines et états 64 bits en chaînes décimales et les restaurer comme entiers.

## 4. Données et identifiants (TD04)

Catalogues déclaratifs JSON UTF-8 et tables CSV de traduction [P] ; chargement, validation et conversion en structures internes typées. `.tres` et scènes Godot réservés aux assets et à la présentation (ou métadonnées graphiques dérivées) ; aucune seconde définition des coûts de jeu dans les scènes. Les identifiants historiques du GDD Rxx, Bxx, Fxx, Lxx, Txx, Mxx, Exxx, Sxx et les identifiants de métiers/compétences de The Bastion restent les clés stables de conception. Les nouvelles entrées possèdent une clé stable indépendante de la langue, avec table de correspondance des anciens IDs. Une instance a un ID distinct, monotone par type ou global, jamais recyclé. Les références utilisent ces IDs, non les NodePath ni un index de tableau susceptible de changer.

| Entité persistante | Champs essentiels (schémas proposés, non API) |
|---|---|
| Partie | run_id, seed, versions, tick, difficulté, configuration S16, leader_id, statut, next_id, états RNG |
| Résident | id, identité, naissance/âge, statut vital et présence, household_id, occupation_id, employer_id, compte, localisation, activité/engagement, santé, besoins, compétences, traits, convictions, soutien, peur, confiance, relations et mémoire |
| Ménage | id, membres, logement, compte partagé éventuel, personnes à charge, droits d'accès, liens familiaux |
| Groupe social / organisation | id/type, doctrine, membres/relations, responsables, comptes, propriétés, capacités, influence, soutien, visibilité, demandes ; catégorie sociale dérivée distincte d'une organisation propriétaire |
| Chef / Conseil | résident dirigeant, background, traits, mandat, règles ; sièges, titulaire, historique et vacances ; consultation, avis connus, décision |
| Politique / promesse | loi, position, version, date effective, paramètres de portée ; demandeur, engagement, responsable, échéance, statut |
| Ressource / compte / transaction | resource_id/sous-type, unité, propriétaire, lieu, quantité, réservations, qualité/lot si utile ; payer/bénéficiaire, motif, tick, transaction_id |
| Secteur / parcelle | id, type, coordonnées de grille, connecteurs, chemin, limites, protection, accès, parcelles ; propriétaire/droits, occupation et projet |
| Bâtiment / chantier | id, definition_id Bxx, niveau, parcelle, propriétaire, capacité, postes, stocks liés, état, entretien ; travail requis/réalisé, intrants réservés/consommés, échéance |
| Contrat / équipe | id Mxx, commanditaire, site, budget, préférence, plafond, offres, participants et parts, réservations, politique L23/L24 instantanée, état et délais, cargaison, rapports, clôture |
| Monde / site / partenaire | hex, terrain, routes, dangers, réserve réelle de ressources, accès, affiliation, relations, demandes, menaces, connaissance datée |
| Recherche | projet Txx, prérequis, type de déblocage, progrès, savoir acquis, initiateur, ressources |
| Événement / fait / rapport | définition Exxx, instance, contexte, date, acteurs, état des options, échéance, issue ; source, fait observé, connaissance/fiabilité, historique et marqueur d'application |
| Profil interparties | profile_id, version, backgrounds/traits/scénarios débloqués, résultats et run_ids déjà enregistrés ; aucune ressource ni personne de partie |

Catalogue de chaque définition : `id`, `schema_version`, nom/description via clé i18n, tags, paramètres, références, prérequis, provenance (`source`, version, fichier/section, identifiant historique, statut attesté/adapté/proposé). Les tests vérifient unicité des IDs, types, unités, références, traductions manquantes, capacités, cycles impossibles de prérequis, règles d'âge et effets autorisés. Les traductions EN/FR/ES/HU héritées de The Bastion seront évaluées ; langue d'interface initiale à confirmer. Les nouvelles traductions peuvent être ajoutées sans réécriture des sauvegardes. Une définition supprimée possède une migration ou une décision de compatibilité explicite.

## 5. Agents, travail, santé et connaissance (TD05)

Modèle individuel inspiré de `50-npc/`, `35-survival/`, `60-social/` de The Bastion et des tâches de Haven. 38 occupations et 32 compétences importables comme définitions ; seuls les comportements nécessaires à la tranche en cours sont actifs. Pas de portrait et pas de logique complexe par sprite. Un résident possède un statut d'activité exclusif (travail, déplacement, repos, repas, soin, recherche d'emploi, mission, etc.) ; emploi principal et engagement temporaire sont distincts. Absence, disparition, décès et départ sont des états persistants, non des suppressions de lignes ; les décès retirent la personne des effectifs actifs et rendent son poste vacant. La santé et les risques ne sont pas résumés à une seule jauge de bonheur.

Planification simple par priorités et utilité : ensemble d'actions accessibles filtré par lieu, droit, aptitude, ressources, engagement ; calcul de préférence pour ces actions ; arbitrage stable entre choix proches, inertie et durée minimale d'activité. Priorités de santé/danger peuvent interrompre une tâche, avec libération cohérente des réservations. Le choix du métier est moins fréquent que celui de se nourrir. Chaque activité consomme un temps et éventuellement des ressources ; les productions agrégées sont reliées aux heures réellement travaillées. Les 11 besoins du GDD (alimentation, eau, logement, santé, sécurité, loisirs, spiritualité, éducation, travail, libertés, richesse) ont poids et contraintes propres. Besoins vitaux non compensables par un score global élevé. Les opinions dépendent des effets concrets, des convictions, des relations et de l'information reçue. Le chef est aussi une personne soumise aux conditions de fin de partie.

Le système de connaissance sépare vérité interne, observation et opinion. Un fait réel peut créer des rapports datés, incomplets et contradictoires. L'UI normale consulte seulement les rapports et estimations autorisés, y compris les calques et les statistiques. L'inspecteur de développement peut tout voir en mode debug explicite ; il ne fait pas partie de la partie normale. Ne pas révéler la Racine patiente ou un détournement par une infobulle, un total agrégé ou un nom d'icône.

## 6. Économie, réservations et production (TD06)

Les 16 catégories R01–R16 constituent le vocabulaire économique. Les jetons R16 sont un registre monétaire distinct des stocks physiques. Sous-types réels : Rondes brutes versus portions préparées, eau brute versus potable, insectes non convertis, plaques et mycélium brut ; eau de mycélium distincte de l'eau potable. Un affichage global ne somme pas des unités hétérogènes. Valeur entière pour les jetons ; quantités matérielles entières dans une unité minimale définie par ressource, avec reste de production fixe si nécessaire. Fractions monétaires éventuelles à décider avant introduction. Comptes rattachés à propriétaire et lieu (public, ménage, organisation, entrepôt, chantier, mission) ; argent d'un ménage et argent individuel, s'ils existent tous deux, sont des comptes distincts et non deux copies du patrimoine.

- `disponible = détenu - réservé` ; réservé n'est pas consommé. En transit, le bien appartient à un compte de cargaison. Annulation libère les réservations non consommées et n'annule pas les dépenses réellement engagées.
- Chaque achat relie argent du payeur, argent du bénéficiaire et biens transférés. Salaire, taxe, ration, entretien, perte et consommation ont un motif et une transaction. Une création de valeur matérielle est une production/collecte déclarée, une disparition est une consommation/perte. La monnaie n'apparaît ou ne disparaît que via source/puits explicite autorisé ; pas de revenu fictif.
- Les recettes précisent entrées, sorties, capacité, heures de travail, prérequis et état. La production valide disponibilité et capacité de sortie avant consommation, réserve si nécessaire, puis commit. Les lots périssables vieillissent selon calendrier ; la FIFO simple est proposée au MVP. Pas de simulation détaillée de chaque objet d'inventaire au départ ; équipements durables peuvent avoir état et réservation individuels si requis.
- Une opération impliquant plusieurs ressources/agents/lieux est tout ou rien ; vérification préalable, préparation du delta, commit synchronisé à la frontière de phase. Aucun rollback général de toute la partie nécessaire. Identifiants de règlement stables (par contrat/participant/opération) garantissent l'idempotence.
- Prix et salaires publics réglables par le joueur ; privés selon les lois L03/L06/L09/L21 et autres droits. Le marché a offre, demande, capacité de service et pouvoir d'achat. Le budget n'est pas une ressource magique ; un prix imposé peut rendre une activité non rentable.

Reprendre les catégories et mécanismes de The Bastion (`40-world/27-dirty-economy-system.js`, `50-npc/45-npc-personal-economy.js`, districts 45–49), non ses stocks RPG ni ses multiplicateurs historiques. Les tests comparent les flux : stock initial + entrées − sorties = final, fonds publics + fonds privés + comptes en transit réconciliés avec les sources/puits déclarés. Journal compact par transaction, synthèses journalières ; archivage des détails anciens par périodes seulement si le volume mesuré l'exige et sans perdre les preuves importantes.

## 7. Contrats, missions et règlement (TD07)

États : publié → candidatures → sélection → engagé/préparation → parti → trajet/activité/retour → retour partiel ou complet → clôture/règlement. Annulé, abandonné, perdu ou rappelé sont des issues explicites ; aucun saut qui efface un membre. Un contrat contient budget total, préférence et plafond éventuel, commanditaire, coûts de fournitures distincts, conditions et rapport. Les candidats réels évaluent revenu attendu, alternatives, danger, famille, équipement, convictions, santé et qualification par mission ; offres individuelles. Sélection progressive pondérée par préférence, compétence utile, besoins en rôles et coût, avec contraintes du budget. La préférence modifie candidature ET sélection, pas un filtre dur. Tester les résultats sur populations et graines contrôlées conformément à GDD 04 §2.

Réserver budget des parts convenues, personnes et matériel en une opération ; aucune double réservation et aucun versement avant retour. La mission quitte réellement le bastion par une porte puis existe sur la carte régionale, avec roster et cargaison. La résolution par étapes dépend du trajet, du site, du temps de travail, des compétences, de l'équipement et du risque réel/estimé. Des résultats rapportés ne peuvent créer des biens en double ; les quantités récoltées, consommées, perdues, livrées ou cachées ont des transferts correspondants. Aucune scène de combat direct nécessaire.

L23 [V] : juste = survivants + familles des morts, moyenne = survivants + parts redistribuées, dure = survivants seuls. Proposition de règle : figer L23/L24 et le taux annoncé à l'engagement ; réforme applicable aux futurs engagements, sauf renégociation explicite. Pour la redistribution moyenne, répartition égale et reste par ordre stable des IDs [P]. Retour partiel : verser uniquement les parts propres des survivants revenus, maintenir la réserve des disparus et des parts redistribuables jusqu'à clôture documentée. Ne jamais verser la même part deux fois. Cas limites à arbitrer avant activation en jeu : famille inconnue, aucun survivant, délai de recherche d'un disparu, annulation après départ. En attendant, un contrat de test concerné conserve une réserve bloquée et un état « règlement en attente », non un paiement fictif. Cette règle technique de sécurité n'est pas une décision de gameplay définitive.

L24 [V] : propriété publique intégrale au départ ; E077–E079, dissimulation réelle et réforme générale, aucune part privée par contrat sans loi. Un lot caché reste dans un compte réel hors stock public connu ; restitution par transfert. Le taux de partage est paramétrable, sans valeur d'équilibrage validée. Les rapports du joueur restent filtrés. Les deux lois ont leur version et une date d'effet.

## 8. Politique, événements et recherche (TD08)

Le Conseil, les organisations, leurs dirigeants et membres sont des personnes et réseaux persistants ; groupes sociaux agrégés distincts. Les avis du Conseil ne bloquent pas une décision ordinaire du chef. Une commande de loi enregistre état avant, avis motivés, décision, état après, version effective, conséquences et éventuelles obligations. L'application passe par droits, agents et capacités ; ne pas modifier toute la satisfaction en un unique malus. Les élections, la perte effective de pouvoir et les vacances sont séparées des consultations. Prototype : Conseil de référence chef + six sièges [P] ; sélection pondérée sur candidats réels, mémoire des sièges. Aucune procédure de destitution complète inventée : prévoir une interface `PowerLoss` avec une cause vérifiable, tester d'abord une élection perdue et la mort. Les procédures avancées restent à concevoir avant leur activation.

Un événement comporte définition conditionnelle, poids, prérequis, refroidissement, groupe d'exclusion, contexte/participants, options, conséquences et marqueurs de chaîne. Les conditions sont des types bornés (ressource basse, fait historique, loi, faction, date, etc.) et les effets des commandes validées, pas des scripts arbitraires injectés depuis le catalogue. Éligibilité calculée sur les changements pertinents ou à intervalles prévus. E024 peut autoriser E053, sans déclenchement automatique ; tenir compte des autres prérequis. Une instance persistante par occurrence : ouverte/résolue/expirée, choix et effet appliqué exactement une fois. Les demandes de factions, délais et promesses sont des objets persistants, pas des popups oubliées. Pour le MVP, choisir un petit lot d'événements documentés qui modifient réellement les ressources, droits ou relations.

Recherche : projet doté de budget, domaine, prérequis, progrès lié au travail et aux ressources ; découverte de mission, invention organique, et soutien factionnel sont quatre origines distinctes d'un même registre de connaissances/déblocages. Débloquer Bxx ne le construit pas. Un niveau de bâtiment valide prérequis, parcelle, financement et chantier. Les demandes autonomes et projets privés utilisent les mêmes contrats d'urbanisme et ledger que l'État. Pas de création gratuite d'un bâtiment par événement.

## 9. Génération du monde (TD09)

### 9.1 Deux niveaux de carte, trois vues

Carte régionale : grille hexagonale (coordonnées axiales q,r), héritage de Haven. Biomes, dangers, sites, ressources, routes, voisins et patrouilles. La ville locale est une grille carrée en coordonnées (x,y) projetée en isométrie 2D. Secteurs = ensembles de cellules ; parcelles = empreintes réservées. Les deux vues urbaines utilisent cette même topologie et les mêmes instances. Le lien monde/ville est la porte et l'identifiant du bastion sur la carte extérieure. Aucun autre bastion n'exige une ville rendue complète au MVP ; ils disposent d'une économie et d'une politique régionales agrégées, distinctes de la simulation individuelle du bastion du joueur. Leur évolution affecte les prix, demandes, routes et relations ; approfondissement ultérieur possible.

**Arbitrage C [V] :** seuls les habitants du bastion joué sont simulés individuellement de manière exhaustive. Chaque bastion extérieur dispose d'un état collectif persistant : effectifs, stocks, production/consommation, capacités, orientation politique, relations et projets. Les interlocuteurs utiles peuvent être nommés sans générer une population complète. Le même calendrier s'applique à ces communautés ; fréquence de calcul agrégée à mesurer. Les échanges et pertes sont enregistrés dans les comptes régionaux et locaux sans double comptage. Le niveau d'information connu du joueur reste distinct de l'état réel. La vue, le zoom et la découverte d'un voisin ne changent pas sa granularité de simulation.

### 9.2 Générateur semi-procédural

1. Normaliser configuration (graine, taille, difficulté, densité, profil initial et background). Générer une région sous contraintes : relief/biomes cohérents, ressources et sites, routes praticables, voisins et présence des Brûleurs. Bibliothèque de terrains de Haven, poids et densité recalibrés. Au moins les sites vitaux accessibles dans une difficulté normale ; les conditions volontairement difficiles sont explicitement définies.
2. Choisir position du bastion, identité et nom à partir de registres attestés ou générateurs de noms compatibles. Histoire de départ issue d'un assemblage de faits générés et gabarits ; ne pas attribuer une biographie romanesque non vérifiée.
3. Assembler un noyau et secteurs protégés depuis des modèles dessinés : dimension, masque d'occupation, connecteurs de voies, ports d'enceinte/porte, parcelles, terrain, décor possible. Grille locale fixe, rotations discrètes compatibles uniquement ; la caméra ne tourne pas. Connecteurs alignés par largeur/orientation. Générer d'abord topologie, non sprites.
4. Déterminer périmètre et accès, occupation des parcelles, blocs de logement, services et postes. Vérifier capacité de logement, accès aux services et espace de développement selon difficulté. Préparer au moins un secteur adjacent compatible dans le profil normal.
5. Générer ménages et agents avec contraintes cohérentes d'âge, parenté, disponibilité, métiers, positions sociales, opinions et besoins. Affecter logements, comptes, emplois et factions plausibles. Les titulaires du Conseil sont des agents générés, non des personnages surnuméraires. Générer les stocks séparément selon capacité réelle ; tester bilan de départ, sans créer de postes ou habitants fictifs pour corriger l'économie après coup.
6. Initialiser connaissance, relations, demandes, patrouilles, technologies et historique de départ. Valider connectivité, intégrité des enceintes, parcelles, accès, identités, disponibilités et stocks ; rejeter une carte invalide.
7. En cas d'échec, nouvelle tentative déterministe avec sous-graine et nombre d'essais borné ; enregistrer la raison. Si impossible, erreur de configuration explicite (pas de ville invalide silencieusement acceptée). Un gabarit de test de secours n'est utilisé que s'il est annoncé et conforme aux contraintes du mode.

Contrôle de génération : chemins de tous les bâtiments occupés vers un réseau de voies et une porte ; secteurs protégés connectés ; aucune parcelle en chevauchement ni occupation fictive ; enceinte fermée à l'exception des portes contrôlées ; chemins navigables ; capacités et propriétaires cohérents ; au moins un secteur de croissance si attendu ; sites et voisins atteignables avec le modèle de distance. Même graine + mêmes versions + mêmes paramètres = même état initial, indépendamment de la caméra. Conserver en sauvegarde la carte générée (pas seulement la graine) et la version du générateur.

### 9.3 Extension

Reconnu → annexé/projeté → dégagement et danger traités → nouvelle enceinte et porte achevées → connexions validées → protégé / parcelles constructibles. L'ancienne enceinte reste fonctionnelle tant que le nouveau périmètre n'est pas sûr ; une transition atomique actualise la protection et le réseau. Les travaux génèrent des ressources seulement après exécution. Le chantier possède réservations, état, travail, propriétaire et droits ; une démolition ou annulation modifie le réseau avec une validation préalable.

## 10. Navigation, représentation et interface (TD10)

Choix [P] : TileMapLayer pour sol et couches de décor/voirie, sprites de bâtiments ancrés à leur base, `Camera2D`, `Control` pour UI. Projection de grille classique, par exemple cellule 64×32 pixels à tester (format logique 2:1, non décision de direction artistique). Les bâtiments occupent une empreinte logique ; une image haute ne bloque pas arbitrairement une voie. Tri Y par ancrage au sol, couches de toit/occlusion et surbrillance de sélection ; prévoir tests croisement de grands bâtiments et agents. Ne pas utiliser de Node3D ni de moteur physique pour les trajets urbains. Les visuels temporaires doivent être légers et remplacerables sans toucher aux données.

Navigation : graphe de rues/portes et points d'accès des bâtiments construit à partir de la topologie. Les trajets logiques ont chemin, départ, destination, temps estimé et statut ; coût selon distance et état des routes. A* sur graphe (ou grille si nécessaire), cache par version de topologie ; recalcul seulement lors de nouveau trajet ou changement pertinent. Une route bloquée réévalue le trajet, retarde ou annule la tâche ; l'agent ne traverse pas un mur parce que l'animation l'autorise. Les sprites interpolent les trajets, sans collision individuelle exhaustive ; l'agent en mission n'est pas également dans la rue. Un logement collectif peut être représenté par un seul bâtiment. Sélection d'un sprite révèle une personne réelle autorisée, jamais un figurant généré sans fiche. La congestion individuelle détaillée est hors MVP, mais capacité des voies et services peut être abstraite si nécessaire.

Les trois vues : carte du monde avec brouillard et rapports, stratégique avec secteurs/calques et commandes, rapprochée vivante avec bâtiments/agents et fiches. Les changements de vue/zoom ne changent pas le temps ni les tirages. Au zoom éloigné, réduire/masquer les représentations par niveau de détail (culling, activation visuelle uniquement), pas les individus simulés ; aucune scène par individu hors écran. Pas d'optimisation complexe avant mesure. UI minimale dès la première tranche jouable : pause/vitesses, jour, trésorerie libre, vivres et eau en jours, population, santé du chef, liste d'agents, flux, contrats, événements. Puis navigation par carte, panneaux et calques de connaissance. Aucune information vitale uniquement par couleur ; texte, icônes et raisons des erreurs. Tester lisibilité et redimensionnement à la résolution de référence.

### 10.1 Adaptabilité aux écrans et au tactile (B validé ; modalités [P])

Une seule simulation et un seul catalogue de contenu pour tous les appareils. La présentation peut changer de disposition sans modifier les règles ni l'état de partie. Employer les conteneurs `Control` et les ancres Godot ; tailles minimales lisibles, texte capable de revenir à la ligne, panneaux défilants, icônes avec libellés, zones sûres et panneaux repliables. Sur ordinateur, les panneaux peuvent être côte à côte ; sur écran étroit, privilégier un panneau principal à la fois et une navigation par onglets. La vue de carte utilise son propre zoom ; ne pas simplement réduire toute l'interface à la taille du téléphone.

Les actions essentielles doivent être accessibles au clic comme au toucher. Le survol, le clic droit et les raccourcis clavier sont des compléments, jamais les seuls moyens d'accéder à une commande. Prévoir déplacement de carte au glissement, zoom par pincement ou boutons et sélection au toucher. Les gestes de carte ne doivent pas intercepter le défilement d'un panneau. Les commandes destructrices restent explicites. Le paysage est l'orientation initiale recommandée pour le prototype ; une orientation portrait n'est ni exclue ni promise.

Limiter la charge graphique par le nombre de sprites visibles, des atlas et une résolution de rendu réglable ; ces options n'altèrent pas le nombre d'individus simulés. Tester tôt le redimensionnement, le clavier/souris et les parcours tactiles sur fenêtres représentatives (p. ex. bureau 1280×720 et écran compact 800×450 en unités de référence, valeurs à tester), puis sur appareils réels lorsqu'ils sont disponibles. La publication sur Android/iOS dépendra de tests, de la chaîne d'export et des contraintes de distribution correspondantes.

## 11. Sauvegardes, sécurité logique et profils (TD11)

Format initial : JSON explicite versionné, dates/IDs/entiers 64 bits encodés sans perte, contrôle de cohérence. En-tête : save_schema_version, content_version, engine_version, generator_version, build_version, run_id, tick, seed. Corps : état du monde généré, personnes et historique, comptes et lots, réservations, droits, contrats/rosters/parts et règlement, calendriers, RNG, événements en attente, connaissance, objectifs et statut terminal. Les caches, ressources graphiques et chemins recalculables ne sont pas sérialisés ; les informations nécessaires aux tâches en cours le sont. Sauver uniquement à une frontière de tick après commit. Sauvegarde manuelle et automatique tournante, emplacement de fichier propre au nouveau projet (`user://` distinct) ; écrire temporaire, fermer, valider, renommer atomiquement si le système le permet et conserver une dernière copie saine. Aucune sauvegarde de The Bastion, Haven ou ancien Beyond ne doit être écrasée.

Au chargement : lire et vérifier format/version, migrer sur copie étape par étape, construire état en mémoire, reconstruire index, valider références/invariants, puis seulement remplacer la partie active. Refuser les versions plus récentes inconnues avec message explicite. Un contrat résolu ne sera jamais réglé une seconde fois. Comparer état après chargement et exécution continue par empreinte canonique ; tester sauvegarde pendant mission, retour partiel, chantier, événement ouvert et promesse imminente. Le profil indépendant enregistre uniquement déblocages et résultats légitimes avec identifiant de partie et clé d'attribution unique ; réouvrir un ancien écran de bilan ne duplique pas la récompense. L'ironman et le nombre d'emplacements définitifs restent ouverts ; sauvegarde libre proposée au MVP.

## 12. Reprise des sources et organisation du dépôt (TD12)

| Source documentée | Réutilisation envisagée | Non repris automatiquement |
|---|---|---|
| The Bastion v0.3.72 candidat — `50-npc/`, `35-survival/`, `60-social/` | professions, compétences, traits, ménages, besoins, mémoire et tests de population | état SugarCube, dialogues RPG et modèle de progression tel quel |
| The Bastion — `83-council-house/`, `84-assembly-house/`, `81/82-*`, `58-burner-population-200.js` | institutions, huit axes historiques, quatre croyances et cellule, réseaux, tributs, listes, mémoire, événements | import des 74 modules du Conseil et formules politiques RPG en bloc |
| The Bastion — `45–49`, `70`, `80–86`, `85-expedition-yard/`, `88-living-stories/` | 13 pôles, chaînes, missions, manifestations, textes, relations et cas de recette | budgets individuels, minijeux, CSS/Twine, multiplicateurs et inventaires de joueur |
| Haven v0.0.160 — `terrain_definitions.gd`, `resource_definitions.gd`, `special_tile_definitions.gd`, `haven_rules.gd`, `threat_system.gd` | 10 terrains, 17 ressources de terrain, six sites, 16 constructions, groupes, patrouilles, routes, algorithmes isolables et tests | `GameState` global, snapshots de groupes actifs, calibration de petite équipe, campagne complète |
| Romans + ancien Beyond | vocabulaire et sources canoniques, références visuelles, sons et compositions si autorisés | moteur 3D, assets lourds ou droits non établis, coordonnées exactes du Vert-d'Acier |

Processus : source originale montée en lecture seule → extraction reproductible (outil de conversion hors runtime) → table de correspondance et provenance → revue d'écarts → validation automatique → import des définitions et tests métier. Conserver l'identifiant originel, une version de source et les changements motivés. Quand une mécanique nécessite adaptation, écrire la règle du nouveau jeu et ses invariants avant d'implémenter. Pas d'extension de corpus canonique automatique. Les scripts portés depuis Haven doivent d'abord être isolés et leurs tests exécutés dans le moteur cible. Aucun import massif de bibliothèque de ressources.

Arborescence proposée, sans création de projet :

```text
Beyond_Survival_2D/             # chemin réel à confirmer
  docs/                        # Fondation, GDD, TDD, décisions, rapports
  game/                        # project.godot, scènes d'entrée
    simulation/                # state, clock, commands, domains
    content/                   # catalogues JSON, i18n, provenance
    generation/                # région, secteurs, ménages
    persistence/               # sauvegardes, migrations, profils
    presentation/              # monde, stratégique, isométrie, UI
    assets/                    # ressources légères, notices et manifestes
    tests/                     # test runner et fixtures, sans UI requise
  tools/                       # extraction, validation de contenu, rapports
```

Git dans le nouveau dossier, ancien projet intact. Ignorer `.godot/`, caches, exports locaux, sauvegardes utilisateur, fichiers temporaires ; conserver sources, définitions, scènes, tests et notices. Ne pas effacer d'anciens dossiers. Commits de jalons, tags, fichier CHANGELOG, rapport avec état initial/final, liste des fichiers touchés, résultats réellement exécutés et limites. Pas d'achat, d'installation ou de transfert de code avant validation. Les assets tiers nécessitent preuve de licence et attribution ; un modèle 3D n'est éventuellement réutilisé que par pré-rendu hors ligne autorisé, pas importé dans le runtime.

### 12.1 Collaboration directe (D [V])

Vivien valide la direction, les règles structurantes et les étapes ; ChatGPT rédige, crée et modifie les fichiers du nouveau jeu dans son environnement de travail et fournit des versions récupérables, ainsi que des notes de version et de test. Vivien installe ou ouvre ces versions dans Godot sur sa machine, joue, transmet ses observations, captures, journaux d'erreur ou fichiers pertinents. ChatGPT analyse les retours et prépare la version suivante. Pas de transmission de directives à un autre assistant. Chaque version est autonome autant que possible, avec les instructions minimales nécessaires pour l'ouvrir et la tester. Les résultats d'exécution sont distingués des vérifications statiques et des tests à effectuer localement.

Le dépôt local éventuel et le chemin `C:\SOUPIR\Beyond_Survival_2D` restent des propositions, non des dossiers créés ou inspectés. ChatGPT n'a pas d'accès implicite au PC de Vivien. Toute installation, export ou exécution locale requiert les outils et accès effectivement disponibles. Les archives sources des anciens jeux restent en lecture seule. Pas de modification ou suppression de l'ancien Beyond Survival.

## 13. Bac à sable de référence et feuille de route (TD13)

S16 reste le premier mode. Les valeurs 120 habitants (20 enfants, 15 adolescents, 85 adultes), 4 secteurs et 14 parcelles (12 occupées, 2 libres), 480 portions, 360 eau, 1 800 jetons et autres quantités du GDD 06 §4.1 constituent **la fixture de recette**, pas les paramètres définitifs de départ. Le cas historique de 180 habitants de The Bastion (30/20/130) reste une seconde fixture. Génération réelle et test fixe partagent le même schéma et les mêmes règles. Les 12 parcelles occupées de S16 doivent être vérifiées sur la carte, notamment B06/B07 combinés en service d'eau, et marché/assemblées provisoires dans espaces communs sans occupation invisible. Une fixture réduite de 20–30 agents facilite les tests unitaires. Les 44 bâtiments, 37 recherches, 28 backgrounds, 70 situations et 25 missions ne constituent pas le premier lot obligatoire.

| Jalon proposé | Tranche et résultat observable | Critère de passage |
|---|---|---|
| 0 — Validation TDD | A–D enregistrés ; confirmer les autres choix structurants et préparer le premier lot | Décisions enregistrées, aucun code |
| 1 — Socle et micro-bac à sable | Catalogue minimal, horloge, RNG, résidents, ménages, stocks, travail, besoins, une loi de distribution, UI de diagnostic jouable | Pause, vitesse, plusieurs jours, un choix avec effet matériel et politique visible ; tests headless de conservation/déterminisme |
| 2 — Autonomie et collecte | M01 Rondes, M05 bois, M03 fouille, candidatures, récompenses, départ/retour, carte extérieure minimale | Budget total, recrutement différent selon préférence, aucune double réservation ; paiement L23 testé, biens L24 livrés ; sauvegarde/reprise |
| 3 — Carte et urbanisme | Générateur de secteurs, voies, parcelles, services, chantier, protection et extension ; aperçu isométrique minimal | Cartes valides sur graines multiples, extension réelle, deux vues urbaines cohérentes, trajets indépendants du rendu |
| 4 — Politique et sociétés | Conseil consultatif, garde, groupes et organisations ; événements, demande privée, réforme, élection et défaite | Loi malgré avis contraires, conséquences distinctes par individu, engagement tenu/rompu, perte de pouvoir effective ; secrets filtrés |
| 5 — Région active | Voisins, commerce, reconnaissance, patrouilles, pression/tribut des Brûleurs ; recherche minimale | Menace et possibilités même sans scénario, diplomatie et économie reliées, choix de soumission/résistance avec conséquences |
| 6 — S16 alpha complète | Plusieurs tailles/graines/difficultés ; trois vues, UI complète minimale, backgrounds, sauvegardes, journal et bilan | Au moins deux trajectoires viables à évaluer, aucun délai de scénario imposé, défaite compréhensible ; tests de stabilité et mesures |
| 7 — Enrichissement | Étendre catalogues, améliorer visuels et ergonomie, équilibrer ; ensuite premiers scénarios | Chaque lot enrichit un mécanisme prouvé ; scénarios utilisent le moteur S16 plutôt qu'une simulation spéciale |

Un petit aperçu 2D avec actifs temporaires arrive dès qu'une topologie existe ; un contrôle visuel très limité du renderer et du format de tuile peut être fait lors du jalon 1, sans détourner le travail vers une démo graphique. La politique apparaît dès le micro-bac à sable, pas après des mois d'économie. Chaque tranche inclut des fonctions bout en bout et une recette réversible. L'ordre détaillé sera ajusté si les tests démontrent un risque ; pas de calendrier réel promis.

Périmètre candidat S16 alpha : eau, nourriture, insectes, bois/métal, carburant, médicaments et jetons, autres catégories définies mais activées avec leurs usages ; 12 parcelles occupées selon GDD, services essentiels et extension, 5–7 missions dont M01/M03/M04/M05 et M07, premier lot de politiques historiques et L23/L24, 2–3 organisations plus Conseil/Garde et Brûleurs (les croyances restantes peuvent être définies puis activées par lot), 12–20 événements représentatifs, 4–6 backgrounds ordinaires et 1 déblocable ; nombre de recherches et événements à réduire si nécessaire. Pas de promesse de tous ces comportements au premier prototype technique.

## 14. QA, mesure et critères de performance (TD14)

Runner headless Godot, sans addon obligatoire ; tests unitaires, intégration par tick, tests de propriétés sur plusieurs graines, tests de sauvegarde et smoke tests UI. Rapports avec version du moteur, commit, configuration, graines, nombre de tests, durée et codes de sortie. Aucun test déclaré PASS sans exécution. GDD 07 §6 QA01–QA31 reste la matrice de recette, à associer aux tests concrets et jalons. Les invariants permanents (sans stock négatif, aucun engagement double, unicité IDs, état terminal et propriétaire réel) sont contrôlés après chaque opération dans les tests et au moins à chaque tick en mode debug ; les contrôles lourds peuvent être espacés en production selon mesure.

| Famille | Recette essentielle |
|---|---|
| Comptes QA01–03 | Transferts et recettes conservés, pénurie réelle, distinction public/privé |
| Contrats QA04–07, QA27–30 | Préférence, plafond, offres, pertes, parts inégales, retours partiels, dissimulation, réforme, sauvegarde sans paiement double ; cas limites ouverts avant activation |
| Urbanisme QA08–12, QA21 | 100 graines de test proposées, validité topologique, délai et annulation de chantier, nouvelle enceinte avant ouverture, projet privé sans dépenses publiques fictives |
| Société QA13–18, QA26 | Appartenance multiple, vacance, Conseil non bloquant, élection/défaite, prérequis d'événements, secrets et rapports |
| Recherche / profil QA19, QA22–23 | Ressources et travail, objectifs sans contradiction, déblocage idempotent |
| Temps / vues QA20, QA24–25, QA31 | Même état à tick N avec/sans rendu, x1/x4 et sauvegarde ; graines S16, lisibilité, fin de partie |

Plan de benchmark : fixtures 20–30, 60, 120, 180, 400, puis davantage seulement si résultats favorables. Mesurer temps de génération (p50/p95), temps logique par tick et p95/p99, mémoire au démarrage et après simulation prolongée, FPS et frametime dans chacune des trois vues, latence des commandes, volume du journal et des sauvegardes, temps de chargement, import à froid et réouverture de l'éditeur. Indiquer machine de référence, OS, CPU, GPU, RAM, résolution, renderer, population, durée et graine. Comparer builds debug et release pertinents. Tester les mêmes commandes avec affichage coupé et activé. Inclure une recette de portabilité UI dès les premières tranches : redimensionnement bureau/écran compact, accès aux commandes vitales sans survol ni clavier, lisibilité, absence de débordements, défilement et sélection de carte. L'émulation d'un format tactile ne remplace pas un test sur un appareil réel ; les mesures et exports mobiles restent à réaliser lorsqu'un appareil est disponible.

Cibles de diagnostic provisoires, pas résultats ni exigences finales : à 180 habitants, viser tick p95 inférieur à 100 ms (avec marge par rapport à x4), 60 FPS souhaitables / 30 FPS plancher d'essai à résolution de référence, absence de croissance mémoire continue hors historique prévu. Les à-coups, le coût des frames avec tick et l'utilisation CPU sont examinés séparément ; 100 ms en bloc serait déjà trop long pour une frame fluide. Si nécessaire, répartir les calculs préparatoires entre frames sans publier d'état partiel ni modifier l'ordre déterministe, puis profiler les zones chaudes. Aucun maximum d'habitants, taille mémoire ou durée de chargement garanti avant mesures réelles. Au-delà des optimisations simples (index, cache, activités espacées, culling), envisager changements de structures, puis seulement multithreading ou code natif si le goulot est prouvé.

## 15. Risques, arbitrages et validation

| Risque | Contre-mesure et test de décision |
|---|---|
| Trop d'ambition visuelle avant la jouabilité | Assets temporaires, pas de 3D, aperçu précoce léger, tests de rendu et de profondeur avant embellissement |
| Simulation puissante mais opaque | Rapports causaux, journal, fiches, calques filtrés et vérification de plusieurs styles de gouvernement |
| Explosion des systèmes et du code | Tranches verticales, modules propriétaires, catalogues bornés, aucun singleton logique géant |
| Économie impossible à équilibrer | Ledger, fixtures, bilan quotidien, pénuries observables, coûts et recettes paramétrables ; ne pas imposer des stocks magiques |
| Générateur produit villes inutilisables | Connecteurs, validation de graphe, tests de graines et essais bornés |
| Portage introduit des divergences de canon ou de règles | Provenance, source brute avant extraction, tests hérités réécrits et revue auteur |
| Sauvegardes fragiles et RNG divergent | Versions figées, état sérialisé, test de reprise, migrations, journal de règles |
| Simulation régionale trop chère | Voisins agrégés et actifs, bastion du joueur individualisé ; détail supplémentaire après mesure |

### Décisions enregistrées et points techniques restant à confirmer avant le démarrage

- **TD01 [V/P] :** Godot 4.7.2 Standard, GDScript, 2D uniquement et adaptabilité PC/tablettes/téléphones validés. GDScript typé, GL Compatibility et PC comme première cible de recette proposés. Version réellement installée, matériel et exports restent à vérifier.
- **TD02–TD07 :** simulation centrale modulaire, tick horaire, ledger transactionnel, agents individuels, catalogues versionnés, conditions de contrats figées à l'engagement en proposition. Réserves de cas limites non résolus. Valider le principe d'architecture ; aucune valeur d'équilibrage figée.
- **TD09–TD10 :** simulation agrégée des voisins validée [V]. Région hexagonale, bastion en grille isométrique par secteurs et navigation logique avec représentation interpolée restent des propositions techniques [P]. Les modalités de présentation responsive et tactile sont à tester.
- **TD13 :** tranches verticales d'abord ; premier alpha S16 avant scénarios. Assets de test neutres et aucune décision irréversible de style visuel avant essai ; choix pixel art ou sprites dessinés/prérendus à discuter lors du prototype graphique, non une condition de programmation du ledger.
- **Environnement de travail [V/P] :** collaboration directe Vivien–ChatGPT validée, sans intermédiaire. Nouveau projet distinct ; chemin `C:\SOUPIR\Beyond_Survival_2D` proposé et non confirmé. Version installée et possibilités de test à vérifier avant exécution. Aucun accès local présumé.

### Questions différées, volontairement non réouvertes

Choix initial facultatif des conseillers, modalités de destitution, points de traits, détail du contrôle privé, fraction L24 et cas limites L23, difficulté, langues définitives, conditions d'émancipation/fin facultative, chronologie canonique, style graphique, sauvegarde ironman. Le TDD prévoit les structures nécessaires, mais les règles seront résolues avant activation de la tranche concernée. La base de temps, les valeurs S16 et objectifs de performance restent des paramètres expérimentaux, pas des décisions acquises. La durée réelle de partie ne sera pas imposée maintenant.

**Prochain jalon :** terminer la validation de la conception technique, définir le contenu de la première version jouable et son protocole de recette. Après accord explicite de Vivien pour démarrer, ChatGPT produit directement les premiers fichiers du nouveau projet et une version récupérable, limitée au socle technique et à ses tests. Aucun développement n'a commencé avec ce document.


# 16 — Contrat technique et feuille de route actualisés

## Contrat technique de la base v0.0.38

- `game/simulation/mastery.gd` : `profession_hours` par domaine, seuils [0,80,200,360,560,800], interpolation par tranche, rang borné à 4 ; `normalize` fusionne les anciens domaines par maximum, plafonne à 800. `seed_history` utilise le RNG de génération. Les anciens champs `skills` restent dans les données : ne pas les supprimer sans migration.
- `agents.gd` : `assign_initial_jobs`, `recruit`, `match_vacancies`, `dismiss`. Vacances calculées par bâtiment et occupation, candidats adultes vivants sans poste, dirigeant exclu ; score = heures du domaine, départage par ordre stable. `rehire_after_tick = tick+24`. Aucun déplacement de salarié par l’algorithme de recrutement. Vérifier à terme la complexité du matching pour grandes populations.
- `production.gd` : `record` vérifie vivant, activité work, inside_id == work_id, bâtiment ouvert, plafond de postes ; accumule heures pondérées et apprend une heure. `close_day` à 16h, ordre B06/B07/B09/B11/B13/B14/B39/B12/B15/B16/B18/B10/B29, fraction = heures pondérées / (staff nominal × 8), multipliée par état 0–100 %. Entrées/sorties bornées par Ledger, sorties arrondies vers le bas et entrées vers le haut, commit atomique, rapport `production.last`. Pas de production sans présence. Vérifier concordance staff catalogue et postes réels, et unités/arrondis avant équilibrage.
- `simulation.gd` : migration des connaissances et commande de licenciement ; `presentation/main.gd` : fiche citoyen et commande UI. Sauvegardes anciennes : pas de génération rétroactive d’historiques.
- Stockage sec B08/B38 : capacité passive, charge uniforme provisoire ; conserver les débordements existants. Unités natives : matériaux en milli-unités, eau en litres entiers, repas en quarts de portion. Pas de nouveau système d’usure ni de procurement industriel dans cette base.
- QA : rapport v0.0.38 annonce 73/73 tests principaux et smoke production, maîtrise/recrutement, UI citoyen réussis sous Godot 4.7.2 ; ancien smoke graphique obsolète (démarrage, largeur tour L2). Ces résultats sont historiques, non réexécutés ici. Assertions catalogue 45 familles/135 niveaux. Ajouter tests de présence des services, conservation des flux, usure et pièces, migration, égalités de recrutement, absence de remplacement, benchmark multigraine. Ne jamais déclarer PASS sans exécution.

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

### Addendum v0.0.46 — Prototype Lab
Person.rank, patience, waiting, leader_opinion. Tirage p_local=(1,.8,.7,.6,.4,.2), poids 1 + 4 fois la somme des intensites des traits correspondants. Offre locale = stock/service positif au moment du tirage. Pool vide: aucun reve, nouvelle tentative ulterieure. Patience uniforme 3-7; compteur suspendu si besoins prioritaires bloques, remis a zero si budget insuffisant. Abandon: -0.5 opinion, plancher 0. Seuils de rang experimentaux en jours XP 0/10/25/45/70/100, independants du salaire. Pas de portage Godot.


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
