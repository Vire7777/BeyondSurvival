# v0.0.52w — paie et employeurs (partiel)
Base 52s + 52t + 52u + 52v. Aucun fichier supprimé.

| Domaine | Lab | Godot | État |
|---|---|---|---|
| Priorité salariale | viability_v049b.settle_payroll | economy.gd pay_day / essential_reserve | Liste identique des bâtiments essentiels; priorité stable; réserve de trois jours pour salaires publics non essentiels; paiement partiel des essentiels si fonds insuffisants. Réserve calculée sur les affectations, même absentes. |
| Employeurs | payroll_owner / run | economy.gd owner | Comptes distincts public, mafia, faith0–3, housing, market, culture; aucun financement automatique. Compte religion agrégé conservé provisoirement pour les dons historiques. |
| Loyer en mission | run | economy.gd pay_day | Loyer payé même absent; repas et rêves restent exclus. Aide parentale et arriérés spécifiques restent distincts. |
| Audit | run | economy.gd close_daily_accounts | Soldes et salaires dus/versés cumulés par compte ajoutés aux lignes quotidiennes. |

Choix : reprendre la priorité et réserve existantes de Godot sans changer les grilles, prix ou seuils. Attention : les recettes culturelles restent publiques dans les deux moteurs alors que B32 paie depuis culture; cette incohérence native n'est pas résolue ici. Les comptes religieux distincts sont disponibles pour la paie, mais affiliation, dons et redistribution restent à porter; pas de parité complète. Le Lab ne construit pas encore tous les bâtiments concernés. Horaires, arrondis globaux, services, production, missions simultanées, opinion et registres matériels restent ouverts. La condition d'éligibilité Lab santé >=60 est conservée comme approximation du travail effectif Godot. Ordre de paie à l'intérieur d'une priorité conservé, pas de répartition proportionnelle.

Contrôles exécutés : py_compile des deux modules modifiés/ajoutés; 16 tests unitaires (test_parity_v052w, test_parity_v052v, test_supply_v047, test_skills_v051), tous réussis. Aucun benchmark, aucun test Godot, aucun Codex. Prochain lot : attribution des recettes et financement réel des organisations, puis dons et quotas de services.
