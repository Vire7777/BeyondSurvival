# Reprise v0.0.16 — Fog & Architectural Identity I

Lire d'abord la reprise v0.0.15 et le GDD/TDD déjà fournis. La v0.0.16 est une mise à jour différentielle sur la base v0.0.15 Living Bastion (ZIP intégral dans la bibliothèque). Pour reconstituer la source, extraire d'abord la v0.0.15 puis superposer le ZIP PATCH v0.0.16 au dossier `Beyond_Survival_2D` contenant `game/`. SHA-256 de la base : `cadd3a3110a82d230ef79e862bdbfdb4979aaa879f8b2ea57b93d550d8d03828`.

Les dernières décisions du créateur priment sur les anciens rapports :
- Implémenter directement dans les fichiers réels à chaque demande ; sans Codex ni étape de validation intermédiaire inutile. Livrer un ZIP différentiel de fichiers nouveaux/modifiés, arborescence conservée et éventuelles suppressions explicitement listées. Indiquer l'état qualitatif du contexte 🟢🟡🟠🔴. Ne jamais substituer une maquette au jeu.
- MONDE initialement : 7 hexagones visibles (bastion + 6 adjacents), les autres masqués sans information de terrain. Découverte réelle future liée aux expéditions ; la caméra et les tuiles Haven originales restent intactes.
- Refaire en ordre B01–B44, trois architectures distinctes pour chaque famille. Les seules familles approuvées sont B24, B27, B32, B39 : protéger leurs fichiers. B01–B03 ont maintenant des sprites candidats refaits intégrés à la v016, à tester localement. Prochain ordre B04, B05, B06, etc. Les défenses sont modulaires ; préserver raccords, ancrages, orientations et poses de porte.
- Les trois vues restent INTERNE, HIGH classique (ni papier ni atlas), MONDE Haven. Pas d'avatar jouable. Toutes les décisions GDD/TDD précédentes sont conservées.
- Le jalon Autonomie et collecte (missions, candidatures, expéditions, récompenses) n'est pas implémenté par la v016. Reprendre la feuille de route TDD après les retours de jeu. Aucun changement de simulation ou de schéma dans ce patch.

Rapport et procédure : `RELEASE_REPORT_v0.0.16.md`. Le moteur Godot n'a pas été exécuté dans l'environnement de création ; demander les retours de la recette locale, pas une nouvelle discussion de conception.
