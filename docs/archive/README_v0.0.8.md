# SOUPIR: Beyond Survival
## v0.0.8 — Wider Interior Camera / Charcoal Bastion Plan

7 décembre 2026 — Créateur : Vivien René

Cette version suit directement la v0.0.7 validée visuellement. Elle applique les trois décisions du créateur :

1. **Vue interne** : zoom minimum plus large pour voir davantage la forêt, le chemin extérieur et l’environnement immédiat du bastion.
2. **Vue haute** : conservation du vrai plan 1:1, mais rendu poussé vers une **carte artisanale au charbon sur papier usé**.
3. **Vue monde** : architecture **définitivement hexagonale**, avec cadrage initial bien plus rapproché et zoom maximum plus fort.

## Installation

1. Décompresser le ZIP dans un **nouveau dossier** et conserver v0.0.7 en secours.
2. Importer `game/project.godot` dans Godot 4.7.2 Standard.
3. Lancer F5 : ouverture sur la vue **Interne** avec le cadrage élargi.
4. Utiliser les trois boutons de vue, la molette, `+` / `-`, glisser et `Centrer`.

## Changements principaux

| Vue | Changement | Résultat attendu |
|---|---|---|
| Interne | Zoom min. abaissé de 1.42 à 0.96 | Vue plus large, forêt alentours visible, départ du chemin plus lisible |
| Haute | Palette, fond, légende et traitement graphique retravaillés | Impression de plan dessiné au charbon sur papier usé, plus cohérent avec Soupir |
| Monde | Zoom min. relevé à 1.8 et zoom max. porté à 4.4 | Ouverture moins lointaine, navigation plus lisible autour du bastion tout en gardant la structure hexagonale |

## Sauvegardes

Écriture dans `user://sandbox_v008.json` et sa copie de secours. Lecture de compatibilité maintenue pour les sauvegardes v0.0.1 à v0.0.7.

## Vérification

Les tests Godot n’ont pas été exécutés dans cet environnement faute de moteur installé. Les scripts de test ont été mis à jour pour les nouvelles bornes de zoom et la présence des trois vues.
