# v0.0.52x — recettes culturelles et dons (partiel)
Base 52s + 52t + 52u + 52v + 52w. Aucun fichier supprimé.

- `aspirations.gd:buy` et `viability_v049b.py:run` : les recettes B32 alimentent culture, qui finance déjà ses salaires. Prix inchangé.
- `aspirations_v048.py:donation_offer/consume` : offre individualisée selon affiliation, sanctuaire ou rotation B23 (J1 = foi 0); Racine patiente sans lieu. Les dons vont au compte faith0–3 ou root. Le Lab conserve le compte religion historique dans les totaux pour compatibilité. Pas de nouveau financement.
- `viability_v049b.py:run` : affiliation initiale et immigrés selon la distribution uniforme -1 à 4 de Godot, RNG séparé pour ne pas déplacer les tirages existants. Pas de conversion hebdomadaire portée.
- Les offres culturelles restent partagées entre acheteurs du Lab; les dons ne consomment pas un quota artificiel par foyer. Les visites ordinaires Godot précèdent la clôture de production : ne pas leur appliquer naïvement les quotas de la veille. Quotas communs, visites ordinaires du Lab, dons clandestins spontanés, redistribution, politique religieuse et mafieuse restent ouverts. Le Lab ne construit pas encore tous les sanctuaires. Les règles de rêves (trois indisponibilités) restent à auditer séparément.
- Contrôles : compilation Python et 18 tests unitaires (dont 2 nouveaux) réussis. Aucun benchmark, aucun test Godot, aucun Codex. Pas de parité complète.
