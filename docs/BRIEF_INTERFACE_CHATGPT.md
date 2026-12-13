# Brief pour la refonte graphique de l'interface

Ce document est à donner à ChatGPT (ou à tout graphiste). Il décrit les écrans du jeu, ce qu'ils doivent montrer et ce qui compte. **Le code est déjà fait** : on demande l'aspect graphique (maquettes et éléments d'interface), pas la logique.

## 1. Le jeu en quelques lignes

- **SOUPIR : Beyond Survival** est un jeu de gestion et de politique en 2D. Le joueur est le **dirigeant** d'un bastion fortifié après l'effondrement du monde.
- L'univers est sombre, post-apocalyptique : forêts brûlées, cendre, champignons (la Mort Blanche, les Rondes), ruines de l'« Avant-Monde ». Des pillards, les **Brûleurs**, exigent des tributs. Quatre cultes (le Cercle, les Témoins de la Cendre, les Auditeurs du Bourdon, la Dernière Flamme) et une pègre peuvent apparaître.
- Le cœur du jeu, ce sont les **décisions** : des événements arrivent tous les 3 à 6 jours, souvent des dilemmes moraux durs, et chaque choix oriente la société (dictature, théocratie, bastion militaire, etc.).
- **Pas de tutoriel** : le joueur apprend par l'expérience. Le premier matin, un jeune homme du Conseil s'adresse directement à lui, comme un conseiller qui parle au joueur.
- Langues : anglais, français, hongrois et espagnol. Le français et le hongrois sont souvent 20 à 30 % plus longs que l'anglais : prévoir la place, ne jamais écrire de texte dans les images.

## 2. Contraintes techniques

| Point | Valeur |
|---|---|
| Moteur | Godot 4.7 (2D), aussi exporté pour le navigateur (itch.io) |
| Résolution de base | **1280 × 800**, l'interface s'agrandit jusqu'au plein écran (1920 × 1080 et plus) |
| Contrôle | souris et clavier, pas de tactile |
| Vue principale | le bastion en **isométrique** (tuiles 64 × 32), avec des images de bâtiments déjà peintes |

**Formats attendus**

- **Maquettes** : une image PNG par écran, en 1280 × 800.
- **Cadres et fonds de panneaux** : PNG découpables en 9 parties (« 9-slice »), avec les marges indiquées (par ex. « bords de 24 px »).
- **Boutons, onglets, cases** : chaque état séparé : normal, survol, appuyé, désactivé (grisé), sélectionné.
- **Icônes** : SVG (ou PNG 128 × 128 sur fond transparent), en une seule couleur claire, lisibles à 24 px.
- Tout est à déposer dans `game/art/ui/`, avec des noms simples en anglais (`button_hover.png`, `icon_army.svg`…).

## 3. Direction artistique actuelle (à garder ou à faire évoluer)

- **Fond sombre et chaud** : brun presque noir `#181411`, panneaux `#211a16`, boutons `#30261f`, survol `#453123`, sélection `#60452e`, filets `#85694d`.
- **Texte** : ivoire `#ede2d1`, or pour les titres `#e3bd89`, gris chaud pour le secondaire `#bfb09e`.
- **Les documents** (lettres, rapports, récit d'un événement) sont sur du **papier** ivoire `#f5ead5`, encre brune `#30261c`, encre rouge `#722f25` pour le danger, encre verte `#304528` pour le positif.
- Ambiance : un bureau de dirigeant dans une forteresse de fortune. Métal riveté, bois usé, papier jauni, cire, cendre. **Pas** de science-fiction propre ni de fantasy brillante.
- Les fonds du menu existent déjà : `art/menu/bastion_at_dusk.webp` et `art/menu/city_background.webp`. L'icône du jeu aussi : `art/icon/icon.png`.

## 4. Les écrans

### A. Le menu (hors partie)

| Écran | Ce qu'il montre |
|---|---|
| **Accueil** | titre du jeu sur le fond du bastion au crépuscule ; Nouvelle partie, Charger, Paramètres, Encyclopédie, Crédits, Quitter |
| **Modes et scénarios** | liste des modes ; pour un scénario, son récit et ses conditions |
| **Création du bastion** | nom du bastion, population de départ (50, 75, 100), difficulté |
| **Création du dirigeant** | nom, âge, genre, origine (28 origines), traits (22, avec un budget de points, des qualités et des défauts) ; le résumé de leurs effets |
| **Paramètres** | langue, volumes (musique, effets), plein écran |
| **Encyclopédie** | articles sur l'univers, les bâtiments, les ressources, les cultes : une liste à gauche, l'article à droite |
| **Crédits** | texte défilant, avec les crédits audio |

### B. Le jeu : ce qui reste toujours à l'écran

1. **Barre du temps** (en haut à gauche) : jour, heure, vitesses (pause, 1, 2, 3).
2. **Barre des réserves** (en haut) : vivres (en jours), eau potable (en jours), trésor (jetons), habitants, soutien (%), puis bois, métal, pierre, combustible, pièces mécaniques. Chaque valeur doit pouvoir passer **en alerte** (rouge) quand elle baisse dangereusement.
3. **Alertes** : une courte pile de messages (« Plus que 2 jours d'eau », « Les Brûleurs approchent »).
4. **Navigation** : mini-carte et choix de la vue (bastion, plan, région).
5. **Dock de gestion** (en bas) : 7 boutons à icône qui ouvrent la fenêtre de gestion : Gestion, Population, Bâtiments, Expéditions, Économie, Politiques, Journal.

**Important** : la carte du bastion doit rester visible au maximum. Ces éléments doivent être compacts.

### C. La fenêtre de gestion (grand panneau, 7 onglets)

C'est là que le joueur passe le plus de temps. Beaucoup de **tableaux** : ils doivent être lisibles (en-têtes nets, lignes alternées, ligne sélectionnée visible, colonnes de chiffres alignées à droite).

| Onglet | Pages |
|---|---|
| **Gestion** | Situation (les rapports du jour : eau, vivres, logements, ateliers, réserves) ; Projets et promesses |
| **Population** | Habitants (tableau, puis la fiche d'une personne : foyer et emploi, aspirations et comptes, compétences) ; Logements et emplois |
| **Bâtiments** | Catalogue (ce qu'on peut construire, coûts) ; Bâtiments en service ; Chantiers et défrichage (agrandir le bastion) |
| **Expéditions** | En cours ; Historique |
| **Économie** | Réserves ; Trésor ; Commerce extérieur (offres des bastions partenaires, achats aux contrebandiers, ventes) |
| **Politiques** | Rations et impôt ; Lois ; Conseil (les 6 conseillers, leur orientation, leur confiance) ; Organisations (pègre et cultes) ; Brûleurs (relation, tributs) ; Armée (soldats, équipement, milice, dernière bataille) |
| **Journal** | les faits du bastion, jour après jour |

**Les options indisponibles sont grisées**, avec la raison écrite (par ex. « Commercer demande un comptoir (B36) ouvert »).

### D. Les fenêtres par-dessus la carte

| Fenêtre | Ce qui compte |
|---|---|
| **Décision d'événement** (la plus importante) | Le titre ; « Jour 12 · le temps reste en pause jusqu'à la décision ». À gauche, le **récit sur papier**, comme une lettre ou un rapport, parfois long. À droite, **les choix** (2 à 5 gros boutons de texte, un sélectionné) et le bouton « Confirmer ». En bas, « Consulter les conseillers » et « Laisser le Conseil choisir ». Une variante montre les **votes des conseillers** (tableau : conseiller, choix, motif). Le ton doit être grave : c'est ici que le joueur hésite. |
| **Rapport de résultat** | le même cadre, avec seulement le récit de ce qui s'est passé |
| **Lettre de bienvenue** | la même fenêtre au premier matin ; elle peut être plus chaleureuse, comme une vraie lettre signée |
| **Confirmation** | petite boîte : question, conséquence, Annuler / Confirmer |
| **Fiche de parcelle ou de bâtiment** | image du bâtiment, niveau, état, employés, production, boutons Améliorer, Fermer, etc. |
| **Expédition** | choix de la destination sur la carte du monde, équipe, durée, risques |
| **Fin de partie** | renversement par une révolution, ou conquête par les Brûleurs : un récit de qui a pris le pouvoir ; ce doit être un moment fort |

### E. Les cartes

- **Le bastion** (vue isométrique) : déjà dessiné, ne pas refaire.
- **Le plan** : vue du dessus, simple et lisible.
- **La région et le monde** : cases connues et inconnues, ruines, forêts brûlées, bastions partenaires, bastion des Brûleurs.

## 5. Icônes à fournir

Il en existe déjà quelques-unes (`art/hud/` : vivres, eau, argent, habitants, soutien, bâtiments, économie, lois, journal, monde, paramètres, pause, lecture, accéléré). À refaire dans un même style, et à compléter :

- ressources : bois, métal, pierre, combustible, pièces mécaniques, armes, armures, reliques ;
- armée, commerce, caravane, expédition, chantier, défrichage, conseil, culte (un par culte), pègre, Brûleurs, révolution, alerte, naissance, mort.

## 6. Ce qu'on attend en premier

1. **La fenêtre de décision d'événement** (maquette), car c'est le cœur du jeu.
2. **Le jeu avec sa barre du haut, son dock et la fenêtre de gestion ouverte sur un tableau** (maquette).
3. **Le kit** : cadres, boutons dans tous leurs états, onglets, tableau, barre de défilement, jauge, carte de papier.
4. Les icônes.
5. Le menu et la création du dirigeant.

Une fois ces fichiers déposés dans `game/art/ui/`, Claude les intègre dans le jeu.
