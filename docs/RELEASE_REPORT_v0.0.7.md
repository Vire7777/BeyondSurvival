# Rapport v0.0.7 — Three Views / Haven Cartography

## Base et décisions

Base : archive v0.0.6 HUD Hotfix, dont le créateur a confirmé le bon affichage. Les deux captures données par le créateur définissent les références de zoom interne. La vue Haut doit être un plan vertical dessiné et non une deuxième caméra iso ; le monde doit employer les tuiles existantes de Haven. Le style reste cendreux, sobre et fonctionnel.

- Limites choisies : 1,42 et 2,85 (ancien maximum 3,8). Réglage visuel à valider sur la machine du créateur, et non mesure exacte des captures. Par défaut, la vue Interne s'ouvre au minimum, le bastion entier est visible.
- `presentation/strategic_plan.gd` : dessin orthogonal du plan local, mêmes bâtiments, parcelles, routes, frontières et registre des défenses. Clic sur bâtiment/défense ouvre la fiche existante ; sélection parcelle libre uniquement informative.
- `presentation/world_map.gd` : projection axiale et ratio de sprite d'Haven v0.0.160 ; biomes par bruit dérivés de son `world.gd`, adaptés à une graine de partie. Rayon 8 provisoire, rayon visible 6. Aucun autre bastion ou lieu spécial n'est ajouté arbitrairement. Carte de démonstration, non encore intégrée à la simulation stratégique, ni découverte jouable.
- `presentation/navigation_map.gd` : minimap locale orthogonale (indicateur de caméra iso projeté en quadrilatère) ou régionale ; clic pour recentrer. `main.gd` : trois Control plein écran exclusifs, HUD éprouvé inchangé dans son organisation, zoom routé vers vue active, sélection synchronisée, caméras indépendantes. `graphic_lab_view.gd` : limites internes ; sauvegarde nouvelle v007 compatible en lecture des anciens formats.
- Source originale Haven récupérée depuis la bibliothèque et CRC contrôlé : `Soupir_In_Search_Of_Haven_FULL_v0.0.160(1).zip`. 34 PNG comparés octet pour octet ; 11 terrains runtime, 6 lieux spéciaux et 17 icônes de ressources réservés hors import. Aucune retouche d'image ni téléchargement externe. Les fichiers originaux de simulation, de génération locale, de catalogues et d'art de v0.0.6 sont préservés (133 SHA256 comparés à l'archive).

## Contrôles effectués

| Suite indépendante | PASS | FAIL |
|---|---:|---:|
| check_static.py | 32 | 0 |
| check_graphic_lab.py | 79 | 0 |
| check_ash_pass.py | 60 | 0 |
| check_defense_pass.py | 40 | 0 |
| check_hud_hotfix.py | 25 | 0 |
| check_three_views.py | 67 | 0 |
| Total | 303 | 0 |

Les contrôles incluent vérification de PNG et hashes, 12 plans, limites nominales du HUD, correspondance des coordonnées et vérifications de câblage source. Ils ne parsèrent pas GDScript et ne remplacent pas une recette dans le moteur. `game/tests/ui_smoke.gd` inclut les régressions HUD v0.0.5 et les tests des trois vues, de chargement des 11 terrains, de géométrie axiale, de sélection et du zoom. Ces tests Godot **n'ont pas été exécutés** dans cet environnement. Godot n'est pas installé ; l'accès réseau à l'exécutable a échoué. Les performances GPU, l'ergonomie tactile et le support mobile restent à vérifier.

L'aperçu vertical est généré par `tools/preview_strategic_plan.py` à partir du plan 00 et des identifiants réels des défenses. Le HUD y est reconstitué à titre indicatif. Ce n'est pas une capture du moteur. La nouvelle carte régionale sera à vérifier visuellement sur la machine du créateur.

## Recette locale

- F5 : le bastion vivant et le HUD apparaissent, aucun panneau ne recouvre tout l'écran.
- Interne : molette, +/- jusqu'aux deux bornes ; glisser, recentrer et cliquer bâtiments/habitants.
- Haut : vue strictement verticale ; comparer les positions de bâtiments et porte, sélectionner un bâtiment et un emplacement libre, vérifier légende et minimap.
- Monde : présence des illustrations originales, couronne brûlée, carte inconnue en périphérie ; sélection terrain, zoom/pan, clic bastion pour retourner à la ville.
- Passer d'une vue à l'autre et faire avancer le temps, vérifier que les caméras gardent leurs cadrages. Tester EN/FR, sauvegarde, chargement, plusieurs graines et `TESTS_WINDOWS.bat`.
