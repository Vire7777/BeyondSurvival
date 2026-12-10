# Rapport v0.0.2 — Graphic Lab

## Décisions validées
- Référence principale : image 2 / caméra haute. Les autres maquettes servent de référence de détail, non de fond de carte.
- Le joueur observe librement la ville sans avatar contrôlable. Le dirigeant reste simulé. La caméra libre ne préjuge pas de l'accès futur aux informations secrètes.
- La grille interne carrée reste invisible dans le rendu artistique ; pas de 3D temps réel.
- Cette livraison précède l'ajout des nouvelles mécaniques de marché et de politique.

## Changements
- `presentation/graphic_lab_view.gd` étend la vue d'origine ; bascule sans modifier l'état de jeu.
- `presentation/main.gd` : contrôles graphiques, vue élargie, diagnostic, palette neutre, commande de caméra.
- `generation/town_generator.gd` : douze modèles semi-procéduraux validés statiquement, ancienne génération en repli.
- `content/organic_layouts.json` : neuf bâtiments et sept parcelles libres par modèle, accès au réseau, unique porte.
- `persistence/save_system.gd` : nouvel emplacement de sauvegarde, lecture de l'ancien en l'absence de nouveau.
- `art/graphic_lab/` : sprites transparents séparés et terrain continu ; aucune image de ville utilisée comme arrière-plan.
- `tests/` : ajout de tests de couverture des plans et de bascule graphique ; tests originaux conservés.

## Vérifications réellement réalisées
- 28 contrôles statiques généraux réussis, 0 échec.
- 79 contrôles statiques du Graphic Lab réussis, 0 échec : 12 plans distincts, 16 parcelles non chevauchantes accessibles par plan, réseau relié, enceinte fermée hors porte, chemin maximal entre entrées occupées de 22 cellules, 61 images attendues, alpha PNG, absence d'assets 3D, empreintes des fichiers de simulation et du catalogue identiques à v0.0.1.
- Prévisualisation assemblée hors moteur de l'atlas découpé, du terrain, des murs et du modèle 0. Cette prévisualisation sert à vérifier visuellement les silhouettes et les proportions, pas à certifier le rendu réel.
- Godot et un parseur GDScript n'étaient pas disponibles. Tests headless, compilation, performances, sauvegardes et interface restent à vérifier localement. Les plans modifient les trajets ; l'équilibrage et la non-régression de la simulation doivent être confirmés en jeu.

## Décisions provisoires
- Rendu 2D custom hérité de v0.0.1, sprites en alpha, tri par profondeur ; sélection par masque alpha lorsque disponible.
- 12 plans générés hors ligne et sélectionnés selon la graine, pas encore de génération urbaine complète.
- 6 familles de vêtements, 2 orientations, 3 poses (prototype), décor contextuel limité ; les agents en intérieur sont partiellement masqués visuellement.
- Cendre optionnelle ; ombres de contact simples. Pas de navigation multi-étages, animation de production complexe ou refonte complète de l'interface.

## Provenance artistique
La planche de huit bâtiments est une génération originale pour le projet à partir de la direction visuelle approuvée ; elle est conservée dans `art_source/building_atlas.png`. Les illustrations de référence antérieures sont des concepts, non des captures du jeu. Terrain, murs, figurines, ombres et props sont fabriqués par `tools/build_lab_art.py`. Aucun pack tiers ni modèle 3D n'a été incorporé.
