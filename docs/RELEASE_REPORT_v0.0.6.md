# Rapport v0.0.6 — Correction de l'interface

## Diagnostic

La v0.0.5 utilisait un `MarginContainer` comme parent direct de toutes les surcouches. Godot y redimensionne les enfants pour remplir le conteneur ; le dernier panneau opaque de navigation apparaissait donc sur toute la ville. La capture du créateur confirme le symptôme. L'ancien contrôle statique ne vérifiait ni cette structure ni les rectangles réels. Un deuxième défaut a été identifié : `refresh(false)` appelait `set_view_mode(view_mode)` et réinitialisait la caméra à chaque tick.

## Correctif

`game/presentation/main.gd` sépare la carte et les surcouches sous un `Control` sans gestion automatique de leur disposition. Les positions et dimensions nominales du HUD sont recalculées en cas de redimensionnement. `navigation_map.gd` affiche une minimap construite sur les mêmes tuiles et une carte régionale provisoire explicitement inexplorée. Les contrôles et les contenus existants restent accessibles. Les 17 icônes SVG sont des ressources locales légères.

`game/tests/ui_smoke.gd` vérifie maintenant au démarrage les dimensions effectives de la carte, la visibilité des panneaux, les rectangles du HUD, les transitions de vue et la conservation de caméra après simulation. Ces tests sont fournis, non exécutés ici.

## Résultats réellement exécutés

| Script | PASS | FAIL |
|---|---:|---:|
| check_static.py | 30 | 0 |
| check_graphic_lab.py | 79 | 0 |
| check_ash_pass.py | 60 | 0 |
| check_defense_pass.py | 40 | 0 |
| check_hud_hotfix.py | 23 | 0 |
| Total | 232 | 0 |

Tests statiques et géométriques indépendants uniquement. Les tests de non-chevauchement utilisent la formule nominale du HUD, pas le moteur Godot ni les minima réels des polices et des conteneurs. `TESTS_WINDOWS.bat` permet de lancer les tests moteur chez le créateur. Pas de capture Godot produite ni de mesure FPS effectuée. Le monde extérieur est seulement une vue de navigation provisoire. Les graphismes et positions des défenses restent ceux de v0.0.5 ; pas de nouvelle refonte de porte dans ce correctif.

Comparaison avec le ZIP v0.0.5 : 116 fichiers de simulation, génération, catalogues et anciens assets vérifiés identiques octet pour octet.
