# v0.0.16c — Shared isometric orientation

## Retours du créateur
Le style des B01–B03 est apprécié et le rééquilibrage des tailles en v0.0.16b est jugé nettement meilleur. Le retour suivant demande une orientation commune, en prenant notamment la cuisine commune B10 comme exemple de perspective cohérente avec le terrain.

## Réalisation
- Neuf nouveaux sprites individuels B01, B02 et B03, niveaux I–III, issus d'une nouvelle planche source. Les dessins montrent deux façades, avec la façade principale du côté inférieur gauche comme B10. Il s'agit de dessins axonométriques, pas de modèles 3D mathématiquement projetés : la cohérence de l'angle est à confirmer visuellement en jeu.
- Largeurs visibles (px sur canevas 500 px) : B01/B03 288, 376, 455 ; B02 280, 366, 445. Exactement les largeurs de v0.0.16b. Les hauteurs évoluent naturellement avec les nouvelles silhouettes. Centrage horizontal et marge inférieure de 8 px. Largeur de rendu nominale 116 et parcelles logiques 2x2 inchangées.
- Aucun changement des sprites B10, B24, B27, B32 et B39, des défenses, de la caméra, des agents, de la carte, de l'économie, de la logique de construction ou des sauvegardes. Même slot compatible v016.
- Planche source et script d'extraction conservés hors runtime. Nouveau contrôle de régression `tools/check_v016c.py`. Le test ciblé v016 accepte également les tailles approuvées après correction v016b.

## Vérification
706 contrôles statiques/indépendants PASS / 0 FAIL, certains se recoupant. Voir `CHECKS_v0.0.16c.txt`. Contrôle visuel des sprites extraits à échelle commune et de leur progression. Godot n'est pas installé dans cet environnement : aucune exécution moteur, aucun contrôle du rendu réel ni validation utilisateur prétendue.

## Recette locale
Fermer Godot, extraire le patch à la racine de v0.0.16b, accepter les remplacements, relancer F5. Comparer les niveaux I/II/III de B01–B03 à B10, puis vérifier leur implantation sur les rues. Tester également sur les bâtiments existants et sur les parcelles libres du laboratoire. Le correctif ne porte pas sur le reste des familles. Prochain ordre artistique : B04, B05, B06, etc. Les quatre familles approuvées restent protégées. Le jalon de simulation Autonomie et collecte est encore à réaliser.
