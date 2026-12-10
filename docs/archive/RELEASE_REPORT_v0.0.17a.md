# RELEASE REPORT v0.0.17a — Style reboot lot 1

## Base
- Base attendue : **v0.0.16d**
- Cible : **v0.0.17a**

## Contenu du lot
Reprise graphique des six premières familles du catalogue :
- B01 Maison du Conseil
- B02 Logements populaires
- B03 Logements aisés
- B04 Porte et caserne
- B05 Enceinte
- B06 Eau / filtration

## Raison de la reprise
Retour créateur :
- les proportions et la progression étaient bonnes,
- mais la direction artistique dérivait vers du **moyenâgeux**,
- la présence de vert/plantes était incompatible,
- l'univers doit redevenir un **bastion industriel post-apocalyptique sous cendre**.

## Décisions visuelles appliquées
- Cendre visible sur toutes les toitures et surfaces horizontales.
- Zéro végétation.
- Matériaux de récupération systématiques : bois, tôle, bâches, tuyaux, béton/pierre.
- Éclairage chaud interne pour garder la lisibilité.
- Niveaux I/II/III conservés dans leur logique d'évolution.

## Compatibilité pipeline
- B01/B02/B03/B06 : PNG finaux remis à **500 px de large** pour rester compatibles avec le test `ui_smoke.gd`.
- B04/B05 : PNG finaux remis aux largeurs habituelles des défenses (**401 / 412 / 418 px**).
- `game/content/evolution_art.json` mis à jour sur les provenances B01–B06.

## Vérifications hors moteur
- Présence des 18 PNG finaux : OK
- Dimensions finales conformes à la convention du lot : OK
- JSON reformaté et valide : OK
- Documentation de charte ajoutée : OK

## Limites
- Godot n'a pas été exécuté ici.
- Vérification locale recommandée : Graphic Lab, ancrages, lecture des silhouettes, absence de dérive verte, cohérence d'ensemble avec la référence prioritaire.
