# SOUPIR: Beyond Survival
## Dossier de fondation v0.2 — 7 décembre 2026

**Mise à jour active — 9 décembre 2026, base jouable v0.0.39.** Les sections historiques ci-dessous sont conservées pour leur provenance. Les arbitrages récents en fin de document priment sur toute formulation antérieure incompatible. [I] = implémenté dans la base inspectée ; [V] = décision validée ; [P] = proposition ou réglage provisoire ; [O] = question ouverte. Une règle [I] ne constitue pas une preuve d’équilibrage.


**Statut :** consolidation des choix du créateur depuis la v0.1. Aucun développement commencé. Aucun fichier source des anciens jeux n'a été modifié.

### Régle de lecture et priorité

Le manifeste v0.2 et le registre des décisions (`08_Decisions_et_questions.md`) sont la référence active. `07_Gameplay_et_architecture.md` traduit ces décisions en règles et propositions testables. Les documents 01 à 04 et leurs annexes sont des audits de la v0.1, conservés avec leur provenance ; leurs anciennes recommandations de gameplay ne peuvent pas annuler les choix v0.2. Les documents 05 à 08 constituent la conception actuelle. L'architecture reste une proposition conditionnelle et les nombres d'exemple ne sont pas un équilibrage validé.

### Identité du projet

- Un seul univers SOUPIR : les trois romans et tous les jeux sont des sources de même légitimité.
- Jeu de gestion politique et de survie à scénarios, plus bac à sable. Bastion déjà existant, taille variable ; personnage dirigeant mortel, librement personnalisable.
- Perdre le pouvoir ou mourir = fin de partie. Aucun système de succession jouable.
- Gestion indirecte de la population, des expéditions et de l'armée, avec objectifs et enveloppes de récompenses.
- Régimes, factions, élections et dilemmes politiques à conséquences concrètes ; les Brûleurs sont la puissance dominante initiale et l'adversaire ultime potentiel.
- 2D isométrique (Fallout, Majesty, Kairosoft), trois vues, pas de 3D temps réel. Individus simulés, fiches de données sans portraits.
- Secteurs limités par les murailles, parcelles constructibles, projets autonomes des organisations selon les lois ; recherche et améliorations de bàtiments.

### Ordre de lecture

| Fichier | Fonction |
|---|---|
| `01_Encyclopedie_SOUPIR.md` | Synthése de l'univers, référence v0.1 conservée. |
| `02_Audit_The_Bastion.md` | Données et systèmes de la société. |
| `03_Audit_Haven.md` | Exploration, monde, factions et autonomie. |
| `04_Audit_Ancien_Beyond_Survival.md` | Patrimoine visuel et urbain ; leçons de la 3D. |
| `05_Concordance_et_arbitrages.md` | Concordance, arbitrages et statut actuel. |
| `06_Manifeste_fondateur.md` | Identité et engagements v0.2. |
| `07_Gameplay_et_architecture.md` | Régles fonctionnelles, interfaces, tests et architecture proposée. |
| `08_Decisions_et_questions.md` | Registre des décisions du créateur, points ouverts et prochain jalon. |
| `annexes/` | Preuves, index et rapports historiques v0.1. |

### Recommandation centrale

Construire un simulateur de société observable dans lequel les lois, les factions, l'argent, les ressources et la population font apparaître des choix politiques. Prouver cette boucle dans un petit scénario complet avant d'augmenter le contenu et l'ambition graphique.

### Méthode et limites

Les trois manuscrits DOCX ont été intégralement extraits et indexés (44 chapitres, 133 149 mots par découpage sur espaces, titres inclus). Une relecture thématique s'appuie sur les passages ciblés, des repères de tous les chapitres et les concordances déjà disponibles. Cela **ne certifie pas** une relecture littéraire ligne par ligne ni l'exhaustivité de chaque relation biographique. Les entrées non résolues doivent rester ouvertes.

Les archives de référence ont été vérifiées par CRC. L'index de code couvre 576 modules JavaScript de The Bastion, 36 scripts GDScript de Haven (tests inclus), 12 scripts GDScript de la livraison Beyond v0.0.23 et 19 du correctif v0.0.31. Les catalogues et mécanismes centraux ont été inspectés, mais pas chaque branche des 178 886 lignes JavaScript de The Bastion. Le validateur officiel de The Bastion passe ; la suite ciblée a produit 69 assertions PASS et aucune FAIL avant interruption volontaire à 18 secondes. Cette suite est **incomplète**. Un second lancement limité à trois tests démographiques des Brûleurs (population initiale, arrivée de ménage et perte persistante/deuil) s’est terminé avec **3/3 PASS**, code de sortie 0, sur 2 921 tests disponibles. Godot n'est pas installé dans l'environnement d'audit ; Haven et l'ancien Beyond ne sont donc pas rejoués. La v0.0.31 est un correctif, non une archive autonome. Les bibliothèques 3D et modifications manuelles locales ne sont pas toutes présentes.

Les termes « établi », « croyance », « donnée de jeu », « proposition » indiquent le degré de connaissance ou la nature d'un élément, jamais une priorité entre roman et jeu. Les chiffres de gameplay historiques sont des références, pas des lois physiques du monde. Les références abrégées sont explicitées dans chaque document et les annexes. Tout nouvel ajout non attesté est proposé, non présenté comme une découverte.


Les limites de l’audit v0.1 restent inchangées : la v0.2 est une mise à jour de conception, pas une nouvelle campagne de tests ou une relecture exhaustive.

---

# 01 — Encyclopédie unifiée de SOUPIR

> **Note v0.2 :** audit v0.1 conservé. Les constats de sources restent valables dans leurs limites ; les recommandations de gameplay sont historiques et doivent être lues avec les documents 05 à 08.

## Règle éditoriale

SOUPIR est un seul monde. Les faits littéraires et ludiques sont mis en commun ; les divergences réelles sont signalées, pas effacées. Une rumeur peut exister dans ce monde sans être vraie. Une mécanique numérique peut être valable pour un bastion sans constituer une loi universelle. Les noms doivent rester stables entre langues et supports. Les idées nouvelles de Beyond Survival sont à qualifier comme propositions jusqu'à validation.

**Références :** T1/T2/T3 = les trois manuscrits édités ; `B` = The Bastion v0.3.72 (`src/javascript/`), `H` = In Search of Haven v0.0.160 (`scripts/`), `V` = ancien Beyond Survival v0.0.23 et contexte v0.5. Les paragraphes P sont les positions 1-indexées dans le document Word, espaces vides compris. L'annexe `CONCORDANCE_ROMANS.csv` permet de remonter aux scènes. Le registre JSON extrait les termes existants sans reprendre l'ancienne hiérarchie des sources.

## 1. Le monde matériel

| Entrée | Connaissance commune | Implications pour Beyond Survival |
|---|---|---|
| Cendre | Dépôt fréquent qui recouvre le bâti, les sols, les végétaux et les équipements. (T1 ch.1–4 ; T3 ch.1, 5) | Usure, protection, nettoyage, visibilité et travail quotidien ; pas une simple texture grise. |
| Tempêtes | Conditions qui perturbent déplacement, collecte et exposition. (T1 ch.4 ; T2 ch.14 ; B `10-core/18-bastion-weather.js`) | Prévision imparfaite, fermeture temporaire de lieux, coût de report des missions. |
| Eau | Ressource vitale : filets de condensation, bassines, sources, citernes, Fil. (T1 P10, P186–194 ; T3 ch.1 ; H `resource_definitions.gd`, `haven_rules.gd`) | Séparer eau potable, eau brute et eau de mycélium ; collecte, stockage et rationnement. |
| Ciel et lumière | Le monde est largement gris, sans lumière solaire franche dans les scènes étudiées. | Palette cendre/terre/métal, foyers localisés et atmosphère oppressante. Ne pas inventer l'origine certaine du ciel. |
| Relief | Forêts, collines, marais, montagnes, plaines brûlées et zones d'eau. (H `terrain_definitions.gd`) | Biomes et accessibilité déterminent risques et ressources. |
| Ancien Monde | Bâti, matériel, routes, infrastructures et équipements récupérables, souvent envahis. (T2 ch.4 ; H `special_tile_definitions.gd`) | Fouille de ruines, réparation, réemploi plutôt que production industrielle moderne illimitée. |
| Mycélium | Réseau vivant omniprésent dans de nombreux milieux, matière exploitée et menace. (T1 ch.4–6 ; T2 ch.4, 7–8 ; T3 ch.5–7 ; B registre) | Cultiver/travailler le mycélium n'est pas le même acte que l'éliminer. Propagation, risques et divergences idéologiques. |
| Bourdon | Vibration persistante ressentie par le corps et transmise par la matière ; variations remarquées. (T1 P116, ch.6 ; T2 ch.7, 12 ; B `40-world/36-hum-activity-system.js`) | Signaux imparfaits, tension, veille, ambiance sonore ; ne pas transformer chaque variation en prédiction certaine. |
| Mort Blanche | Manifestation visible du réseau mycélien selon le registre existant, non espèce distincte. (T1 ch.4 ; T3 ch.7 ; B `10-core/06-canon-registry.js`) | Indices environnementaux et inquiétude sanitaire. |
| Feu | Protection, activité industrielle, menace et doctrine. Les Brûleurs emploient le feu ; le Cercle s'oppose à la logique de destruction du réseau. | Ressource et choix politique : risques de propagation, brûlage, négociation et visibilité extérieure. Ne pas tout résoudre par le feu. |

### Lieux emblématiques

- **Vert-d'Acier** : bastion du premier roman, habitat de récupération, forge, enceinte, cour, élevage d'insectes, infirmerie, filets d'eau, expéditions et autorité locale. L'ancien Beyond a produit une implantation manuelle détaillée ; il reste à décider si le nouveau jeu se situe à cet endroit et à quelle époque.
- **Grand Désert** : complexe industriel lié aux Brûleurs, briques, cheminées, chaleur, moteurs, extraction et travail forcé. T1 ch.10–12 (notamment P737, P771). Ne pas confondre avec une faction générique « désertique » ni en faire seulement une zone de combat.
- **Ville de l'Ancien Monde** : T2 ch.4 montre des ruines et un réseau de Rondes jusque dans les espaces commerciaux. Haven distingue également six sites spéciaux : bâtiment en ruine, site industriel abandonné, ville en ruines, mine abandonnée, fissures volcaniques, lac.
- **Cercle du Saiman** : communauté sans enceinte, huttes, partage, rites et autorité charismatique ; voir section politique.
- **Jardin** : caldeira protégée, arbres retenant une partie de la cendre, cavernes, ruisseau Fil, cultures et vie familiale. T3 ch.1–6. Un lieu viable n'est pas nécessairement durable : des Rondes apparaissent et la famille doit partir.
- **Le Fil et le Vieux Glacier** : repères du Jardin et du parcours de montagne (T3 ch.1, 7). Ils donnent une géographie vécue et des indices climatiques, sans imposer leur position sur une carte globale non vérifiée.
- **Havre** : objectif de recherche et de rassemblement dans Haven. L'existence du lieu dans cette campagne n'établit pas à elle seule une carte unique ou une fin imposée à toutes les histoires.
- **Bastions voisins** : plusieurs communautés aux profils locaux et factions différentes dans Haven. The Bastion tire un nom stable parmi 20 noms (`10-core/05-bastion-identity.js`). Ils font partie du vocabulaire géographique, pas de 20 positions déjà cartographiées.

## 2. Bestiaire et écologie

La classification ne doit pas gommer l'étrangeté biologique. Certaines créatures sont décrites en détail ; d'autres sont seulement nommées dans des tables de dangers. Leur existence est retenue, leur comportement reste indéterminé lorsque la source ne le définit pas.

| Entrée | Description et rôle établi | Référence |
|---|---|---|
| Ronde | Croissance vivante du réseau, matière alimentaire et autres ressources ; taille et activité variables, récolte risquée, ruptures et projections acides. | T1 ch.5–6, 12 ; T2 ch.4, 7 ; B `06-canon-registry.js` |
| Petite Ronde | Jeune forme, liée à des signaux du réseau ; certains personnages lui attribuent une fonction d'alerte. L'interprétation religieuse n'est pas une certitude scientifique. | T2 ch.7 P760–787, ch.8 P983 |
| Crocheuse | Organisme filamenteux prédateur lié au réseau ; menace extérieure majeure, intervient dans des événements collectifs. | T1 ch.6, 14 ; T2 ch.4, 7, 12 ; B registre |
| Mange-Douce | Masse vivante prédatrice, attraction sensorielle, apaisement, paralysie progressive puis digestion. **Pas** une drogue, un champignon ordinaire ou de l'eau de mycélium. | T2 ch.5–6 ; B registre |
| Verrier | Organisme translucide, gélatineux et luminescent, absorbe lentement de petits insectes ; hybride décrit comme végétal, animal et fongique. | T3 ch.10 ; B registre |
| Ignifère | Petit animal de type lézard/salamandre, attiré par la chaleur et particulièrement les corps fiévreux. Pas une spore. | T3 ch.11 ; B registre |
| Cendrier | Organisme segmenté, camouflé comme des débris, s'agrippe et mord. Référencé dans plusieurs milieux et mines. | T3 ch.8 ; H terrains/sites ; B `07-haven-ecology-041.js` |
| Voilard | Petit mammifère arboricole gris, membrane de vol plané ; viande et peau ; ressource des collines dans Haven. | B `06-canon-registry.js` ; H ressources/inventaire |
| Poche-Noire | Ressource de marais ; matériau utilisé pour préparer des appâts. Nature biologique précise non définie. | H ressources/recettes ; B écologie |
| Broutemousse | Ressource de colline et zones rocheuses, associée à la confection de couvertures ; illustration animale, anatomie non documentée. | H ressources/recettes ; B écologie |
| Vipère de suie | Danger potentiel des plaines, collines, forêts et marais. Pas de routine propre identifiée. | H terrains ; B écologie |
| Criquets aux ailes dentelées | Danger des plaines ; une exposition prolongée peut détruire des vivres. | H `PERSISTENT_DANGER_EFFECTS`, `game_state.gd:2079` |
| Fleurs de verre | Dangers nommés de plusieurs biomes. Ne pas assimiler aux Verriers sans confirmation. | H terrains ; B écologie |
| Frelons-fumée | Dangers nommés de collines et montagnes ; comportement spécifique non identifié. | H terrains ; B écologie |
| Tisseurs gris | Danger forestier, colonies mentionnées ; taxonomie non fixée. | H terrains ; B écologie |
| Mange-Fer | Danger de montagne et forêt brûlée, perte d'objets métalliques avec exposition prolongée. Morphologie indéterminée. | H terrains et `game_state.gd:2079` ; B écologie |
| Insectes et rongeurs | Élevage, chasse, alimentation, ressources. | T1 ch.1 ; H ressources et `insects` ; B `47-insect-works/` |
| Marmotte | Bouboule, animal du Jardin ; cohabite avec la famille et interagit avec le potager. Son existence ne garantit pas une population commune de marmottes partout. | T3 ch.2–3, 5 |

**Règle de jeu proposée :** ne pas développer un simulateur de combat et d'IA pour chaque espèce dès la première version. Commencer par des dangers à contexte et conséquences persistantes (blessure, perte de matériel, expédition en retard, rumeur, modification d'un site). Les animaux visibles viendront uniquement s'ils donnent une information utile.

## 3. Société, politique et croyances

### Les Brûleurs

Faction humaine organisée, armée, utilisant la coercition et les rapports commerciaux. Leur présence combine violence, contrôle de routes, pression sur la main-d'œuvre, commerce, prélèvements et conflits idéologiques. T1 ch.8–9 : la liste porte la marque de Matej ; Irena annonce la demande au nom de la communauté. La demande de six enfants et trois accompagnateurs appartient à cette scène, pas à une règle universelle. T1 ch.10–12 : Grand Désert et exploitation. T1 ch.13–14 : pression et attaque. T2 ch.1 et 14 : convois et présence extérieure. T3 ch.4 : relations entre Brûleurs et autre bastion.

Dans The Bastion, les Brûleurs ont une économie de tribut, des annonces, des demandes nominatives, des révisions et des conséquences familiales, des pertes et arrivées persistantes. Le jeu contient un système d'espoir lié à la pression des Brûleurs. Haven ajoute patrouilles mobiles, traces, connaissance périssable, relations factionnelles et contrats ; un accord local n'oblige pas toutes les patrouilles. La menace doit être structurelle, prévisible dans certaines limites et jamais réduite à des vagues d'ennemis.

### Formes de pouvoir

| Institution / faction | Éléments à conserver |
|---|---|
| Conseil | Forme de gouvernement de plusieurs bastions ; légitimité variable. The Bastion : sept sièges, révision à 90 jours, membres concrets, succession/vacance, politiques, crises et mémoire. T1 ch.9 ; T2 ch.8 ; B `83-council-house/`. |
| Conseils des bastions | Faction régionale de Haven : protection, murs, registres et obéissance. Ne pas confondre chaque Conseil local avec une alliance parfaitement unifiée. H `campaign/haven_rules.gd`. |
| Assemblées libres | Faction de Haven : accueil des fuyards, partage, cuisines communes, rivalités. Distincte de la Maison des assemblées de The Bastion, qui accueille plusieurs groupes. |
| Passeurs | Faction de Haven : chemins, contacts, solidarité intéressée, relais et indices sur le Havre. Pas automatiquement alliés permanents. |
| Cercle du Saiman | Doctrine de communion avec l'Humus Blanc, rejet de la destruction du réseau, partage, autorité d'un ancien Brûleur, rites et tensions entre appartenance et choix personnel. (T2 ch.6–10, surtout P888–938). |
| Humus Blanc | Vocabulaire et interprétation du mycélium par le Cercle. T2 P808 juxtapose cette croyance avec le regard d'Ilan. Ne pas créer une seconde espèce à partir de ce nom. |
| Théocratie du bastion de Mira | Shamane, prêtresses, contrôle des distributions, eau de mycélium et relations coercitives avec les Brûleurs. (T3 ch.4 P786–859). Structure distincte du Conseil à sept et du Cercle. |
| Maison des assemblées | Institution de The Bastion : cercle, Les Témoins de la Cendre (ashWitnesses), Les Auditeurs du Bourdon (humListeners), La Fraternité de la Dernière Flamme (lastFlame). Libellés vérifiés dans `84-assembly-house/01-assembly-house-texts-fr.js:42–45`. |
| Racine patiente (patientRoot) | Cellule clandestine associée au sabotage dans The Bastion. Peut provoquer enquête, soupçon, conséquences sur les services. B `40-world/26-sabotage-system.js`, `84-assembly-house/`. |
| Pègre | Économie parallèle, réseaux de pouvoir, recrutement, protection, racket, recel, trafics, jeux et conséquences. B `81-lower-district/`, `82-upper-district/`. |
| Garde et justice | Défense, contrôle des accès, sanctions, enquête et maintien de l'ordre. Peut protéger ou servir des intérêts. B `86-entrance-barracks/`, `83-council-house/`. |
| Familles et générations | Individus liés par ménages, filiation, entraide, conflits et transmission. Les listes des Brûleurs, décès et injustices affectent les proches. B `50-npc/`, T1–T3. |

**Principe :** ne pas fixer une « bonne » idéologie absolue ou traiter une religion comme une simple jauge. Des individus peuvent adhérer, douter, refuser, dépendre d'un réseau d'aide ou rejoindre une autre communauté. Séparer adhésion, pouvoir institutionnel et comportement.

## 4. Économie et métiers

### Chaînes matérielles

- Nourriture : Rondes, élevage d'insectes, farine, pâtée, portions, séchage, chasse/collecte et réserves. Les racines, tubercules, feuilles et salades existent au Jardin (T3 P40, P107, P929–1032) ; Haven possède ressources racines et jardin de racines. Ce n'est pas une autorisation d'installer un marché moderne de fruits et légumes. L'agriculture protégée est possible mais rare et vulnérable.
- Eau potable : collecte/condensation/sources, filtration, citernes, distribution en gourdes. **Eau de mycélium** : substance médicale et psychoactive, contrôlée ; dépendance et intoxication possibles ; jamais comptée comme eau potable (B registre, B `52-drugs/`, T1 ch.8, T3 P806).
- Matières : bois, pierre, charbon, fer, argile, lianes, ferraille, plaques de mycélium, peaux ; H `resource_definitions.gd` liste 17 ressources de terrain. Transformation et réparation : forge, ateliers, presses, outils, équipements et recettes.
- Patrimoine et culture : livres, savoir-faire, art, atelier, œuvres de récupération, gramophone et activités collectives existent dans The Bastion. Préserver la culture comme activité sociale, pas seulement comme bonus d'espoir.
- Santé : fatigue, faim, soif, blessures et maladies, pharmacie, infirmerie, repos, soins, hygiène, dépendance. Coûts et accès aux soins ont une dimension politique. H possède aussi vieillissement des vivres et risques de terrain.
- Monnaie : jetons du Bastion et pièces de Haven, rémunération, paiements en nature, prix, crédit, dette, réserves privées/publiques et contrats. Aucun taux de conversion universel n'est établi dans les sources examinées.

### Métiers existants dans le registre des résidents du Bastion

Le code `50-npc/00-npc-data.js` décrit 38 identifiants d'occupation (dont enfant, apprenti et sans emploi). Ils couvrent garde, clerc, éclaireur, fouilleur, chasseur, coureur de Rondes, conducteur, médecin/soignant, pharmacien, aide, vendeur, coursier, artiste, éleveur d'insectes, réparateur, ouvrier du mycélium, coupeur de Rondes, chimiste, porteur, magasinier, forgeron, mécanicien, cuisinier, serveur, revendeur, travail du sexe adulte, contrebandier, receleur, conseiller, secrétaire, officiel, prêtre, prédicateur, gardien/entretien, domestique, sans emploi, apprenti et enfant. Ce registre d'occupations ne doit pas être confondu avec le nombre de carrières jouables ou de compétences. Il définit également horaires, lieu de travail, statut social et risques.

Le futur jeu pourra réutiliser ces identifiants et descriptions, sans importer leur salaire ou courbe de progression à l'identique. La tâche d'un habitant doit produire un effet matériel ou social, et son absence créer un coût.

## 5. Treize pôles urbains de référence

La carte fonctionnelle de The Bastion (13 lieux) correspond aux 13 groupes de Vert-d'Acier de l'ancien Beyond. L'identité des lieux est à préserver, leur échelle et leurs coordonnées métriques ne doivent pas être recopiées dans une grille 2D.

| Pôle | Fonction de société |
|---|---|
| Porte et caserne | Entrées, gardes, contrôles, alerte, défense et convois. |
| Cour des expéditions | Préparation, volontaires, véhicules, fournitures, retour et tri. |
| Infirmerie | Quarantaine, soin, triage, pharmacie et personnel. |
| Marché / place centrale | Commerce, rassemblements, annonces, artistes, rumeurs. |
| Manufacture d'insectes | Élevage, traitement, main-d'œuvre, sécurité alimentaire. |
| Manufacture du mycélium | Culture, entretien, découpe, presses et substances. |
| Entrepôts | Stockage, manutention, inventaires, distribution, vols et pertes. |
| Forge et ateliers | Réparation, fabrication, outils, emploi et entretien. |
| Restaurant commun | Préparation et service, rationnement, files, sociabilité. |
| Quartier bas | Habitat dense, pauvreté, artisanat informel et activités clandestines. |
| Maison du Conseil | Délibérations, administration, archives, décisions, enquêtes. |
| Maison des assemblées | Réunions de croyances et associations, rituels et revendications. |
| Quartier haut | Habitat privilégié, services, réseaux d'influence, activités de la pègre. |

## 6. Personnes et mémoire narrative

| Personnes / groupes | Repères et pertinence |
|---|---|
| Jure et Maja | Frère et sœur de Vert-d'Acier, trajectoires marquées par la faim, les violences, l'expédition et les Brûleurs. T1. |
| Irena, Ragan | Autorité et organisation communautaire ; Irena parle au nom du groupe lorsque Ragan est indisponible. T1 ch.8–9. |
| Matej | Lieutenant des Brûleurs, associé à la Liste. T1 ch.8–12. Garder les ambiguïtés narratives ; ne pas créer un rôle de scénario définitif sans choisir une époque. |
| Ilan et Ayla | Survie extérieure, rencontre, divergence entre croyance et expérience, Cercle. T2. |
| Le Saiman | Figure charismatique du Cercle ; ancien Brûleur selon le récit d'Ayla. T2 ch.8–10. |
| Mira, Tomas, Lina, Bouboule | Famille du Jardin, refuge, mémoire du bastion antérieur, contamination et départ. T3. |
| Habitants de The Bastion | Population générée mais persistante ; noms, liens, biographies, opinions, métiers. Ne pas inventer de continuité biographique avec les personnages des romans sans décision de campagne. |

Les anciens personnages ne doivent pas obligatoirement apparaître comme PNJ. Une campagne indépendante conserve leurs histoires comme événements du monde, rumeurs, souvenirs ou archives selon l'époque retenue. L'absence de réponse sur la chronologie est une décision ouverte, pas un oubli à combler arbitrairement.

## 7. Ce que nous ne savons pas encore

La cartographie générale, les dates exactes et l'ordre relatif de certains événements, les effectifs et structures des Brûleurs, l'origine du réseau, les limites de chaque croyance, les mécanismes de propagation de nombreuses espèces et la répartition des bastions ne sont pas intégralement déterminés. Le jeu ne doit pas transformer un mystère en une fiche omnisciente. Un registre pourra distinguer : phénomène observé, explication institutionnelle, croyance de groupe, témoignage personnel, information non vérifiée. Le journal de jeu doit conserver le point de vue et la date de chaque information.

## 8. Traitement éditorial

La violence, l'exploitation, la peur, les privations et le pouvoir font partie de SOUPIR. Le jeu peut les représenter par des conséquences sociales et politiques, sans complaisance. Les enfants existent pleinement comme personnes et familles ; leur exploitation par le travail ou les prélèvements est traitée avec gravité. Le travail du sexe, les relations intimes et toute représentation sexuelle sont strictement réservés aux adultes ; aucune scène sexuelle impliquant des mineurs. Ne pas transformer les personnes en récompenses interchangeables. Les morts et absences doivent laisser une mémoire durable.

---

# 02 — Audit fonctionnel de The Bastion

> **Note v0.2 :** audit v0.1 conservé. Les constats de sources restent valables dans leurs limites ; les recommandations de gameplay sont historiques et doivent être lues avec les documents 05 à 08.

**Référence :** `SOUPIR_The_Bastion_src_v0.3.72_CANDIDAT.zip`. Jeu Twine/SugarCube, code modulaire JS, passages Twee, quatre langues. 2 121 entrées dans le ZIP, 576 modules JS runtime, 178 886 lignes dans ces modules. Le rapport de release v0.3.72 porte sur l'interface : il ne valide pas toute la simulation. Les mécanismes centraux, le manifeste, la documentation et les groupes fonctionnels ont été examinés ; l'index intégral des modules est fourni. Cet audit ne prétend pas avoir exécuté chaque scénario ni vérifié chaque fonction.

## 1. Architecture et résultats vérifiés

Le projet utilise des registres `setup.*`, une API de domaine pour l'état, un ordre d'assemblage déclaré, un générateur aléatoire déterministe, des hooks de temps et de localisation et un registre d'événements. Les districts enregistrent leurs services et métiers au lieu de tous remplacer le même système.

Le validateur officiel `node build/validate-javascript.mjs` a été exécuté sur la source intégralement extraite : **PASS**. 576 modules, 1 436 dépendances d'ordre, 20 overrides autorisés, 13 districts standardisés, 130 modules requis, 149 extensions explicites, 183 assets déclarés / 182 référencés. Aucun fichier manquant, cycle, collision non autorisée, erreur syntaxique ou violation vérifiée par ce validateur. Le test ciblé `TEST_FILTER='burner|council|npc autonomy|resident generations|expedition.*(crew|departure|reward)|personal economy' node tests/run-tests.mjs` a été interrompu volontairement au bout de 18 s (timeout, code 124) : **69 PASS, 0 FAIL affichés**, donc **pas de certification de la suite sélectionnée**. Parmi les assertions exécutées : population initiale 180, familles d'arrivée persistantes, règles de publication des listes, perte durable et deuil, investigation, retour de mission et cohérence des traductions. Un second lancement restreint à trois tests démographiques des Brûleurs (initialisation, arrivée de ménage et perte persistante/deuil) s’est terminé normalement : **3/3 PASS**, sur 2 921 tests disponibles. Voir les trois journaux annexés.

Le rapport de livraison indique compilation Tweego, tests Node ciblés 19/19, i18n 53 028 valeurs, contrôle Chromium de la chronique. C'est un résultat historique, non rejoué ici ; l'ancien échec de calibration des convois n'est pas résolu dans cette release. Ni la suite complète, ni navigateur, ni Android ne sont certifiés dans le présent audit.

## 2. Couverture de tous les groupes fonctionnels

| Dossier runtime | Modules | Systèmes examinés / cartographiés | Orientation de reprise |
|---|---:|---|---|
| `00-languages` | 5 | Localisation EN/FR/ES/HU, chaînes partagées. | Conserver dictionnaires et noms, adapter le format Godot ; traduire après gel des textes. |
| `10-core` | 31 | État, sauvegardes, RNG, événements, chroniques, identité, météo, audio, registre et hooks. | Refaire infrastructure en Godot ; reprendre contrats, identifiants, invariant et concepts. |
| `20-character` | 15 | Identité, passé, compétences, traits et création du joueur. | Générateur de résidents et conseillers ; pas d'avatar à commander. |
| `30-prologue` | 6 | Arrivée, quarantaine, admission, premières décisions. | Transformer en accueil de migrants ou contexte initial ; pas de prologue RPG imposé. |
| `35-survival` | 6 | Besoins, fatigue, santé, actions interruptibles. | Simulation individuelle, soins et réserves communes. |
| `40-world` | 55 | Carte, items, inventaire, objectifs, carrières, crédits, pression économique, espoir, météo, événements. | Constitue une base de données et de règles importante ; rendre les stocks réels plutôt que doubler le système avec des jauges. |
| `41-rumours` | 7 | Rumeurs, information indirecte, propagation. | Information politique imparfaite et médiation. |
| `45-central-square` | 24 | Marché, vendeurs, artisanat/artiste, événements de place. | Échanges, étals, annonces et commande culturelle. |
| `46-workshops` | 10 | Forge, réparations, apprentissage et économie d'atelier. | Production et réparation avec capacités, matières, personnels. |
| `47-insect-works` | 20 | Manufacture, métiers, production, événements, fosse d'insectes. | Chaîne de nourriture principale ; distinguer industrie et activité clandestine. |
| `48-mycelium-works` | 10 | Presses, découpe, entretien, économie. | Chaîne distincte, substances contrôlées et risques. |
| `49-communal-restaurant` | 10 | Préparation, emploi, prix et service. | Distribution effective, qualité, files et accès. |
| `49-warehouses` | 10 | Stockage, manutention, personnel, événements. | Inventaire public/privé, pertes, transport, contrôle. |
| `50-npc` | 79 | Population, génération, liens, emplois, emplois du temps, personnalité, désirs, économie individuelle, mémoire, initiatives, opinions, générations, Brûleurs. | Cœur de la simulation : modèles de données et fonctions testables, pas portage de l'interface RPG. |
| `52-drugs` | 15 | Substances, alcool, tabac, effets, dépendance, circuits parallèles. | Politique de santé et commerce ; réduire granularité au début. |
| `53-serial-killer` | 5 | Histoires et enquêtes spécialisées. | Réserve d'événements avancés, non cœur du prototype. |
| `55-interactions` | 7 | Conversations et interactions. | Entrevues, pétitions, avis, témoignages, sans dialogues à chaque clic. |
| `60-social` | 11 | Relations, confiance, réputation, interactions. | Prendre en compte réseau social et mémoire, pas une unique popularité. |
| `70-infirmary` | 10 | Soins, pharmacie, emplois, événements. | Réseau de soins et capacité d'accueil. |
| `80-housing` | 41 | Logement, accès, économie, vie privée. | Habitat, ménages, inégalités et santé. |
| `81-lower-district` | 62 | Quartier bas, pègre, recrutement, recel, commerces et travail du sexe adulte. | Économie informelle, corruption et recours ; traiter les sujets sensibles par conséquences sociales. |
| `82-upper-district` | 19 | Quartier haut, lieux de pègre et jeux. | Pouvoir économique, classes, dépendance et lois. |
| `83-council-house` | 74 | Conseil, succession, mandats, politique, diplomatie, crises, enquêtes, autonomie, mémoire, legs. | Centre du nouveau jeu. |
| `84-assembly-house` | 10 | Associations, sermons, croyances et cellule clandestine. | Factions intérieures, réunions, libertés et tensions. |
| `85-expedition-yard` | 10 | Calendrier, inscriptions, équipe, départs, retours, carrières. | Contrats publics et volontaires. |
| `86-entrance-barracks` | 10 | Garde, accès, tâches et événements. | Sécurité, frontières, défense. |
| `88-living-stories` | 8 | Histoires vivantes, états et conséquences. | Chroniques et événements causaux à l'échelle de la population. |
| `89-expedition-prototypes` | 6 | Monde extérieur, scènes, compagnons, narration et terrain. | Réutiliser données et structure, pas les minijeux obligatoires à la première version. |

## 3. Population : ce qui donne au jeu sa singularité

`50-npc/00-npc-data.js` et `10-npc-population-system.js` initialisent une population stable et décrivent 38 identifiants d'occupation. `58-burner-population-200.js:11` fixe la référence 30 enfants, 20 adolescents, 130 adultes ; `:52–59` définit les classes d'âge et bornes 80–120 %. Les tests lancés confirment l'initialisation exacte. Cette borne est un mécanisme historique de régulation, pas une obligation de maintenir magiquement un quota. Un bastion de gestion doit pouvoir réellement décliner ou s'agrandir.

Les sources distinguent plusieurs dimensions qu'il faut conserver : emploi du temps (`20-npc-schedule-system.js`), mémoire et relations (`42-npc-social-memory.js`, `48-npc-social-ripples.js`), comportement (`43-npc-behaviour-profile.js`), désirs et initiatives (`44-*`), économie personnelle (`45-npc-personal-economy.js`), histoires et conséquences (`51-*`, `52-*`, `53e-*`, `53l-*`, `54-*`), opinions (`75-npc-opinions-050.js`) et générations (`79-resident-generations-061.js`). Les PNJ ne sont pas un pool anonyme de travailleurs.

**Adaptation :** chaque personne a un identifiant persistant, des besoins, un ménage, un métier, un portefeuille, quelques relations significatives, des préférences et une mémoire d'événements. Les actions possibles sont évaluées en fonction du besoin, de l'argent, du temps, du risque, des convictions et des relations. La simulation peut calculer plusieurs agents de façon espacée, sans effacer leur individualité. Ne pas porter les centaines de dialogues avant d'avoir testé les effets de ces choix.

## 4. Conseil : les mécanismes déjà développés

`83-council-house/50-council-house-events.js:539–554` : Conseil à sept, revue à 90 jours et huit axes (justice, réserves, commerce, frontières, Brûleurs, travail, expéditions, contrebande). Les sièges ne disparaissent pas automatiquement au terme de 90 jours. Les conseillers sont des personnes réelles et le modèle prévoit les vacances, successeurs, histoire des sièges, origine et mémoire des décisions. Le président ne possède pas une autorité infinie.

Les modules de succession (`70-*`), mandat (`72-*`), leadership (`74-*`), difficultés (`75-*`), responsabilité (`76-*`), diplomatie (`77-*`), campagnes (`78-*`), autonomie (`80-*`), politique publique (`82-*`), concordance (`84-*`) et legs (`86-*`) sont déjà une base extrêmement riche. Les mécanismes d'enquête et de bouc émissaire (`55–59`) apportent des témoignages, dossiers, sanctions et conséquences plutôt qu'un simple bouton « justice ».

**Adaptation :** les conseillers expriment des avis circonstanciés, défendent des groupes et votent selon leurs convictions, intérêt, relations et informations. Les lois ont besoin d'un budget, d'acteurs et d'un mode d'application. La garde et les producteurs peuvent refuser, ralentir ou contourner une décision. Les huit axes sont une base ; ajouter d'autres lois seulement après que ces axes ont un effet observable sur la simulation.

## 5. Brûleurs et espoir

`50-npc/58-burner-population-200.js` : publication de demandes et de listes, catégories d'âge/profil, sélection avec contraintes, recours, amendements, résolution, départs persistants, secours, arrivées, deuil, vieillissement. `40-world/28-bastion-hope-system.js` relie économie, tension des Brûleurs, attaque annoncée et résultats d'expédition à l'espoir. Les tests exécutés montrent notamment la publication au moment prévu, la préservation des traces et le deuil des proches.

**Adaptation :** séparer puissance extérieure, demande, liste et décision du Conseil. Les résidents ne doivent pas apparaître/disparaître sans preuve dans le registre. Le joueur peut solliciter une négociation ou tenter une politique de résistance, mais n'édite pas librement les demandes extérieures. Les répercussions de l'acceptation, du refus, du retard ou de l'évasion passent par des personnes, ressources et relations régionales. Ne pas confondre pression économique, obéissance et soutien moral.

## 6. Économie et production : attention aux abstractions héritées

Le système `EconomicPressure` (`40-world/27-dirty-economy-system.js`) calcule pression sectorielle, prix, disponibilité, dettes, intérêts et effets externes. Le pseudo-portefeuille des PNJ, les stocks propres aux quartiers et les réserves du joueur répondent à un jeu RPG. Le nouveau jeu doit construire un **grand livre physique et financier** cohérent : transferts uniques, argent public distinct de celui des ménages, stocks privés, pertes et consommation, rémunérations en argent/nature, contraintes d'approvisionnement. Ne pas faire à la fois un rendement simulé et un bonus abstrait de rareté pour la même production.

Les lieux `45–49` fournissent les catégories de produits, méthodes et rôles ; le registre de métiers donne des capacités, horaires et compétences. L'artiste, le marché, la bibliothèque et le restaurant sont aussi des lieux de vie. La monnaie est un moyen de redistribution : si l'argent n'achète rien, il ne peut pas constituer une récompense motivante.

## 7. Pègre, croyances et information

La pègre est un réseau de personnes et d'activités, pas une classe de personnage isolée. Les familles et les commerces qui en dépendent peuvent opposer une politique de répression. L'assemblée et les croyances offrent du sens, de l'entraide, de la contestation. La Racine patiente introduit une opposition clandestine, des incidents et des enquêtes. Les rumeurs et témoignages doivent être distingués des données certaines du moteur. Une politique de surveillance peut révéler des faits, mais ne confère pas d'omniscience.

## 8. Expéditions et histoires

`85-expedition-yard/` gère rendez-vous, rôles, inscription, départ, résolution et retour. `89-expedition-prototypes/` contient des couches dédiées à l'extérieur, aux scènes, aux compagnons et au terrain. L'intérêt pour le nouveau jeu est de proposer des missions autonomes, des rapports, des retards et des conséquences. Les expéditions de recherche, de fouille, de chasse, de collecte et de transport doivent se distinguer par objectifs, besoins, temps, dangers et compétences. Conserver la possibilité de décisions de crise à distance, pas de minijeu imposé pour chaque récolte.

## 9. Verdict de reprise et risques

| Reprise | Contenu |
|---|---|
| Haute | Terminologie, 13 lieux, professions, items et besoins, règles politiques, listes, espoir, événements, histoires, illustrations/audio admissibles, tests métier. |
| Adaptation | Génération, relations, horaires, économie, santé, recrutement, tributs, missions et succession : changer d'échelle du joueur individuel au système collectif. |
| À réécrire | État global Godot, ordonnanceur, comptabilité, navigation 2D, interface, sauvegarde et localisation technique. |
| À différer | Minijeux, dialogues exhaustifs, progression RPG, nombreux systèmes de carrière et interactions très spécialisées. |
| À ne pas reprendre aveuglément | CSS, passages Twine, dépendance SugarCube, paramètres d'équilibrage historiques, score unique de popularité, quotas de population automatiques. |

**Tests de référence à transposer :** population nominative persistante, décès et absence uniques, transferts conservés, liste publique sans fuite anticipée, révisions et recours, indépendance entre témoins et preuves, départ/retour de missions et conservation de l'équipe, siège vacant, sauvegarde et déterminisme. Examiner les tests anciens comme spécifications comportementales ; ils ne prouvent pas que leur réécriture sera correcte.

---

# 03 — Audit fonctionnel et technique de In Search of Haven

> **Note v0.2 :** audit v0.1 conservé. Les constats de sources restent valables dans leurs limites ; les recommandations de gameplay sont historiques et doivent être lues avec les documents 05 à 08.

**Référence :** `Soupir_In_Search_Of_Haven_FULL_v0.0.160(1).zip`. Projet Godot 4.7 déclaré en GL Compatibility, scène principale StartMenu, singleton GameState. Archive de 353 entrées, 36 scripts `.gd` (tests compris) et six scènes `.tscn`. Pas de cache `.godot`. Le README précise que certains portraits ajoutés localement ne sont pas inclus. Audit statique : Godot n'est pas disponible ici, aucun test runtime relancé. Les résultats anciens de la v0.0.123 ne constituent pas une certification de la v0.0.160.

## 1. Architecture existante

| Famille | Scripts | Fonction |
|---|---|---|
| État central | `game_state.gd` (5 446 lignes) | Difficultés, groupes, inventaires, survie, maladies, vieillissement de la nourriture, actions, craft, économie des bastions. |
| Monde | `world.gd` (2 316 lignes), `hex_tile.gd`, `expedition_marker.gd` | Carte hexagonale, déplacements, génération, visibilité, groupes et événements. |
| Campagne | `campaign/campaign.gd` (957 lignes) | Orchestration de plusieurs groupes, phases, diplomatie, fins, sauvegardes, historique. |
| Autonomie | `campaign/npc_autonomy.gd` (310 lignes), `characters/character_context.gd` | Planification par phase, priorité des tâches, compétences, nourriture, repos et services. |
| Construction | `campaign/camp_system.gd` (449 lignes), `haven_rules.gd`, `settlement_view.gd` | Fondation, construction, coûts, travail, stocks, niveaux, production et défense ; panorama de camp. |
| Menace | `campaign/threat_system.gd` (364 lignes) | Patrouilles des Brûleurs, traces, mémoire, observation et contacts. |
| Événements | `campaign/event_definitions.gd` (1 366 lignes), `event_director.gd` (322 lignes) | Situations, contextes, interlocuteurs, options, conséquences et résolution. |
| Catalogues | `bastion_definitions.gd`, `terrain_definitions.gd`, `resource_definitions.gd`, `special_tile_definitions.gd`, `crafting_definitions.gd` | Données de terrain, ressources, lieux, prix, professions, recettes. |
| Personnages | `characters/character_data.gd`, `character_definitions.gd`, `character_generator.gd`, `expedition_task_definitions.gd`, `illness_definitions.gd`, `inventory_definitions.gd` | Caractéristiques, génération, compétences, traits, tâches, objets, santé. |
| Interfaces | `campaign/campaign_ui.gd`, `map_overlay.gd`, `ui/*`, `i18n.gd` | Navigation, groupe, bastion, menu, traduction. |
| Tests | `tests/test_campaign.gd` | Scénarios de campagne et invariants, à relancer sous Godot avant toute reprise directe. |

### Point d'attention technique

`GameState` contient une grande partie de la logique et `Campaign` échange des instantanés des groupes actifs. Cette organisation fonctionne pour des groupes de survivants, mais la porter telle quelle à 180 habitants et de nombreuses entreprises introduirait couplages et risque de double traitement. Il vaut mieux réutiliser les catalogues, les idées et les algorithmes isolables qu'importer le singleton ou le système de groupes actifs dans le nouveau projet.

## 2. Les données de monde déjà disponibles

**Biomes :** plaines, collines, forêt, forêt dense, marais, montagne, plaines brûlées, forêt brûlée, bastion, eau. `terrain_definitions.gd` décrit les dangers et risques. `resource_definitions.gd` donne la correspondance par milieu et une probabilité d'apparition d'une ressource ; `special_tile_definitions.gd` définit six sites nommés (voir encyclopédie). Les cartes et sprites hexagonaux de Haven peuvent servir à la carte extérieure du futur jeu.

**17 ressources** de terrain : bois, pierre, charbon, fer, source d'eau, Poche-Noire, Voilard, Broutemousse, insectes, rongeurs, champignons, plantes médicinales, lianes, argile, racines comestibles, Rondes, ferraille. Exemple : collines = pierre, fer, Voilard, Broutemousse ; marais = Poche-Noire, argile, source, Rondes. Les tables de dangers ne sont pas toutes des IA de créatures. Le comportement individualisé des criquets et du Mange-Fer se trouve dans la gestion des risques de l'inventaire ; les autres restent principalement des dangers référencés.

**Adaptation :** la carte extérieure peut rester hexagonale, même si la ville est isométrique. Elle donne une représentation intelligible de la distance, du risque, des découvertes et des routes. Les agents affectés à un contrat quittent le bastion par une porte réelle, puis sont représentés par un groupe sur cette carte. Pas de deuxième monde 3D à construire.

## 3. Factions et diplomatie : un trésor pour Beyond Survival

`campaign/haven_rules.gd:9–14` définit quatre factions : Conseils des bastions, Assemblées libres, Passeurs, Brûleurs. Elles ont des rivalités, des besoins de ressources, des contrats et récompenses. `campaign/campaign.gd:515–580` gère relations -100 à +100, affiliation des hubs, engagement, prix commerciaux, livraisons, réputation et indices du Havre. Six positions de bastions reçoivent un profil de faction explicite dans `faction_for_bastion`. Ce sont les positions d'une carte de jeu, non des coordonnées universelles établies.

L'allégeance permanente de Haven est appropriée à un convoi et à sa campagne. Dans Beyond Survival, les pactes sont proposés, votés, renégociés, dénoncés et mémorisés ; l'irréversibilité éventuelle est une conséquence politique (trahison, dette, perte de confiance), pas nécessairement un verrou technique.

Le joueur négocie avec un bastion ou un interlocuteur précis. Une même faction n'est pas une conscience unique. Cette nuance se trouve déjà dans la description des Brûleurs : négocier avec un chef ne lie pas toutes les patrouilles.

## 4. Patrouilles et sécurité

`threat_system.gd` possède une menace mobile, une progression régionale et des traces d'activité, de la connaissance par groupe et des contacts. Les informations anciennes expirent ; les éclaireurs aident à repérer. Ce système est très utile pour rendre la carte extérieure active sans afficher une armée entière dans la ville.

**Adaptation :** garder séparés pression diplomatique (tribut, accords), pression territoriale (routes, patrouilles), information (ce que les habitants savent) et menace locale (enceinte, garde). Les missions peuvent être reportées, changées, perdues ou abandonnées. Les Brûleurs doivent exister même lorsque le joueur reste longtemps dans son bastion. Les réactions doivent dépendre de leur pouvoir et de l'histoire des relations, et pas seulement d'un compteur de jours.

## 5. Construction et économie des camps

`haven_rules.gd` définit 16 types de construction, niveaux, coûts, travail, prérequis, fonctions. Ce modèle est une base de système de bâtiments (catalogue déclaratif).

| Groupe | Types existants |
|---|---|
| Survie | Abris, foyer commun, citerne filtrante, réserves, couvées d'insectes, jardin de racines, séchoir. |
| Services | Atelier, infirmerie, forge, maison commune. |
| Défense | Palissade, tour de guet, murs et portes, sortie dissimulée. |
| Contacts | Relais des passeurs. |

Les coûts d'un niveau sont dérivés d'une base et exigent du travail ; les conditions et productions sont documentées. La citerne fournit de l'eau, les couvées des insectes, le jardin consomme de l'eau pour fournir des racines, les réserves ralentissent la dégradation. `camp_system.gd` centralise files de construction et stockage local. Le jeu conserve les stocks d'un camp lorsque le groupe repart.

**Adaptation :** utiliser cette logique pour les agrandissements et ateliers urbains. Un bâtiment n'est pas achevé parce que le joueur a cliqué : matériaux livrés et travailleurs disponibles. Les bâtiments doivent avoir des coûts d'entretien, d'accès et de fonctionnement. Ne pas importer les rendements par phase (calibrés pour un petit groupe) à l'échelle d'un bastion.

## 6. Personnes, besoins et temps

Le code des groupes prévoit autonomie de choix, travail, repos, alimentation, équipements, traits, blessures et maladies. Le jeu distingue inventaire partagé, inventaire personnel, nourriture vieillissante, qualité et risque de maladie, encombrement. `game_state.gd:1072` fait avancer la qualité des vivres ; `:1238` résout la survie des PNJ ; `:1359` traite l'usage autonome des ressources ; `:2079` traite les dangers persistants sur les objets.

`campaign.gd:351–437` illustre une orchestration par phase de tous les groupes, avec survie, construction, social, patrouilles, événements, sauvegarde automatique. C'est une bonne inspiration pour un tick logique. L'autonomie actuelle des membres d'un groupe ne vaut pas démonstration d'une ville complète à 180 agents ; il faut la reconstruire en fonction du contrat de gouvernance indirecte.

## 7. Événements, fin et sauvegarde

Haven propose des rencontres contextuelles et différées, des interlocuteurs et résultats conditionnels. Ses chemins de fin comprennent atteindre le Havre avec indices et survivants réunis, ou défendre son propre refuge jusqu'à devenir bastion. Le code `campaign.gd:581–655` montre ces deux orientations. Beyond Survival pourrait conserver la fondation d'un bastion comme scénario et le Havre comme quête lointaine ; éviter que tout le jeu ne se réduise à un unique objectif obligatoire.

Sauvegardes et sérialisation des groupes (`campaign.gd:746+`, schéma 1) donnent des exemples de persistance et validation. Nouveau schéma nécessaire pour le Conseil, les ménages, les stocks publics et privés et les missions autonomes. Le test `tests/test_campaign.gd` est à exécuter dans un environnement Godot avant extraction de modules réutilisables.

## 8. Verdict

Priorité haute : carte hexagonale et visuels admissibles, données de biomes/ressources, catalogue de métiers/compétences à harmoniser, factions, contrats, patrouilles, règles de construction et vieillissement de vivres. Priorité moyenne : événements, santé, autonomie, objets, sauvegarde (réécriture des interfaces). À ne pas porter tel quel : singleton massif, contrôle des groupes, basculement du groupe actif, seuils et progression du convoi, UI ancienne, fin unique, nombres de phases et limites de groupe. La base Godot rend la **réutilisation de certaines fonctions isolées** plus plausible que depuis SugarCube, sans justifier un fork intégral de Haven.

---

# 04 — Ancien Beyond Survival : patrimoine récupérable

> **Note v0.2 :** audit v0.1 conservé. Les constats de sources restent valables dans leurs limites ; les recommandations de gameplay sont historiques et doivent être lues avec les documents 05 à 08.

**Références :** archive `SOUPIR_Beyond_Survival_v0.0.23.zip`, `SOUPIR_Beyond_Survival_Contexte_v0.5.md`, `SOUPIR_Vert_Acier_v0.0.31_Streaming_Secteurs.zip`. La v0.0.23 (87 entrées) contient la scène, des scripts et registres de placement, des captures et résultats ; elle dépend de ressources locales. Le correctif v0.0.31 (20 entrées) est partiel et exige la base 0.0.30h/i. Nous n'avons pas une copie autonome certifiée du dernier projet installé. Aucune scène 3D n'a été exécutée ici.

## 1. Ce qui a réellement été construit

Selon `RAPPORT_VILLE_023.md` : 101 placements manuels préservés, 91 références avec gabarits calibrés, 13 groupes de lieux, 58 travées de muraille (dont trois tours et une porte), 78 nouvelles instances de 49 références, graphe intérieur et tests de parcours. Le registre `QUARTIERS.csv` contient les coordonnées, destinations et quantités de décor. Le rapport distingue les fonctions urbaines envisagées et les simples marqueurs de circulation. Ne pas présenter ces marqueurs comme un simulateur économique déjà opérationnel.

### Urbanisme à transmettre à la 2D

- Pôle logistique : porte/caserne → cour des expéditions → entrepôts, proche de la forge ; marché plus éloigné. Cette organisation offre des trajets et des coûts de manutention intéressants.
- Manufacture du mycélium : cuves rondes, plus basses et compactes ; manufacture d'insectes : structures hautes et massives. Silhouettes distinctes, immédiatement lisibles dans une petite vignette isométrique.
- Quartier bas : dense, irrégulier, réparé, caravanes, toiles et matériaux récupérés. Quartier haut : vieux bâtiments civils en pierre/brique/enduit, villas et cours relativement mieux entretenues. Pas de base médiévale ou d'architecture moderne neuve.
- Conseil et Maison des assemblées : architecture civile réemployée, repères identifiables, la Maison des assemblées n'est pas nécessairement une église de religion unique.
- Infirmerie, restaurant et marché : zones d'attente et d'activité. Chaque bâtiment doit être reconnaissable sans devoir lire son nom.
- Enceinte : silhouette continue, portes et tours ; les véhicules et l'outillage rendent le monde industriel post-catastrophe. Le rendu peut représenter les murs en sprites modulaires, sans reproduire leurs maillages ni collisions.

L'ancienne scène de Vert-d'Acier est une référence spatiale, pas un plan à recoder à l'échelle métrique. Si le nouveau bastion est différent, ce patrimoine peut être une famille architecturale commune et un scénario de ville existante.

## 2. Bibliothèque artistique

| Famille | Usage possible en 2D | Condition |
|---|---|---|
| Oleg Ushenok Post Apocalypse Kitbash et Workshop | Silhouettes industrielles, forge, ateliers, habitat bas, portes, outils. | Vérifier actifs locaux et droits de rendu intégré. Le dossier v0.5 documente 45 ensembles et 1 314 accessoires, pas tous utilisés. |
| Vestiges Blendkit sélectionnés manuellement | Habitat haut, Conseil, institutions, maisons anciennes et commerces. | Respecter la sélection, la patine et les licences individuelles ; éviter les achats supplémentaires. |
| Tarp Pack et conduites industrielles | Bâches, raccords, seuils, cuves, auvents. | Utiliser pour sprites et variations, non des dizaines de maillages au runtime. |
| Ressources médicales et mobilier | Infirmerie, restaurant, marché, ateliers et objets. | Attributions et redistribution selon licence ; ne pas supposer que tous les packs sont disponibles. |
| Poly Haven / ambientCG / matières existantes | Textures de pierre, rouille, bois, métal et accessoires ; éclairage pré-rendu. | Vérifier les fichiers, dérivés et licences ; tenir un registre. |
| Portraits et personnages | Portraits et petits sprites si autorisés, vêtements et silhouettes distinctes. | Pas besoin de squelettes 3D dans le jeu ; licences et droits d'usage des portraits à confirmer. |
| Sons de The Bastion | Ambiance, lieux, Bourdon, vents et activités. | Relire `ATTRIBUTIONS-AUDIO.md`, `PROVENANCE-AUDIO.md` ; chaque son doit garder attribution et conditions. |

Certaines ressources Blendkit ou CGTrader portent des restrictions NoAI. Un rendu local manuel n'est pas automatiquement interdit, mais ne pas envoyer une ressource à un système d'IA ou la redistribuer sans vérifier les conditions exactes. Les ressources achetées restent dans leur bibliothèque locale ; le dossier de fondation ne redistribue ni modèles ni textures. Les sources maîtres et fichiers de production peuvent être conservés séparément ; le jeu ne reçoit que les sprites finaux nécessaires.

## 3. Les coûts techniques de la 3D que nous évitons

Le rapport v0.0.23 indique, sur RTX 2080 SUPER et des cadrages courts, une amélioration à 128 habitants de 10,12 à 51,44 FPS en moyenne, mais un pic vidéo déclaré d'environ 6 855 Mio après intervention et un chargement passé de 58,7 à 65,3 s. Ces chiffres proviennent du rapport, pas d'un nouveau benchmark. La v0.0.31 introduit streaming par secteurs de 20 m, préchargement, caches et solutions de repli ; son README indique expressément qu'il n'a pas été testé dans Godot et qu'aucun gain chiffré n'est garanti. Le coût provient du nombre de ressources et textures, des collisions, de la navigation, du chargement et du rendu. Une caméra 3D haute n'aurait pas éliminé ces coûts.

**Décision :** ne pas porter `city.gd`, le contrôleur du joueur, les caméras 3D, l'enceinte physique, les collisions, les shaders 3D, le streaming de scènes et les optimisations de texture GPU comme dépendances du nouveau jeu. Conserver les enseignements et les gabarits de composition. La 2D exigera néanmoins tri de profondeur, masques d'occlusion, sprites animés, navigation et budgets de texture ; elle n'est pas gratuite.

## 4. Méthode graphique proposée, à tester après le gameplay

1. Définir un angle isométrique fixe, une taille de tuile et une lumière commune, puis tester une petite rue. Éviter la multiplication des orientations de sprites avant validation.
2. Fabriquer quelques bâtiments à partir de dessins 2D ou rendus hors ligne autorisés (Blender local facultatif), en conservant une silhouette reconnaissable, le point de contact au sol, les ombres et l'emprise.
3. Export PNG transparents, optimiser dimensions et atlas. Tester la lisibilité à taille réelle. Séparer ombres et éléments occultants si nécessaire.
4. Personnages : sprites simples (quelques directions et cycles marche/travail), couleurs de vêtements et postures, sélection par indicateur. Les habitants hors champ ou à l'intérieur d'un bâtiment restent simulés.
5. Tester une scène avec 20 puis 180 représentations avant d'étendre le catalogue. Le prototype jouable doit fonctionner avec des rectangles et sprites provisoires.

**Budget de départ proposé :** 5 bâtiments-types fonctionnels, quelques variantes de sol/mur, 1 jeu de sprites d'habitants, 1 porte, pas de commande d'assets. Puis reprendre les 13 fonctions et les variations de décor. La fidélité de la ville proviendra d'abord de la fonction et de la composition, non du nombre d'accessoires.

## 5. Fichiers utiles à préserver

| Fichier / ressource | Valeur |
|---|---|
| `Vert_Acier_Editable.tscn` + sauvegarde | Plan manuel et positions relatives ; garder en lecture seule. |
| `Registres_023/QUARTIERS.csv`, `ASSEMBLAGES.csv`, `ASSET_USAGE_AUDIT_023.csv`, `ENCEINTE.csv` | Inventaires et structure urbaine, correspondance avec bâtiments et ressources. |
| `edition/compositions_023.json`, `gabarits_ville_023.json`, `matieres_ville_023.json` | Catalogue de composition, dimensions, références de matière. |
| `RAPPORT_VILLE_023.md`, `POINT_DE_REPRISE_023.md`, `Tests/*.csv` | Historique, limitations, preuves et benchmarks. |
| Contexte v0.5 et catalogue de ressources | État des packs, décisions manuelles et attributions ; la hiérarchie des références et la 3D temps réel sont désormais obsolètes. |
| Correctif v0.0.31 | Documentation d'une impasse de coût/complexité. À garder comme historique, ne pas intégrer au runtime 2D. |

Ce dossier n'ordonne aucune suppression de fichiers. On pourra décider de conserver seulement les documents utiles, les ressources autorisées et les projets originaux nécessaires, après vérification de leur présence et de leur intégrité.

---

# 05 — Concordance des systèmes et arbitrages

Cette synthèse ne distingue pas un canon noble et un canon secondaire. Elle sépare des faits du monde, des conventions de représentation, des règles propres aux campagnes et les propositions nouvelles. Une différence de règles n'est pas forcément une contradiction narrative. Une ancienne note documentaire n'annule pas une décision nouvelle du créateur.

## 1. Systèmes communs : matrice de reprise

| Domaine | Romans | The Bastion | Haven | Ancien Beyond | Nouveau système proposé |
|---|---|---|---|---|---|
| Habitat | Communautés fermées ou ouvertes, abris et refuges | 13 lieux, logements, classes | Camps, abris, bastions | Implantation de 13 groupes | Une ville fonctionnelle, agrandissement possible, bâtiments lisibles |
| Gouvernement | Conseil, chef, anciens, shamane, Saiman | Sept sièges, succession, huit axes, enquêtes | Factions, contrats et allégeance | Maison du Conseil | Votes de personnes réelles, politique intérieure, puissance extérieure |
| Population | Familles et trajectoires | 180 PNJ, occupations, mémoire, opinions | Groupes, traits, autonomie | Marqueurs de circulation | Individus persistants, tâches autonomes, ménages |
| Brûleurs | Tribut, exploitation, commerce, conflit | Liste, demande, révisions, pertes, espoir | Patrouilles, traces, contrats, factions | Porte, caserne, convois | Pression extérieure multi-dimensionnelle, registre des personnes et événements |
| Besoins | Faim, soif, blessures, chaleur | Besoins et soins | Survie par phase, dégradation | Services implantés | Flux de nourriture/eau, repos, santé, soins et coûts |
| Économie | Ressources, rareté, distribution, exploitation | Jetons, crédit, disponibilité, pseudo-économie | Pièces, prix, troc, stocks | Lieux et trajet logistique | Stocks et monnaie conservés, public/privé, contrats et prix |
| Extérieur | Expéditions, ruines, biomes | Cour, missions, équipes, scènes | Hexagones, groupes, ressources, dangers | Porte et cour | Carte régionale, missions indirectes, rapports, découverte |
| Écologie | Réseau vivant et créatures | Registre, contexte, menaces | Biomes, dangers, pertes de matériel | Atmosphère et décor | Registre partagé, événements environnementaux, conséquences |
| Religion | Cercle, Humus, shamane | Quatre assemblées et cellule clandestine | Assemblées libres, factions | Maison des assemblées | Convictions, associations, légitimité, droits et tensions |
| Crime | Coercition et abus de pouvoir | Pègre, dette, recel, enquêtes | Risques, rencontres et marchés | Quartiers contrastés | Économie informelle, corruption, justice et recours |
| Culture | Récits, chants, gestes, mémoire | Artistes, livres, gramophone, chroniques | Journal, récits | Ateliers et places | Culture, deuil, cohésion, information et archives |

## 2. Contradictions, nuances et points ouverts

| ID | Différence constatée | Décision proposée / statut |
|---|---|---|
| C01 | Les anciens documents de concordance séparaient « novelCanon » et « gameOriginal » ; l'utilisateur a expressément refusé une hiérarchie. | **Validé :** un univers, sources égales. Garder les références et la distinction fait/croyance/incertitude ; neutraliser les anciens statuts de priorité dans les nouveaux outils. Ne pas modifier le code des jeux historiques. |
| C02 | Vert-d'Acier est un lieu nommé des romans et de la scène 3D. The Bastion génère un nom parmi 20 ; Haven a des hubs de faction et des profils. | Il s'agit de lieux/campagnes potentiellement distincts, pas nécessairement d'une contradiction. Choisir l'identité et l'époque du bastion de Beyond avant de réutiliser les personnages. |
| C03 | Ancienne note politique : « mandat de 90 jours ». Source v0.3.72 : `COUNCIL_REVIEW_DAYS = 90`, siège conservé jusqu'à vacance. | Correction factuelle : revue, non expiration. Pour le nouveau jeu, la cadence et les procédures d’élection restent à définir ; elles dépendent du régime. |
| C04 | Les sept sièges du Bastion coexistent avec les anciens de Vert-d'Acier, le Cercle et la shamane. | Pas de contradiction : les gouvernements varient. Ne pas imposer sept conseillers à tous les bastions. |
| C05 | Le précédent principe d'absence de fruits/légumes ordinaires au marché est trop absolu si généralisé. T3 montre un potager protégé, racines, tubercules, salades ; Haven propose jardin de racines. | Maintenir Rondes et insectes comme nourriture centrale des bastions. L'agriculture exceptionnelle existe dans des milieux protégés et peut être contaminée. À valider : disponibilité des semences et possibilité de culture en ville. Aucun étal de fruits modernes par défaut. |
| C06 | Eau de mycélium ressemble lexicalement à une ressource d'eau ; le registre indique substance psychoactive et médicinale, non potable. | Deux identifiants distincts et chaînes distinctes. Consommer cette substance ne remplace jamais l'hydratation. |
| C07 | La Mange-Douce est un prédateur et non le même produit que les substances du Bastion ; Mort Blanche et mycélium, Humus Blanc et mycélium peuvent être confondus. | Identifiants biologiques stables ; Humus Blanc = interprétation/vocabulaire lié au réseau ; Mort Blanche = manifestation. Le degré de connaissance des personnages reste limité. |
| C08 | Fleurs de verre et Verriers partagent une image lexicale. Haven ne fixe pas leur équivalence. | Deux entrées distinctes jusqu'à confirmation. Idem pour les créatures simplement nommées : ne pas inventer d'anatomie ou de conduite certaine. |
| C09 | Les tributs et listes du Bastion sont encadrés par des quotas démographiques ; les romans et Haven permettent de véritables pertes et campagnes. | Éviter la compensation automatique magique : si un départ vide un ménage, les conséquences persistent. Événements migratoires et naissances ont des causes. Les quotas historiques servent de paramètres de départ, pas de garantie. |
| C10 | Les monnaies de The Bastion et de Haven portent des identifiants/libellés différents (`tokens`/jetons, `pieces`/pièces selon le contexte). | Garder les monnaies sources en catalogue ; monnaie publique initiale du joueur : jeton, proposition. Vérifier si les monnaies régionales sont fongibles, troc ou conversion. Aucun taux inventé. |
| C11 | Une déclaration d'allégeance est permanente dans Haven ; la politique du Conseil est dynamique dans The Bastion. | Convention de campagne différente. Dans Beyond, engagements mémorisés et coûteux à rompre ; le joueur peut changer de politique sauf pacte ou fait qui l'empêche. |
| C12 | Le calendrier de The Bastion repose sur les minutes et semaines ; Haven sur phases de groupe et jours. | Adopter un calendrier unique interne et convertir les anciennes durées de façon explicite. Les phases et valeurs anciennes ne se cumulent pas avec les nouveaux ticks. |
| C13 | Inventaires et besoins individuels déjà simulés dans les deux jeux, à deux échelles ; risque de deux producteurs du même stock. | Un seul grand livre de ressources. Les événements produisent des transactions, les rapports lisent ces transactions. Aucune ressource créée en double lors d'une livraison. |
| C14 | Les métiers, talents, objets et recipes des deux jeux ne partagent pas nécessairement les mêmes noms, échelles et catégories. | Table d'identifiants avec alias, source et décision. Ne pas fusionner automatiquement un apprenti avec un métier ou un objet avec une ressource. Conserver données brutes en référence avant rééquilibrage. |
| C15 | Haven commence en petite expédition adulte et fixe cinq groupes de huit personnes ; The Bastion est une population de 180 de tous âges. | Ce sont des périmètres ludiques distincts. Nouveau jeu : ménages complets, équipes externes limitables sans plafonner la population à 40. |
| C16 | Les PNJ de The Bastion possèdent des histoires et les personnages des romans ont des trajectoires nommées. | Aucun personnage littéraire ne doit être généré en double, ressuscité ou intégré à une date incompatible. Garder les personnages uniques et décider de la chronologie. |
| C17 | L'ancien Beyond donne 101 placements et 13 groupes, mais n'a pas simulé leurs 13 économies. | Ne pas assimiler présence graphique à existence fonctionnelle. Une scène 2D peut être plus petite et conserver la fonction du lieu. |
| C18 | Ancien projet : avatar, caméra libre, streaming 3D. Nouveau projet : gestion indirecte 2D. | **Validé :** rupture d'architecture. Ne réutiliser que données, compositions, références, sprites et sons autorisés. |
| C19 | Menace extérieure, légitimité, espoir, crainte et soutien politique sont parfois résumés par une seule jauge. | Pas de score unique omnipotent. Distinguer besoins, confiance et obéissance ; agréger à l'interface sans créer une seconde source de vérité. |
| C20 | Plusieurs religions ou associations peuvent employer un vocabulaire commun mais avoir des pratiques différentes. | Les associations sont locales et les croyances individuelles ; ne pas assimiler Maison des assemblées, Assemblées libres, Cercle et théocratie. |

## 3. Arbitrages de conception v0.2

| Sujet | Décision actuelle | Statut |
|---|---|---|
| Point de départ | Bastion existant, taille variable et conditions de scénario. | Validé ; nom et chronologie ouverts |
| Dirigeant | Personne mortelle, background choisi librement parmi les options débloquées ; mort ou perte de pouvoir = défaite. | Validé |
| Succession | Remplacement des conseillers, mais jamais de succession jouable du dirigeant. | Validé |
| Politique | Événements conditionnels, factions autonomes, élections selon le régime, annulation possible. | Validé ; procédure institutionnelle à préciser |
| Population | Tous les habitants ont des données individuelles, fiches sans images ; pas d'omniscience. | Validé ; profondeur et performance à mesurer |
| Recrutement | Budget maximal, coùt individuel variable, préférence de qualification, effectif maximal optionnel. | Validé ; formule et barèmes proposés uniquement |
| Expansion | Secteurs prédéfinis en parcelles, défrichage et sécurisation, enceinte, construction. | Validé |
| Autonomie | Organisations peuvent proposer, construire et parfois agir sans permission ; emplacement et règlementation selon les lois. | Validé |
| Ressources | Environ quinze catégories ; liste v0.2 de seize avec insectes. | Direction validée ; unités et recettes ouvertes |
| Recherche | Financement ciblé, fouilles, inventions organiques, soutien des factions. | Validé |
| Bàtiments | Niveaux, technologies et ressources ; demandes de faction avec délais. | Validé |
| Temps | Heures/jours simulés et pause/vitesses ; pas de limite arbitraire d'actions de gestion. | Validé ; durée réelle et vitesse ouvertes |
| Extérieur | Découvrir, commercer, piller, diplomatie ; Brûleurs dominants puis affranchissement possible. | Validé ; occupation territoriale non exigée |
| Vues | Monde connu, bastion stratégique, bastion vivant en 2D ; génération semi-procédurale. | Validé pour l'instant |
| Progression | Scénarios à objectifs et bac à sable ; contenus débloqués entre les parties. | Validé |
| Difficulté | Paramêtres de départ et pressions, pas uniquement multiplicateurs. | Validé ; niveaux et valeurs ouverts |

Le registre `08_Decisions_et_questions.md` fait foi pour le niveau de validation des propositions. Les règles propres à une ancienne campagne ne sont pas des obligations du nouveau jeu.
## 4. Gouvernance de la connaissance

Le registre commun devrait comporter `id`, `labels`, `definition`, `source_refs[]`, `nature` (fait, observation, croyance, inconnu, proposition), `variants_locales[]`, `relations[]`, `mechanics_by_game[]`, `validation`. Les anciennes sources doivent rester accessibles. Les identifiants et paramètres sources peuvent être conservés pour référence mais toute nouvelle valeur est versionnée. Les contradictions nouvelles reçoivent un identifiant Cxx, une preuve, une option de résolution et une décision explicite ; ne jamais corriger les jeux historiques en silence.

---

# 06 — SOUPIR: Beyond Survival
## Manifeste fondateur v0.2

**Survivre ne suffit pas. Encore faut-il savoir quelle société nous voulons construire, et combien de temps elle nous laissera la gouverner.**

### La vision

Beyond Survival est un jeu de gestion politique, économique et de survie en 2D isométrique dans l'univers unique de SOUPIR. Le joueur incarne le dirigeant mortel du Conseil d'un bastion existant. Il dirige, propose, négocie, finance, incite, règlemente et parfois contraint, mais ne commande pas directement les déplacements de ses habitants. Il doit accomplir l'objectif de son scénario tout en restant vivant et au pouvoir. En cas de mort ou de perte effective de l'autorité, la partie s'achève. Le bac à sable permet de tenter de survivre longtemps ou de s'affranchir des Brûleurs et de les vaincre.

Le bastion n'est pas une toile vierge. Il a déjà des habitations, des institutions, des stocks, des pouvoirs concurrents, des convictions, des inégalités et des obligations extérieures. Sa taille, son organisation et son environnement peuvent varier. Les Brûleurs dominent au départ ; cette domination peut faire l'objet de compromis, de commerce, de résistance et d'émancipation. Ils ne constituent pas une vague de monstres arbitraire.

### Les engagements

**1. Un monde, plusieurs œuvres.** Les trois romans, The Bastion, In Search of Haven et les anciens Beyond Survival sont constitutifs de SOUPIR. La provenance est un moyen de retrouver une information, non de hiérarchiser sa légitimité. Les contradictions se résolvent avec le créateur. Cendre, mycélium, Bourdon, Rondes, Brûleurs et croyances ont leur place.

**2. Des habitants autonomes.** Chaque habitant possède une fiche individuelle de données : travail, compétences, besoins, convictions, satisfaction, santé, argent et activité. Les statistiques agrégées découlent de ces individus. Pas de portrait individuel requis ; les animations urbaines restent simples. Certaines informations demeurent inconnues au joueur.

**3. Un dirigeant avec un passé.** Le joueur choisit librement parmi ses backgrounds disponibles, même si ce choix complique son scénario. Les compétences ordinaires peuvent n'offrir que de modestes avantages ; les privilèges importants peuvent engendrer des obligations et des contreparties. Les passés exceptionnels ouvrent des histoires spécifiques. Certains se débloquent entre les parties, y compris après certaines défaites. Pas de progression qui rend automatiquement chaque partie plus facile.

**4. Le pouvoir est disputé.** Les classes sociales, les religions (quatre publiques et une cachée), la pègre, la garde, les intellectuels, les marchands et d'autres groupes se partagent la richesse, la force et l'influence. Leurs intérêts se croisent. L'adhésion au dirigeant, aux institutions et la satisfaction matérielle ne sont pas synonymes. La composition du Conseil change selon les pertes et les rapports de force. Les élections peuvent être maintenues ou annulées selon le régime, avec conséquences politiques contextuelles.

**5. Une politique de choix gris.** Les événements ouvrent des dilemmes, avec choix et suites conditionnels. Travail des enfants, rationnement, justice, état militaire, religion, propriété, corruption ou collaboration avec les Brûleurs transforment concrètement les besoins, les risques, les relations et la production. Il n'y a pas de karma universel. Les abus et leurs conséquences sont traités avec sérieux ; aucune sexualisation des mineurs et travail du sexe uniquement adulte.

**6. Des missions, non des unités commandées.** Le dirigeant fixe des objectifs, des budgets et des préférences de qualification. Les personnes choisissent de candidater en fonction de leurs capacités, attentes, risques et besoins. Une équipe nombreuse et peu qualifiée coûte moins par personne et peut échouer ou subir des pertes. Les expéditions et l'armée partagent ce principe. Le budget n'est pas forcément dépensé entièrement.

**7. Une économie matérielle.** Une ration consommée disparaît. Un salaire est un transfert. Les stocks publics et privés sont distincts. Seize catégories de ressources sont envisagées, dont les insectes, et le dirigeant peut règler salaires, taxes, prix et rations dans les limites du régime. Les habitants et organisations peuvent agir économiquement sans lui.

**8. Un espace rare.** Les secteurs ont un nombre de parcelles constructibles. Agrandir nécessite de préparer et sécuriser le secteur puis de l'intégrer aux murailles. Chaque parcelle peut accueillir des logements ou une infrastructure. Les organisations proposent ou construisent leurs propres projets selon leur autonomie légale et de fait. Un bàtiment peut changer de niveau grâce aux technologies et ressources. Une faction peut exiger la réalisation d'un projet débloqué dans un délai donné.

**9. Un progrès pluriel.** La recherche financée, les découvertes des expéditions, les innovations organiques de la population et les investissements dans les factions ouvrent différentes possibilités. Débloquer une technologie n'est pas construire gratuitement le bàtiment correspondant. Chaque orientation peut mener à des développements particuliers.

**10. Des histoires rejouables.** Un pool d'événements aléatoires et conditionnels exploite l'état du bastion, ses décisions et son histoire. Certains événements ouvrent de nouvelles branches, d'autres ont des échéances de scénario. Chaque partie a des objectifs mesurables : survie, richesse, régime, religion, pègre, préparation ou confrontation aux Brûleurs. La mort ou la destitution termine la partie, sans succession jouable.

**11. Un monde observable.** Trois vues cohérentes : carte du monde connu, bastion stratégique (secteurs et informations), bastion rapproché vivant. La 2D isométrique prévaut ; les graphismes ne déterminent jamais la simulation. La génération semi-procédurale assemble des secteurs et leurs parcelles compatibles, au lieu de reconstruire une ville 3D.

**12. Une ambition réalisable.** Les actions de construction et les missions ne sont pas limitées par des points d'action quotidiens arbitraires. Le temps simulé, les matériaux, les finances, les volontaires, l'espace et les institutions sont les limites. La difficulté modifie la situation et les pressions. Un premier scénario testable précéde l'expansion du catalogue, des graphismes et de la complexité.

### Les inspirations et leur fonction

Majesty : recrutement indirect. Frostpunk : survie et dilemmes. Republic: The Revolution : influence et réseaux. Tropico : régime, élections et dirigeant. Norland : pouvoir supérieur dont on peut s'affranchir. Kairosoft : lisibilité et activité quotidienne. Fallout : représentation 2D et monde hostile. Rebel Inc : autonomie des initiatives, sans transposer automatiquement son modéle de financement. The Bastion et Haven : systèmes et univers existants.

**Statut :** orientations consolidées. Le lieu initial exact, les règles de vote, les coûts, la durée réelle d'une session, le catalogue de contenus, l'équilibrage et le moteur restent à préciser. Aucun lancement de programmation n'est autorisé par ce document.

---

# 07 — Gameplay et architecture de référence v0.2

**Statut :** règles de conception validées dans leur principe, spécification fonctionnelle proposée dans leurs détails. Aucun code du nouveau jeu n'est implémenté. Les nombres sont des exemples, non des valeurs équilibrées. Le moteur et les choix d'architecture viennent après le gameplay.

## PARTIE A — Gameplay

### 1. Boucle, joueur et scénarios

Le joueur prend la tête d'un bastion existant (même s'il vient d'être fondé). Son objectif permanent : rester vivant et au pouvoir. Son objectif de scénario : remplir les conditions annoncées. Une perte effective du pouvoir (défaite électorale, destitution, révolution, coup d'État), la mort du dirigeant ou la destruction du bastion termine la partie. Il n'y a pas de mode de reprise du pouvoir ou de succession jouable. Une tentative de destitution avortée ne suffit pas à elle seule à déclencher une défaite.

Boucle : observer les besoins, les stocks et les rapports -> consulter le Conseil si utile -> lancer des constructions, règler l'économie, financer des recherches, négocier, publier des missions -> laisser le temps s'écouler -> réagir aux conséquences et aux événements -> atteindre l'objectif ou perdre. Le temps, l'argent, les parcelles, les matériaux, les travailleurs et les institutions limitent les actions ; pas de nombre quotidien arbitraire de constructions ou de missions.

| Scénario (titre de travail) | Objectif possible, à calibrer |
|---|---|
| La Guerre annoncée | Préparer puis survivre à une invasion des Brûleurs à échéance connue |
| Les Jours de cendre | Survivre pendant une durée déterminée |
| L'Àge des marchands | Accumuler une richesse mesurable pour la ville, non pour le seul dirigeant |
| Tous pour un | Créer une société collectiviste fonctionnelle |
| Le Conseil des ombres | Créer un empire mafieux |
| La Foi nouvelle | Construire un grand temple ou une cathédrale ; objectifs religieux à définir |
| Le Dernier Tribut | Se libérer des Brûleurs |
| Les Affamés | Sortir d'une famine et retrouver une situation viable |
| Bac à sable | Survie maximale ou vaincre les Brûleurs, objectif libre possible |

Proposition : un scénario est un jeu de données : carte/graine, taille et composition initiales, stocks, relations, institutions, lois, menace, objectifs, délais, événements spécifiques, défaite, déblocages. Les conditions de victoire doivent être mesurables, non moralisantes, et clairement présentées. Ne pas imposer des parties multigénérationnelles. La durée réelle reste à fixer ; les jours simulés n'ont pas la durée de jours réels.

### 2. Création et progression du dirigeant

Identité, àge, origine, passé professionnel, traits et croyances constituent les pistes de personnalisation. Le choix du background disponible est libre dans chaque scénario, même contre-productif. Le joueur peut vieillir, tomber malade, subir des menaces ; la mort est définitive pour cette partie. Le patrimoine privé du dirigeant est distinct du trésor.

| Background | Exemple d'effet | Contrepartie |
|---|---|---|
| Cueilleur de Rondes | +5 % rendement et sécurité de collecte | Aucune |
| Explorateur | Bonus modeste de découverte | Aucune |
| Artisan | Bonus modeste de productivité | Aucune |
| Ancien conseiller | Bonus modeste administratif | Aucune |
| Lieutenant de la pègre | +15 % de relation initiale (unité à fixer) | Attentes et dégradation accrue si refus des demandes |
| Ancien esclave des Brûleurs | Connaissances et relations spécifiques | Chaînes narratives particuliéres, pas de malus obligatoire |
| Dignitaire religieux | Influence et accès à des développements | Attentes du culte, selon passé |

Les chiffres sont des exemples du créateur et de la conception, non des barèmes finaux. Les passés ordinaires ont des bonus seuls, modestes. Les avantages importants peuvent impliquer des obligations. Les backgrounds exceptionnels doivent surtout modifier le récit et non la puissance. Un refus d'une demande reste possible. Des traits évolutifs, points de création et surnoms historiques sont des propositions, non des exigences.

Des contenus (backgrounds, événements, scénarios et encyclopédie) peuvent être débloqués par des accomplissements ou des défaites. Exemple : survivre à une situation de domination, explorer des sites, découvrir un culte caché. Les conditions exactes sont ouvertes. Le profil de progression est distinct des sauvegardes de partie : aucun stock, argent ou pouvoir n'est automatiquement transféré à la partie suivante.

### 3. Population : individus sans portraits

Chaque habitant a un identifiant persistant et des données individuelles. La population initiale varie selon le bastion ; ne pas imposer 180 habitants à toutes les parties. Les agrégats sont calculés à partir des personnes (emploi, àge, quartier, qualification, opinion, religion connue, besoins). Il n'est pas nécessaire de construire un RPG personnel pour chaque habitant.

Champs proposés : nom, àge, logement/foyer, profession, qualification par domaine, santé, fatigue, patrimoine/revenus, activité actuelle, besoins et satisfaction, convictions politiques, confiance, appartenance et quelques relations/mémoires significatives. Les besoins incluent alimentation, eau, logement, santé, sécurité, travail, loisirs, spiritualité, éducation, libertés et richesse. L'importance de chacun varie selon la personne et sa situation. Distinguer besoin matériel, satisfaction subjective, soutien au dirigeant et adhésion au régime.

Fiches uniquement de données ; pas de portraits individuels, même pour les fiches courantes de dirigeants/conseillers par défaut. Les sprites génériques servent à l'animation. Un générateur de portraits hors ligne par couches 2D reste une option de finition, non une exigence ni un service d'IA.

L'autonomie combine les urgences, les horaires de travail, les obligations, les occasions de dépense, le risque, le besoin d'argent, les préférences, la compétence et le temps disponible. Les agents décident à des intervalles logiques ; aucun calcul exhaustif à chaque image. Un mort ne travaille plus, un absent n'occupe pas un poste local. Les migrations, naissances, vieillissement, éducation et apprentissage sont possibles ; pas d'obligation de suivre plusieurs générations dans une partie. Les conséquences démographiques et la perte d'un enfant restent importantes même sur un horizon court.

### 4. Pouvoirs, factions et institutions

Le bastion comporte des groupes qui se recoupent : quartiers bas nombreux, quartiers hauts riches, travailleurs, intellectuels, marchands, garde, pègre souterraine, quatre religions publiques et une cachée. Une appartenance ne détermine pas toutes les autres. Le soutien n'est pas un bloc uniforme. Le créateur veut que le joueur puisse satisfaire les pouvoirs en place ou convaincre et mobiliser une autre base de soutien. Des personnalités influentes et des alliances ouvrent des actions et événements.

Cinq dimensions de pouvoir proposées : légitimité, influence, richesse, force, information. Les grandeurs sociales doivent être des effets de la simulation, pas une seconde monnaie abstraite qui double les données. La popularité, l'adhésion au régime, les conditions de vie, la crainte et le ressentiment peuvent diverger. Les intellectuels peuvent mal accepter la suppression des élections même sous un dirigeant populaire ; aucune réaction n'est universelle ou automatique. Les groupes peuvent former des coalitions, faire gréve, protester, refuser une décision, comploter ou se révolter. Les conséquences se basent sur leurs intérêts, convictions, moyens et histoire.

**Conseil.** Sept sièges constituent le modéle de référence de The Bastion, pas une obligation pour tous les scénarios. Les conseillers initiaux sont tirés aléatoirement ; proposer une option de sélection manuelle au départ (modalité non arrétée). Les conseillers sont des habitants réels, non des représentants anonymes figés. Une vacance (mort, mission, vieillesse, assassinat dans le jeu) permet un remplacement tiré au sort parmi les candidats éligibles, pondéré par la démographie et l'influence politique du moment. Exemple : un bastion ouvrier a plus de candidats ouvriers, une pègre dominante plus de chances de placer ses alliés. Une perte ne garantit jamais un remplaçant favorable. Les règles de remplacement sans mort, de nomination ou de vote restent ouvertes ; ne pas simuler de succession du dirigeant.

Le joueur peut demander des avis sur crises, lois, factions et Brûleurs. Les conseillers peuvent avoir des informations imparfaites, divergentes ou cachées. Les grandes décisions viennent surtout des événements ; les paramêtres économiques et missions restent accessibles sans points d'action quotidiens. Les votes et prérogatives dépendent des lois ; seuil, quorum, choix unilatéraux et recours sont à préciser. Les élections peuvent être acceptées, annulées ou rétablies si le régime le permet. Annuler une élection n'annule pas la contestation. Perdre effectivement le poste est une défaite.

Axes hérités de The Bastion : justice, réserves, commerce, frontières, Brûleurs, travail, expéditions, contrebande. Extensions : liberté des cultes, régime de propriété, soins, éducation, état militaire, travail du sexe adulte. Un changement de loi doit affecter la simulation, les moyens disponibles et l'application réelle ; pas seulement un bonus/malus. Dilemme proposé par le créateur : collecte des Rondes par des enfants, plus légers et plus nombreux, avantage contextuel fictif, mais exposition au danger, décès, deuil, impopularité, perte d'éducation et de future main-d'œuvre. Ne pas réduire ces conséquences à un score moral. Aucun contenu sexuel impliquant des mineurs.

### 5. Économie, ressources et besoins

Catalogue de travail (16 catégories, inventaire exact à valider) : bois, métal, pierre, carburant, nourriture, eau, insectes, mycélium, textiles, médicaments, outils, armes, armures, véhicules, pièces détachées, jetons. La population et les effectifs ne sont pas des stocks consommables. Les Rondes et insectes sont des sources de nourriture, mais les insectes disposent d'une catégorie distincte avant transformation. Les types d'objets, recettes, unités, qualités et conservation restent à définir ; ne pas ajouter de compteurs sans nécessité.

Stocks publics, privés et en transit distincts. Réservations, achats, salaires, production, pertes et transferts figurent dans un registre commun. Une manufacture d'insectes requiert des ressources, du travail et du temps ; elle peut réduire la dépendance aux collectes. Une scierie transforme le bois, ne le crée pas. Les ateliers dépendent du matériel et des compétences. Maintenir les particularités de SOUPIR ; consulter l'encyclopédie avant d'ajouter un produit banal d'un monde pré-apocalyptique.

Le joueur peut règler salaires, taxes, prix et rations ; la portée des réglages publics/privés dépend du régime. Les habitants travaillent comme salariés, comme indépendants ou sur des missions. Une organisation ou un marchand peut proposer ses propres missions. Les ressources d'une collecte privée n'appartiennent pas d'office au Conseil. Les contrats déterminent qui paie et qui reçoit le butin. Une réquisition modifie les stocks et les relations ; un prix imposé ne crée pas d'offre. Les obligations, services et besoins sont incarnés par des personnes et installations.

### 6. Recrutement des expéditions et de l'armée

**Régle centrale :** budget maximal d'une mission, et non prime uniforme par personne. Le joueur fixe objectif, destination, budget, qualification préférée (tous niveaux, amateurs, confirmés, experts, vétérans) et éventuellement effectif maximal. L'équipe est constituée indirectement. Un amateur peut accepter une somme faible, un vétéran demander davantage. Les prétentions dépendent du risque, de la personne et du domaine de compétence. Les préférences influencent l'attractivité et/ou la sélection réelle : changer la préférence au même budget doit modifier la composition, pas uniquement le libellé.

Distinguer : (1) personnes disponibles et éligibles, (2) candidats, (3) prix demandé par personne, (4) choix/formation de l'équipe, (5) coùt engagé, (6) départ et résolution. La préférence n'est pas une exclusion stricte par défaut ; un filtre strict est une option à discuter. Les détails de l'effectif minimum, de l'attente, des conditions d'annulation et du paiement avant/après retour restent à fixer. Pas de garantie de succès.

Exemple de référence donné par le créateur, budget 120 : préférence vétérans, équipe possible 0 amateur, 1 confirmé, 2 experts, 3 vétérans ; préférence amateurs, vivier possible de 10 amateurs, 5 confirmés, 1 expert, 0 vétéran. Ces deux chiffres de population ne sont pas automatiquement des effectifs effectivement payés. Si la mission est limitée à six personnes et les amateurs privilégiés, elle peut ne coùter qu'environ 70 au lieu de 120.

Exemple de test comptable, barème fictif (pas de prix fixe de production) : six amateurs à 11 chacun = 66 ; un confirmé à 15, deux experts à 18 et trois vétérans à 23 = 120. Le même budget permet donc des compositions et des coùts différents. Sans limite d'effectif, davantage d'amateurs peuvent rejoindre l'équipe tant que leur prix cumulé ne dépasse pas le budget. Le nombre de candidats n'est jamais assimilé au nombre de personnes recrutées.

La mission réserve son budget et ses fournitures, puis engage uniquement le coùt retenu. Le solde redevient disponible selon les règles d'annulation et de départ. L'expédition part, prend du temps et peut ramener ressources, connaissances, blessures ou pertes. Les personnes gagnent en expérience dans leur domaine ; un combattant vétéran n'est pas automatiquement expert en fouilles. Les risques dépendent de la tàche, des effectifs, de la compétence, de l'équipement et du monde. Les militaires et collecteurs sont des personnes autonomes ; pas de RTS tactique ni de minijeu obligatoire. Les batailles peuvent être illustrées sans que le joueur contrôle les unités.

### 7. Monde extérieur et Brûleurs

Carte du monde connu, routes, biomes, sites de Rondes, foréts, montagnes, ruines, bastions, communautés, camps et patrouilles. Les données de Haven et le bestiaire de SOUPIR servent de référence. Les découvertes et rapports peuvent être incomplets et anciens. Découvrir, commercer, piller, négocier et former des alliances sont des actions régionales ; la conquéte/occupation de bastions n'est pas une exigence. Les autres sociétés ont un état et des relations, avec une profondeur adaptée au périmêtre.

Les Brûleurs dominent au départ, avec pression diplomatique, militaire et économique, tribut, listes, contraintes et commerce. Une demande a un interlocuteur, un délai, des options et un historique. Les proches réagissent aux pertes. On peut négocier, collaborer ou tenter de s'affranchir en devenant assez fort. Inspiration Norland : autorité supérieure dont l'émancipation devient possible. Les représailles dépendent du rapport de force, de la diplomatie et de l'histoire ; pas de progression préécrite obligatoire. Leur défaite peut être une condition de victoire en bac à sable ou dans un scénario. Les formes exactes de victoire militaire et d'indépendance restent à spécifier.

### 8. Secteurs, parcelles et construction

Un secteur contient un nombre prédéfini de parcelles constructibles. Le bastion initial occupe au moins un secteur protégé. Les secteurs adjacents peuvent être préparés, nettoyés des dangers, défrichés, puis intégrés à l'enceinte avant de devenir constructibles. Chaque phase coùte du temps, des ressources et/ou des travailleurs. Le terrain peut rester dangereux si l'enceinte n'est pas achevée. Les routes et entrées doivent rester cohérentes. Les murs délimitent la zone protégée ; ne pas débloquer des parcelles par un simple clic sans coùt.

Exemple approuvé dans son principe : secteur initial de trois parcelles ; secteur voisin de quatre. Une parcelle peut héberger un quartier de 25 logements populaires, de cinq logements aisés, ou une installation (restaurant, casino, etc.). Les capacités sont illustratives. Une occupation de parcelle a des coùts d'opportunité politiques et économiques.

Les projets publics sont décidés par le joueur selon ses moyens. Les acteurs privés et organisations peuvent proposer un projet, le financer et le réaliser. Le joueur peut accepter, refuser, exiger un emplacement, imposer des conditions ; en fonction de la liberté accordée et du rapport de force, certaines initiatives peuvent ne demander aucune autorisation. Exemples : casino de la pègre, caserne, lieu de culte, amélioration de la soupe populaire, potence imposée par une organisation coercitive. La réaction dépend de la faction, de la décision et de l'historique, non d'un barème universel. Ce système est inspiré de l'autonomie de Rebel Inc, mais ne transpose pas ses règles de financement.

**Niveaux de bàtiments validés.** L'amélioration dépend des connaissances, ressources, financement, travailleurs et conditions du projet. Propositions de lignées : chapelle -> temple -> cathédrale ; dispensaire -> infirmerie -> hôpital ; atelier -> manufacture -> usine ; tripot -> casino -> casino avancé ; poste de garde -> caserne ; élevage d'insectes -> manufacture. Le catalogue et les noms doivent respecter SOUPIR. Une amélioration peut rester sur la même parcelle si le modéle de bàtiment le permet ; ne pas faire de tout niveau une extension spatiale.

### 9. Recherche et demandes de factions

Quatre voies complémentaires : recherche financée par domaine, découvertes en fouilles/expéditions, innovation organique liée à la population, progrès débloqué par le soutien aux factions. Les domaines possibles incluent industrie, alimentation, médecine, exploration, militaire, société et mycélium. Le joueur peut investir dans une faction pour développer ses installations ou capacités. Un soutien populaire important peut susciter une innovation ; la formule, les compétences et la probabilité sont à calibrer.

Une faction peut débloquer un nouveau bàtiment puis demander au dirigeant de le construire dans un laps de temps maximal. Exemple : un culte acquiert la technologie de la cathédrale, annonce sa demande, le joueur accepte, refuse ou négocie selon les choix disponibles ; si un engagement est pris, le délai et les conditions sont affichés. La construction achevée avant l'échéance peut renforcer la confiance ; une promesse rompue peut la dégrader. Ne pas confondre découverte, autorisation, construction, achèvement et accomplissement de demande. Le délai exact, le paiement et les sanctions sont ouverts. Une demande peut être bloquée par des parcelles occupées, une technologie manquante ou une pénurie et l'interface doit l'expliquer.

### 10. Événements, histoires, information

Le jeu tire ses événements dans un pool aléatoire conditionnel, avec poids, contexte et suites. L'événement 024 peut ouvrir le 053 sans le déclencher immédiatement. Les choix effectués, les conditions du bastion, les factions et le scénario filtrent le pool. Des crises obligatoires de scénario peuvent avoir une date et des avertissements. Le joueur consulte les conseillers et reçoit des rapports incomplets ; les informations secrétes restent masquées jusqu'à leur découverte. Les rumeurs ne deviennent pas des faits fiables automatiquement.

Proposition de fiche d'événement : ID, texte, conditions d'éligibilité, poids, cooldown, caractère unique/répétable, choix, effets, marqueurs historiques, successeurs, dates limites, sources de connaissance, conditions d'expiration. Les conséquences sont des modifications d'état concrètes : stock, construction, santé, soutien, institution, contrat, découverte. Les suites peuvent dépendre du choix ou de la réalisation d'une promesse, pas seulement de l'apparition de la fenêtre. L'interface conserve un historique des décisions et permet de retrouver une obligation en cours. Les chiffres et probabilités ne sont pas encore équilibrés.

### 11. Temps, trois vues et cartes

Temps continu avec pause et vitesses, calendriers heures/jours simulés. Pas de progression pendant la pause. Exemples de durées à calibrer : collecte de Rondes 0,5 à 1 jour selon distance, fouille plusieurs heures à plusieurs jours, défrichage et construction plusieurs jours. Les missions et constructions se déroulent en parallèle. Les délais de demandes et scénarios utilisent la même horloge.

| Vue | Fonction |
|---|---|
| Monde | Carte des territoires connus, sites, ressources, reliefs, routes, bastions, patrouilles et missions |
| Bastion stratégique | Secteurs, parcelles, murs, bàtiments et calques de richesse, sécurité, politique ou santé |
| Bastion vivant | Vue rapprochée isométrique, sprites d'habitants en activité, rues et installations |

Les deux vues urbaines utilisent le même plan et la même simulation ; zoom/LOD 2D et couches d'information n'affectent pas l'état du jeu. La carte régionale peut reprendre une représentation de Haven. Génération semi-procédurale validée pour l'instant : assembler des modéles de secteurs et parcelles compatibles ; utiliser une graine, un graphe de connexions et des contraintes de murs/chemins. Préserver les lieux et fonctions de l'univers sans imposer la carte de l'ancien projet à toutes les campagnes. Pas de scène 3D temps réel. Les sprites peuvent être produits hors ligne à partir d'assets autorisés.

### 12. Difficulté, progression et interfaces

Difficulté : plusieurs niveaux, modifiant notamment pression des Brûleurs, risques extérieurs, crises, richesse et stabilité initiales. Les nombres et seuils doivent être lisibles. Ne pas cacher un multiplicateur de mortalité non expliqué. Tester la difficulté par objectif de scénario ; une configuration riche mais politiquement fragile peut être difficile autrement qu'une configuration pauvre.

Écrans de base : trois vues, panneau de population (sans images), Conseil/factions, économie publique et privée, contrats et rapports, recherche et catalogue de constructions, événements/demandes et chroniques, objectifs et temps restant, profil/déblocages entre parties. L'interface doit permettre d'identifier le coùt, la raison d'un blocage et le résultat d'une décision. Les informations inconnues sont affichées comme telles, non estimées sans source.

## PARTIE B — Architecture conditionnelle et plan de validation

### 13. Recommandations techniques (non validées comme lancement)

Godot 2D est proposé, choix de version après vérification locale. Pas de Node3D, Unreal, streaming 3D ou services d'IA requis. Nouveau projet séparé ; anciens projets en lecture seule. La logique JavaScript/SugarCube de The Bastion est une source de données et de comportements, pas un portage automatique ; Haven fournit des catalogues et structures GDScript à évaluer. Les sprites, sons et ressources existants ne sont réutilisés que si leurs droits le permettent. L'architecture sépare simulation, présentation, données et sauvegarde ; la simulation doit pouvoir être testée sans affichage.

| Module logique proposé | Responsabilité |
|---|---|
| Definitions | Catalogues d'identifiants, ressources, lois, factions, professions, technologies et textes |
| SimulationState / Clock | Etat unique et calendrier déterministe ; aucun sprite source de vérité |
| AgentSystem | Personnes, besoins, travail, choix, opinions, progression de compétences |
| EconomyLedger | Stocks, propriété, réservations, transactions et production |
| MissionSystem | Contrats, candidatures, sélection, coùts individuels, équipes, rapports |
| CouncilSystem / FactionSystem | Membres, vacances, rapports de force, régime, élections et soutien |
| ConstructionSystem | Secteurs, parcelles, travaux, enceintes, autorisations, niveaux |
| ResearchSystem | Recherche, découvertes, déblocages de factions et innovations |
| RegionSystem | Territoires, dangers, sites, diplomatie et Brûleurs |
| EventSystem | Pool, prérequis, choix, obligations, échéances, historique |
| ScenarioSystem | Objectifs, règles initiales, défaite/victoire |
| SaveSystem / ProfileSystem | Sauvegarde de partie distincte des déblocages ; version du schéma |
| View2D / UI | Trois vues et commandes validées ; aucune modification d'état hors modéle |

Proposition d'une horloge logique à ticks fixes (granularité à tester), mises à jour espacées des agents, journal des transactions, graine stable. Nav 2D sur grille/graphe, tri par ancrage au sol, masques d'occlusion et interpolation uniquement visuelle. Tester 20, 180 et des tailles supérieures représentatives des scénarios ; ne promettre aucune capacité avant mesures sur la machine cible.

### 14. Tests d'acceptation avant extension

| Domaine | Exemple d'invariant ou de test |
|---|---|
| Partie | Mort ou perte effective du pouvoir met fin à la partie ; aucune succession du joueur |
| Scénarios | Objectif mesurable, délai explicite, victoire/défaite sans conflit silencieux |
| Comptabilité | Pas de stock négatif, double paiement ou transfert fictif ; réservation non doublée |
| Recrutement | A budget égal, préférence modifie l'équipe ; candidats distincts de recrutés ; coùt <= budget, effectif <= maximum |
| Recrutement plafonné | Six amateurs peuvent coùter moins que l'enveloppe ; solde disponible ; aucune sélection de mort/absent |
| Population | Identités persistantes, agrégats exacts, besoins et opinions différenciés ; pas d'information secréte visible |
| Conseil | Vacance unique, pondération démographie/influence, aucun conseiller mort ne vote |
| Elections | Annulation modifie les réactions selon convictions ; perte de mandat termine la partie |
| Expansion | Parcelles inaccessibles avant préparation et enceinte ; nombre et occupation exacts |
| Organisation | Projets conformes à leur autonomie ; autorisations et coùts réels ; refus et délais mémorisés |
| Recherche | Découverte n'est pas construction ; niveaux requièrent technologie et ressources |
| Demandes | Une cathédrale achevée avant/après délai produit des résultats distincts ; engagement non résolu persiste en sauvegarde |
| Evénements | 053 non éligible avant prérequis 024 ; débloqué ne veut pas dire forcé ; aucun effet appliqué deux fois |
| Vues | Méme état et temps avec/sans rendu et entre les trois vues |
| Sauvegarde | Budget, équipes, deadlines, lois, personnes et événements uniques restaurés |
| Droits et contenu | Origine et licence des ressources vérifiées ; mineurs jamais sexualisés |

### 15. Plan de conception et de prototypage

P0 : détailler le premier scénario, ses conditions initiales, ses objectifs, l'unité de temps et l'économie minimale. Pas de développement avant accord.

P1 : simulateur sans rendu, petit bastion de test, besoins, économie, recrutement pondéré, factions, événements et défaite. Propositions de tests : 20-30 agents et quelques ressources/bàtiments, pas la population définitive. Démontrer au moins deux stratégies viables et des choix gris.

P2 : maquette jouable 2D stratégique et rapprochée, carte régionale minimale, interface des missions et parcelles. Tester la clarté des causes, pas la beauté des assets. P3 : approfondir la recherche, la construction autonome, les Brûleurs, les scénarios et l'équilibrage. P4 : catalogue, art, contenu et performance uniquement après preuve de la boucle.

Chaque jalon futur devra avoir une directive unique et versionnée, un objectif, des fichiers attendus, des tests et preuves. Le modéle Codex sera choisi parmi les options effectivement disponibles au moment de la directive. Ne pas acheter d'assets ni lancer une refonte graphique avant les essais. Aucun code, achat, suppression ou action sur le PC n'est effectué par cette mise à jour de fondation.

---

# 08 — Registre des décisions du créateur et questions ouvertes

Version 0.2, 7 décembre 2026. Consolidation de la discussion après le dossier v0.1. Les décisions explicites priment sur les maquettes et recommandations antérieures. Les identifiants ci-dessous servent à la future traçabilité du développement.

## Décisions validées dans leur principe

| ID | Décision |
|---|---|
| D01 | Un seul univers SOUPIR ; romans et jeux également légitimes. |
| D02 | Titre Beyond Survival, gestion politique et survie indirecte en 2D isométrique (pas de 3D temps réel). |
| D03 | Le joueur dirige un bastion existant ; taille et population variables. |
| D04 | Le dirigeant est une personne mortelle ; sa mort termine la partie. |
| D05 | La perte du pouvoir (dont destitution et élection perdue) termine la partie. |
| D06 | Scénarios à objectifs, parties non multigénérationnelles par défaut ; bac à sable pour survie maximale et défaite des Brûleurs. |
| D07 | Background librement choisi parmi ceux disponibles, même en contradiction avec l'objectif du scénario. |
| D08 | Certains backgrounds donnent seulement de modestes avantages ; les gros privilèges peuvent avoir des obligations. |
| D09 | Backgrounds débloquables entre parties, avec missions et histoires différentes ; priorité à la rejouabilité narrative. |
| D10 | Événements et choix gris ; régimes qui évoluent ; la population et les contre-pouvoirs réagissent. |
| D11 | Factions et réseaux : bas/hauts quartiers, pègre, religions (quatre publiques et une cachée), garde, groupes sociaux. |
| D12 | Convaincre la population ou composer avec les pouvoirs en place ; inspiration Republic. |
| D13 | Élections selon le régime, annulation possible ; réactions contextuelles et intellectuels pouvant s'opposer même au dirigeant populaire. |
| D14 | Conseillers aléatoires au départ ; vacance puis remplacement pondéré par population et influence. Possibilité de choix initial à étudier. |
| D15 | Données individuelles de chaque habitant, compétences, emploi, opinions, bonheur global et par sujets. |
| D16 | Pas de portraits requis ; fiches textuelles. Information partielle, secrets masqués. |
| D17 | Missions et armée autonomes, objectifs et récompenses à la Majesty, sans contrôle direct. |
| D18 | Qualification privilégiée modifie l'équipe ; budget total et coùt réel distincts, effectif maximal optionnel ; risques liés à l'expérience. |
| D19 | Découverte, commerce et pillage des autres bastions ; pas de conquéte territoriale exigée. |
| D20 | Brûleurs : puissance dominante au départ, adversaire ultime potentiel, possibilité de s'affranchir (Norland). |
| D21 | Construction publique et initiatives autonomes des organisations ; autorisation, choix d'emplacement ou liberté selon les lois. |
| D22 | Secteurs contenant des parcelles ; défrichage, suppression des dangers et enceinte avant extension. |
| D23 | Une parcelle peut accueillir des logements populaires/aisés ou un bàtiment spécifique. |
| D24 | Bàtiments à niveaux, avec technologies et ressources ; demandes de faction avec délai maximal. |
| D25 | Nomenclature économique à stabiliser ; stock indépendant d’insectes supprimé ; eau brute distincte de l’eau potable. |
| D26 | Salaires, taxes, prix et rations réglables. |
| D27 | Découvertes par fouilles/aléatoire, recherche financée par domaines, innovations organiques et soutien aux factions. |
| D28 | Pool d'événements aléatoires conditionnels, suites et prérequis ; événement 024 peut débloquer 053. |
| D29 | Grandes décisions politiques principalement via événements ; construction et missions sans limite quotidienne arbitraire. |
| D30 | Temps simulé en heures et jours ; durée des missions selon distance et nature ; pause et vitesses. |
| D31 | Trois vues : monde, bastion stratégique, bastion vivant rapproché. |
| D32 | Génération semi-procédurale par secteurs, approuvée pour le moment. |
| D33 | Besoins individuels détaillés et importance variable selon habitant. |
| D34 | Plusieurs difficultés influençant notamment situation initiale, crises, pressions et dangers. |

## Décisions antérieures explicitement remplacées

- Population uniquement statistique : remplacée par fiches individuelles de données (D15), statistiques dérivées.
- Succession jouable ou reconquéte du pouvoir : rejetées (D04, D05).
- Contrepartie obligatoire pour chaque background : rejetée (D08).
- Prime uniforme par personne : remplacée par enveloppe de mission et coùts individuels (D18).
- Construction totalement libre sans parcelles : remplacée par secteurs et extension protégée (D22).
- Actions politiques quotidiennes limitées par points : non retenues ; contraintes naturelles (D29).
- Ville 3D et avatar contrôlé : non retenus (D02).
- Réutilisation des seules informations des romans comme canon : non retenue (D01).

## Questions encore ouvertes

| Priorité | Question | Pourquoi |
|---|---|---|
| P0 | Quel premier bastion, quelle époque et quelle situation initiale ? Vert-d'Acier est une proposition, pas une décision. | Cohérence des personnages et scénarios. |
| P0 | Quel premier objectif jouable ? Proposition : préparer une crise de tribut ou une invasion annoncée. | Tester la promesse centrale sans développer tous les systèmes. |
| P0 | Quelle durée réelle de partie, vitesse par défaut et calendrier ? | Le créateur a défini les durées simulées, pas encore les durées devant l'ordinateur. |
| P0 | Comment les lois sont-elles votées et appliquées ? Quorum, droits du dirigeant, nombre de sièges, fréquence des élections et règles de remplacement. | Distinguer une opposition d'une perte de pouvoir effective. |
| P0 | Quel calcul de recrutement ? Rémunérations, préférence, taille, équipement, engagement et paiement, annulation. | Garantir le comportement souhaité et un budget cohérent. |
| P0 | Quelles ressources exactes, unités, coùts, recettes et flux minimaux ? | Eviter une simulation trop large ou des incohérences de stocks. |
| P0 | Quel catalogue initial de bàtiments et combien de parcelles ? | Rendre la première mission jouable. |
| P1 | Quels noms, croyances et pouvoirs des factions, quelles technologies et demandes propres ? | Exploiter les sources SOUPIR et ne pas inventer de nouveaux faits sans validation. |
| P1 | Quelle formule de difficulté, de satisfaction et de risques ? | Equilibrer les dilemmes, pas les rendre arbitraires. |
| P1 | Quels backgrounds et scénarios initiaux/secrets, quels déblocages ? | Rejouabilité sans inflation de puissance. |
| P1 | Quel niveau de détail visuel, performances et moteur exact ? | A mesurer après le prototype de simulation. |

## Prochaine étape proposée

Spécifier un premier scénario complet (point de départ, population, ressources, Conseil, secteurs, événements, calendrier, objectifs, fin de partie), puis en vérifier la boucle sans graphismes définitifs. La conception est assez précise pour passer à ces spécifications, pas encore à l'implémentation générale du jeu. Tous les nombres d'exemple dans le dossier sont provisoires. Ne pas traiter les anciens documents de prototype comme des instructions de programmation actives.


## Arbitrage complémentaire — Pègre et Racine patiente

La Racine patiente ne possède aucun bâtiment propre. Les cinq bâtiments uniques de la pègre sont B28 (contrebande), B30 (jeux), B31 (bar), B43 (maison de passe) et B45 (maison du parrain). Construction et évolution événementielles, jamais directement par le Conseil. Plafond structurel de 80 % au niveau 3 des cinq bâtiments. B45 nécessite au moins trois des quatre autres établissements, même au niveau 1 ; leur disparition ultérieure ne supprime pas automatiquement B45. Grille proposée N1/N2/N3 : B28, B30 et B43 3/8/15 ; B31 2/5/10 ; B45 5/12/25. Le Conseil peut emprunter au parrain à des intérêts très élevés.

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


# Addendum — décisions de conception du 9 décembre 2026

Le projet est désormais en développement direct. Les audits des anciens jeux et le canon commun restent inchangés. Le modèle de maîtrise professionnelle remplace la progression RPG comme cible de gestion des citoyens ; il ne modifie pas les règles de The Bastion. La stabilité de l’emploi est la règle par défaut, la spécialisation autonome une future option politique.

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
