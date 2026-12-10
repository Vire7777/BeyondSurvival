# Rapport de livraison — v0.0.1

## Périmètre et provenance

Le TDD v0.2, la Fondation v0.2, le GDD v0.2 et la fiche de reprise sont reproduits dans docs/ pour préserver les décisions. Le catalogue `game/content/catalog.json` conserve les 38 IDs du tableau des métiers GDD §04 et les 32 IDs des compétences. Les codes B01, B02, B03, B04, B06, B08, B09, B10 suivent le catalogue GDD §03 ; B04 regroupe porte/caserne, B06 collecte/filtration. Les valeurs d'initialisation, la grille, les noms et la logique des rations sont des adaptations du prototype. Les sources originales ne sont pas contenues dans l'archive de reprise et n'ont pas été portées.

## État technique

- Architecture : `simulation/` (catalogue, agents, grand livre, orchestration), `generation/` (topologie, BFS et cache), `persistence/` (JSON et rotation), `presentation/` (UI et dessin isométrique), `tests/` (recettes headless). Pas de dépendance tierce.
- Le registre des habitants demeure la source de vérité ; l'affichage prend une copie de l'état et des chemins visuels. L'affichage ne commande la simulation que par les actions UI.
- Entrée `game/project.godot` / scène `presentation/main.tscn`.

## Résultats effectivement obtenus

- Lecture des catalogues JSON par Python et références `res://` : contrôles statiques réussis.
- Géométrie indépendante des 16 emplacements : accès à la porte, pas de chevauchement ni empiétement sur les rues/murailles, 9 bâtiments/7 libres.
- Analyse simple des délimiteurs des scripts GDScript, sans parseur Godot : réussie.
- `python tools/check_static.py` : **27 PASS / 0 FAIL** (voir le rapport TXT). Ce résultat n'est pas une validation du langage GDScript ni de son exécution.
- Godot introuvable dans PATH et dans les emplacements contrôlés. Tentative d'accès au téléchargement GitHub : résolution DNS indisponible. Aucun import de projet, compilation, exécution Godot, test UI ou benchmark n'a donc eu lieu.
- `game/tests/run_tests.gd` : prévu, non exécuté (100 graines, population, comptes, rationnement, déterminisme, restauration, décès). `game/tests/ui_smoke.gd` : prévu, non exécuté.

## Recette bloquante avant validation

1. Importer le projet dans Godot cible, vérifier console et lancement F5.
2. Exécuter les deux scripts headless ; vérifier aussi les erreurs de l'éditeur (un code zéro ne garantit pas l'absence de messages d'erreur).
3. Jouer quelques jours à 100 % puis 50 %, vérifier la cohérence des stocks et des conséquences. Sauvegarder/recharger. Vérifier visuellement les silhouettes, interactions et disposition desktop/compact.
4. Corriger les défauts constatés dans une version de maintenance avant extension.

Pas de certification runtime, aucun chiffre de FPS annoncé. Périmètre et restrictions détaillés dans README.md.
