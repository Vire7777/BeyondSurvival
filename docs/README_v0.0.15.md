# SOUPIR: Beyond Survival 2D — v0.0.15

## Living Bastion — Strategic Plan & Defense Art

Version candidate, basée sur v0.0.14. Décompresser dans un nouveau dossier, importer `game/project.godot` dans Godot 4.7.2 Standard, puis lancer F5. Aucun téléchargement supplémentaire pour jouer. Ne pas écraser la v0.0.14.

### Changements
- HIGH revient définitivement au plan vertical classique, sans mode papier ni atlas illustré. Les ressources et le code des anciens modes ont été retirés de ce projet. Les 44 pictogrammes sont renforcés, avec des symboles beaucoup plus grands, libellés bilingues, indication du niveau de test et légende adaptée aux bâtiments réellement présents. Les parcelles, routes, remparts et sélections restent issus des données de la ville.
- Les personnages utilisent six silhouettes en vêtements de récupération, quatre directions et cinq poses par direction (repos + quatre poses de marche), soit 120 sprites texturés. Les proportions sont ajustées et l'orientation suit le déplacement. Le rendu est encore une première passe de silhouettes peintes procéduralement, pas une animation dessinée à la main comparable à la référence.
- Six décors remplacent les objets sommaires : caisses, fûts, chargements de récupération, bois empilé, bassines et tente. Trois compositions réutilisent des détails détourés des bâtiments existants ; les autres sont des sprites texturés construits hors moteur.
- Défenses II/III : 54 sprites de rendu refaits (36 modules muraux, 16 variantes de porte avec ouverture et orientations, 2 tours) et 6 miniatures de catalogue. L2 tôle rivetée, ossature et passerelles ; L3 béton renforcé, renforts, équipements métalliques, garde-corps. La porte reste une ouverture à deux vantaux. Les dimensions longitudinales, pivots, arêtes et positions logiques sont conservés. Les nouvelles variantes utilisent des textures et des détails extraits de ressources existantes ; elles ne sont pas de nouvelles illustrations indépendantes. Les ressources de niveau I restent inchangées.
- Les 44 familles / 132 variantes sont conservées ; les nouvelles variantes B24/B27/B32/B39 de v014 restent présentes. Les évolutions, ouvertures et démolitions restent purement visuelles dans le Graphic Lab. Les tuiles Haven et la simulation ne changent pas.

### Vérifier localement
1. Ouvrir HIGH : plan unique, grands pictogrammes, clics et zoom. Vérifier les libellés FR/EN et les bâtiments testés.
2. Revenir à Interne, lancer x1 : vérifier l'orientation, les proportions et la marche des habitants, la présence des petits décors.
3. Cliquer sur un mur, une porte et une tour : passer I/II/III, tester le bouton ouvrir/fermer et réinitialiser. Vérifier les raccords et la profondeur sur plusieurs bastions.
4. Tester `TESTS_WINDOWS.bat` en indiquant le chemin de Godot. Les tests incluent les vérifications de chargement des nouveaux sprites et du plan.

### Vérification hors moteur
650 contrôles statiques/indépendants réussis, 0 échec (certains se recoupent). Les 215 fichiers protégés de v014 sont strictement identiques. Godot n'est pas installé dans cet environnement : compilation, tests headless et rendu réel non exécutés. Nouveau slot `sandbox_v015`, lecture des anciens slots maintenue.

Voir `docs/RELEASE_REPORT_v0.0.15.md` et `docs/00_REPRISE_v0.0.15.md`. La prochaine étape recommandée après validation est le jalon 2 du TDD : collecte et missions rémunérées. Aucun nouveau système de construction ou de ressources n'est activé dans cette version.
