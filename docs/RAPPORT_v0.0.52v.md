# v0.0.52v — audit transversal, lot partiel
Base 52s + 52t + 52u. Aucun fichier supprimé. Aucun lancement Godot ni Codex.

| Domaine | Lab | Godot | Constat / état |
|---|---|---|---|
| Fiscalité | viability_v049b.run / payroll_tax | economy.gd pay_day | Corrigé côté Lab : 15 % du salaire ordinaire effectivement versé, arrondi au centime; plus de taxe sur revenu glissant. Revenu glissant conservé pour logement. Expéditions non taxées dans les deux moteurs. Choix de la règle Godot existante, à confirmer en équilibrage. |
| Absence en mission | viability_v049b.run | simulation.gd tick, aspirations.gd close_day, agents.gd close_demography | Lab : exclusion des achats primaires et aspirations pendant mission, liste busy actualisée après lancement. Godot loyer encore dû pendant mission : différence résiduelle (Lab saute aussi le loyer). |
| Départ du dirigeant | viability_v049b.run | agents.gd close_demography | Lab : official protégé de l'émigration volontaire; approximation du leader_id, succession et fin de partie non portées. |
| Sorties foyers | viability_v049b.run | economy.gd close_daily_accounts | Champ household_outflow ajouté au CSV Lab, exclut cadeaux; soutien parental non enregistré comme dépense. Ne couvre pas toutes les transactions externes, notamment achats de bois après instantané; registre exact restant. |
| Salaires | viability_v049b.run | economy.gd pay_day / owner / essential_reserve | Priorité vitale et réserve de trois jours côté Godot, employeurs distincts; Lab public et ordre des emplois. Non résolu, nécessite arbitrage. |
| Horaires et arrondis | viability_v049b.run | simulation.gd, production.gd | Lab journalier, Godot horaire, unités différentes. Non résolu. |
| Services | aspirations_v048.consume | aspirations.gd service_venue / buy, economy.gd settle_visit, production.gd close_day | Visites physiques non débitées des quotas de rêves; quotas calculés à 16h, visites dès 10h. Non résolu; ne pas simplement partager les quotas de la veille. |
| Religions | viability_v049b.run, aspirations_v048.consume | aspirations.gd donation_venue, economy.gd pay_day / settle_visit | Lab compte agrégé et offre assembly; Godot quatre comptes et offices, racine clandestine. Non résolu. |
| Production | viability_v049b.run output | production.gd close_day | Rendements nominaux partiellement alignés; santé, heures, condition, recettes natives et attribution restent distinctes. |
| Expéditions | expeditions_v049b.Region | expeditions.gd | Mission unique contre simultanées; rémunération au retour, santé et récupération à comparer plus finement. |
| Opinion | aspirations_v048.consume | aspirations.gd close_day, agents.gd close_day | Opinion aspiration et soutien politique non équivalents. |
| Marché noir | supply_v047.Supply.restock | economy.gd import_black_retail | Indépendance B36 déjà corrigée en 52t; registre matériel non achevé. |
| Conservation | viability_v049b.run, monetary_v044.Boundary | economy.gd transfer, ledger.gd | Assertion globale Lab conservée; audit détaillé et pertes matérielles à compléter. |

Contrôles exécutés : compilation Python du module actif; 11 tests unitaires ciblés (taxe, supply, skills). Aucun benchmark de diagnostic lancé : parité non terminée. Les changements intégrés ne prouvent pas la parité complète. Le registre de la copie de travail n'est pas fusionné. Les priorités B36/export/rentabilité restent reportées.
