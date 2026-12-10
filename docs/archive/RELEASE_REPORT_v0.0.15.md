# Rapport v0.0.15 — Living Bastion

Base : v0.0.14. Cette passe applique le retour du créateur : abandon de l'atlas illustré et des anciennes cartes papier ; retour au plan vertical avec grands symboles ; personnages et petits décors plus cohérents ; refonte des niveaux II et III des trois familles de défense.

## Fichiers et garanties
- `game/presentation/strategic_plan.gd` : projection verticale unique, vrais contours et parcelles, légende et symboles, sélection logique. Tous les chemins du mode papier/atlas sont supprimés.
- `game/presentation/main.gd` : suppression du bouton de changement de style et de son état. `game/art/cartography` ne contient que les 44 SVG nécessaires. Les aperçus et scripts obsolètes de carte ont été retirés de cette copie. L'archive v014 est intacte.
- `game/presentation/graphic_lab_view.gd` : 6 variantes de vêtements, 4 orientations, 5 poses, 120 PNG. Petits décors proportionnés à leurs textures et ancrés au sol. Pas de modification des déplacements simulés.
- `game/art/evolutions/defense_variants.json` : 54 variantes remplacées. Les 6 miniatures B04/B05/B22 des niveaux II/III utilisent le même art. Le pipeline `tools/build_living_bastion_v015.py` génère les assets hors jeu avec Pillow, NumPy, OpenCV et SciPy ; aucune dépendance nouvelle dans Godot. Les textures et éléments peints proviennent de sprites approuvés. Les portes ouvertes et fermées sont des poses différentes, avec contrôle d'alpha sur le passage. Pas de nouveau gameplay défensif.
- `game/tests/ui_smoke.gd` : vérifie projection verticale, sélection, sprites de personnages et variantes défensives. `game/persistence/save_system.gd` écrit dans v015 et conserve les versions antérieures.

## Contrôles effectivement exécutés
| Script | PASS | FAIL |
|---|---:|---:|
| check_static.py | 34 | 0 |
| check_graphic_lab.py | 79 | 0 |
| check_evolution_lab.py | 210 | 0 |
| check_three_views.py | 67 | 0 |
| check_living_bastion_v015.py | 260 | 0 |
| Total (avec recoupements) | 650 | 0 |

Le contrôle v006 de l'identité des fichiers exclut explicitement les changements graphiques demandés et les anciennes modifications approuvées de contours, puis contrôle strictement les autres fichiers. Le nouveau contrôle v015 vérifie en plus les 215 fichiers protégés de la v014, les PNG de défense, les 120 poses et les 44 SVG. L'ancien contrôle historique nécessitant les ressources supprimées de la carte papier ne s'applique plus à la version actuelle. Aucune exécution Godot n'a été possible. Le niveau artistique des silhouettes et des fortifications reste à juger en jeu : les nouveaux sprites sont des compositions texturées, non des illustrations photoréalistes. Les précédents prototypes et sauvegardes restent intacts.
