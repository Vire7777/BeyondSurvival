# Rapport v0.0.8 — Wider Interior Camera / Charcoal Bastion Plan

## Base et objectif

Base : v0.0.7. Le créateur a validé la séparation des trois vues, puis a demandé trois ajustements ciblés :

- **Vue interne** : le zoom minimum devait reculer davantage pour montrer le pourtour du bastion, la forêt et le départ du chemin.
- **Vue haute** : la géométrie et les données devaient rester identiques, mais le rendu devait quitter un aspect trop “jeu” pour se rapprocher d’une carte artisanale sur papier usé, au charbon.
- **Vue monde** : l’architecture hexagonale de type Haven est retenue définitivement ; le cadrage initial devait être beaucoup plus rapproché et le zoom maximum nettement augmenté.

## Modifications techniques

- `presentation/graphic_lab_view.gd` : borne minimale interne abaissée à `0.96`, sans changer la borne maximale `2.85`. Le cadrage initial de la vue interne suit cette nouvelle borne minimale.
- `presentation/strategic_plan.gd` : nouveau traitement visuel du fond papier, palette plus sépia/charbon, bords de feuille usée et légende adaptée. La géométrie 1:1, les bâtiments, les parcelles, les routes, la porte et les tours restent inchangés.
- `presentation/world_map.gd` : architecture hexagonale conservée ; zoom min. `1.8`, zoom max. `4.4`, et `fit_map()` ouvre désormais sur le nouveau cadrage rapproché.
- `game/tests/ui_smoke.gd` : seuils de zoom interne mis à jour ; contrôles ajoutés pour les nouvelles bornes de la vue monde.
- `persistence/save_system.gd` : nouveau slot `sandbox_v008` avec lecture compatible des formats `0.0.1` à `0.0.8`.

## Contrôles

Aucune exécution Godot n’a été possible dans cet environnement. Les contrôles restent donc statiques. La recette à effectuer sur la machine du créateur est :

1. **Interne** : vérifier que le zoom minimum laisse voir nettement plus de forêt et le départ du chemin hors bastion.
2. **Haute** : vérifier que la carte donne bien une impression de plan dessiné au charbon sur papier usé, sans perdre la lisibilité.
3. **Monde** : vérifier que l’ouverture est bien rapprochée, que le zoom minimum correspond à l’ancien zoom fort, et que le zoom maximum permet d’approcher davantage le bastion et ses hexagones voisins.
4. Vérifier EN/FR, changement de vue, sauvegarde, chargement, et absence de réinitialisation des caméras pendant le temps simulé.
