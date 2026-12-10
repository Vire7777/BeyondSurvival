# v0.0.18a — Civic architecture & detailed defenses

Base : v0.0.18. Remplace `SOUPIR_Beyond_Survival_2D_PATCH_v0.0.18_B01_B05_refresh.zip` ; ne pas superposer cet ancien refresh ensuite.

## B01
Trois salles civiques, développées en largeur et profondeur plutôt que comme des maisons hautes : salle d'assemblée de récupération, administration, siège élargi. Emblèmes du Conseil, entrée publique et grande halle. Matériaux industriels récupérés et toits cendreux. Silhouettes découpées par composantes alpha, arêtes de référence rectifiées à ±0,5. Les dessins 2D ne garantissent pas une projection parfaite pour chaque détail local.

## B03
Dessins du refresh conservés, largeurs visibles 286/375/454 px, centre au sol recalibré.

## B04/B05
Le refresh brut comprimait des tronçons de trois cellules dans des tronçons courts, inversait l'orientation A/B et décalait les passages. Les couleurs et détails des dessins approuvés sont maintenant reprojetés sur les silhouettes exactes v0.0.18. Cela préserve les positions, raccords et poses ; les silhouettes des défenses restent celles de la v0.0.18, pas des copies littérales des nouvelles planches conceptuelles. Les anciens assets de secours (ash_pass/defense_pass) restent ceux de la v0.0.18.

## Vérifications hors moteur
- 156 modules : dimensions et canal alpha identiques à v0.0.18.
- 78 paires A/B : miroir exact.
- 24 paires de portes ouvertes/fermées : contrôle du passage central.
- 6 miniatures : dérivées des modules réellement chargés.
- B01/B03 : trois niveaux complets, transparence, largeur et hauteur progressives, bornes du terrain.
- Toutes les entrées de catalogue hors B01/B03/B04/B05 inchangées.
- Godot non exécuté ; recette visuelle nécessaire.

## Installation
Fermer Godot, extraire ce ZIP à la racine du projet v0.0.18 et accepter les remplacements.
