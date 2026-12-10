# SOUPIR: Beyond Survival
## v0.0.1 — A Living Bastion (prototype source)

**7 décembre 2026 — Créateur : Vivien René**

Première tranche jouable du nouveau jeu de gestion en 2D isométrique. Projet indépendant de The Bastion, de In Search of Haven et de l'ancien Beyond Survival 3D.

### Démarrer sur Windows

1. Extraire entièrement le ZIP dans un **nouveau dossier** (par exemple `C:\SOUPIR\Beyond_Survival_2D`). Ne pas extraire par-dessus un ancien jeu.
2. Ouvrir Godot **4.7.2 Standard** (version cible validée). Dans le gestionnaire de projets, cliquer sur Import et sélectionner `game/project.godot`.
3. Ouvrir le projet puis appuyer sur **F5** pour lancer la scène principale. Aucune ressource externe, aucun addon, aucun .NET requis.
4. Le jeu ouvre un bastion généré, en pause. Cliquer sur ×1, ×2 ou ×4 pour le faire vivre. `+1 h` et `+1 day` permettent de tester sans attendre.

L'archive contient **les sources Godot**, pas un exécutable Windows. Le moteur cible n'a pas pu être installé ni lancé dans l'environnement de création ; un premier test local est indispensable. En cas d'erreur, transmettre le premier message de la console Godot, le fichier et le numéro de ligne. Ne pas modifier le projet ancien pour corriger celui-ci.

### Première recette manuelle

- Lancer le jeu, inspecter un habitant et un bâtiment. Les 60 habitants sont persistants ; les 38 métiers et 32 compétences sont des définitions héritées des registres du GDD. Tous les métiers ne sont pas actifs.
- Cliquer sur ×4, puis sur Pause ; observer les trajets et la variation des stocks. La carte et l'horloge doivent se figer en pause. Molette / boutons + − et glissement déplacent la vue.
- Dans Overview/Gestion, noter les réserves, le soutien et la satiété d'un habitant. Laisser passer 2 à 3 jours avec des rations à 100 %, puis essayer 50 %. L'effet de la politique intervient lors des repas, puis dans le bilan social à la fin de chaque jour. Les 100 % correspondent à une portion par repas, deux repas par jour ; les ressources alimentaires sont comptabilisées en quarts de portion.
- Dans Debug, cliquer sur Check invariants. Les stocks doivent rester positifs ou nuls, les identifiants et trajets valides, le rapprochement du grand livre équilibré. Noter le FPS et le temps du dernier tick.
- Enregistrer avec Save, avancer de quelques heures, puis Load. Vérifier la restauration du jour, des stocks, des résidents et de la politique. Une sauvegarde de secours est conservée. Le fichier est propre à ce projet (`user://sandbox_v001.json`).
- Entrer une autre graine et utiliser New town/Nouveau. Une même graine doit recréer la même carte et la même population avec la même version moteur. La nouvelle partie démarre en pause, sans écraser automatiquement la sauvegarde manuelle.
- Tester le bouton FR/EN et redimensionner la fenêtre. Sur écran étroit, le bouton Map/details permet d'alterner la carte et les panneaux. Tester le toucher reste nécessaire avant tout export mobile.

### Tests Godot à lancer localement

Le moteur doit être installé. Depuis le dossier racine de l'archive, avec le chemin du binaire Godot adapté :

```powershell
& 'C:\chemin\Godot_v4.7.2-stable_win64.exe' --headless --path game --editor --import --quit
& 'C:\chemin\Godot_v4.7.2-stable_win64.exe' --headless --path game --script res://tests/run_tests.gd
& 'C:\chemin\Godot_v4.7.2-stable_win64.exe' --headless --path game --script res://tests/ui_smoke.gd
```

Les deux scripts sont inclus, mais **non exécutés** lors de cette livraison. `TESTS_WINDOWS.bat` permet de choisir le chemin de Godot et de lancer ces commandes. Le contrôle statique facultatif `python tools/check_static.py` ne requiert que Python 3 ; son rapport est fourni dans `docs/STATIC_CHECKS_v0.0.1.txt`.

### Ce qui existe dans le code livré

- Simulation indépendante de la scène, données JSON et identifiants durables ; rendu sans scène 3D.
- Générateur à graine : 21 × 21 cellules, rues et enceinte fixes pour cette tranche, 16 parcelles, 9 bâtiments de 8 types (deux blocs populaires), 7 parcelles libres, nom et implantation variables. Porte/caserne et service d'eau/filtration combinés.
- 60 individus : 10 enfants, 7 adolescents, 43 adultes, 20 ménages ; santé, satiété, hydratation, énergie, satisfaction, soutien estimé, patrimoine, compétences, métier, logement, lieu de travail. Activités exclusives, parcours de rues calculés et mis en cache. Les sprites sont associés aux véritables personnes ; représentation simplifiée à l'entrée des bâtiments pour les activités intérieures.
- Production par les travailleurs : collecte et filtration de l'eau, élevage d'insectes consommant de l'eau, préparation des vivres consommant insectes et eau. Ressources entières, opérations atomiques, capacité, consommation réelle et historique compact. Eau distribuée abstraitement au logement/lieu de travail. Monnaie publique et patrimoines personnels distincts, sans salaires ni marché à ce stade.
- Deux repas par jour, rations de 0 à 125 % par pas de 25 %, pénurie réelle, effet sur santé et politique. Les décès restent enregistrés ; mort du dirigeant = fin de partie. Les seuils et valeurs économiques sont provisoires et non équilibrés.
- Horloge à l'heure logique, pause, x1/x2/x4, avance manuelle ; interface anglaise/française, fiches, journal, debug ; sauvegarde JSON et copie de secours, restauration de la graine et de l'état, validation initiale des références.

### Limites et décisions provisoires

Cette version est un **candidat à tester**. Aucun lancement, rendu Godot, test GDScript, test Windows/tactile ni benchmark n'a été exécuté ici. Les tests statiques contrôlent les fichiers, références, catalogues, délimiteurs et géométrie déclarée ; ils ne garantissent pas la compilation GDScript. Les tests headless fournis doivent être exécutés avant de considérer la v0.0.1 comme validée.

Pas encore de marché, salaires, contrats d'expédition, carte régionale, recherche, Conseil consultatif complet, factions, événements avancés, construction, changements démographiques hors décès, vieillissement, élection, diplomatie ou Brûleurs actifs. Les métiers sont affectés à la génération, les compétences sont stockées sans progression ; l'autonomie est une première planification par priorités et calendrier, pas encore l'IA complète du GDD. Pas encore de véritable économie privée active, de logistique interne, de vieillissement des stocks, de séparation de chaque bâtiment en compte physique, de capacité détaillée de service, de rapports filtrés de connaissance ni de vraie migration de sauvegarde. La version 0.0.1 utilise un seul entrepôt public logique ; son grand livre sépare les ressources matérielles et les jetons. L'interface de prototype expose des valeurs internes en partie pour les essais. Les formes 2D, couleurs, noms générés, unités et recettes sont des propositions techniques, pas de nouveaux faits canoniques.

Les fichiers d'origine des jeux et des romans ne sont pas inclus dans le dossier de reprise : la reprise des identifiants est fondée sur le GDD et les audits, pas sur un portage direct du code historique. Les assets sont dessinés par le code, sans contenu tiers ni bibliothèque 3D. Aucun export Android/iOS n'a été produit. Le format compact vise la portabilité, sans certification mobile.

La vue utilise un `Control` et un dessin isométrique custom, au lieu de TileMapLayer/Camera2D à ce stade ; choix provisoire réversible pour éviter les assets et les nœuds lourds dans le premier prototype. Les positions et la topologie sont indépendantes de ce rendu. Les RNG de génération/population sont indépendants ; aucun tirage aléatoire pendant les ticks de cette version. Le run_id est un identifiant provisoire basé sur la graine (pas un identifiant de profil unique interparties). Aucune sauvegarde automatique à ce stade.

### Suite

Valider la compilation et les premières parties, corriger les défauts de la v0.0.1, puis préparer la v0.0.2 (emplois, salaires, patrimoine et marché) selon le GDD. Ne pas élargir le périmètre avant cette recette.
