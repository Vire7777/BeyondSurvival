# RELEASE REPORT v0.0.17b — Style reboot lot 2

## Base
- Base attendue : **v0.0.17a**
- Cible : **v0.0.17b**

## Contenu du lot
Reprise graphique des six familles suivantes du catalogue :
- B07 Filtration
- B08 Réserve
- B09 Couvées d’insectes
- B10 Cuisine commune
- B11 Séchoir
- B12 Forge

## Intentions visuelles appliquées
- Univers **industriel post-apocalyptique** cohérent avec SOUPIR.
- Cendre visible sur toutes les toitures et surfaces horizontales.
- Zéro végétation visible.
- Matériaux de récupération : bois, tôle, bâches, tuyaux, béton/pierre.
- Niveaux I/II/III lisibles et cohérents.
- Maintien des largeurs précédentes par famille afin de limiter les écarts de rendu dans l'interface et les vues existantes.

## Sources générées et intégrées
- `art_source/style_reboot_B07_filtration_v0.0.17b.png`
- `art_source/style_reboot_B08_storage_v0.0.17b.png`
- `art_source/style_reboot_B09_insect_broods_v0.0.17b.png`
- `art_source/style_reboot_B10_communal_kitchen_v0.0.17b.png`
- `art_source/style_reboot_B11_drying_rack_v0.0.17b.png`
- `art_source/style_reboot_B12_forge_v0.0.17b.png`

## Compatibilité pipeline
- B07/B08/B09 conservent une largeur finale de **500 px** par sprite.
- B10/B11/B12 conservent les largeurs précédemment utilisées niveau par niveau, afin d'éviter un saut visuel brutal dans les écrans existants.
- `game/content/evolution_art.json` mis à jour sur les provenances B07–B12.

## Vérifications hors moteur
- Présence des 18 PNG finaux : OK
- JSON reformaté et valide : OK
- Documentation mise à jour : OK
- Manifeste de patch régénéré : OK

## Limites
- Godot n'a pas été exécuté ici.
- Vérification locale recommandée : Graphic Lab (B08/B09/B10), Town view, lisibilité des silhouettes, cohérence avec la référence prioritaire et avec le lot 1.
