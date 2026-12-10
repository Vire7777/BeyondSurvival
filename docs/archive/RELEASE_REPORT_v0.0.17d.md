# v0.0.17d — Sprite recovery

Base compatible : v0.0.17b FULL ou v0.0.17c. Ne pas utiliser les patches 17a/17b/17c après celui-ci.

## Causes et corrections
- Les premières planches avaient été coupées en trois bandes arbitraires. La deuxième ou troisième architecture commençait avant la limite de bande, produisant des morceaux voisins. B01 et B04 avaient également été intervertis.
- Les 18 planches ont été réidentifiées visuellement. Les 48 variantes de bâtiments ordinaires B01–B03 et B06–B18 sont extraites par leurs propres composantes alpha, avec marges fixes et échelle progressive. Les 6 miniatures B04/B05 sont à nouveau les vrais modules de défense déjà présents; les nouveaux dessins de porte/enceinte restent des concepts à adapter aux raccords.
- Les tailles visibles des bâtiments B01–B03 et B06–B09 se fondent sur celles des versions 0.0.16c et 0.0.16d; B10–B18 utilisent 280/385/470 px visibles sur un canevas nominal de 500 px. Pas de changement de parcelle ni de simulation.
- Les trois planches de QA dans ce dossier montrent les PNG finaux réellement référencés par le jeu, à échelle commune.
- Version affichée dans le HUD et project.godot corrigée. Slot de sauvegarde v016 conservé. Tests de prévisualisation étendus aux 20 familles ordinaires concernées, dont quatre anciennes familles protégées.

## Tests hors moteur
- 206 contrôles de production des sprites réussis.
- STATIC RESULT: 34 PASS / 0 FAIL
- EVOLUTION LAB RESULT: 210 PASS / 0 FAIL
- THREE VIEWS STATIC RESULT: 67 PASS / 0 FAIL
- GRAPHIC LAB STATIC RESULT: 79 PASS / 0 FAIL
- LIVING BASTION RESULT: 260 PASS / 0 FAIL
- V017D RESULT: 162 PASS / 0 FAIL
- Le contrôle historique v015 a d’abord signalé les modifications voulues B10–B18. Son exclusion explicite a été actualisée, puis les autres fichiers protégés vérifiés à nouveau.
- Aucune exécution Godot possible dans cet environnement; recette locale indispensable. Aucun changement de comportement des modules de défense, de la carte, des personnages ou des sauvegardes.
