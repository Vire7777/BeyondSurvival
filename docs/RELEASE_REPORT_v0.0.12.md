# SOUPIR: Beyond Survival 2D — v0.0.12

## Architectural identity & illustrated cartography

Build candidate du 7 décembre 2026, à partir de la v0.0.11. Importer `game/project.godot` dans Godot et lancer F5. Conserver la version précédente dans un dossier distinct.

### Changements
- Nouveaux dessins isolés pour B06 (collecte de pluie sous bâches), B10 (cuisine/restaurant complet), B24 (Salle du Cercle circulaire), B25 (mémorial), B27 (chapelle de la Flamme avec bûcher), B32 (atelier artistique à verrière), B33 (école), B42 (place publique), B44 (potence vide). B01, B21 et B23 sont retournés pour rapprocher leur façade de l'axe des logements; les autres sprites ont été nettoyés et les verts identifiés atténués.
- 44 familles et trois niveaux, soit 132 fichiers PNG de catalogue. Les niveaux partagent une emprise de deux cellules par deux et une largeur projetée fixe; une évolution peut modifier la hauteur et les détails, mais ne reçoit pas de parcelle plus grande. Les nouvelles variantes sont modulaires, pas 132 illustrations indépendantes, et certaines familles anciennes restent à distinguer davantage. La cohérence de perspective exacte et des points de contact de chaque sprite reste une validation visuelle à réaliser.
- Remparts, portail et tour : évolution du bois vers le métal puis le béton renforcé, même largeur et emplacement; poses ouverte et fermée de la porte maintenues. Les douze plans, leur périmètre et leur brouillard sont préservés.
- Quand un bâtiment ou une défense est sélectionné, les éléments fixes de premier plan recouvrant sa boîte de dessin deviennent transparents (20 à 22 % d'opacité); le clic peut passer à travers eux dans la zone de recouvrement. Fermer la fiche rétablit le rendu.
- Bouton « Démolir (essai visuel) » dans le menu Bâtiments, confirmation et parcelle libérée pour un autre essai. Les bâtiments simulés, leurs habitants, métiers et stocks restent intacts. Réinitialiser les essais rétablit tous les bâtiments d'origine. Les remparts restent des structures défensives non démolissables dans ce laboratoire.
- Vue HIGH sur papier illustré : bord de feuille irrégulier, forêt en gravures, miniatures sépia des vrais bâtiments et de leurs niveaux, routes à traits interrompus, 44 pictogrammes distincts, légende et rose des vents. Le plan demeure vertical et suit les coordonnées réelles. Le bouton de style permet de revenir à la carte classique. Ce rendu est une adaptation de la maquette approuvée, pas une image fixe ni sa reproduction exacte.
- Simulation, génération et tuiles Haven préservées. Sauvegarde v012 séparée, lecture des versions précédentes. Les essais graphiques restent temporaires.

### Vérification
- 34 contrôles statiques généraux, 22 cartographie, 210 laboratoire d'évolution, 124 nouveaux contrôles d'identité: 390 PASS / 0 FAIL (certaines vérifications se recoupent). Les 20 fichiers protégés comparés à la v0.0.11 sont byte-identiques.
- `game/tests/ui_smoke.gd` contient les contrôles Godot supplémentaires pour les emprises, la démolition réversible et les ressources de carte. Le moteur Godot n'est pas installé dans l'environnement de préparation. Ces tests, la compilation et le rendu effectif n'ont donc pas été exécutés ici.
- `docs/ILLUSTRATED_PLAN_PREVIEW_v0.0.12.jpg` est une composition Python utilisant le vrai plan et les ressources incluses, pas une capture de Godot. `docs/ATLAS_1.jpg` à `docs/ATLAS_4.jpg` présentent les PNG actuels. Les outils de génération d'art sont à utiliser sur la base v0.0.11; ils ne doivent pas être relancés sans restaurer les sprites de départ. Le jeu n'a pas besoin de Python pour fonctionner.

### À tester en premier
1. Ouvrir la vue HIGH et basculer le style de plan. Sélectionner des bâtiments et vérifier les symboles.
2. Poser B06/B07, B27/B25, B32/B33 sur des parcelles libres et comparer les niveaux 1, 2 et 3.
3. Sélectionner un bâtiment derrière un autre (ou depuis la liste); vérifier sa visibilité et le clic.
4. Démolir un bâtiment dans le labo, tester un nouveau bâtiment sur cette parcelle, puis réinitialiser.
5. Tester les trois matériaux des remparts, de la porte et des tours, puis les vitesses de simulation.

