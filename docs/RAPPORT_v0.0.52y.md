# v0.0.52y — quotas de visites Godot (partiel)
Base 52x. Aucun fichier supprimé.

- `simulation.gd:step`: visites payantes de 17h à 20h, après clôture de production à 16h. Choix de chronologie pour éviter le quota de la veille; réduit la fenêtre de visites. Les visites religieuses suivent également cette fenêtre.
- `production.gd:record/close_day`: B43 utilise sa capacité existante, pondérée par travail et état du bâtiment, comme B30/B31.
- `economy.gd:visit_plan/settle_visit`: B30/B31/B43 exigent une place restante; contrôle au paiement, débit d'une place par visite (pas par mise). Vérification de solvabilité initiale. Les rêves B30/B31 consomment déjà ce même registre. Pas de nouveau prix.
- `economy.gd` et `aspirations.gd`: rotation B23 alignée sur Lab, J1=foi0; date de clôture des rêves corrigée (tick déjà incrémenté).
- Limites: visites ordinaires et jeux de hasard non portés au Lab; redistribution, dons spontanés, changements d'affiliation et politiques restent ouverts. Le calcul du bénéfice Godot est cumulatif jusqu'au prélèvement hebdomadaire; ne pas le remplacer par une simple variation de solde (prêts et investissements exclus). Aucun test Godot ni Codex ni benchmark. Contrôle statique seulement pour GDScript; compilation à confirmer localement.

Contrôle de non-régression Python : 13 tests réussis (test_parity_v052v/w/x et test_skills_v051). Aucun nouveau test de comportement Godot.
