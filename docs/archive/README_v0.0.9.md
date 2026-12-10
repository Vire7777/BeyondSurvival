# SOUPIR: Beyond Survival
## v0.0.9 — Straighter Walls / Stable Wall Sorting

7 décembre 2026 — Créateur : Vivien René

Cette version suit directement la v0.0.8. Elle applique deux corrections visuelles demandées sur la vue interne artistique :

1. **Murailles plus droites** : le périmètre visuel conserve le bastion organique, mais les petits retours en **U** sur les flancs sont lissés pour privilégier de longues lignes droites, surtout à droite et secondairement à gauche.
2. **Stabilité d’affichage** : l’ordre de rendu est désormais déterministe, afin d’éviter les sautes de murailles et les recouvrements qui changent quand les habitants se déplacent.

## Changements principaux

- Lissage léger du contour **uniquement pour le rendu des remparts**. La logique de carte, les routes, les bâtiments, les parcelles et la porte restent inchangés.
- Extraction du périmètre à partir d’une **silhouette visuelle adoucie**, ce qui réduit les créneaux en U non désirés sur les côtés.
- Comparateur de profondeur renforcé : à profondeur égale, le tri utilise aussi la position et un identifiant stable.
- Petit biais stable ajouté aux modules de mur pour empêcher les échanges d’ordre visuel frame à frame.
- Slot de sauvegarde séparé : `user://sandbox_v009.json`, avec lecture compatible des sauvegardes `v0.0.1` à `v0.0.8`.

## Vérification locale conseillée

1. Lancer plusieurs bastions et vérifier particulièrement le **côté droit** et le **côté gauche** de l’enceinte.
2. Accélérer le temps et observer les déplacements des habitants : les murs ne doivent plus sembler glisser l’un sur l’autre.
3. Vérifier que la porte reste correctement ouverte et lisible.
4. Vérifier que la carte haute et la carte monde restent inchangées par rapport à v0.0.8.
