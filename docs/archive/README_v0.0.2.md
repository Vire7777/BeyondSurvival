# SOUPIR: Beyond Survival
## v0.0.2 — Graphic Lab / Organic Bastion

**7 décembre 2026 — Créateur : Vivien René**

Nouvelle version source, basée sur la v0.0.1 que Vivien a confirmée fonctionnelle dans Godot 4.7.2. Le but de cette livraison est de tester la direction artistique et la navigation libre dans la ville, non d'ajouter de nouvelles mécaniques économiques ou politiques.

## Installation

1. Décompresser le ZIP dans un **nouveau dossier**, sans écraser v0.0.1.
2. Dans Godot 4.7.2 Standard, importer `game/project.godot` et laisser l'importation des images se terminer.
3. Appuyer sur F5. Le Graphic Lab est activé au démarrage. Aucun téléchargement supplémentaire, aucun addon, aucun modèle 3D.
4. Appuyer sur ×4 pour observer les résidents et les activités de la simulation existante.

## Commandes

- **Lab / Labo** : alterner le nouveau rendu et le rendu géométrique de diagnostic. La partie en cours n'est pas réinitialisée.
- **Full view / Vue large** : masquer le panneau de gestion sur PC pour agrandir la ville. Sélectionner un habitant ou un bâtiment réouvre ses informations.
- **Ash / Cendre** : activer ou désactiver les particules atmosphériques 2D.
- **Names / Noms** : afficher ou masquer le nom des bâtiments.
- **Molette / + / −** : zoom ; **Fit / Centrer** : vue d'ensemble.
- **Glisser** pour déplacer la caméra. Après un clic sur la carte, utiliser aussi les flèches ou ZQSD/WASD. Aucun avatar n'est contrôlable. Le dirigeant reste une personne mortelle de la simulation, et non une unité jouable.
- **FR / EN** : langue. Les fonctions de rationnement, journal, temps, sauvegarde et diagnostic restent présentes.
- Sur petite fenêtre, le bouton carte/détails permet d'alterner les deux panneaux. Le toucher (émulation souris) reste à tester sur appareil réel.

## Éléments livrés

- 8 sprites de bâtiments originaux découpés sur une planche générée, avec transparence, silhouettes différenciées et éclairage intégré : Conseil, logements populaires et aisés, caserne, citerne, entrepôt, manufacture d'insectes, restaurant.
- 61 images de runtime (dont les huit bâtiments, le terrain, l'ombre, les murs, les props et 36 poses de personnages) ; géométrie carrée masquée dans le rendu artistique.
- 12 modèles de ville présélectionnés par la graine : 21 x 21 cellules internes, 16 parcelles, 9 bâtiments, accès reliés, enceinte irrégulière. Les modèles restent semi-procéduraux, et non un générateur urbain final. Nouvelle disposition pouvant modifier la durée des déplacements, sans modification des règles de simulation.
- Sol continu, chemins à bords moins nets, profondeur des sprites, murs et décor séparés, affichage des habitants réels. Les personnes à l'intérieur d'un bâtiment ne sont pas toutes représentées par des sprites devant la porte ; elles restent présentes dans le registre.
- Les quatre scripts de simulation et le catalogue d'origine sont identiques octet pour octet à v0.0.1. La carte, la présentation et la persistance ont changé.

## Sauvegardes

La nouvelle version écrit dans `user://sandbox_v002.json` avec sa propre copie de secours. Elle ne modifie pas le fichier `sandbox_v001.json`. Si aucune sauvegarde v0.0.2 n'existe, le bouton Charger tente de lire l'ancienne sauvegarde. Celle-ci conserve son ancienne géométrie ; pour découvrir les nouveaux plans, démarrer une nouvelle partie. Le schéma interne et le contenu de simulation restent v0.0.1 ; le build de présentation est v0.0.2. Compatibilité à confirmer dans Godot.

## Vérification locale

- Voir si l'importation et F5 fonctionnent. Comparer les modes Labo et classique. Contrôler le zoom, le déplacement de caméra, les clics, les résidents et les FPS.
- Tester plusieurs graines, +1 jour, rations, sauvegarde et chargement.
- Dans Debug, relever le FPS, le temps du tick et le temps CPU de préparation des commandes de dessin (ce dernier n'est pas une mesure de temps GPU). Vérifier les invariants.
- `TESTS_WINDOWS.bat` exécute l'importation, les tests de simulation et le smoke test UI (incluant les contrôles du Graphic Lab). Les tests Godot n'ont pas été exécutés dans l'environnement de fabrication, faute de moteur disponible.

Les contrôles réellement effectués sont dans `docs/STATIC_CHECKS_v0.0.2.txt` et `docs/GRAPHIC_LAB_STATIC_CHECKS_v0.0.2.txt`. Ils ne constituent pas une compilation GDScript. Aucun FPS ou benchmark n'est annoncé.

## Référence artistique et limites

`docs/ART_REFERENCE_PRIORITY.webp` est l'image 2 sélectionnée par Vivien : référence permanente, pas une capture du jeu. `docs/ART_ASSEMBLY_PREVIEW.png` est un assemblage hors moteur des assets et d'un plan livré ; ce n'est pas une capture Godot. Le jeu n'affiche jamais une image de ville figée. L'atlas généré et les scripts de fabrication des éléments d'essai sont conservés dans `art_source/` et `tools/`. Les bâtiments sont des sprites individuels ; le sol, les murs, les props et les habitants sont des assets provisoires fabriqués en 2D. La fumée de certains bâtiments est intégrée au sprite ; aucune simulation de fumée complexe ni de passerelles navigables n'est promise. Les bâtiments sont visuellement détaillés mais les variations d'habitat, les murailles, la densité, les textures et les animations doivent encore être enrichies. L'export mobile n'est pas validé. Les fonctions non implémentées restent celles énumérées dans `docs/README_v0.0.1.md`.

L'architecture reste 2D uniquement, sans dépendance de production externe. Pour l'export, inclure toutes les ressources du projet (les textures sont chargées par chemin). Les scripts Python de fabrication sont facultatifs et non requis pour jouer.

**Priorité suivante :** recette visuelle de Vivien dans Godot, correction des erreurs éventuelles, puis décision sur les proportions, la densité, l'architecture et les détails de la ville avant les nouvelles mécaniques.
