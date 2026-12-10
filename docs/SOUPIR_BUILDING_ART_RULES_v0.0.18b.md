# SOUPIR — Building art rules v0.0.18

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

## 11. Projection mesurée et faces des défenses (v0.0.18)
- La seule référence géométrique est la projection du moteur : `(x-y)*32, (x+y)*16`. Les axes au sol sont +0,5 et -0,5 (±26,565°), les verticales restent verticales. Ne jamais se contenter d'une consigne « isométrique » au générateur, ni d'un miroir horizontal.
- Pour des dessins préexistants, isoler les silhouettes entières, relever deux arêtes architecturales parallèles au sol, puis rectifier les axes par transformation affine. Vérifier visuellement les fondations, les corniches, les portes et les proportions; un dessin 2D peut conserver des variations locales de perspective. Si le redressement déforme l'architecture, reconstruire le volume sur une géométrie 2:1, plutôt que multiplier les étirements.
- Les bâtiments ordinaires conservent leurs parcelles logiques 2x2 et la largeur nominale de 116 unités. Les largeurs opaques augmentent avec les niveaux. Le centre au sol est calibré séparément de la boîte du sprite grâce à `ground_anchor_px`; l'ombre évolue avec `ground_width_px`. Les familles non reprises conservent leur placement précédent.
- Les remparts et portes utilisent de vrais modules géométriques 2:1, avec les mêmes extrémités, longueurs, positions et ancrages qu'avant. Le côté visible est extérieur lorsque la normale extérieure est +x ou +y. Les faces extérieures sont jointives, sans renforts horizontaux ou diagonaux saillants; les faces intérieures ont traverses, ossature et chemins de ronde. B04 et B05 ont des capots et toits chargés de cendre. Les miniatures proviennent des modules de jeu.
- Ne pas changer les IDs ni les types de bâtiment. B01 = bâtiment du pouvoir avec emblème du Conseil et entrée civique ; B02 = habitat collectif populaire ; B03 = résidence aisée, confort, ornements récupérés, fenêtres et terrasses ; B06 = collecte et stockage de l'eau. Vérifier les correspondances sémantiques avant import.
- QA obligatoire : comparer les trois niveaux des véritables sprites finaux sur des parcelles 2:1 au même zoom, mesurer les largeurs et les ancrages, vérifier le vrai côté des murs, les poses de porte, les autres familles et la compatibilité des sauvegardes. Une planche de vérification hors moteur n'est pas une capture de Godot.

## 12. Identité fonctionnelle et contrôle des défenses
- B01 : grande salle publique, entrée et emblème civiques, silhouette plus horizontale qu'une demeure de noble. B03 : résidence privée aisée, confort et ornements récupérés. Ne pas employer une silhouette interchangeable pour les deux.
- Ne jamais étirer un dessin de porte ou de mur pour le placer dans tous les canevas de modules. Contrôler les coordonnées du sol, les deux directions, chaque longueur et le passage dans les deux poses. Une image séduisante seule n'est pas une validation.
- Ne pas sacrifier la profondeur et le volume par des étirements verticaux excessifs. Contrôler les trois niveaux à zoom identique sur leur parcelle.


## Addendum obligatoire v0.0.18b
- B01 doit former une halle civique compacte et profonde, et non une barre etroite ou une residence.
- B03 conserve le luxe de recuperation mais ses aretes de reference suivent les deux diagonales de la parcelle 2:1. Ne pas simplement retourner le sprite ou le dilater en hauteur.
- Pour les remparts B05, hauteur structurelle commune des trois niveaux : 40 unites du monde. Pour la porte B04, piliers de 47 unites et passage de 38. Epaisseur et materiaux peuvent changer; raccords, ancrages et ouverture ne changent pas. Ne jamais etirer l image entiere pour simuler un niveau superieur. Appliquer les materiaux a une geometrie dessinee a sa hauteur finale, conserver une densite de texture stable.
- Une verification de deux aretes mesurees ne garantit pas la perspective de tous les elements peints : verifier aussi les PNG finaux sur parcelles puis dans Godot.
