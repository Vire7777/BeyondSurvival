# v0.0.45 LAB

## Addendum v0.0.45 — aspirations (prototype Lab)
Décisions validées : besoins primaires > secondaires > rêves; objectif de consommation de 70 % du revenu, épargne mobilisable pour les besoins secondaires puis les aspirations. Traits multiples pondérés (2–4 par adulte), patrimoine et usure, aspirations renouvelables. Expert : recherche de logement haut et préférence alimentaire supérieure, sous contraintes de budget et de disponibilité. Aucun achat fictif. Économie fermée ou ouverte uniquement; création salariale exclue des nouveaux benchmarks.
Implémentation expérimentale : aspirations_v045.py et viability_v045.py. Les offres initiales se limitent aux suppléments alimentaires et dons, ainsi qu'aux transferts entre ménages. Les biens absents bloquent les besoins et aspirations; les stocks, prix et recettes de qualité détaillés restent à développer. Durées d'usure provisoires 60/90/180 jours. Le seuil 70 % est une cible, non une garantie; les achats de rêves peuvent dépasser ce seuil en utilisant le patrimoine. Pas de portage Godot.
720 simulations Python, 10 graines, J50/J180/J365, scénarios 40/60/80 et croissance optionnelle. Conservation monétaire vérifiée quotidiennement. Le manque de biens secondaires bloque les aspirations à long terme.

Voir results_v045.csv et tests_v045.txt.
