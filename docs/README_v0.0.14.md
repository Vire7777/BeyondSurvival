# SOUPIR: Beyond Survival 2D — v0.0.14

## Architectural Tiers — dernière passe graphique avant le gameplay

Version candidate, basée sur l'archive v0.0.13. Décompresser dans un nouveau dossier, importer `game/project.godot` dans Godot 4.7.2 Standard, puis lancer F5. Aucun téléchargement supplémentaire pour jouer. Rendu 2D, caméra libre, sans avatar contrôlable.

### Art
- B24 Salle du Cercle : abri ouvert, temple circulaire couvert, sanctuaire en pierre/métal.
- B27 Chapelle de la Flamme : foyer sous abri, autel ouvert, sanctuaire monumental.
- B32 Atelier artistique : verrière basse, maison culturelle à dôme de verre, grande verrière ronde renforcée.
- Ces trois familles reçoivent neuf dessins indépendants issus d'une nouvelle planche source à alpha réel. Découpage par composantes connexes et normalisation de la base. Les neuf dessins ne sont pas de simples agrandissements.
- B39 Jardin protégé de racines : trois nouvelles compositions modulaires texturées avec les matériaux existants, plates-bandes de racines sans végétation verte, abri en toile, structure renforcée. Ce ne sont pas trois nouvelles illustrations peintes.
- Les 12 PNG modifiés et leurs 24 variantes cartographiques (HIGH illustré et gravures historiques) sont inclus ; les 120 autres sprites de catalogue et tous les modules de défense existants sont préservés.
- Les parcelles et leur emprise 2x2 restent constantes ; les marges transparentes laissent plus d'espace au niveau I. Les pieds restent alignés. Les deux styles de carte haute, le monde Haven, le brouillard, la porte, la transparence à la sélection et la démolition réversible de test sont conservés.

### Tester
Dans Bâtiments, choisir B24/B27/B32/B39, « Tester sur parcelle libre », puis niveaux 1, 2, 3. Comparer Interne et HIGH. Retirer le prototype ou réinitialiser les essais. Aucun coût, délai, production supplémentaire ou vrai chantier ne découle d'un changement d'apparence.

### État et suite
44 familles, 132 variantes : catalogue visuel complet en couverture, pas en finition artistique. Onze familles composites sont encore provisoires ; d'autres paliers peuvent être mieux différenciés. B28 reste discret, non plaçable publiquement. Consulter `docs/AUDIT_GRAPHIQUE_v0.0.14.md` pour les 44 entrées. Les niveaux de gameplay ne sont pas validés par les dessins.
Reprendre le TDD §13, jalon 2 (autonomie, collecte, missions), puis jalon 3 (urbanisme, chantier réel, coûts et personnel). Retoucher les bâtiments au fur et à mesure de leur activation au lieu de retarder indéfiniment le bac à sable.

### Vérification
688 contrôles statiques/indépendants réussis, aucun échec (des recoupements existent). 51 fichiers protégés de simulation, génération, présentation et Haven strictement identiques à la v013 ; 203 autres fichiers du dossier évolutions également identiques. Nouveau slot `sandbox_v014`, anciens slots conservés en lecture. Godot n'est pas installé ici : compilation, tests headless et rendu en jeu non exécutés. `TESTS_WINDOWS.bat` inclut les tests de chargement, de sélection et de base stable des quatre familles révisées.

Consulter `docs/RELEASE_REPORT_v0.0.14.md`, `docs/00_REPRISE_v0.0.14.md` et `docs/NEW_TIERS_PREVIEW_v0.0.14.jpg`. Les aperçus sont assemblés avec les véritables sprites, hors Godot. Les maquettes d'interface accidentellement générées ne sont pas incluses.
