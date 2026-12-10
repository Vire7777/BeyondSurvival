# SOUPIR: Beyond Survival
## v0.0.6 — Full-screen HUD hotfix

Correctif de la v0.0.5, dont le dernier panneau recouvrait la totalité du jeu. Le `MarginContainer` racine imposait une dimension pleine fenêtre à toutes les surcouches. Les panneaux du HUD sont maintenant des enfants indépendants d'un `Control`, et seule la carte principale remplit la fenêtre. La simulation et les ressources visuelles de v0.0.5 sont conservées.

## Installation

1. Décompresser dans un nouveau dossier (garder les anciennes versions).
2. Importer `game/project.godot` avec Godot 4.7.2 Standard ; attendre la fin de l'import puis F5.
3. Au démarrage, le bastion apparaît en plein écran ; aucune fenêtre d'inspection ni d'options n'est ouverte.

## Interface

- En haut à gauche : jour, heure, pause, x1, x2, x4 ; nom du bastion.
- En haut : cinq compteurs compacts avec icônes et info-bulles (population, nourriture, eau, jetons publics, soutien).
- En haut à droite : réglages (sauver, charger, nouvelle ville, graine, pas de temps, cendre, noms, diagnostic et ancien mode Lab), langue EN/FR.
- En bas : Gestion, Population, Bâtiments, Économie, Politiques (rations), Journal. Ces menus affichent les systèmes déjà implémentés. Recherche, diplomatie, expéditions, etc. ne sont pas encore implémentées et ne sont donc pas représentées comme menus fonctionnels.
- En bas à droite : minimap du vrai plan de ville, indicateur du cadrage et clic pour déplacer la caméra. Monde, Haut et Interne ; +/- et Centrer.
- Le bouton Monde ouvre une carte hexagonale **provisoire** indiquant uniquement le bastion du joueur et la région inconnue. Aucun faux voisin, aucune ressource régionale fictive. La génération du monde demeure à développer.
- Haut et Interne utilisent le même état de ville, avec deux niveaux de cadrage ; déplacement libre par glisser et molette (flèches/ZQSD après clic dans la carte). Le passage du temps ne remet plus le zoom à zéro.
- Les fiches s'ouvrent au clic sur un habitant, bâtiment ou défense, et se ferment avec ×, Échap ou le même bouton de menu. Aucun avatar jouable.

## Sauvegardes

Nouveau slot `sandbox_v006.json`, anciens slots v0.0.5 à v0.0.1 lus uniquement si le slot actuel et sa copie sont absents. La v0.0.5 écrivait encore dans le slot v0.0.4. Format de simulation inchangé. Aucune ancienne sauvegarde n'est écrasée par cette version.

## Vérifications et limites

232 contrôles statiques/indépendants réussis, dont 23 nouveaux contrôles HUD. Les dimensions nominales et intersections ont été vérifiées à cinq tailles logiques. Ce ne sont pas des mesures de rectangles dans Godot. Le smoke test Godot est étendu aux rectangles réels du HUD, à la ville visible au démarrage, aux trois vues, à la minimap et à la persistance du zoom/cadrage après une journée simulée. Il est fourni mais **non exécuté** : Godot n'est pas installé dans l'environnement de fabrication et le téléchargement réseau n'y est pas accessible.

Lancer `TESTS_WINDOWS.bat` pour exécuter localement l'import headless, la suite simulation et le smoke test UI. Contrôler aussi le rendu en F5 à 1280×800, EN/FR, zoom et sélection, changement de fenêtre. Le support tactile et mobile reste à valider.

Voir `docs/RELEASE_REPORT_v0.0.6.md` et `docs/HUD_HOTFIX_STATIC_CHECKS_v0.0.6.txt`. Aucun autre projet SOUPIR n'a été modifié.
