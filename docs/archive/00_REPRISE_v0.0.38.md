# Reprise active — SOUPIR Beyond Survival 2D

Base : archive Beyond_Survival_2d(4).zip (v0.0.35b), puis patches 0.0.35c, 0.0.36, 0.0.37, 0.0.38 dans cet ordre. Appliquer ensuite le patch documentaire. Aucun changement de version jouable. Lire GDD/TDD/Fondation v0.2, leurs addenda actifs du 9 décembre, puis les rapports 36–38. Les anciennes reprises restent historiques.

## Feuille de route active — 9 décembre 2026

1. Production et ressources — en cours : recettes, présence, maîtrise, stockage déjà intégrés ; entretien, usure, approvisionnement industriel, choix de fabrication, réparation et services restants. Prochain lot proposé v0.0.39 : Maintenance & Supply Chains.
2. Vie des habitants — consommation, achats, vêtements, mobilier, santé, patrimoine, emploi, salaires, éducation, satisfaction.
3. Construction et urbanisme — coûts, chantiers, améliorations, financement public/privé, projets autonomes.
4. Expéditions — recrutement indirect, enveloppes, équipement, compétences, fouilles, Rondes, risques et découvertes.
5. Politique et contre-pouvoirs — Conseil, lois (dont spécialisation), élections, religions, mafia, justice, révoltes et destitution.
6. Recherche et développement — technologies, inventions, bâtiments et améliorations.
7. Monde extérieur — bastions, diplomatie, commerce, caravanes, migrations, Brûleurs.
8. Bac à sable complet — événements, équilibre, stratégies viables, défaite ; scénarios ensuite.

[P] Ordre de travail révisable, non calendrier promis ; intégrer les conséquences politiques dès les tranches économiques. Benchmarks Godot : 60/120/250 habitants à J50/J180/J365, plusieurs graines, stocks, flux, finances publiques/privées, mortalité, pénuries, emplois, organisations et performance. Comparer au Lab à paramètres identiques ; ne pas confondre résultats Python et résultats Godot. Le Lab v0.7 signale une fragilité des petits bastions ; diagnostic à reproduire. Aucun nouveau benchmark exécuté dans cette mise à jour documentaire.

[V] Livraison directe ChatGPT–Vivien, ZIP différentiel à la racine du projet, base/cible explicites, liste des suppressions si nécessaire. Chaque livraison actualise les documents concernés et le rapport de version, en distinguant règles validées, code réel, propositions et tests exécutés. Ne pas écraser le canon des romans ou les audits historiques.

## Contrat technique de la base v0.0.38

- `game/simulation/mastery.gd` : `profession_hours` par domaine, seuils [0,80,200,360,560,800], interpolation par tranche, rang borné à 4 ; `normalize` fusionne les anciens domaines par maximum, plafonne à 800. `seed_history` utilise le RNG de génération. Les anciens champs `skills` restent dans les données : ne pas les supprimer sans migration.
- `agents.gd` : `assign_initial_jobs`, `recruit`, `match_vacancies`, `dismiss`. Vacances calculées par bâtiment et occupation, candidats adultes vivants sans poste, dirigeant exclu ; score = heures du domaine, départage par ordre stable. `rehire_after_tick = tick+24`. Aucun déplacement de salarié par l’algorithme de recrutement. Vérifier à terme la complexité du matching pour grandes populations.
- `production.gd` : `record` vérifie vivant, activité work, inside_id == work_id, bâtiment ouvert, plafond de postes ; accumule heures pondérées et apprend une heure. `close_day` à 16h, ordre B06/B07/B09/B11/B13/B14/B39/B12/B15/B16/B18/B10/B29, fraction = heures pondérées / (staff nominal × 8), multipliée par état 0–100 %. Entrées/sorties bornées par Ledger, sorties arrondies vers le bas et entrées vers le haut, commit atomique, rapport `production.last`. Pas de production sans présence. Vérifier concordance staff catalogue et postes réels, et unités/arrondis avant équilibrage.
- `simulation.gd` : migration des connaissances et commande de licenciement ; `presentation/main.gd` : fiche citoyen et commande UI. Sauvegardes anciennes : pas de génération rétroactive d’historiques.
- Stockage sec B08/B38 : capacité passive, charge uniforme provisoire ; conserver les débordements existants. Unités natives : matériaux en milli-unités, eau en litres entiers, repas en quarts de portion. Pas de nouveau système d’usure ni de procurement industriel dans cette base.
- QA : rapport v0.0.38 annonce 73/73 tests principaux et smoke production, maîtrise/recrutement, UI citoyen réussis sous Godot 4.7.2 ; ancien smoke graphique obsolète (démarrage, largeur tour L2). Ces résultats sont historiques, non réexécutés ici. Assertions catalogue 45 familles/135 niveaux. Ajouter tests de présence des services, conservation des flux, usure et pièces, migration, égalités de recrutement, absence de remplacement, benchmark multigraine. Ne jamais déclarer PASS sans exécution.
