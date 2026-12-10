# SOUPIR: Beyond Survival
## v0.0.3 — Graphic Lab / Ash, Ground & Perimeter

7 décembre 2026 — Créateur : Vivien René

Cette version poursuit le Graphic Lab après la validation en jeu de la v0.0.2 et des huit sprites de bâtiments. Elle reprend exactement le même générateur urbain, les mêmes habitants, ressources, bâtiments et règles de simulation. Aucun nouveau système de gameplay n'est introduit.

## Installation

1. Décompresser ce ZIP dans un **nouveau dossier** (conserver v0.0.2 en secours).
2. Importer `game/project.godot` dans Godot 4.7.2 Standard.
3. Laisser terminer l'importation des images, puis F5.
4. Utiliser **Full view / Vue large** pour observer la ville. **Fit / Centrer** donne une vue plus reculée du périmètre et de la forêt. La molette permet de zoomer sur les chemins.

Tous les assets nécessaires sont inclus. Aucune installation de Python, aucun téléchargement, aucun addon, aucun modèle 3D n'est nécessaire pour jouer. Les scripts Python sont des outils facultatifs de fabrication et de contrôle.

## Changements visibles

- Sol gris cendre plus clair et plus texturé, avec des zones de suie et des détails granuleux. Chemins usés, irréguliers et piétinés, traces de semelles statiques peintes sur le réseau de circulation réel.
- Fortifications de récupération : 18 sprites de tronçons (3 longueurs, 3 familles, 2 orientations). Tôles rouillées, éléments de containers, bois, bâches, renforts et postes de garde. Les modules suivent le contour logique de la ville, sans quadrillage visible.
- Une tour à côté de la porte, et un chemin extérieur qui se prolonge au-delà des murs. L'ouverture de la porte n'est pas fermée par un sprite décoratif.
- Bande brûlée proche de la ville : arbres morts, souches, bois calciné, quelques foyers et fumées. Au-delà, forêt dense recouverte de cendre, composée de deux familles de groupes d'arbres et de variations d'échelle et de placement.
- Le rendu de la forêt, des foyers et des traces est **décoratif**. Il n'y a pas de propagation du feu, de récolte ou de repousse, ni d'expéditions dans la forêt à ce stade. Les pas ne sont pas un historique individuel dynamique.
- Cendre atmosphérique légèrement renforcée ; bâtiments, habitants et accessoires précédents préservés.

La référence artistique reste `docs/ART_REFERENCE_PRIORITY.webp`. `docs/ASH_ASSEMBLY_PREVIEW.jpg` est un aperçu indépendant hors Godot, obtenu avec les vrais sprites, un plan livré et une graine visuelle de contrôle ; ce n'est pas une capture du moteur.

## Commandes

- **Lab / Labo** : alterner rendu artistique et rendu géométrique de diagnostic. Si les nouveaux assets ne se chargent pas, le rendu artistique précédent sert de repli.
- **Ash / Cendre** : activer ou désactiver les particules atmosphériques, sans modifier la cendre au sol.
- **Full view / Vue large** : agrandir la zone de ville, **Fit / Centrer** : vue d'ensemble.
- Molette / + / − : zoom ; glisser : déplacer la caméra. Après un clic sur la carte, les flèches ou ZQSD/WASD permettent également de se déplacer. La caméra libre n'a pas d'avatar.
- **Names / Noms** : afficher les noms. Cliquer sur un bâtiment ou un habitant visible ouvre ses informations.
- **FR / EN** : langue. Les rations, le temps, le journal et les diagnostics restent présents.

## Sauvegardes et compatibilité

Cette version écrit dans `user://sandbox_v003.json` et sa copie de secours. Si les deux sont absents, le chargement tente les sauvegardes v0.0.2 puis v0.0.1. Les anciens fichiers restent intacts. Le format interne de simulation reste identique ; la compatibilité effective du chargement est à vérifier dans Godot. L'extérieur est construit à partir de la carte chargée, y compris d'une carte classique précédente.

## Architecture et performances

`game/presentation/ash_environment.gd` calcule le périmètre à partir des cellules extérieures de la carte, agrège les tronçons contigus et construit deux bandes d'environnement par distance au contour. Les éléments sont dérivés de manière déterministe sans consommer le RNG de la simulation. Une ouverture à la vraie porte et une zone de passage vers l'extérieur sont maintenues. La composition de terrain (3072 x 2048) est mise en cache sur changement de carte, pas à chaque heure ou image. Les sprites hors écran sont filtrés avant le tri de profondeur. Les sprites de remparts et de forêt peuvent masquer les objets situés derrière eux, y compris lors de la sélection. La caméra est bornée à la surface préparée du prototype.

L'architecture reste 2D et sans avatar joueur. Les futurs secteurs, le monde extérieur jouable, les modifications de terrain et les assets mobiles feront l'objet d'autres passes. La surface de terrain en cache représente environ 24 Mio en RGBA8, sans compter l'image source et les autres textures ; mémoire et FPS à mesurer dans le moteur, notamment sur mobile. Aucun gain de performances mesuré n'est annoncé.

## Vérification

- 168 contrôles statiques réussis (29 généraux, 79 Graphic Lab, 60 Ash Pass).
- 69 fichiers de la v0.0.2 vérifiés identiques octet pour octet : scripts de simulation, génération, catalogues et anciens assets graphiques. Les huit bâtiments ne sont pas modifiés.
- Couverture des segments de mur, absence de décor placé sur le corridor extérieur, séparation des bandes brûlées et forestières : vérification indépendante des 12 plans et d'un plan classique.
- `docs/*STATIC_CHECKS_v0.0.3.txt` : résultats réels des contrôles. `TESTS_WINDOWS.bat` inclut les tests de simulation et le smoke test UI (chargement des assets et stabilité du cache lors du passage du temps).
- **Godot n'est pas disponible dans l'environnement de fabrication** : les scripts modifiés n'ont pas été compilés ni exécutés. Le ZIP est une version candidate, non une release validée dans Godot. Il faut vérifier F5, plusieurs graines, zoom, déplacements, sélection, passage du temps, sauvegarde/chargement et FPS.

Voir le rapport dans `docs/RELEASE_REPORT_v0.0.3.md` et l'historique dans `CHANGELOG.md`.
