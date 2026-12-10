# SOUPIR: Beyond Survival
## v0.0.5 — Graphic Lab / Interior Towers & Full-Screen UI

7 décembre 2026 — Créateur : Vivien René

Cette version poursuit v0.0.4 avec les retours du créateur : les tours sont désormais clairement placées à l'intérieur des remparts, l'entrée lit mieux comme une porte défendue, et l'interface se rapproche davantage de la maquette de référence avec une ville visible en plein écran.

## Installation

1. Décompresser le ZIP dans un **nouveau dossier**.
2. Importer `game/project.godot` dans Godot 4.7.2 Standard.
3. Laisser terminer l'import des images, puis lancer avec F5.
4. Tester surtout les boutons **World / Bastion high / Inner bastion**, le masquage des détails, la sélection des bâtiments/défenses et le cadrage.

Tous les assets nécessaires sont inclus. Aucun téléchargement, aucun addon et aucun modèle 3D ne sont requis pour jouer. Les scripts Python sont uniquement des outils facultatifs de contrôle et de prévisualisation.

## Changements visibles

- **Tours intérieures** : les quatre tours principales gardent leur logique défensive par direction, mais leur sprite est désormais placé visuellement à l'intérieur du périmètre au lieu de déborder vers l'extérieur.
- **Porte plus lisible** : le portail principal garde la géométrie stable de v0.0.4, mais deux petites tours de garde sont ajoutées à l'intérieur pour renforcer la lecture visuelle de l'entrée comme un vrai point défensif.
- **Nouvelle UI** :
  - la ville occupe tout l'écran ;
  - les ressources sont regroupées en haut dans une barre plus discrète ;
  - le jour et les vitesses sont en haut à gauche ;
  - les actions principales sont en bas ;
  - le bloc carte/vues est en bas à droite ;
  - le panneau de détails est flottant, masquable, et réapparaît à la sélection.
- **Vues rapides** : `World`, `Bastion high`, `Inner bastion` règlent le zoom/cadrage pour se rapprocher du comportement demandé dans la maquette.

## Sauvegardes et compatibilité

La compatibilité de lecture avec les sauvegardes précédentes est conservée. Les défenses restent dérivées de la carte chargée. Cette livraison ne modifie toujours ni l'économie, ni la politique, ni les règles de combat, ni les coûts de construction.

## Vérification

- 208 contrôles statiques réussis : 29 généraux, 79 Graphic Lab, 60 Ash Pass, 40 Defense Pass.
- `docs/DEFENSE_ASSEMBLY_PREVIEW.jpg` a été régénéré pour refléter la nouvelle implantation visuelle des tours et de l'entrée.
- Godot n'est pas installé dans l'environnement de préparation : cette version doit être validée localement dans l'éditeur et en exécution réelle.

Consulter aussi `docs/README_v0.0.5.md` et `docs/RELEASE_REPORT_v0.0.5.md`.
