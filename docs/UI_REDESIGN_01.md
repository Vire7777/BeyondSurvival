# SOUPIR Beyond Survival 2D — v0.0.31
Patch différentiel à appliquer après v0.0.30b, en fusionnant les dossiers game/ et docs/.

## Interface
- Identité visuelle des menus inspirée du titre 3D de SOUPIR : fond original `soupir_interface/start/city_background.webp` de Vert_Acier_020, panneaux vert acier, accents or, titres serif, icônes déjà intégrées au HUD 2D.
- Thème dédié aux menus et à l'encyclopédie ; aucun changement de rendu du bastion ni de règles économiques.
- Bac à sable : étape 1 bastion (nom, graine, population, difficulté), étape 2 dirigeant (nom, âge, genre, passé). Retour sans perte des champs, validation de la graine avant l'étape 2.
- Liste de 15 scénarios du GDD avec objectifs proposés consultables. Aucun scénario canonique n'est faussement présenté comme jouable. Le pilote de configuration est un test technique sans objectif scénarisé : graine 2026, 60 personnes, difficulté normale et passé de cueilleur imposés. Les verrous sont appliqués aux valeurs finales, pas seulement à l'affichage.
- Les autres populations, difficultés, effets du passé et traits attendent leur intégration dans la simulation.

## Encyclopédie
- Sept catégories, recherche, nombre de résultats et filtres thématiques.
- 45 bâtiments, 135 configurations de référence, y compris B45 (illustrations indisponibles pour B45).
- Galerie architecturale et tableaux comparatifs N1/N2/N3, construction, fonctionnement, conditions, effets, provenance. Les valeurs sont des données de conception, pas une modification des capacités ou coûts effectivement simulés.
- 39 métiers/statuts, 32 compétences ; 38 correspondances lieu de travail / compétences dominantes importées du GDD v0.2 ; domaines de compétences ; grilles salariales issues de content/economy.json, lorsqu'elles existent.
- Sources françaises conservées pour les textes de référence non traduits, même si l'interface est en anglais.
- Fermeture de l'encyclopédie par bouton ou Échap.

## Tests
Godot 4.7.2, import et exécution headless. Test dédié :
`godot --headless --path game --script res://tests/menu_smoke.gd`
Vérifie les parcours, les champs verrouillés, les deux langues, la consultation des fiches, les filtres et le lancement. Le rendu graphique interactif Windows n'a pas été vérifié ici.
