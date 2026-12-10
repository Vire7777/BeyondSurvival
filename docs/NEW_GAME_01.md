# v0.0.29 — New game
Apply over v0.0.28 at repository root. No deletions.
Startup no longer generates a town automatically. New Game opens mode selection and sandbox configuration. Existing save slot remains compatible. Leader identity is applied to the actual existing leader resident and saved in state; seed and name are persisted. Game starts paused. In-game New bastion returns to setup.
Limitations: 60 residents only (existing generator is fixed); 120/250 disabled. Normal difficulty only. Scenarios and advanced background locked. Background bonuses not yet connected to production or expeditions. Encyclopedia is a building catalogue; settings currently language only. Continue and Load use the same existing save slot. Godot runtime not tested.
Manual QA: boot menu; invalid seed; create named town and leader; verify pause and leader profile; save, restart, continue; verify identity and seed; start another bastion via settings; check existing economy and map.


## Arbitrage v0.0.41 — 9 décembre 2026 (prioritaire sur les anciennes règles)
[V] Aucun bâtiment initial aléatoire. B01, B02, B03, B20 et fortifications conservés ; B06, B07, B09, B10 obligatoires. B08 et B15 facultatifs. Stockage commun naturel fixe dimensionné pour 100 habitants, indépendant de la population.
[I/P] Capacité de base 1 000 unités (1 000 000 milli-unités), hors eau et repas soumis aux limites existantes. B08 ajoute 800/1800/3500 unités ; B38 ajoute 250/600/1200. Niveaux initiaux provisoires B06/B07/B09/B10 : 50 habitants 1/2/2/2 ; 75 habitants 1/2/3/2 ; 100 habitants 1/2/3/3. Capacités nominales, non garanties en exploitation. Les sauvegardes existantes ne sont pas régénérées ; elles bénéficient de la capacité de base.
[O] Validation Godot et benchmark J50 à effectuer. Construction publique encore gratuite et instantanée : résultats actifs non représentatifs de la viabilité financière finale.
