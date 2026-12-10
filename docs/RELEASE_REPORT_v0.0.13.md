# Rapport v0.0.13 — Illustrated Bastion Atlas

## Objectif
Intégrer dans le jeu la carte HIGH proche de la référence illustrée validée par Vivien, sans livrer une maquette figée. Conserver le plan vertical classique, les trois vues, les essais d'évolutions et les règles de simulation antérieures.

## Livré
- Rendu HIGH cavalier dynamique, projection affine et inverse, paper/legend/forest textures, blasons, routes, remparts et porte en élévation, détails des vrais bâtiments et de leurs niveaux. Le choix graphique est un compromis : la référence montre un bastion plus dense, alors que le jeu conserve ses neuf bâtiments et ses parcelles vacantes réelles. Les contours suivent les véritables murs.
- Nouvelle bibliothèque cartographique : 132 illustrations de bâtiment, 3 textures de façade de rempart, 6 dessins de porte (trois niveaux, poses ouverte et fermée), 4 objets forestiers et 1 feuillet de légende, soit 146 PNG, plus la texture de fond papier. Le plan classique et les pictogrammes v012 restent présents.
- 33 variantes de bâtiment affinées dans 11 familles avec des fixtures fonctionnels texturés, en conservant les silhouettes de niveau de la v012. Les autres assets v012 sont conservés ou nettoyés pour les dominantes vertes identifiées; pas de promesse de 44 familles artistiquement définitives. Une tentative de génération de nouvelles planches n'a pas fourni d'asset exploitable dans cette passe; les améliorations utilisent les ressources disponibles.
- La sélection de la carte utilise centres de parcelle, blasons, masques alpha des silhouettes et polygones de façade. Minimap et zoom passent par la même transformation inverse. La porte est synchronisée dans les deux vues locales.
- Les 3 niveaux, la démolition graphique réversible, les placements de test, la brume et la transparence de sélection de la v012 sont maintenus. Aucun nouveau gameplay défensif ni économique.
- Nouveau slot de sauvegarde v013; anciens formats acceptés.

## Tests effectués
| Suite statique indépendante | PASS | FAIL |
|---|---:|---:|
| Général | 34 | 0 |
| Cartographie | 22 | 0 |
| Laboratoire évolution | 210 | 0 |
| Identité (contrôle historique adapté à la nouvelle vue) | 124 | 0 |
| HUD | 27 | 0 |
| Atlas v013 | 84 | 0 |
| Total | 501 | 0 |

Ces suites comportent des recoupements. 43 fichiers protégés de v012 vérifiés à l'identique. Les contrôles portent sur les ressources, les données, la géométrie indépendante, la compatibilité des sauvegardes et le raccordement des sources. Ils ne constituent pas une compilation.

## Limites / recette locale
Godot absent et téléchargement du moteur inaccessible. Aucun test de moteur exécuté ici. Les tests inclus ont été étendus pour les assets d'illustration, le clic sur les blasons, l'inverse de projection et la synchronisation de la porte. Lancer les tests Windows ou F5. Tester en priorité HIGH (style illustré / classique), zoom, sélection, niveaux 1 à 3, clic sur un rempart, pose de porte, démolition et réinitialisation. Comparer les dessins à la référence; la direction artistique reste à affiner, en particulier les familles modulaires anciennes et la richesse visuelle du bastion.
