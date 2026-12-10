# v0.0.43 — tranche expérimentale Economic Lab

Décisions conservées : bâtiments initiaux N1 sauf logements populaires, stockage commun 500, objectifs alimentaires 40/60/80 kg/j pour 50 habitants, distribution initiale 30/35/20/10/5. Les ménages aspirent à un logement supérieur et à des repas de qualité lorsque leurs revenus augmentent.

Module autonome viability_v043.py : contrats de trois jours, trois explorateurs, rémunération réservée au départ et versée au retour, frais 6 jetons, échec 10 %, budgets 24/36/48. Récoltes irrégulières. Salaires issus de careers.py, loyers issus de households.py, mobilité hebdomadaire et qualité expérimentale. Conservation monétaire vérifiée quotidiennement. 540 simulations, 24 tests Python réussis (unittest discover). Aucun test Godot.

Limites : modèle ciblé, pas de portage Godot dans cette tranche. Affectation professionnelle aléatoire, progression salariale simplifiée, tous les emplois simulés payés par le Conseil, aide alimentaire et hydrique implicite mesurée, qualité limitée à un supplément de service sans nouvelle recette, absence de mortalité, entretien, carburant, fiscalité, commerce et construction. Croissance exogène, surcharge des logements populaires mesurée. Les stocks non alimentaires sont fixes. Les salaires impayés sont mesurés et non reportés comme dettes. Le résultat ne valide pas la viabilité globale. Les objectifs de récolte sont calibrés sur 35 kg d'insectes, mais la production effective évolue. Prochaine priorité : budget public, propriété des services, intrants et financement des expéditions, avant portage.

Exécution : depuis SOUPIR_Economic_Lab, python viability_v043.py puis python -m unittest discover -q. Résultats dans results_v043.csv.
