# SOUPIR — Building art rules v0.0.17d

## Objectif
Référentiel commun pour toute future création/reprise de bâtiment dans **SOUPIR: Beyond Survival 2D**.

## 1. Univers obligatoire
- Monde **industriel post-apocalyptique**.
- Lecture visuelle entre **Fallout / Mad Max / Wasteland / bastion industriel de récupération**.
- Jamais médiéval pur, jamais village rustique, jamais fantasy.

## 2. Cendre permanente
- La cendre tombe en permanence. C’est de la cendre grise et sèche, jamais de la neige ni de la glace.
- Tous les toits, rebords, bâches, tuyaux horizontaux, passerelles et plateformes doivent montrer de la cendre.
- Toitures souvent pentues ou à relief pour laisser glisser la cendre.
- La cendre doit être visible sans envahir au point de masquer totalement la lecture du bâtiment.

## 3. Végétation interdite
- **Aucune végétation verte à l’extérieur.** Les cultures sont enfermées et protégées de la cendre.
- Pas de mousse, lierre, herbe, potager extérieur, arbre décoratif ni jardinière.
- Si une production végétale existe, elle doit être **protégée en serre**.

## 4. Matériaux autorisés
- Bois récupéré, planches, poutres, palettes.
- Tôles, plaques rivetées, métal rouillé, grillage, garde-corps.
- Tuyaux, conduites, réservoirs, filtres, ventilations.
- Bâches, tissus, rafistolages, auvents, tentures usées.
- Pierre et béton surtout aux niveaux avancés.

## 5. Progression visuelle des niveaux
### Niveau I
- Plus modeste, bricolé, survie immédiate.
- Bois et bâches dominants, tôle ponctuelle.
- Peu d'équipements lourds.

### Niveau II
- Plus structuré, plus dense.
- Tôle et tuyauterie plus présentes.
- Circulations extérieures, plateformes, renforts, volume accru.

### Niveau III
- Plus vaste, plus stable, plus institutionnel/industriel.
- Mélange bois + tôle + béton/pierre.
- Détails fonctionnels plus nombreux : réservoirs, ventilation, conduites, passerelles, annexes.

## 6. Orientation et composition
- Perspective isométrique/axonométrique commune validée par le projet.
- Toujours une lecture claire des deux façades principales.
- Bâtiment isolé sur fond transparent.
- Pas de décor de sol inutile ; seulement la base propre au bâtiment.
- Base/ancrage stable entre les trois paliers d'une même famille.

## 7. Ambiance et détails
- Lumières intérieures chaudes acceptées et souhaitables.
- Couleurs globales : gris, brun, métal rouillé, cendre, tissus ternes.
- Détails attendus : caisses, garde-corps, raccords, renforts, cheminées, valves, réservoirs, lampes, auvents.
- Pas d'éléments modernes trop propres ni de surfaces neuves brillantes.

## 8. Cas particulier : agriculture
- Pas de cultures extérieures sous cendre.
- Production végétale en **serres** : d'abord bâches plastiques, puis verrières plus grandes.
- Toits de serre pentus, chargés de cendre, avec lampes intérieures visibles.

## 9. Règle de validation rapide
Avant d'accepter un bâtiment, vérifier :
1. Est-ce lisible comme **SOUPIR** ?
2. Est-ce assez **industriel** ?
3. La **cendre** est-elle visible ?
4. Y a-t-il **zéro végétation verte** ?
5. La progression I → II → III est-elle claire ?
6. L'ancrage et la taille logique restent-ils compatibles avec le jeu ?

## 10. Pipeline obligatoire (correctif v0.0.17d)
- Identifier la planche par son contenu et son ID Bxx, jamais par un nom généré automatiquement ou l’ordre de retour du générateur. Vérifier visuellement les trois niveaux.
- Interdiction de découper une planche en trois bandes égales. Isoler les trois silhouettes par composantes connexes du canal alpha; vérifier leurs vraies limites et les espaces libres entre elles. Rejeter une planche ambiguë plutôt que de découper un bâtiment.
- Les bâtiments ordinaires utilisent un canevas transparent de 500 px de large et un ancrage constant à la base (8 px de marge basse). Ne pas agrandir les petits paliers pour remplir leur canevas. Respecter les largeurs approuvées et vérifier l’échelle par rapport aux habitants.
- Pour B04/B05/B22, les miniatures doivent provenir des modules effectivement rendus en jeu; ne pas substituer une illustration conceptuelle aux poses et tronçons raccordables.
- Contrôler les PNG finaux réellement chargés par Godot, pas seulement la planche source : silhouette entière, absence de fragments voisins, bon ID, fond transparent, croissance des trois niveaux. Conserver un relevé de provenance (nom et empreinte de la source, limites de découpe, empreinte finale).
- Mycélium : plateaux, racks et chambres abritées; pas de plantes décoratives. Les cultures végétales, y compris B39, doivent être en serres fermées à toiture inclinée, bâche plastique initiale puis verrières plus grandes, éclairage intérieur, cendre glissant vers les côtés.
- Vérifier le numéro affiché dans Godot et fournir exclusivement un ZIP différentiel avec lien de téléchargement.
