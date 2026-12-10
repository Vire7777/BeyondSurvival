# Rapport v0.0.9 — Straighter Walls / Stable Wall Sorting

## Base et objectif

Base : v0.0.8. Après validation des trois vues, le créateur a signalé deux défauts visuels dans la vue interne Graphic Lab / Ash Pass :

- certaines murailles formaient des **retours en U** indésirables, surtout sur le flanc droit ;
- lors des déplacements d’habitants, des **sautes visuelles de murailles** apparaissaient, comme si des tronçons changeaient d’ordre de recouvrement.

## Modifications techniques

- `presentation/ash_environment.gd` : ajout d’une **silhouette visuelle lissée** du bastion. Cette silhouette remplit seulement de petites concavités latérales pour le rendu des remparts et du glacis brûlé, sans modifier la carte logique. Les modules de mur reçoivent un biais de profondeur très faible mais stable.
- `presentation/graphic_lab_view.gd` : application du même lissage au fallback de remparts, pour garder le même comportement si l’environnement enrichi n’est pas actif.
- `presentation/town_view.gd` : comparateur `_depth_less()` renforcé pour fournir un ordre totalement déterministe à profondeur égale (profondeur, puis position, puis identifiant stable, puis type).
- `persistence/save_system.gd` : nouveau slot `sandbox_v009`, lecture compatible maintenue pour `0.0.1` à `0.0.8`.

## Effet attendu

- Les murailles latérales doivent paraître **plus droites** et moins crénelées en U.
- Les remparts ne doivent plus se **réordonner visuellement** quand la foule bouge ou quand le tri par profondeur est recalculé.
- La porte, les tours, les routes, les bâtiments, la simulation et les autres vues ne changent pas.

## Limite

Aucune exécution Godot n’a été possible dans cet environnement. La version a été préparée statiquement ; la recette visuelle finale doit donc être faite sur la machine du créateur.
