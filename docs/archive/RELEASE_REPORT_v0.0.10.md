# v0.0.10 — Cartographie : papier et contour des hexagones

Base : v0.0.9. Deux corrections ciblées, sans changement de gameplay.

## Carte haute
- Le rendu précédent utilisait toujours la texture sombre de cendre. Le mode papier emploie désormais une véritable texture de papier vieilli (1536 × 1024, générée de manière déterministe) et un rendu indépendant : traits de charbon, hachures de toitures, routes dessinées, symboles de forêt, encres désaturées et légende assortie.
- Le plan classique de v0.0.7 reste accessible. Dans la vue haute, le bouton en haut à droite « Plan classique » / « Plan papier » change le rendu sans changer la carte, le zoom ou la simulation. Le papier est le mode initial ; le choix reste conservé pendant la session, y compris au changement de langue.
- Les bâtiments, parcelles, routes, porte, coordonnées et interactions restent les mêmes. Les corrections de murailles de v0.0.9 ne sont pas modifiées.

## Carte du monde
- Le contour de sélection n'est plus un hexagone régulier réduit autour du centre logique : les six points sont calibrés sur la surface supérieure du dessin, en tenant compte du socle et du ratio d'image particulier de la colline.
- Le contour est dessiné avec la tuile concernée et le clic utilise la même surface projetée ; les coordonnées axiales et la génération hexagonale sont conservées. Les 34 PNG d'origine de Haven restent intacts.

## Vérification
- 32 contrôles statiques généraux, 25 contrôles HUD, 67 contrôles des trois vues, 22 contrôles ciblés cartographie : 146 PASS, 0 FAIL.
- 149 fichiers du jeu identiques octet pour octet à v0.0.9 ; sept fichiers modifiés et une nouvelle texture. Simulation, générateur et catalogues inchangés.
- Tests Godot étendus pour les 217 centres de cases et le basculement papier/classique sans modification de l'état ni de la caméra. Godot n'est pas installé ici : compilation, tests en moteur et aspect final à vérifier localement.
- Sauvegarde v0.0.10 séparée ; les neuf versions antérieures sont acceptées à la lecture.
