# Rapport v0.0.14 — Architectural Tiers

Base exacte : `SOUPIR_Beyond_Survival_2D_v0.0.13_ILLUSTRATED_ATLAS.zip`. Les graphismes sont séparés du moteur de simulation.

## Livré
- Nouvelle planche source `art_source/architectural_tiers_sheet_9.png`, neuf composantes alpha distinctes. Découpage par composantes, nettoyage des pixels verts dominants, normalisation de la largeur PNG à 500 pixels, base alignée à 8 pixels du bas. B24, B27, B32 : nouveaux dessins spécifiques aux trois niveaux. B39 : trois nouvelles compositions modulaires avec textures existantes, racines sans verdure, abris progressifs.
- 12 sprites et 24 variantes de carte recalculées. Aucune modification du plan logique, des niveaux de simulation, des vrais modules de défense, de la brume ou de Haven. Le rendu peut varier en hauteur mais la largeur maximale de parcelle et l'ancrage restent constants.
- Quatre planches de catalogue régénérées ; comparaison ciblée `NEW_TIERS_PREVIEW_v0.0.14.jpg` ; audit des 44 familles. Les générations d'images qui ont produit des maquettes d'écran n'ont pas servi à la livraison. Le reste du catalogue ne prétend pas être artistiquement définitif.
- Nouveau slot v014 et test d'exécution prévu pour placement, trois paliers, cartes synchronisées, retrait et invariance de l'état.

## Contrôles effectivement réalisés
| Suite | PASS | FAIL |
|---|---:|---:|
| Statique générale | 34 | 0 |
| Cartographie | 22 | 0 |
| Laboratoire évolution | 210 | 0 |
| Identité v012 | 124 | 0 |
| HUD | 27 | 0 |
| Atlas v013 (hors comparaison optionnelle v012) | 72 | 0 |
| Architectural tiers v014 (comparaison avec ZIP v013 inclus) | 199 | 0 |
| Total | 688 | 0 |

Ces suites ont des recoupements. 51 fichiers protégés comparés octet pour octet à v013, 120 sprites antérieurs de catalogue inchangés ; 203 fichiers non ciblés du dossier évolutions inchangés. Tous les 44 × 3 fichiers et leurs illustrations sont présents. Les contrôles portent sur les ressources, la géométrie indépendante et les sources ; aucun test moteur exécuté ici.

## Recette locale
Godot 4.7.2 Standard : import et F5, vérifier chaque niveau des quatre familles dans les deux vues, sélection, démolition graphique et reset. Vérifier la lisibilité et la cohérence artistique. Les anciens bâtiments et leur fonctionnement de simulation ne sont pas modifiés. Les sauvegardes précédentes sont conservées en lecture et les nouveaux essais ne font pas partie de l'état de simulation.

## Suite recommandée
Couverture graphique complète, finition non complète. Voir l'audit détaillé. Reprendre le GDD v0.2 et le TDD v0.2 (jalon 2, autonomie et collecte ; puis 3, urbanisme). Ne pas inventer une seconde économie dans l'interface ni transformer les variantes de test en niveaux réels sans droits, coûts, travail et gestion des stocks.
