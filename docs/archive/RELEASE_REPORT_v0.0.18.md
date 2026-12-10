# v0.0.18 — Parcel-aligned Architecture I

Base : v0.0.17f. Patch différentiel, aucune suppression.

- B01 : les trois dessins civiques complets sont réattribués au Conseil ; emblèmes, entrée et architecture de pouvoir conservés. B03 : les trois vrais dessins de résidence aisée, ornements récupérés et fenêtres plus riches, distincts des B02. Correction de l'inversion B01/B03 et des coupes de v017e/f.
- B02 et B06 : dessins industriels cendreux originaux conservés. B01, B02, B03, B06 : douze sprites complets rectifiés sur deux arêtes mesurées à ±0,5, verticales non inclinées ; largeur visible croissante (B01/B03 286, 375, 454 px ; B02 278, 365, 444 px ; B06 300, 390, 480 px), canevas 500 px. Le centre au sol est désormais une donnée de chaque niveau, indépendante de la hauteur et de la boîte du sprite.
- B04/B05 : 156 textures réelles pour murs/portes aux deux faces, dont 78 remplacées et 78 nouvelles, et six miniatures extraites des modules. Les deux côtés correspondent à la normale de l'enceinte, sans modifier le périmètre, la largeur, le nombre de cases, les niveaux ni les états ouvert/fermé. Bois, plaques métalliques, béton, renforts intérieurs seulement, cendre sur les sommets. B22 et B07–B44 non modifiés.
- Les éclairages, textures et identité artistique des peintures industrielles sont conservés. La rectification affine d'une peinture 2D aligne les arêtes de référence, mais ne peut pas garantir que chaque détail d'origine soit une projection orthographique exacte. Elle accentue également la hauteur de certains volumes. Recette visuelle de l'échelle humaine dans Godot nécessaire.
- Aucun changement des scripts de simulation, de la logique économique, des routes, du brouillard régional, des sauvegardes, des autres familles ou des personnages. Les noms et les coûts existants restent les mêmes.

## Validation
Voir `CHECKS_v0.0.18.txt`, `GEOMETRY_AUDIT_v0.0.18.json`, `QA_v0.0.18_buildings_on_plots.jpg` et `QA_v0.0.18_defense_faces.jpg`. Les planches montrent les véritables sprites exportés, assemblés hors moteur sur le quadrillage 2:1. Godot n'est pas installé dans cet environnement ; compilation et exécution des scripts non testées. `TESTS_WINDOWS.bat` permet de lancer les tests moteur localement.
