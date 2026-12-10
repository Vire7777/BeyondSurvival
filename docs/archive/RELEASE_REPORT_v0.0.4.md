# Rapport v0.0.4 — Gate, Watchtowers & Defensive Identity

## Périmètre et provenance

Base : `SOUPIR_Beyond_Survival_2D_v0.0.3_ASH_PASS.zip` (CRC vérifié). Le créateur a confirmé le 7 décembre 2026 que le nouveau rendu se rapprochait de la cible et a demandé d'ajouter la porte et les tours, avec possibilité d'amélioration future. La seconde maquette reste la référence visuelle.

- Nouveau sprite de portail assemblé hors ligne à partir de la texture de container/bois du module de mur v0.0.3 ; les deux orientations sont des reflets, versions pleine et compacte. `tools/build_defense_art.py` permet de reproduire les PNG. Pas d'asset externe ajouté.
- Porte ancrée à l'arête extérieure de la cellule `gate`, flancs réservés ; chemin logique et chemin extérieur décoratif maintenus. Toutes les cartes livrées ont deux flancs contigus. La version compacte n'est qu'un repli de rendu.
- Tours indépendantes dimensionnées à 1,77x la référence précédente. Candidats sur véritables arêtes, sélection déterministe par direction, éloignés de la porte et des autres tours. Leurs bases extérieures sont dégagées de décor. Le reste de la forêt est inchangé dans son principe.
- Registre de rendu des défenses, sélection et noms, catalogue préparatoire de trois niveaux. Pas de nouveau système de construction, de portes ouvrantes/fermantes, d'affectation de garde, de combat, de points de sécurité ni de coût. Niveaux 2/3 non actifs, pas de sprites pour eux. Lors de l'implémentation, l'état de simulation devra devenir autoritaire pour ces valeurs.
- Simulation et génération inchangées ; aucune modification d'un ancien projet. Le portique ne remplace pas le service de la caserne. Le cache de terrain reste reconstruit uniquement au changement de carte, le mode classique demeure disponible.

## Tests effectués

| Contrôle indépendant | PASS | FAIL |
|---|---:|---:|
| `tools/check_static.py` | 29 | 0 |
| `tools/check_graphic_lab.py` | 79 | 0 |
| `tools/check_ash_pass.py` | 60 | 0 |
| `tools/check_defense_pass.py` | 40 | 0 |
| Total | 208 | 0 |

Ces contrôles sont statiques / indépendants ; ne pas les présenter comme des tests Godot. La vérification SHA256 compare 110 fichiers de la v0.0.3 (simulation, générateur, anciens catalogues et anciens assets) au ZIP source. Le contrôle de géométrie Python vérifie les 12 modèles organiques et la carte classique. L'assemblage visuel a été inspecté hors moteur. Les tests de smoke UI ont été adaptés pour vérifier la présence d'une porte, de quatre tours, et la fiche de la porte sans mutation de simulation. Ils n'ont pas été lancés.

## Limites / recette locale

Godot absent dans cet environnement. Vérifier l'import, la compilation et les scripts avec F5 et `TESTS_WINDOWS.bat`. Tester porte, tours et tronçons cliquables, plusieurs graines, temps, langue, cache, sauvegarde v0.0.4 et lecture de v0.0.3 si le nouveau slot n'existe pas. Aucune performance GPU ou FPS mesurée. La porte est une composition de textures existantes, susceptible d'une future amélioration visuelle ; son passage reste ouvert. Aucune promesse de compatibilité mobile ou d'upgrade jouable à ce stade.
