# SOUPIR: Beyond Survival 2D — v0.0.11
## Building Evolution Lab — 7 décembre 2026

### Installation
1. Décompresser le ZIP dans un **nouveau dossier**.
2. Importer `game/project.godot` dans Godot 4.7.2 Standard.
3. Laisser terminer l'import des images, puis F5. Tous les sprites sont inclus. Aucun modèle 3D, addon ou téléchargement externe requis.

### Essais graphiques
- Cliquer sur un bâtiment, une muraille, une tour ou la porte. Dans la fiche **Bâtiments**, trois vignettes et trois boutons permettent de changer instantanément de niveau visuel (1, 2, 3). Les fiches gardent séparément le niveau réel de la simulation.
- Ouvrir **Bâtiments** et choisir l'une des 44 entrées B01–B44 du GDD v0.2. Les trois variantes sont consultables même si le type n'existe pas encore dans la simulation.
- Pour voir un bâtiment nouveau en ville, choisir son niveau puis **Tester sur parcelle libre**. Pour choisir précisément son emplacement, sélectionner une parcelle libre sur la carte haute avant de choisir le type. Chaque prototype est cliquable, évolutif et retirable. Le contour discret indique qu'il s'agit d'un objet test. Les sept parcelles libres du pilote peuvent recevoir des prototypes.
- Les types B04/B05/B22 se testent sur les véritables porte, tronçons de mur et tours, pas sur une parcelle artificielle. Le bâtiment de service B04 du pilote garde son sprite original et utilise les variantes de caserne B21. La cellule clandestine B28 est uniquement consultable dans le catalogue.
- Dans la fiche de la porte, **Ouvrir/Fermer la porte (visuel)** permet d'observer les deux poses. La fermeture est une pose graphique et ne bloque pas la navigation.
- **Réinitialiser les essais** retire les prototypes et restaure les apparences d'origine. Les niveaux de test et les prototypes sont conservés pendant la session (y compris changement de langue), mais pas dans la sauvegarde de gameplay. Nouveau bastion et chargement les réinitialisent.
- Dans les réglages, **Brume périphérique** permet de comparer avec et sans brume. La brume est ancrée à la carte, commence vers la fin du chemin et masque le bord de forêt. Elle ne modifie pas la visibilité de jeu ni les territoires connus.

### Contenu
44 familles du GDD, 132 images de catalogue (3 variantes par famille), 62 variantes de sprites défensifs et une texture de brume. 15 nouveaux sprites de familles issus de la planche isolée de 16 éléments, le seizième sert d'annexe de caserne ; huit bâtiments originaux sont conservés (B04 physique reclassé graphiquement B21). Les autres modèles et niveaux sont des compositions modulaires, **prototypes à valider artistiquement**, pas 132 illustrations indépendantes. Les noms supplémentaires non définis par le GDD sont marqués comme propositions graphiques. Les maquettes promotionnelles générées pendant la conception ne sont pas incluses dans le jeu.

Les 12 nouveaux plans ont des flancs rectilignes ; leur porte, leurs routes et les 16 parcelles restent aux mêmes coordonnées. La carte haute papier/classique et la minimap partagent le même périmètre que la vue interne. Les anciennes sauvegardes conservent leurs données et utilisent la silhouette visuelle commune. Le tri fixe des remparts est séparé du tri des habitants.

### Préservation
Le catalogue de gameplay, les fichiers de simulation et les tuiles Haven sont inchangés. Nouveau slot `user://sandbox_v011.json`, lecture des précédentes versions jusqu'à v0.0.10. Aucun nouveau coût, capacité, emploi, production, recherche, combat ou véritable chantier.

### Vérification
247 contrôles statiques/indépendants réussis : 34 généraux, 191 Evolution Lab, 22 cartographie. Les scripts ne compilent pas le GDScript. Godot n'est pas disponible dans l'environnement de préparation ; compilation et fonctionnement réel restent à vérifier localement. `game/tests/ui_smoke.gd` comporte les nouveaux contrôles d'exécution (non exécutés ici).

Aperçus réels des assets : `docs/ATLAS_1.jpg` à `docs/ATLAS_4.jpg`. `docs/GATE_FOG_ASSEMBLY_PREVIEW.jpg` est un assemblage Python des ressources intégrées, pas une capture de Godot. Les documents et tests d'anciennes versions sont conservés comme historique ; les tests valides pour cette livraison sont `tools/check_static.py`, `tools/check_cartography.py`, `tools/check_evolution_lab.py` et les tests Godot.

### Architecture
`evolution_art.gd` charge paresseusement les sprites des trois niveaux. `main.gd` conserve les niveaux et parcelles tests hors simulation. `graphic_lab_view.gd` associe l’image et le masque de sélection au niveau visuel. `ash_environment.gd` résout les variantes de défense au même ancrage logique. `perimeter.gd` fournit la silhouette commune aux vues locales ; les nouveaux templates corrigent aussi les cellules logiques de la carte. La texture de brume est calculée hors moteur et dessinée dans les coordonnées du terrain après les sprites.
