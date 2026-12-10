# SOUPIR: Beyond Survival
## v0.0.7 — Three Views / Haven Cartography

7 décembre 2026 — Créateur : Vivien René

Cette version poursuit la v0.0.6 validée visuellement par le créateur. Elle distingue enfin les trois échelles de jeu, sans modifier la simulation de la population.

## Installation

1. Décompresser le ZIP dans un **nouveau dossier** et conserver v0.0.6 en secours.
2. Importer `game/project.godot` dans Godot 4.7.2 Standard. Le premier import peut être plus long à cause des PNG de Haven.
3. Lancer F5 : ouverture sur la vue **Interne** du bastion, HUD de v0.0.6.
4. Utiliser les trois boutons en bas à droite. Molette / +/- pour zoomer, glisser pour déplacer, Centrer pour revenir au cadrage initial, clic minimap pour recentrer.

Tous les fichiers nécessaires sont fournis, sans téléchargement ni addon. Aucun modèle 3D.

## Trois vues réellement distinctes

| Vue | Fonction | État |
|---|---|---|
| Interne | Bastion vivant isométrique, habitants et bâtiments réels, caméra libre | Zoom min. 1,42, max. 2,85, réglage choisi d'après les deux captures ; pas d'avatar |
| Haut | Plan vertical dessiné, orthogonal, vue urbanistique | Routes, remparts, porte, tours, bâtiments, parcelles libres ; couleurs et légende bilingues |
| Monde | Carte hexagonale, tuiles de Haven | Aperçu régional déterministe : 217 cases, 127 visibles / 90 inconnues ; sélection des terrains et retour au bastion |

Le zoom et le déplacement sont mémorisés séparément pour chaque vue tant que la partie est ouverte. Ils ne sont pas remis à zéro à chaque heure simulée. La langue EN/FR préserve également les trois caméras. L'installation d'une nouvelle partie ou le chargement réinitialisent les cadrages.

### Vue Haut

Les bâtiments ont les véritables emprises 2×2 du générateur. Le dessin ne pivote pas l'isométrie : il lit les coordonnées x/y directement. Les routes visibles suivent les cellules de circulation existantes. Les tours et la porte proviennent du même registre de défense que la scène isométrique. Les emplacements libres sont marqués en pointillés ; leur clic ne construit rien. Les fiches existantes des bâtiments/défenses s'ouvrent au clic. Les modifications de défense et de construction ne sont pas encore actives.

### Vue Monde — réutilisation de Haven

Source retrouvée : `Soupir_In_Search_Of_Haven_FULL_v0.0.160(1).zip`. Les 34 PNG ont été comparés directement à l'archive, sans changement de résolution, format ou contenu. Les 11 images terrain (y compris inconnu) sont dans `game/art/haven/terrain/`. Les 6 lieux spéciaux et 17 ressources sont conservés dans `art_source/haven/`, hors du dossier importé par Godot, pour éviter de charger/importer des textures inutilisées. La vue Monde emploie la projection axiale et le rapport largeur de sprite/rayon de Haven. Le générateur provisoire adapte les seuils et mélanges de bruit de `_generate_natural_terrain` en utilisant la graine de la partie ; rayon réduit à 8 pour la démonstration. La première couronne est brûlée, et les zones extérieures au rayon 6 affichent la tuile d'inconnu.

**Ce n'est pas encore le monde simulé.** La région est une représentation générée et reproductible avec cette version du code, sans autre bastion actif, ressource exploitable, exploration jouable, trajet d'expédition, combat ni diplomatie. Elle n'est pas enregistrée dans l'état autoritaire de simulation et est régénérée depuis la graine. Les mécanismes de découverte seront intégrés plus tard.

## Sauvegardes

Écriture dans `user://sandbox_v007.json` et sa copie de secours. En l'absence des deux, lecture des anciens slots v0.0.6 à v0.0.1. Format interne inchangé ; les anciennes sauvegardes ne sont pas écrasées. Compatibilité en jeu à confirmer.

## Vérification

- 303 contrôles statiques/indépendants réussis : 32 généraux, 79 Graphic Lab, 60 Ash Pass, 40 Defense Pass, 25 HUD, 67 Three Views.
- 133 fichiers antérieurs de simulation/génération locale/catalogue/art byte-identiques à v0.0.6 ; 34 PNG Haven vérifiés contre l'archive originale.
- Les 12 plans locaux, 217 coordonnées hexagonales et limites de zoom ont des vérifications indépendantes. Les nouveaux tests Godot contrôlent notamment le démarrage, les trois vues, les textures Haven chargées, les coordonnées, le clic sur un bâtiment, les limites de zoom et l'absence de mutation de simulation par les vues.
- Godot n'est pas installé dans l'environnement de fabrication ; la tentative de récupération de l'exécutable n'a pas abouti (réseau indisponible). Aucune compilation ou exécution Godot n'a été effectuée. L'aperçu du plan dans `docs/STRATEGIC_PLAN_PREVIEW_v0.0.7.jpg` est une composition indépendante issue du vrai plan, pas une capture du jeu.
- Lancer `TESTS_WINDOWS.bat` pour l'import headless et les suites simulation/UI locales. En jeu, tester Haut, Interne, Monde, zoom/molette, minimap, clic bâtiments et défense, changement de langue, sauvegarde/chargement et plusieurs graines. Aucun test de performance GPU ni mobile réalisé.

Voir `docs/RELEASE_REPORT_v0.0.7.md` et `docs/THREE_VIEWS_STATIC_CHECKS_v0.0.7.txt`. Aucun ancien projet SOUPIR n'a été modifié.
