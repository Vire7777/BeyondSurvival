# Audit 52t — lot partiel

## v0.0.52t — synchronisation partielle
- Marché noir durable indépendant du B36 : `supply_v047.py:Supply.restock` et `game/simulation/economy.gd:import_black_retail`. Commerce public toujours soumis au B36. Réserves, prix et plafonds inchangés.
- `viability_v049b.py:run` : éviter la recherche de métier pour un logement sans poste; figer les dépenses avant retrait des morts et émigrants. Le registre TreasuryAccounts de la copie de travail n'est pas intégré (classification à vérifier).
- Contrôles : cinq tests unitaires test_supply_v047 réussis; compilation Python des deux modules réussie. Aucun test Godot, aucun benchmark de diagnostic (parité non achevée).
- Matrice restante : fiscalité (run / economy.gd : revenu glissant contre salaire payé), priorité salariale (run / economy.gd), horaires et arrondis (run / simulation.gd), quotas visites/rêves (aspirations.gd / aspirations_v048.py), production native (production.gd / run), missions simultanées (expeditions.gd / expeditions_v049b.py), opinion et conservation matérielle : non résolus. Migrations et registre matériel clandestin restent à vérifier. Ne pas considérer la parité complète.
