# v0.0.20b — B17 et B18

Les trois niveaux du dispensaire et de la pharmacie ont été reconstruits à partir de volumes projetés en orthographie, puis exportés en sprites 2D transparents. Les axes au sol vérifiés correspondent à (32, 16) et (−32, 16) par case. Le terrain du jeu apparaît jusqu’au contact des murs, des marches et des poteaux. Chaque niveau a son centre au sol mesuré et se loge dans une parcelle de 2 × 2 cases.

Le dispensaire en planches devient une infirmerie avec une aile attenante, puis un hôpital avec une entrée abritée et un étage de soins. La pharmacie à comptoir devient un atelier de remèdes, puis un laboratoire avec des baies quadrillées et une installation d’extraction en toiture.

Godot 4.7.2 a exécuté l’import, les 29 tests de simulation et la suite d’interface, dont la pose et le changement de niveau des deux familles. Le contrôle visuel des sprites sur le terrain de cendre, avec un habitant à échelle commune, a été effectué hors moteur.

| Sprite | Largeur du dessin (px) | Marge minimale au sol (cases) |
|---|---:|---:|
| b17_l1.png | 278 | 0.482 |
| b17_l2.png | 367 | 0.317 |
| b17_l3.png | 437 | 0.184 |
| b18_l1.png | 259 | 0.469 |
| b18_l2.png | 356 | 0.333 |
| b18_l3.png | 433 | 0.183 |
