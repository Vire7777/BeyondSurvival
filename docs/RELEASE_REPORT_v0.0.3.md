# Rapport de livraison — v0.0.3 / Ash, Ground & Perimeter

## Origine et périmètre

Vivien a confirmé le fonctionnement de v0.0.2 et apprécié les bâtiments. Retours : davantage de cendre, chemins piétinés, murailles improvisées de tôles et containers à l'esprit Mad Max / Waterworld, forêt de cendre brûlée près du bastion puis dense au-delà. Aucune révision du gameplay, de l'architecture de simulation ou de la direction sans avatar.

## Changements techniques

- Nouvelle planche transparente générée pour ce projet, conservée dans `art_source/ash_perimeter_atlas.png` : trois types de fortification, deux groupes forestiers, arbre mort, souche et bois calciné, feu et tour. `tools/build_ash_art.py` découpe les silhouettes, aligne la base des remparts sur la projection isométrique, fabrique les textures et les décors de sol. 24 sprites environnementaux et 16 images de terrain/décalcomanies dans `game/art/ash_pass/`.
- `ash_environment.gd` : reconstruction déterministe des visuels sur la carte actuelle, assemblage des arêtes contiguës, zone extérieure autour du vrai périmètre, approche de la porte sans objets décoratifs bloquants, texture mise en cache. Pas d'état de jeu supplémentaire. `graphic_lab_view.gd` : intégration, tri, culling, cadre caméra, masques de clic ; ancien rendu de repli.
- `main.gd` : numéro de version et informations diagnostiques. `save_system.gd` : nouveau slot et lecture des anciens. `ui_smoke.gd` : vérification de disponibilité de l'environnement et de non-reconstruction du sol pendant 24 heures de simulation. `run_tests.gd` : numéro d'affichage uniquement.

## Vérifications réellement effectuées

- 29/29 contrôles statiques généraux ; 79/79 contrôles historiques Graphic Lab ; 60/60 contrôles Ash Pass (168/168 au total). Ces vérifications sont des contrôles Python de fichiers, d'invariants géométriques, d'intégrité et d'assets ; elles ne constituent pas une exécution de GDScript.
- 69 fichiers d'origine (simulation, génération, contenu et assets historiques) identiques aux empreintes SHA256 de l'archive v0.0.2.
- Les 12 modèles urbains et le modèle classique ont été contrôlés par une implémentation indépendante de la règle de placement des éléments. Les images ont été assemblées et inspectées hors moteur (`tools/preview_ash_pass.py`). Le rendu réel peut différer, en particulier le cadrage et la graine visuelle.
- Pas de moteur Godot dans le conteneur. Aucune compilation GDScript, exécution de tests headless ou mesure de FPS, de consommation mémoire ou de temps d'import réalisée. Tester en priorité le chargement, le cache et le rendu sur Godot 4.7.2.

## Limites / décisions provisoires

Les empreintes et foyers sont statiques ; la chute de cendre est animée. Les remparts utilisent des modules issus de trois silhouettes, et les arbres de deux groupes ; répétitions et raccords visuels à améliorer après test. Une vraie forêt interactive, la propagation du feu, les ressources et l'expansion urbaine sont hors périmètre. Le monde extérieur est visuel, borné à la surface de la carte de laboratoire. L'échelle des sprites et le cadrage ont été choisis pour l'essai, pas définitivement validés. La compatibilité des sauvegardes et la portabilité mobile restent à confirmer en moteur. Aucune dépendance au runtime 3D.
