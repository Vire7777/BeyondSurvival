# v0.0.18d — Correctif B03/B04/B05

Base : v0.0.18b ou v0.0.18c ART FIX. Ce patch remplace le correctif incomplet 18c. Il ne faut pas réinstaller 18c après celui-ci.

- B03 : trois silhouettes entières, séparées par composantes alpha, sans fragments voisins. Les largeurs visibles sont 268/342/402 pixels sur canevas 500, à échelle de rendu commune 116 unités. Les axes mesurés sont recalés à 2:1, sans dilatation verticale de l'image. Le centre au sol est recalculé par niveau. Les statues sont dans l'illustration approuvée ; aucune plante extérieure n'est ajoutée.
- B05 : 108 modules détaillés en bois, métal et béton, sur les mêmes longueurs et ancrages que v0.0.18b. Détail pictural original transféré à échelle uniforme par bandes de travées, avec les deux orientations exactes de la grille et une hauteur nominale commune. L'intérieur est basé sur la dernière planche validée ; l'extérieur sur les illustrations détaillées antérieures, moins chargées en renforts. Les petites tours du dessin de référence ne sont pas répétées sur chaque travée, les tours du jeu B22 restent inchangées.
- B04 : 48 textures actives de portes ; les faces extérieures utilisent les dessins détaillés ouverts/fermés appariés, les faces intérieures l'illustration approuvée, avec une ouverture pratiquée dans le dessin et les vantaux repliés. Les variantes compactes omettent les ailes latérales et l'abri de guet débordant. Les dimensions, ancrages, orientations et références de fichiers sont conservés.
- Les miniatures B04/B05 sont les découpes alpha des textures réellement utilisées sur la carte ; aucune illustration de concept indépendante.
- B01, B02, B06–B44 et toute la simulation restent inchangés. Le code de présentation n'est touché que pour afficher la version.

Les planches QA montrent les PNG finaux et non de nouvelles maquettes. Les tests hors moteur ne remplacent pas une exécution Godot ; l'appréciation artistique et la perspective locale du dessin restent à valider dans le jeu.
