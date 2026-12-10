# Rapport v0.0.5 — Interior Towers, Gate Readability & Full-Screen UI

## Base et objectif

Base de travail : `SOUPIR_Beyond_Survival_2D_v0.0.4_DEFENSE_PASS.zip`.

Objectif de cette passe : corriger trois points de retour du créateur sans toucher à la simulation ni aux layouts livrés :

- tours trop extérieures ;
- porte encore peu lisible ;
- interface trop éloignée de la référence.

## Modifications livrées

### 1) Défenses

- Les quatre tours principales sont toujours choisies sur de vraies arêtes du périmètre, mais leur **empreinte visuelle** est décalée vers l'intérieur.
- Les zones de décor proches sont dégagées à la fois à l'intérieur et à l'extérieur afin d'éviter que forêt/souches ne collent aux bases des tours.
- Le portail principal garde sa géométrie stable de v0.0.4 et reçoit deux petites tours intérieures supplémentaires, uniquement visuelles, pour mieux lire l'entrée.

### 2) Interface

- `main.gd` a été réorganisé en surcouches HUD flottantes.
- La vue de la ville occupe tout l'écran.
- Les ressources sont regroupées en haut, le temps et la vitesse en haut à gauche, les commandes principales en bas, et le bloc de navigation/vues en bas à droite.
- Le panneau latéral de détails est masquable et se rouvre automatiquement lors d'une sélection.
- Trois vues rapides ajustent le zoom/cadrage : Monde, Bastion haut, Bastion interne.

## Contrôles statiques exécutés

| Contrôle | PASS | FAIL |
|---|---:|---:|
| `tools/check_static.py` | 29 | 0 |
| `tools/check_graphic_lab.py` | 79 | 0 |
| `tools/check_ash_pass.py` | 60 | 0 |
| `tools/check_defense_pass.py` | 40 | 0 |
| Total | 208 | 0 |

Les sorties complètes sont archivées dans :

- `docs/STATIC_CHECKS_v0.0.5.txt`
- `docs/GRAPHIC_LAB_STATIC_CHECKS_v0.0.5.txt`
- `docs/ASH_PASS_STATIC_CHECKS_v0.0.5.txt`
- `docs/DEFENSE_PASS_STATIC_CHECKS_v0.0.5.txt`

## Limites

- Godot absent de l'environnement de préparation : compilation, import réel, interactions UI et smoke tests restent à valider localement.
- Le mini-bloc carte/vues est un HUD de navigation et de cadrage ; ce n'est pas encore une vraie minimap interactive complète.
- Aucun gameplay défensif nouveau : pas de construction, pas d'upgrade, pas de gardes, pas de combat, pas de coût.

## Recette locale recommandée

1. Lancer plusieurs graines et vérifier la lisibilité de la porte.
2. Vérifier que les tours sont bien perçues à l'intérieur du périmètre.
3. Tester les trois vues rapides et le bouton d'affichage des détails.
4. Vérifier la sélection bâtiment/personne/défense, la langue FR/EN, les vitesses, la sauvegarde et le chargement.
