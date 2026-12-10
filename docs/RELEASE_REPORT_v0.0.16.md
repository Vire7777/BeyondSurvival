# v0.0.16 — Fog & Architectural Identity I

Base: v0.0.15 Living Bastion, archive SHA-256 `cadd3a3110a82d230ef79e862bdbfdb4979aaa879f8b2ea57b93d550d8d03828`.
Version candidate. Livraison différentielle, à superposer au dossier de la v0.0.15. Aucun fichier à supprimer.

## Retours du créateur traités
- MONDE : la visibilité initiale est de rayon axial 1. Le bastion et ses six voisins sont connus (7/217) ; les 210 autres cases utilisent la tuile originale `unknown.png` de Haven. Le rendu, la minicarte, les contours et le libellé de la sélection utilisent `visible_terrain()`, qui ne renvoie pas le biome réel hors du rayon connu. Le cadrage de la caméra est conservé grâce à une constante indépendante. Aucune découverte par clic ; la découverte réelle et persistante sera reliée aux expéditions, pas au rendu.
- B01 (Conseil) : maison civique en bois et tôle, administration maçonnée, siège monumental à ailes et escalier.
- B02 (logements populaires) : baraquements empilés, bloc à galerie et escalier, ensemble d'habitat renforcé et distribué sur trois niveaux.
- B03 (logements aisés) : maison isolée avec porche, maison confortable à oriel, résidence de pierre à ailes et vérandas.
- Neuf dessins indépendants en PNG RGBA. Source conservée dans `art_source/architectural_tiers_B01_B03_v016.png`, extraction reproductible par `tools/build_architectural_tiers_v016.py`. Chaque dessin est intégré aux trois niveaux existants, pas une maquette ni un nouvel écran. Même largeur logique (116), emprise 2×2, orientation et marge au sol ; largeur de canevas 500 px et marge de base de 8 px. Les images restent des candidates à l'appréciation du créateur.
- B24, B27, B32 et B39 approuvés par Vivien : aucune modification. B04 et B05 restent inchangés à ce stade : leur refonte doit respecter chaque orientation, longueur et pose ouverte/fermée, et les ancrages des modules. Reprendre ensuite B06 etc. dans l'ordre du catalogue, en sautant les quatre familles approuvées.
- Les trois vues, les pictogrammes HIGH, toutes les autres familles et la logique de simulation sont préservés.

## Version et sauvegardes
`0.0.16` dans Godot et les libellés, nouveau slot `sandbox_v016`, import de v015 et des anciens slots sans écraser leurs fichiers. Pas de changement de `content_version` ou de schéma de sauvegarde. Aucun gameplay de mission/expédition/collecte ajouté dans ce lot ; jalon Autonomie et collecte encore à implémenter après la recette et les retours graphiques prioritaires.

## Vérification
- 674 contrôles statiques/indépendants PASS / 0 FAIL (avec recoupements), dont 24 nouveaux contrôles ciblés : visibilité, minicarte, emprise et alpha, quatre familles approuvées protégées. Voir le journal joint `CHECKS_v0.0.16.txt`.
- Le test Godot `game/tests/ui_smoke.gd` vérifie les 217 cases, 7 connues, 210 inconnues, les 7 familles graphiques refaites au fil des deux passes, le changement de niveau et l'ancrage en jeu. Godot n'est pas installé dans cet environnement ; compilation/import, exécution headless et rendu moteur non vérifiés.
- Le ZIP contient uniquement les fichiers ajoutés ou remplacés. Vérification différentielle contre l'archive originale ; les fichiers non listés restent inchangés. Aucun cache `.godot` ni dépendance runtime supplémentaire.

## Recette locale
1. Fermer Godot (et le jeu), faire une copie de la v0.0.15, extraire le patch à la racine `Beyond_Survival_2D` (qui contient `game/`), autoriser les remplacements. Ne pas importer le ZIP comme nouveau projet.
2. Ouvrir le même `game/project.godot`, laisser réimporter les sprites, F5.
3. MONDE : vérifier le bastion, ses six voisines et la tuile brouillard au-delà ; zoom/minicarte et clic sur une tuile inconnue (le biome reste inconnu).
4. INTERNE, catalogue bâtiments : essayer les niveaux I/II/III de B01, B02 et B03 dans le jeu, vérifier silhouettes, proportions et intégration au sol. Les améliorations sont des essais graphiques, pas encore des travaux économiques.
5. Vérifier la réouverture d'une sauvegarde v015 et lancer `TESTS_WINDOWS.bat`.
