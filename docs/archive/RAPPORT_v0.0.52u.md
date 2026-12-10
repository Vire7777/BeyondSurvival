# Correctif v0.0.52u
Base : v0.0.52t partielle.

## v0.0.52u — correctif syntaxique
Le retour Godot de Vivien signale une erreur de parsing dans aspirations.gd:14. Renommage des deux variables locales `trait` en `trait_key` et de leurs trois références (5 occurrences). Aucun changement de comportement, de données ou de sauvegarde. Contrôle textuel des identifiants dans les scripts GDScript : aucune autre déclaration ou boucle utilisant `trait` détectée. Aucun lancement ni test Godot ; compilation à confirmer localement. Synchronisation économique toujours partielle.
