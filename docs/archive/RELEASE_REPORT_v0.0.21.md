# v0.0.21 — B19 à B23

Le marché B19 passe des étals sous bâches à une halle puis à un marché régional à deux travées couvertes. La cour des expéditions B20 présente sacs et panneaux de mission, puis un dépôt avec chariot et un relais avec portique de chargement. La caserne B21 progresse d’une cour d’exercice à une caserne aux ailes renforcées puis à un centre de commandement avec mât de signal. La maison des assemblées B23 présente des bancs face à un pupitre, puis une salle annexe et enfin plusieurs espaces de réunion.

La tour de guet B22 conserve son premier niveau en bois. Les deux niveaux suivants distinguent une galerie d’observation sur une ossature en acier et un poste fermé sur un fût renforcé. Les miniatures proviennent des textures réellement utilisées sur la carte. La largeur nominale au placement et la position des tours sur les remparts sont conservées.

Les douze sprites ordinaires sont projetés suivant les axes (32, 16) et (−32, 16). Les structures, marches et accessoires au sol se placent dans leur parcelle de 2 × 2 cases. Les toits, rebords et bâches portent de la cendre, avec des matières reprises des ateliers existants. Les espaces ouverts laissent voir le terrain.

Godot 4.7.2 a exécuté l’import, les 29 tests de simulation et la suite d’interface étendue aux quatre bâtiments et aux trois niveaux des quatre tours du périmètre. La comparaison visuelle des sprites sur parcelle et des tours sur les remparts a été effectuée hors moteur. La composition des tours emploie la texture de terrain et les rectangles de rendu exportés de la scène Godot.

| Sprite | Largeur visible en unités du jeu | Hauteur visible en unités du jeu | Marge minimale au sol (cases) |
|---|---:|---:|---:|
| b19_l1.png | 52.9 | 51.0 | 0.528 |
| b19_l2.png | 63.8 | 60.6 | 0.416 |
| b19_l3.png | 85.4 | 71.5 | 0.288 |
| b20_l1.png | 49.2 | 40.6 | 0.554 |
| b20_l2.png | 71.7 | 54.1 | 0.419 |
| b20_l3.png | 83.1 | 65.9 | 0.289 |
| b21_l1.png | 62.9 | 50.6 | 0.489 |
| b21_l2.png | 73.1 | 62.6 | 0.421 |
| b21_l3.png | 79.1 | 79.3 | 0.278 |
| b23_l1.png | 58.7 | 44.8 | 0.531 |
| b23_l2.png | 66.4 | 54.3 | 0.412 |
| b23_l3.png | 82.1 | 69.6 | 0.310 |
| b22_l2.png | 55.4 | 113.9 | 0.652 |
| b22_l3.png | 54.6 | 112.0 | 0.670 |
