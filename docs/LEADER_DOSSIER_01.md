# SOUPIR — Dossier du dirigeant — v0.0.33

Patch cumulatif à appliquer **après v0.0.32**. Fusionner game/ et docs/ dans le projet existant. Ne pas supprimer les autres fichiers.

## Interface
- Récupération du shader d'ambiance du menu de SOUPIR 3D, cadre bronze, typographie serif, écran titre et fiche de mandat à deux colonnes.
- Bac à sable : création du bastion, puis identité/parcours et tempérament du dirigeant. Navigation arrière sans perte des choix, profil aléatoire respectant les verrous, lancement fixe en bas.
- 28 origines du GDD v0.2 (section 05), dont 16 disponibles (BG01–15 et BG28) et 12 réservées à la progression. BG23 anonymisé. Les conditions de déblocage sont affichées, mais la progression interparties n'est pas encore implémentée.
- 16 traits du GDD + 6 propositions originales pour SOUPIR : joueur compulsif, buveur invétéré, téméraire, mécène, ascétique, pragmatique.
- Budget expérimental de quatre points, maximum six traits dont deux défauts ; traits neutres gratuits ; exclusions logiques. Aucun trait n'est obligatoire.
- Le pilote conserve ses restrictions. Les scénarios complets restent à implémenter.

## Effets réellement intégrés
- Origine des bas quartiers : +5 points de soutien initial des habitants des bas quartiers.
- Charismatique : +5 points de soutien initial de tous les habitants.
- Diplomate / impatient : +5 / -5 points des relations initiales avec la mafia et les quatre religions publiques.
- Robuste / maladif : +10 / -15 points de santé initiale (plafonnée).
- Joueur compulsif, buveur invétéré, téméraire, ascétique, superstitieux : modifient les préférences personnelles déjà utilisées par l'économie native ; pas les préférences de tous les habitants.
- Économe, artistique, mécène : paramètres personnels enregistrés, comportements correspondants encore incomplets.
- Les autres effets sont documentés et affichés comme prévus. Aucun bonus de production arbitraire, aucun déblocage fictif, aucune création monétaire. Les valeurs sont des propositions de test, non équilibrées.
- Les traits sont enregistrés dans le résident dirigeant et la configuration de partie. Les anciens fichiers restent lisibles. Le mode DEBUG reste intact.
- Aucun portrait ni modèle 3D et pas de mécanique de prise de pouvoir supplémentaire imposée ; le GDD préconise d'abord une origine unique + traits.

## Vérification
Godot 4.7.2, tests headless : validation du catalogue, budget, exclusions, effets initiaux, sauvegarde/restauration de snapshot, sélection et verrou de scénario. Rendu visuel Windows à vérifier en jeu.
