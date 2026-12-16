# SOUPIR : Beyond Survival — règles en vigueur

Version du jeu : **0.0.157** (15 décembre 2026).

Ce document décrit ce que le jeu **fait réellement** aujourd'hui. Il prime sur le GDD, le TDD et la Fondation (`reference/`), qui restent les documents de vision. Il est mis à jour à chaque version. L'historique détaillé de chaque changement est dans `JOURNAL_DES_VERSIONS.md`.

Les valeurs marquées *(provisoire)* fonctionnent mais ne sont pas encore équilibrées.

---

## 1. Le joueur et la partie

- **Le dirigeant est le joueur.** C'est un profil à part (nom, âge, genre, passé, traits), pas un habitant : il ne mange pas, ne meurt pas, n'a ni logement, ni emploi, ni argent personnel.
- **Traits et passé du dirigeant** (`game/content/leader_profiles.json`, `game/simulation/leader_effects.gd`) : chaque trait et chaque passé qu'on peut choisir a un effet réel sur le bastion, décrit dans son infobulle.
  - **Traits** : Charismatique (+5 soutien initial) ; Chanceux (expéditions +5 % de succès, −10 % de risque) ; Inventif (+10 % de science) ; Diplomate (+5 relations pègre et cultes) ; Économe (−10 % de pièces d'entretien) ; Empathique (colère 25 % plus lente) ; Résolu (refuser une demande coûte deux fois moins de confiance) ; Robuste (+5 % force des soldats) ; Curieux (expéditions de découverte +10 % de succès) ; Artiste (+10 % qualité de l'atelier artistique) ; Mécène (+5 % atelier artistique, école, bibliothèque) ; Pragmatique (chantiers 5 % plus rapides) ; Ambitieux (+3 points de vote aux élections, conseillers −5 de confiance) ; Opportuniste (+5 relation pègre, contrebande −10 %) ; Méfiant (+5 % par jour de démasquer un comploteur, conseillers −5) ; Superstitieux (+3 relation cultes, −5 % de science) ; Puritain (−5 pègre, +3 cultes).
  - **Défauts** : Impatient (−5 relations pègre et cultes) ; Maladif (−5 % force des soldats) ; Joueur compulsif (chaque semaine, 1 chance sur 5 de perdre 2 % du trésor) ; Buveur invétéré (−3 soutien initial, conseillers −5) ; Téméraire (expéditions +5 % de butin, +15 % de risque).
  - **Passés** : +5 % de travail dans les bâtiments du métier (Artisan : séchoir, forge, atelier bois, atelier polyvalent ; Ancien conseiller : Maison du Conseil ; Médecin : dispensaire, pharmacie ; Artiste : atelier artistique ; Éleveur d'insectes ; Mécanicien : atelier de réparation et −5 % de pièces ; Ouvrier du mycélium : point d'eau, filtration, atelier mycélium ; Cuisinier : restaurant, cantine) ; Cueilleur de Rondes (+5 % de récolte, −5 % de risque) ; Explorateur (+5 % de succès des expéditions) ; Fouilleur (+5 % de butin) ; Ouvrier (chantiers 5 % plus rapides) ; Marchand (achats aux partenaires −5 %, ventes +5 %) ; Ancien garde (+5 % force des soldats) ; Ancien errant (+5 de soutien de chaque nouvel arrivant) ; Enfant des bas quartiers (+5 soutien initial des bas quartiers).
  - Les 12 passés verrouillés (lieutenant de la pègre, commandant…) attendent encore leur déblocage.
- **Défaite** : la partie se termine si le joueur perd le pouvoir : un assaut des Brûleurs qui submerge le bastion, une révolution ou un coup que la garde fidèle ne peut pas tenir, ou une abdication (§ 12 quinquies).
- **Départ normal** : 50 habitants, le départ conseillé.
- **Départs à 75 et 100 habitants** : présentés comme « départ plus difficile » sur l'écran de création, avec leur explication. Leurs bâtiments vitaux sont de niveau plus élevé (pompe, filtration, élevage d'insectes, restaurant) : 75 → niveaux 2, 2, 2, 2 ; 100 → niveaux 2, 2, 3, 3. Ils ne suffisent pas tout à fait : à 75, les vivres manquent dès les deux premières semaines sans nouvel élevage ou restaurant ; à 100, l'eau s'épuise lentement et la filtration doit grandir vers le 40e jour (mesuré sur 3 graines, 50 jours).
- **Fin de partie** : quand le dirigeant perd le pouvoir, un écran de fin raconte la chute selon le vainqueur (le peuple, les quartiers bas, la garde, la pègre, chacun des quatre cultes, les Brûleurs, l'abdication), puis dresse le bilan du règne : durée, habitants au départ, au plus fort et à la fin, naissances, arrivées, départs, morts, bâtiments achevés, expéditions revenues, soulèvements matés, assauts repoussés, trésor laissé, et l'identité que le bastion a prise (cachée pendant la partie, révélée à la fin).
- **Temps** : la simulation avance heure par heure ; une année dure 30 jours. Trois vitesses : **normale** (une heure de jeu en 7,5 s, une journée en 3 min), **rapide** ×4 (une heure en 1,9 s) et **très rapide** ×16 (une heure en 0,47 s). Les habitants marchent à l'écran 8 cases par heure de jeu, et les camions suivent la même horloge.
- **Pas de tutoriel** : le joueur apprend par l'expérience. Une nouvelle partie s'ouvre sur la lettre de bienvenue : un jeune homme du Conseil, sans nom, s'adresse directement au joueur. Elle propose de lire les rapports (écran Gestion), de rencontrer les conseillers (Politiques → Conseil) ou d'aller voir le bastion. Elle n'a aucun effet, ne passe pas par le vote du Conseil et retarde le premier événement tiré au sort tant qu'elle n'est pas lue. Pas de lettre en mode débogage.

### Scénarios

- **Choix au menu** : Bac à sable ou Scénarios. Un scénario fixe la graine du monde, la population et la difficulté ; le dirigeant reste libre. Données : `game/content/scenarios.json`.
- **Ouverture** : une lettre propre au scénario remplace la lettre de bienvenue ; d'autres lettres arrivent à date fixe. L'immigration est celle d'une partie normale.
- **Objectif principal** : il décide de la victoire. S'il a une échéance et qu'elle passe sans qu'il soit atteint, la partie est perdue (fin propre au scénario). Il reste affiché, avec sa progression, dans le panneau « Objectifs du scénario » sur la carte.
- **Objectifs secondaires** : 2 ou 3, facultatifs. À la victoire : 1 étoile, 2 si au moins un objectif secondaire est atteint, 3 s'ils le sont tous.
- **Victoire** : un écran raconte la victoire, donne les étoiles et le bilan du règne, puis propose de continuer librement (plus d'objectif ni d'échéance) ou de revenir au menu.
- **Identités** : elles restent cachées, sauf l'axe visé par le scénario, montré sous forme de jauge dans le panneau des objectifs.
- **Les 15 scénarios** :
  - **S01 La Guerre annoncée** : aucune visite des Brûleurs, puis un assaut deux fois plus fort que la normale au jour 90. Tenir l'assaut et rester au pouvoir.
  - **S02 Les Jours de cendre** (difficile) : tempêtes de cendre six fois plus fréquentes. Tenir 45 jours avec au moins 80 % des habitants du départ et 5 jours de réserves d'eau et de vivres ; passer sous 80 % fait perdre aussitôt.
  - **S03 L'Âge des marchands** : 1 500 j au trésor public 7 jours de suite, avant le jour 75 (départ : 1 000 j).
  - **S04 Tous pour un** : jauge communautaire ↔ capitalisme visible ; événements sur la propriété plus fréquents ; le serment des fondateurs fait partir la société déjà penchée vers le communautaire et l’égalité (propriété −30, égalité −15). Être communautaire 14 jours de suite avant le jour 100.
  - **S05 Le Conseil des ombres** : le dirigeant est à la solde de la pègre (influence de départ 25, proposition d'établissement au jour 4, lettres anonymes). Un coup d'État de la pègre est une victoire, avant le jour 120 ; toute autre perte du pouvoir est une défaite.
  - **S06 La Foi nouvelle** : un quart des adultes suit la Dernière Flamme ; maison des assemblées et chapelle de la Flamme constructibles. Bâtir la chapelle et avoir 50 % d'adultes dont la croyance la plus forte est la Flamme, 7 jours de suite, avant le jour 90.
  - **S07 Le Bastion des savants** : école, livres et matrices plus fréquents, bûchers rares. Achever 8 recherches dans au moins 3 domaines avant le jour 90.
  - **S08 Les Portes ouvertes** : relais des Passeurs interdit (immigration non réglable) ; réfugiés plus fréquents. 130 habitants avec moins de 10 % sans abri avant le jour 60.
  - **S09 La République** : jauge du pouvoir visible ; purges et privilèges de la garde rares. Gagner 2 élections libres (jours 31 et 61) avant le jour 70 ; truquer, annuler ou suspendre un scrutin fait perdre aussitôt.
  - **S10 Le Poing de fer** : jauges pouvoir et armée visibles ; la société part penchée vers l’ordre (armée +25, pouvoir +15). Être une dictature et un bastion militaire 14 jours de suite avant le jour 100.
  - **S11 Les Affamés** : 3 jours de vivres, manufacture d'insectes à 45 % d'état. Produire chaque jour au moins la consommation, avec 10 jours de réserve, 7 jours de suite, avant le jour 60.
  - **S12 La Mort Blanche** : mycélium blanc cinq fois plus fréquent. Tenir 60 jours avec au plus 10 morts.
  - **S13 Le Grand Désert** : explorer 40 % de la carte de la région avant le jour 150.
  - **S14 Le Dernier Tribut** : Brûleurs hostiles dès le départ (relation 25). Repousser deux assauts avant le jour 150.
  - **S15 La Grande Alliance** : les trois partenaires partent à confiance 30 ; une horde des Brûleurs (assaut deux fois et demie plus fort) frappe au jour 80. Avoir des pactes de défense avec 2 partenaires au moment de l’assaut, et le repousser.
- **Règle d'axes de départ** : un scénario peut faire partir la société déjà penchée sur certains axes (`rules.axes`).

### Comprendre ce qui se passe

- **Causes du soutien** : chaque variation du soutien d'un habitant est enregistrée avec sa cause : repas complets ou manqués, mauvaise santé, envies satisfaites ou contrariées, impôt, eau de mycélium, tribut aux Brûleurs, identité du bastion, soulèvement, ou la décision d'un événement (nommée). Code : `game/simulation/support.gd`.
- **Jauge du soutien** : son survol donne les causes des 7 derniers jours, en points par adulte, la plus forte d'abord ; sous la valeur, l'évolution sur une semaine (▲, ▼ ou =).
- **Fiche d'un habitant** : « Ce qui lui pèse » (sans logement, faim, soif, mauvaise santé, épuisement, sans travail, ne trouve pas ce qu'il désire, économise pour une envie, hostile au dirigeant) et les causes de son soutien sur sa dernière semaine.
- **À surveiller** : en plus des réserves et du tribut, au plus quatre alertes avant la crise, chacune ouvrant l'écran où agir : colère d'au moins 25 sur 100, soutien en baisse d'au moins 3 points en une semaine (avec sa cause principale), bâtiment sous 40 % d'état, au moins 5 habitants sans logement.
- **Bilan de la semaine** : tous les 7 jours, le jeune homme du Conseil écrit une lettre rédigée en phrases, dont le ton suit la situation : la population (arrivées, naissances, départs, morts et leur cause), le trésor (de « fond à vue d'œil » à « se porte à merveille »), le soutien (part des adultes qui soutiennent le dirigeant, dite en mots : « près de deux personnes sur trois »), ce qui a réjoui les habitants et ce qui mérite un coup d'œil, les réserves d'eau et de vivres (largement suffisantes, assez hautes, faibles, critiques), puis le point à surveiller. Elle attend derrière toute autre lettre.

### Interfaces en partie

- **Écrans tactiles** (téléphone, tablette) : un doigt qui glisse déplace la carte (Bastion, Plan, Région), deux doigts qui s'écartent ou se rapprochent zooment ; un pincement ne compte jamais comme un appui. Un appui long (un peu plus d'une demi-seconde, doigt immobile) affiche l'infobulle de ce qui est sous le doigt, sans l'activer ; elle reste deux secondes et demie après que le doigt se lève. Sur un téléphone (diagonale de moins de 7,5 pouces), textes et boutons sont agrandis de 35 % ; sur une petite tablette (moins de 10,5 pouces), de 15 %.
- Le sélecteur de langue des options propose l’anglais, le français, le hongrois et l’espagnol. Le jeu mémorise le choix sur cet appareil.
- Le **bandeau permanent** présente l’eau potable et les vivres en jours de réserve, le trésor, les habitants, le soutien estimé, le bois, le métal, la pierre, le combustible et les pièces mécaniques. Une alerte de réserve ouvre les stocks. Une alerte de tribut ouvre les Brûleurs dans Politiques.
- Les **écrans de gestion** s’ouvrent depuis le bandeau inférieur ; un second appui sur le même bouton (Bâtiments compris) referme l’écran. Bastion, Plan et Région ont leurs propres commandes de vue.
- **Fiche de bâtiment** : un clic sur un bâtiment de la carte (Bastion ou Plan) ouvre sa fiche à droite, sous « À surveiller », sans ouvrir l’écran Bâtiments. Elle reprend tout ce que l’écran Bâtiments montre pour ce bâtiment : image et résumé, « Localiser le bâtiment », les onglets Fonctionnement (amélioration, prêt d’ouvriers au chantier, mutation d’employés, forge, relais, expéditions…) et Rapport, et « Démolir ». Ce sont les mêmes commandes, déplacées dans la fiche tant qu’elle est ouverte. Un second clic sur le bâtiment, la croix ou un bouton du bandeau inférieur la referme. Le son du bâtiment joue tant que sa fiche est ouverte. L’écran Bâtiments ne change pas : depuis « Bâtiments en service », on fait la même chose.
- **Menus d’accueil** : sur chaque page (nouvelle partie, scénarios, fiche d’un scénario, paramètres, crédits), le retour est un petit bouton « ‹ RETOUR » en bas à gauche, comme sur la création du bastion ; l’action principale d’une page (« Commencer ce scénario ») est en bas à droite. Seul l’écran d’accueil affiche le numéro de version.
- **Expéditions** : la mission sélectionnée s’affiche dans le même cadre (papier) dans les onglets En cours et Historique. Une parcelle sélectionnée sur le Plan ouvre une fiche qui mène au catalogue ou aux chantiers.
- Les **registres** permettent de sélectionner un habitant, un établissement, un stock, une expédition, un partenaire ou un fait du journal. Les filtres et sous-sections donnent accès aux détails et aux commandes correspondantes.
- **Projets et promesses** réunit les échéances et les chantiers actifs. Une entrée ouvre directement le tribut, le projet de l’organisation, la fiche de construction ou le chantier concerné. Dans le **Journal**, les faits associés à une action renvoient à leur écran de gestion.
- Lors d’un **événement**, le joueur confirme son choix ou délègue au Conseil. La partie reste en pause pendant la décision. Le refus et la livraison du tribut demandent également confirmation.

## 2. Besoins vitaux

- **Repas** : deux par jour, de 4 quarts de portion chacun. La politique de rations (0 à 125 %) règle ce qui est réellement distribué. Dans Politiques, chaque taux dit en mots ce qu’il implique (sans valeur chiffrée) et combien de jours durent les vivres à ce taux. Effet réel : 0 % environ −8 points d’opinion par jour, 25 % −6, 50 % −4, 75 % −2 (selon la sensibilité de chacun), 100 % +1, **125 % +2** (les habitants apprécient une ration généreuse, mais les vivres partent 25 % plus vite).
- **Prix de base** : repas 1 j, repas premium 2 j, eau 1 j la boisson. Tous les prix sont des jetons entiers.
- **Loyer** : 1 j par jour en logement populaire, 2 j en logement aisé.
- **Faim et soif** : la faim dépend de ce qui a été réellement mangé. Les manques s'accumulent ; au-delà d'un seuil, l'habitant meurt de faim ou de soif. Un habitant en grande détresse peut aussi émigrer.
- **Survie** : un habitant qui a de l'argent achète d'abord ses besoins vitaux ; les enfants sont servis en priorité dans le foyer.
- **Emplois du temps par métier** (`game/content/schedules.json`, modifiable) : chaque habitant dort **8 h**, travaille **8 h** (en 2 ou 3 blocs) et a **8 h libres** par jour. Les collègues d'un même lieu de service alternent entre les variantes, pour que le lieu reste ouvert pendant leurs pauses ; dans les métiers standard, la variante dépend du numéro de l'habitant. Les heures libres servent aux repas, soins, achats, visites et aspirations. Chaque variante a au moins une heure libre pendant l'ouverture des commerces, du dispensaire, des lieux de nuit et des sanctuaires (vérifié par les tests).

| Métier (bâtiment) | Variantes : sommeil · travail |
|---|---|
| Standard (production, eau, vivres, Conseil…) | 23–7 · 8–12 et 14–18 ; 22–6 · 7–11 et 13–17 ; 0–8 · 9–13 et 15–19 |
| Artistes (B32) | 23–7 · 8–12 et 13–17 |
| Comptoirs (B36, B28) | 0–8 · 10–14 et 16–20 ; 1–9 · 11–15 et 17–21 |
| Dispensaire (B17) | 21–5 · 6–10 et 12–16 ; 3–11 · 13–17 et 19–23 |
| Bar, tripot, maison close (B31, B30, B43) | 2–10 · 13–15 et 18–24 ; 4–12 · 0–2, 14–16 et 20–24 |
| Clercs des cultes (B23–B27) | 22–6 · 7–10 et 17–22 ; 23–7 · 9–11 et 12–18 |

- **Services ouverts seulement avec leur personnel** : un lieu de service (dispensaire, bar, tripot, maison close, comptoirs) ne sert que pendant les heures où ses employés travaillent ; ses places disparaissent dès qu'ils partent. Les démarches (mairie, chantier d'expéditions, achats en boutique) se font entre 8 h et 18 h.

## 3. L'argent : une boucle fermée

- **Trésors** : le Conseil (trésor public), chaque habitant, la mafia et chacun des quatre cultes ont leur compte. L'argent ne bouge que par des transferts, et rien n'est créé.
- **Circuit** : le Conseil paie les salaires ; les habitants achètent leurs besoins puis leurs aspirations ; l'argent revient au Conseil, aux factions et aux ateliers.
- **Destructions et sorties** :
  - la mort d'un habitant fait disparaître son argent ;
  - restent volontairement en place : l'argent des émigrants, celui des habitants livrés aux Brûleurs, les achats à l'extérieur et le coût d'achat de la contrebande.
- **Arrivée à l'écran** : chaque nouvel arrivant (immigration ou famille admise par un événement) remonte à pied la fin du chemin extérieur, celui des camions, jusqu'à la porte, qui s'ouvre à son passage ; une famille marche en file. Il porte des habits de sans-abri (un enfant, des habits d'enfant) jusqu'à sa première heure de travail ; un enfant les quitte en entrant dans un logement. Une partie chargée ne rejoue pas les arrivées déjà faites.
- **Immigration** : 0 à 3 adultes par jour, sans condition de lit ni de stock. Ils arrivent avec 3 à 17 j environ. Sans lit, ils sont sans-abri jusqu'à ce qu'on construise du logement. Une fois le **relais des Passeurs (B41)** construit, le joueur fixe un quota d'arrivées par jour, de 0 (immigration fermée) à 3. Il peut le construire dès le début pour faire venir les habitants à son rythme.
- **Émigration** : un habitant en grande détresse (faim et soif) peut partir de lui-même (3 % de chances par jour). Avec le relais, le joueur peut aussi ouvrir l'**émigration organisée** : chaque jour, 0 à 2 adultes mécontents (satisfaction sous 50) partent, les plus mécontents d'abord. Leur argent quitte le bastion avec eux. Quand le dernier adulte d'un foyer part (de lui-même ou par l'émigration organisée), il emmène les enfants du foyer ; tant qu'un adulte reste, les enfants restent. Un enfant parti en expédition à ce moment-là (récolte de rondes) part à son retour, avec sa paie d'expédition.
- **Partage dans le foyer** : au-delà de 35 j, un habitant donne le surplus aux membres de son foyer qui en ont moins, à parts égales, chacun jusqu'à 35 j. Si tout le foyer est déjà au-dessus, ou si l'habitant vit seul, il garde son argent.

## 4. Salaires et impôt

- **Salaires** : de 7 à 20 j par jour selon le métier et l'expérience (grilles dans `game/content/economy.json`). Un habitant en expédition garde son salaire.
- **Qui paie** :
  - le Conseil paie les employés de ses bâtiments ;
  - la mafia paie ceux de B28, B30, B31, B43 et B45 ;
  - chaque culte paie ceux de son lieu (B24 à B27) ;
  - la maison des assemblées (B23) est payée à parts égales par les quatre cultes.
- **Impôt sur le revenu** : choisi par le joueur, de 0 à **50 %** (20 % au départ), dans l'onglet Politiques. Il est prélevé sur chaque salaire.
  - **Réglage** : une jauge colorée, verte avec un visage content vers 0 %, rouge avec un visage fâché vers 50 %. Un trait blanc marque le taux en vigueur. Avant d'appliquer, le jeu affiche l'effet attendu : points d'opinion gagnés ou perdus par salarié et par semaine, et recette estimée d'après les salaires de la veille.
  - **Effet sur l'opinion des travailleurs adultes** : neutre à 20 %. Chaque point d'impôt en dessous de 20 % rapporte +0,03 point d'opinion par jour, chaque point au-dessus en coûte autant. Exemples : +0,6 par jour à 0 %, −0,6 à 40 %, −0,9 à 50 %.
  - **Risque** : un impôt bas peut vider le trésor ; c'est au joueur de l'équilibrer.
- **Pègre et cultes** (Politiques → Organisations) : pour chacun, une attitude du Conseil (intraitable, stricte, neutre, tolérante, coopérative) et un prélèvement de 0 à 50 % de leur bénéfice, pris tous les sept jours. Le prélèvement se règle sur la même jauge colorée que l'impôt. Leur relation avec le Conseil glisse d'un demi-point par jour vers 50 + 18 par cran d'attitude au-dessus de neutre (− 18 en dessous) − un quart de point par point de prélèvement. Sous la jauge, le jeu dit ce que coûte le prélèvement en bienveillance et vers quoi la relation va glisser ; la relation s'affiche en mots (cordiale, bonne, correcte, tendue, hostile). Seules les organisations déjà implantées dans le bastion (un de leurs bâtiments existe) apparaissent ; sans aucune, l'écran dit qu'il n'y a personne à taxer.
- **Ponction sur les factions** : le Conseil peut prélever chaque semaine une part (0 à 50 %) du bénéfice net de la mafia ou d'un culte, au prix de leur mécontentement. L'argent que le Conseil leur verse lui-même ne compte pas dans ce bénéfice.

## 5. Aspirations

- **Une aspiration à la fois**, tirée selon les traits de l'habitant. Elle est tirée :
  - **au début de la partie**, pour chaque adulte qui travaille ;
  - **après chaque réussite** : l'habitant en tire aussitôt une nouvelle ;
  - **quand elle est payable mais introuvable** dans le bastion (pas de produit, pas de service) : il en change.
- **Trop chère** : il la garde et économise, qu'elle soit disponible ou non.
- **Payable et disponible** : il l'achète pendant son temps libre, en se déplaçant si l'achat se fait sur place.
- **Trois aspirations introuvables dans la même journée** : il abandonne jusqu'au lendemain et perd 0,5 point d'opinion.
- **Répétition** : un habitant peut refaire la même expérience plusieurs fois dans la journée, tant qu'il a l'argent.
- **Repas premium** : seulement si le bastion garde un jour de vivres pour tous.
- **Services à places** (soins, bar, tripot, maison close, comptoirs) : les places s'accumulent pendant les heures de travail et restent ouvertes jusqu'à minuit. Un service est proposé si son personnel a travaillé la veille ou le jour même.
- **Son propre lieu de travail** : un employé peut aspirer au service de son propre établissement (un barman boire au bar, un clerc donner à son sanctuaire…). Il le fait pendant ses pauses, servi par l'autre équipe.
- **Atelier artistique (B32)** : chaque heure de travail d'un artiste ajoute sa qualité (selon sa maîtrise et l'état du bâtiment). À 17 h, la qualité moyenne du jour remplace celle des œuvres exposées. Les habitants visitent à toute heure de leur temps libre : avant 17 h ils voient les œuvres de la veille, après 17 h les nouvelles. Sans artistes, les dernières œuvres restent exposées. Prix de la visite selon la qualité : moins de 0,7 → 1 j ; 0,7 → 2 j ; 0,9 → 3 j ; 1,1 → 4 j ; 1,3 et plus → 5 j. L'argent va au Conseil.
- **Désirs courants** : repas premium, cadeau, sortie au restaurant, bar, casino, culture, soins, don. Un habitant modeste ne tire que parmi ceux-ci. L'épargne n'est pas une aspiration : les habitants ne mettent pas d'argent de côté volontairement.
- **Poids selon les bâtiments** : une aspiration dont l'établissement n'existe pas dans le bastion est tirée 10 fois moins souvent ; elle retrouve son poids normal dès que le bâtiment est construit. Outils → forge (B12), vêtements → séchoir (B11), meubles → atelier bois (B13), relique → chantier d'expéditions (B20), comptoir (B36) ou contrebandiers (B28), repas premium et sortie → restaurant (B10), bar → B31, tripot → B30, culture → atelier artistique (B32), don → un sanctuaire (B23–B27), soins → dispensaire (B17). Le cadeau n'a pas besoin de bâtiment. Le trait « peureux » pousse désormais vers les soins.
- **Désirs de riches** : outils (10 j), vêtements (8 j), meubles (16 j), relique (30 j). Un habitant aisé (au moins 8 j d'épargne au-delà de sa réserve, ou de classe aisée) tire parmi les deux familles.

## 6. Où s'achètent les biens

| Bien | Vendeur officiel (prix du bastion) | En dernier recours |
|---|---|---|
| Outils | Forge (B12) | Contrebandiers (B28) |
| Vêtements | Séchoir (B11) | Contrebandiers (B28) |
| Meubles | Atelier bois (B13) | Contrebandiers (B28) |
| Biens importés sans atelier dans le bastion | Comptoir (B36) | Contrebandiers (B28) |
| Reliques | Cour des expéditions (B20), comptoir (B36) | Contrebandiers (B28) |

- **Production du séchoir (B11)** : 2 vêtements par jour au niveau 1, 4 au niveau 2, 6,7 au niveau 3 (plus le supplément en cuir, si le bastion a du cuir).

- **Contrebandiers** : un habitant ne s'adresse à eux que si aucun vendeur officiel ne peut le servir. Ils vendent entre 1,5 et 2 fois le prix du bastion, un facteur qui varie dans le temps. Leur stock vient de l'extérieur, acheté à 0,75 fois le prix du bastion, chaque semaine, jusqu'à 3 unités par bien. Le reste de la vente est la marge de la mafia.
- **Marché noir de base** (vivres et eau) : seulement si la mafia est présente ; 2 j l'achat.

## 7. Commerce extérieur : les bastions partenaires

- **La carte régionale** porte trois bastions partenaires (Ferrecombe, les Salines, Hautevent) et le bastion des Brûleurs. Ils sont placés à 4 à 7 cases du bastion, au milieu d'une couronne de terrain brûlé. Seule leur propre case est connue au départ, et on ne peut pas y envoyer d'expédition.
- **Biens en vente** : ils changent à chaque renouvellement de l'offre, tirés au hasard pour chaque partenaire :
  - vivres et eau toujours, chez les trois ;
  - outils, vêtements, meubles, métal, carburant et bois deux fois sur trois ;
  - reliques et pièces mécaniques une fois sur trois.
- **Offres** : tous les 5 à 10 jours, chaque partenaire met en vente un lot fixe de chacun des biens tirés, à 0,90 à 1,35 fois le prix du bastion. Rien n'est réapprovisionné entre deux offres.
- **Demandes** : à chaque renouvellement de son offre, chaque partenaire demande aussi 2 ou 3 biens qu'il ne vend pas ce cycle-ci, en quantité précise, à un prix qui varie comme ses offres (0,90 à 1,35 fois le prix de base, multiplié par 0,8 + confiance × 0,002). On ne peut lui vendre que ce qu'il demande, et jamais au-delà.
- **Confiance** (0 à 100, 10 au départ) : chaque achat arrivé la fait monter un peu. Une vente la fait monter selon la part de la demande livrée : 5 points pour une demande entière, 2,5 pour la moitié, et ainsi de suite (comptée au dixième près). Elle baisse les prix d'achat, jusqu'à −20 % à 100, et augmente le prix des demandes.
- **Caravanes** :
  - un achat est payé à la commande ;
  - le trajet dure la distance moins 2 jours, soit 2 à 5 jours ;
  - le risque d'incident en chemin vaut 2 % par case : la moitié de la cargaison est perdue, ou toute la cargaison une fois sur trois. Les informateurs qui connaissent les routes d'un partenaire le réduisent d'un quart (connaissance 75) ou de moitié (100) ;
  - si l'entrepôt est plein, la caravane attend à la porte.
- **Exportations automatiques** : les surplus partent vers le partenaire qui demande le plus de ce bien, dans la limite de sa demande, et l'argent arrive avec la caravane. Si personne ne le demande, rien ne part.
- **Commandes automatiques du Conseil** (il faut le comptoir B36) :
  - vivres et eau, seulement en urgence (stock remonté à 1 jour) ;
  - biens d'aspiration jusqu'à 8 unités, seulement si le prix ne dépasse pas celui du bastion ;
  - fournitures industrielles selon les besoins des ateliers ;
  - exportation des surplus de vivres brutes et de matériaux.

  Chacune des quatre peut être coupée dans l'écran de commerce.
- **Réserve du Conseil** : pour les achats vitaux (vivres, eau, pièces d'entretien), le Conseil garde de côté un jour de salaires essentiels ; pour les autres fournitures, trois jours.
- **Importations de vivres d'urgence** : le Conseil ne remonte le stock qu'à **1 jour** de consommation (8 quarts et 3 L d'eau par habitant). Chaque importation est de l'argent qui sort du bastion pour de bon.
- **Écran de commerce** (Économie → Commerce extérieur) :
  - **acheter** : choisir un partenaire et un bien de son offre, puis un nombre de lots. Le prix est payé tout de suite et une caravane les apporte (trajet et risque affichés). Il faut un comptoir (B36) ouvert ;
  - **vendre** : le tableau « Demandes du bastion sélectionné » montre ce que le partenaire demande encore, son prix unitaire et le stock du bastion. On envoie au plus ce qui reste demandé ; l'argent est payé à l'arrivée de la caravane. Prix de base des biens qu'un partenaire peut demander :

    | Bien | Vivres brutes | Bois | Métal | Pierre | Carburant | Outils | Vêtements | Meubles | Relique |
    |---|---|---|---|---|---|---|---|---|---|
    | Prix de base | 2 j | 2 j | 3 j | 1 j | 3 j | 6 j | 5 j | 10 j | 20 j |
    | Quantité demandée | 10–40 | 10–40 | 5–25 | 10–40 | 10–30 | 2–10 | 2–10 | 1–6 | 1–2 |
  - **contrebandiers** : si leur comptoir (B28) existe, le Conseil peut leur acheter n'importe quel bien, livré tout de suite, au prix du lot dans le bastion multiplié par leur facteur du moment (1,5 à 2). Tout l'argent va à la pègre, qui paie 0,75 fois le prix du bastion à l'extérieur. Ces achats du Conseil n'entrent pas dans le bénéfice ponctionné.

### La vie propre des bastions partenaires

- **Prospérité** (0 à 100, 50 à 70 au départ) : elle dérive chaque jour (±3, avec un retour vers 60), baisse pendant une crise et monte un peu avec une alliance et chaque caravane reçue. Elle donne l'état du partenaire : florissant (75 et plus), stable (45 et plus), en difficulté, assiégé ou tombé.
- **Effets sur le commerce** : un partenaire florissant vend des lots plus gros (×1,3) et moins cher (×0,95), un partenaire en difficulté des lots plus petits (×0,6) et plus cher (×1,15) mais paie mieux ses demandes (×1,1, ×1,15 en crise). Un pacte commercial baisse ses prix de 10 %, une alliance de 15 %. En famine, il ne vend ni vivres ni eau. Assiégé, tombé ou en quarantaine, il ne commerce plus : ses caravanes attendent la fin du siège.
- **Crises** (pas avant le jour 12, une à la fois, plus probables quand la prospérité est basse) : chacune arrive par lettre.
  - **famine** (10 jours) : donner ou vendre des portions, ou refuser ;
  - **épidémie** (10 jours) : envoyer des médicaments, fermer les échanges (quarantaine) ou continuer à commercer, au risque qu'une caravane rapporte le mal (40 % : 3 à 6 habitants perdent de la santé) ;
  - **siège des Brûleurs** (5 jours) : envoyer 3 soldats, des armes, 50 jetons, ou refuser. Le siège tombe d'autant moins que le partenaire est prospère et aidé. Les soldats envoyés reviennent ensuite, s'ils survivent.
  Une aide fait monter la confiance ; un refus la fait baisser ; une famine ou une épidémie non aidée coûte 10 points de prospérité.
- **Chute** (prospérité à 0 ou siège perdu) : le partenaire disparaît du commerce, ses pactes et caravanes sont perdus, sa case devient une ruine sur la carte, et les cases brûlées qui l'entouraient redeviennent peu à peu forêt ou plaine (10 à 30 jours chacune). Une lettre annonce ses rescapés (2 à 4 familles, 2 de plus avec un pacte d'accueil) : les accueillir, trier ou refuser.
- **Renaissance** : 20 à 40 jours après la chute, des survivants le relancent, une fois sur deux sur le même site, sinon sous un nouveau nom ailleurs sur la carte (avec sa couronne de terre brûlée). Confiance 5, prospérité 35.
- **Pactes** (Économie → Commerce extérieur, carte « Pactes avec le bastion sélectionné ») :
  - **commercial** (confiance 50, droit d'entrée 30 jetons) : prix plus bas, demandes mieux payées ;
  - **défense** (confiance 60) : il envoie ses soldats contre les assauts des Brûleurs (+8 de force par allié, le double avec une alliance) ; en retour, refuser de l'aider quand il est assiégé rompt le pacte de défense et l'alliance (−20 de confiance) ;
  - **accueil** (confiance 40) : ses familles de migrants viennent chez vous (15 % de chance par jour), vos émigrants partent chez lui ;
  - **alliance complète** (confiance 80, les trois autres signés) : tous les effets, renforcés.
  Un pacte se rompt de lui-même si la confiance retombe 15 points sous son seuil ; l'annuler coûte 5 de confiance.
- **Ce que le joueur sait** : les grandes nouvelles arrivent par lettre. Dans l'écran de commerce, la situation d'un partenaire n'est qu'une rumeur sans informateurs (connaissance sous 25), devient précise ensuite, avec sa tendance à partir de 50 et ses réserves à partir de 75 (rapport de renseignement).

## 8. Expéditions

- **Lancement** : depuis la cour des expéditions (B20), vers une case de la carte régionale.
- **Types** : reconnaissance (révèle la case), récolte (terrains naturels), collecte de Rondes (terrains où poussent des Rondes) ou fouille (sites spéciaux).
- **Collecte de Rondes** : seuls les jeunes coupent les Rondes, de l'âge minimum fixé par le Conseil (10 ans au départ ; 13 ou 16 par décision) jusqu'à 19 ans. Les adultes de 18-19 ans n'y vont que s'ils sont sans emploi ou employés de la cour. Tous rapportent autant ; mais plus le coupeur est lourd, plus ses pas réveillent le champignon : risque d'accident mortel par sortie de 0,4 % par année au-dessus de 6 ans (0,4 % à 7 ans, 2,8 % à 13 ans, 5,2 % à 19 ans), multiplié par 2,5 lors d'une sortie ratée ; risque de blessure double. Les récoltes des adultes ne rapportent plus de Rondes.
- **Paie** : la paie d'expédition est versée aux membres à leur retour, en plus de leur salaire.
- **Reliques** : seules les ruines en contiennent, et rarement. Une ruine de l'ancien monde a 35 % de chances d'en abriter 1 à 3, un bâtiment en ruine 15 % de chances d'en abriter une. On les récupère par la fouille.

## 9. Construction

- **Coût** : le bois, le métal et la pierre sont pris dans les stocks publics à l'ouverture du chantier (`game/content/construction.json`, valeurs pilotes du GDD *(provisoire)*). Le niveau 2 coûte 2 fois le niveau 1, le niveau 3 coûte 3,5 fois.
- **Chantier** : le bâtiment reste fermé jusqu'à la fin des travaux et n'embauche pas son personnel avant.
- **Amélioration** : le joueur peut faire passer un bâtiment au niveau 2 puis 3, sur la même parcelle. Il paie la différence de coût entre les deux niveaux (vers le niveau 2 : une fois le coût du niveau 1 ; vers le niveau 3 : une fois et demie), plus les journées de travail correspondantes. Pendant les travaux, le bâtiment continue de tourner à son niveau actuel ; on peut y prêter des ouvriers comme sur un chantier. À la fin, il passe au niveau supérieur. Les tours (B22) ont leur propre construction.
- **Effet d'un niveau** : la production du catalogue augmente fortement, mais le nombre d'employés n'augmente que d'un tiers au niveau 2 et des deux tiers au niveau 3 (niveau 1 × 4/3 et × 5/3, arrondis au-dessus). Le rendement de chaque employé est donc bien plus élevé. Exemple, la forge : 6 forgerons pour 4 lots par jour au niveau 1, 8 pour 9 au niveau 2, 10 pour 16 au niveau 3. Exception : la porte (B04), la caserne (B21) et les tours (B22) gardent 5, 8 et 12 gardes, car chaque garde compte dans la défense.
- **Ouvriers prêtés** : le joueur peut prêter 0 à 6 travailleurs à un chantier (postes non vitaux d'abord). Ils gardent leur salaire, travaillent au chantier au lieu de leur poste, et y retournent à la fin. Ils passent avant les chômeurs dans l'équipe (6 ouvriers au plus). Chaque jour, jusqu'à 6 chômeurs adultes en bonne santé y travaillent, payés 7 j par le Conseil. Exemple : une forge N1 demande 30 journées de travail, soit 5 jours à 6 ouvriers.
- **Stock de départ** : 120 bois, 80 métal, 100 pierre.
- **Défrichage (agrandir le bastion)** : le terrain non aménagé à l'intérieur des murs forme des friches, tirées au hasard pour chaque carte. Le joueur lance le défrichage de la prochaine friche (il ne choisit ni la zone, ni sa taille, ni ce qu'elle rapporte). Le travail demande 12 + 6 par parcelle + 0 à 12 journées de travail, faites par les chômeurs (payés comme ouvriers de chantier) et les ouvriers prêtés. À la fin, la friche rapporte du bois, de la pierre ou du métal (8 à 14 unités par parcelle de la matière principale, 1 à 4 des deux autres, dans la limite du stockage) et ouvre 3 à 5 nouvelles parcelles. Un seul défrichage à la fois. Selon la carte, les murs contiennent de quoi ouvrir 3 à 8 parcelles.
- **Agrandissement au-delà des murs** : une nouvelle partie se joue sur une carte de 29 × 29 cases : la ville au centre, entourée d'une couronne de 4 cases de forêt brûlée. Quand il ne reste plus de friche dans les murs, le même bouton propose une bande de forêt contre le mur, choisie par le jeu (jamais du côté de la porte). Deux étapes, faites par les mêmes ouvriers :
  1. **Défricher la bande** : 10 + 6 par parcelle + 0 à 10 journées de travail. Elle rapporte surtout du bois (10 à 16 unités par parcelle), un peu de pierre (2 à 5) et de métal (1 à 3), dans la limite du stockage.
  2. **Bâtir la nouvelle enceinte** : par case de mur, 2 pierres, 1 bois et 1 métal (environ 45 à 60 pierres), payés au lancement, puis 2 journées de travail par case. L'ancien mur devient une rue du quartier intérieur, et la bande ouvre 3 à 5 parcelles reliées à la porte.
  Selon la carte, il y a place pour 2 à 3 agrandissements (7 à 12 parcelles). Les parties commencées avant la version 0.0.106 gardent leur carte de 21 × 21 et ne peuvent presque pas s'agrandir.
- **Réserves affichées** : la barre du haut montre, à côté des portions et de l'eau potable, le nombre de jours de réserve (en rouge sous 5 jours). Le panneau de l'économie détaille, pour l'eau et les vivres, les jours de réserve, la production et la consommation de la veille et le besoin quotidien (2 boissons et 8 quarts de portion par habitant ; la nourriture brute compte pour 1 quart de portion par 0,125 unité). Il avertit quand la production ne couvre pas le besoin.
- **Postes vacants** : un nouveau bâtiment n'embauche que des chômeurs. Au départ, tous les adultes ont un emploi : sans immigration ni mutation, un bâtiment neuf reste vide. Le panneau du bâtiment et celui de l'économie affichent les postes vacants et le nombre de chômeurs.
- **Mutation** : dans le panneau d'un bâtiment du Conseil qui a des postes vacants, le joueur peut y muter des employés d'un autre bâtiment du Conseil (les moins expérimentés d'abord, dans la limite des postes vacants). Les bâtiments des cultes et de la mafia ne sont pas concernés. Le poste libéré se remplit ensuite avec un chômeur, s'il y en a.
- **Mode debug** : construction gratuite et immédiate.
- **Entretien** : les bâtiments s'usent ; l'atelier polyvalent (B15) les entretient avec des pièces mécaniques. Sans lui, la production commence à baisser vers le jour 60.

### Recherche

- **Au départ**, seul le strict nécessaire se construit : logements populaires et aisés, point d'eau, filtration, entrepôt, manufacture d'insectes, restaurant commun, atelier polyvalent, cour des expéditions, comptoir, atelier de réparation, relais des Passeurs (et la Maison du Conseil, la porte et l'enceinte). Tout le reste, et le niveau 3 des bâtiments de départ, demande une technologie. Le niveau 2 reste libre.
- **Arbre** : 22 technologies en six domaines (survie, artisanat, santé, défense, savoir et société, extérieur), tirées du catalogue T01-T37 du GDD. Certaines ont des prérequis (la mécanique de récupération après la métallurgie, le laboratoire après la transmission du savoir…). Coûts : 40 à 200 points. Données : `game/content/research.json`, code : `game/simulation/research.gd`.
- **Le joueur choisit** une technologie à la fois (onglet Bâtiments → Recherche) ; il peut la mettre en pause, les points acquis restent.
- **Points de science, à chaque heure travaillée** : comme la production des autres bâtiments, les points tombent pendant que le personnel travaille, au prorata de ses heures et de l'état du bâtiment. Pour une journée complète : la Maison du Conseil 8 (ses commis étudient un peu, environ 4 points par jour en pratique) ; l'école 1, 2 ou 4 ; la bibliothèque 2, 5 ou 9 ; le laboratoire 5, 12 ou 24 selon le niveau. Le soir, le bilan retient les points de la journée par bâtiment.
- **Plans d'expédition** : une fouille réussie a 20 % de chances, une reconnaissance réussie 8 %, de rapporter des plans : 25 points pour la recherche en cours, gardés pour la suivante s'il n'y en a pas.
- **Découverte** : une lettre l'annonce et dit ce qu'elle ouvre ; le bâtiment coûte toujours ses matériaux et ses ouvriers.
- **Bâtiments des cultes et de la pègre** : hors recherche, ils viennent toujours des événements. Les organisations qui construisent elles-mêmes n'ont pas besoin de la recherche du Conseil.
- **Départs à 75 et 100 habitants** : les technologies des bâtiments déjà debout sont connues. En mode debug, tout est ouvert.

### La carte, de jour et de nuit

- **Nuit** : la carte du bastion s'assombrit de 18 h à 20 h et s'éclaircit de 5 h à 6 h 30. Les fenêtres éclairées font partie des images des bâtiments et ne changent pas.
- **Lampadaires** : il n'y a pas d'électricité. Des lampadaires à huile sont répartis le long des rues (au moins trois cases entre deux). À partir de 18 h 36, des allumeurs (au moins deux, un pour cinq lampes environ) partent chacun d'un logement proche de son quartier, suivent les rues, allument leurs lampes une par une puis rentrent. Leur apparence est celle d'un habitant adulte tiré chaque soir, sans effet sur la population ni les stocks. Chaque lampe a un halo ambré autour de la lanterne et sur la cendre au pied du poteau. Chaque lampe s'éteint au matin, entre 4 h 24 et 6 h 48, quand son huile est épuisée : l'heure change d'une lampe et d'une nuit à l'autre. C'est de l'affichage : la simulation n'en dépend pas.
- **Lune** : les nuits suivent un cycle de quatre : claire, demi-claire, vraiment noire, demi-claire, puis on recommence. Les petites heures comptent avec la nuit commencée la veille. Plus la nuit est noire, plus les halos des lampadaires ressortent.
- **Cendre qui tombe** : elle change par périodes de trois heures, avec des transitions douces : chute fine, ordinaire ou épaisse, temps calme, brise ou vent fort (d'un côté ou de l'autre) ; les flocons sont de simples points, et le vent se voit à leur dérive. La cendre suit la vitesse du jeu : immobile en pause, quatre fois plus rapide en ×4, seize fois en ×16. Pendant une **tempête de cendre**, l'air se charge : voile gris sur toute la ville, nuages de cendre qui roulent avec le vent et masquent des quartiers, flocons bien plus nombreux et plus gros, chassés par le vent. C'est de l'affichage.
- **Décor des rues** : ferraille, matériel industriel (générateurs) et une épave couverte de cendre, posés au sol avec leur ombre, environ un objet pour douze cases libres. Ils n'occupent jamais une parcelle, une future parcelle déjà prévue (friche intérieure ou au-delà des murs) ni le trajet du camion. **Tentes** : une tente pour deux familles sans logement (une famille seule a déjà la sienne) ; elles se regroupent en un même campement et disparaissent quand les familles sont relogées ou quittent le bastion. À l'heure du coucher, un habitant sans logement rejoint à pied la tente de sa famille par les rues et y dort hors de vue ; au réveil, il en ressort pour ses trajets de la journée. Les emplacements interdits au décor sont toutes les places où un bâtiment peut aller : parcelles, toutes les friches intérieures encore à défricher et la bande prévue au-delà des murs. C'est de l'affichage.
- **Événements sur la carte** : un losange orange « ! » qui pulse au-dessus du bâtiment dont parle l'événement en attente ; un losange gris « × » au-dessus d'un bâtiment fermé par un événement, jusqu'à sa réouverture.
- **Icônes d'état** : une pastille au-dessus d'un habitant qui va mal, dans cet ordre de priorité : soif (bleue), faim (orange), maladie (rouge), adulte sans logement (grise), colère (soutien sous 20, rouge). On peut les masquer dans Options ; le choix est gardé d'une partie à l'autre.

## 10. Démographie (1 an = 30 jours)

- **Âges** : un anniversaire par an. Un enfant devient apprenti à 12 ans et cherche du travail à 18.
- **Vieillesse** : à partir de 60 ans, risque de mourir à chaque anniversaire, de 2 % par année au-dessus de 55 (10 % à 60 ans, 50 % à 80, 90 % au plus).
- **Naissances** : un foyer avec une femme de 18 à 42 ans et un homme adulte, présents et nourris, a 1 % de chances par jour d'avoir un enfant. Au plus une naissance par an et par foyer, et seulement s'il reste un lit libre.

## 11. Les Brûleurs

- **Visites** : la première a lieu entre le jour 20 et le jour 30, puis une tous les 20 à 40 jours. Ils apportent des « dons » (rations, carburant, vêtements, outils) puis exigent un tribut :
  - enfants de 8 à 15 ans, pour couper leurs Rondes : 1, plus 1 par tranche de 40 habitants ;
  - jeunes femmes de 16 à 25 ans, pour les Brûleurs eux-mêmes : 1, plus 1 par tranche de 60 habitants ;
  - parfois (1 visite sur 3) un jeune homme de 16 à 25 ans ;
  - un adulte de 40 ans ou plus, pour accompagner les enfants ;
  - des vivres et du métal ;
  - un de plus de chaque quand la relation est hostile.
- **Réponse** : le Conseil a 3 jours pour répondre, dans l'onglet Politiques. Ne pas répondre vaut refus.
  - **Livrer** : partent les plus jeunes des enfants, des jeunes femmes et des jeunes hommes demandés, et l'adulte le plus âgé comme accompagnateur. Un tribut complet donne +15 de relation, un tribut incomplet −15. Tout le bastion perd du soutien, et les familles concernées beaucoup plus.
  - **Refuser** : −30 de relation.
- **Relation** (0 à 100, 50 au départ) : cordiale à partir de 60, tendue de 35 à 59, hostile de 15 à 34, chaotique en dessous de 15. Le joueur ne voit que le mot (cordiale, tendue…), jamais le chiffre, y compris pour ce que deviendrait la relation selon la réponse au tribut.
- **Assaut** : quand la relation est chaotique, la visite suivante est un assaut.
  - **Attaque** : 30, plus 1 par tranche de 6 jours écoulés, plus 2 par visite.
  - Le combat se règle comme toute bataille (§ 11 bis). Assaut **repoussé** : relation remise à 30. **Tenu au prix fort** : relation à 20 et un tiers des stocks de vivres, de carburant et de métal pillé. **Submergé** : la partie est perdue.

## 11 bis. Armée et combat

- **Soldats** : les habitants en poste de garde, dans la porte et caserne (B04), la caserne (B21) et la tour de guet (B22), 5 à 12 postes selon le niveau. Le Conseil les paie. Les postes vides se remplissent avec les chômeurs ; on peut aussi **recruter tout de suite** (Politiques → Armée), **uniquement parmi les chômeurs** : au plus le plus petit des deux nombres, postes de garde libres et chômeurs. La garnison de départ peut, elle, prendre des employés des bâtiments publics non vitaux.
- **Force d'un soldat** : 3 (4 dans un bastion militaire), multipliée par son entraînement (maîtrise de garde : 0,6 pour une recrue, jusqu'à 1,5 pour l'élite ; elle s'acquiert en service et à la caserne), puis ×1,5 avec une arme et ×1,25 avec une armure. Les armes (R12) et les armures (R13) de la forge sont réparties dans l'ordre entre les soldats. Une armure réduit de moitié le risque de mourir au combat.
- **Milice** : un ordre donné à l'avance. Quand le bastion est attaqué, tous les adultes valides (18 à 59 ans, santé d'au moins 50) montent aux murs, avec une force de **0,5** chacun, bien moins qu'un soldat (l'écran dit seulement « bien moins forts qu'un soldat »). Les ateliers s'arrêtent ce jour-là. **Tant que l'ordre est donné**, ces adultes perdent 0,25 point d'opinion par jour (un point tous les quatre jours) : personne n'aime l'idée de se battre sans savoir comment. C'est un dernier recours.
- **Fortifications** : 6 par niveau de tour (B22), 5 par niveau de porte (B04), 4 par niveau de caserne (B21) et 4 par niveau d'enceinte (B05).
- **La bataille**, en trois phases, avec un rapport (Politiques → Armée) :
  1. **Les murs** : les fortifications émoussent l'attaque de fortifications ÷ (fortifications + attaque), au plus 60 %.
  2. **La mêlée** : force des soldats + milice + bonus d'identité, tirée entre 85 % et 115 %, contre l'attaque qui atteint les murs. Au moins 1,2 fois : **repoussée** ; de 0,8 à 1,2 : **tenue au prix fort** ; en dessous : les murs **tombent**.
  3. **Le bilan** : repoussée, 0 à 2 morts parmi soldats et miliciens ; tenue, 2 à 5 morts, porte et enceinte abîmées de 5 à 15 points ; murs tombés, porte et enceinte abîmées de 15 à 30 points. Un soldat armé qui meurt perd son arme.
- **Ennemis** : les Brûleurs (§ 11) ; les Crocheuses (attaque 20, plus 1 par tranche de 5 jours, plus 0 à 30), qui, si les murs tombent, tuent un cinquième à un tiers du bastion sans mettre fin à la partie.
- **Révolution** : dans un soulèvement, un soldat compte pour trois fois sa force d'armée (§ 12 quinquies).
- **Au départ**, le bastion a sa porte (B04, niveau 1) et au moins 4 gardes, pris si besoin sur les emplois non vitaux : une défense d'environ 13 à 17. C'est assez contre une petite incursion, pas contre un assaut des Brûleurs (environ 34 au jour 25) : il faut construire des tours ou une caserne, s'équiper et entraîner ses soldats.

## 12. Factions

- **Au départ** : ni mafia ni culte.
- **Bâtiments réservés aux événements** : le joueur ne peut pas construire lui-même la maison des assemblées (B23), les temples (B24 à B27), le marché de contrebande (B28), le tripot (B30), le bar (B31), la maison de passe (B43) ni la maison du parrain (B45).
- **Arrivée de la mafia** : à partir du jour 12, un notable local (un homme de 30 ans ou plus, parmi les plus aisés) propose d'ouvrir à ses frais un premier établissement (bar, tripot, maison de passe ou marché de contrebande, au hasard selon les parcelles libres). Accepter : ses relations à l'extérieur lui apportent 150 j de capital, l'établissement ouvre 10 jours plus tard et appartient à la mafia, qui paie ses employés. « Seulement s'il partage ses marges » : même chose, avec une ponction d'au moins 25 % sur ses bénéfices. Refuser : relation avec la mafia −10 ; il pourra revenir. Ensuite, le même notable propose les autres établissements, puis sa maison du parrain quand trois des quatre existent. Les agrandissements continuent par les demandes de la mafia. Aucune parcelle n'est réservée : une proposition ou une demande de faction n'arrive que s'il existe une parcelle libre, et l'établissement se bâtit à la fin du chantier sur n'importe quelle parcelle encore libre. S'il n'en reste aucune, il attend qu'une se libère.
- **Arrivée des cultes** : à partir du jour 15, si au moins 15 % des adultes ont une foi, un collectif demande une maison des assemblées. La demande débloque sa construction par le joueur (à ses frais) et fixe un délai de 20 jours. « Je vais le faire » (promesse) ou « Je vais y penser ». Construite à temps : soutien des croyants +4 (+3 sans promesse), relations des quatre cultes +10. Délai dépassé : soutien −8 et relations −20 si promis, −4 et −10 sinon. Les cultes ne demandent leurs propres temples qu'une fois la maison des assemblées construite.

## 12 bis. Événements et Conseil

- **Fréquence** : un événement tous les 3 à 6 jours (premier vers le jour 5 à 8), tiré parmi ceux dont les conditions sont réunies ; jamais plus d'un en attente. Le jeu se met en pause à son arrivée et le temps ne peut pas reprendre avant la décision. Le résultat de certains choix (chasse, enquête, carte…) s'affiche ensuite.
- **Le Conseil** : 6 conseillers tirés au hasard en début de partie, chacun avec une orientation (humaniste, pragmatique, militariste, marchand, traditionaliste, proche de la pègre, fervent d'un culte) et deux traits. Ce ne sont pas des habitants. Plusieurs peuvent partager la même orientation.
- **Choix offerts** : les choix propres à l'événement, plus « Demander l'avis des conseillers » (une fois : chaque conseiller indique son choix et sa raison, puis le joueur choisit) et « Laisser les conseillers choisir » (le choix majoritaire est appliqué ; égalité départagée par la confiance). La demande de maison des assemblées et l'ultimatum des habitants n'offrent que les deux réponses du dirigeant.
- **Avis général** : dans Politiques → Conseil, le bouton « Demander son avis sur le bastion » donne, pour le conseiller sélectionné, une lettre avec les deux choses qu'il ferait ensuite. La lettre a la taille de son texte. Il regarde tout le bastion (vivres, faim, soif, malades, trésor, soutien et colère, sans-abri, Brûleurs, soldats, postes vacants et chômeurs, bâtiments en ruine, recherche, expéditions, pègre) et classe ces sujets selon son orientation et ses traits. Il a aussi des convictions, qui se contredisent d’un conseiller à l’autre : baisser l’impôt (marchand, pègre) ou le relever (militaire, traditionaliste) ; ouvrir la porte aux arrivants (humaniste) ou la fermer (militaire) ; laisser le Bourdon nous porter (pieux, traditionaliste) ; plus d’expéditions (pragmatique, marchand) ; investir dans la science (humaniste) ; construire un bâtiment qui manque et qu’il aime (un militaire la caserne, un humaniste le dispensaire ou l’école, un marchand le marché…). Quand rien ne presse, il dit que le bastion se porte bien. Un peu de variation d’un jour à l’autre évite qu’il répète mot pour mot. Il ne conseille jamais ce que son orientation rejette. Le ton dépend de sa confiance. La lettre ne change rien au jeu.
- **Confiance** : quand le dirigeant tranche lui-même, chaque conseiller dont l'avis est suivi gagne 2 points de confiance, les autres en perdent 2 (0 à 100, 50 au départ). Elle n'a pas encore d'autre effet.
- **Lois** : certains événements fixent une loi durable, affichée dans l'onglet Politiques : prostitution (tolérée, légale, interdite), cultes (libres, un seul officiel, interdits), pègre (tolérée, combattue, acceptée), arrivants d'autres origines (accueillis, refoulés, quarantaine pour tous), eau de mycélium (aucune règle, réservée aux soins, vente tolérée, distribuée par le dispensaire), coupe des Rondes (âge minimum). Une loi qui ferme un lieu le garde fermé tant qu'elle est en vigueur.
- **Effets** : ils passent par les systèmes du jeu (soutien des habitants, argent, stocks, politiques, bâtiments). Événements actuels :
  - **Les enfants de la coupe** (après une collecte de Rondes) : garder l'âge minimum (parents d'enfants de 10 à 15 ans −4) ou le relever à 13 ou 16 ans (parents concernés +3).
  - **Un notable entreprenant / Le notable a une nouvelle idée** : arrivée de la mafia (voir § 12).
  - **Une maison pour la ferveur** : arrivée des cultes (voir § 12).
  - **Réserves sous tension** (moins de 3 jours de vivres) : rations aux trois quarts (adultes −2), maintien, ou le Conseil se rationne d'abord (adultes +1).
  - **Des familles à la rue** (8 sans-logis ou plus) : aide de 3 j par famille (+4), porte fermée aux arrivants 10 jours (−1), ou rien (−4).
  - **Une pétition des travailleurs** (soutien moyen des travailleurs sous 40) : prime de 3 j (+4), impôt −5 points (+2), refus (−4).
  - **Une famille à la porte** : accueillir tous, seulement les adultes, ou refuser.
  - **Une fresque pour le bastion** : la financer (20 j à un artiste, adultes +2) ou refuser.
  - **Vol à l'entrepôt** (12 à 30 quarts de portion volés) : sanction publique (voleur −12, sa famille −3), remboursement jusqu'à 5 j (voleur −4) ou clémence (voleur +5).
  - **Les rescapés d'un bastion détruit par les Brûleurs** (à partir du jour 25) : 3 à 5 familles. Tous (1-2 adultes et 0-3 enfants par famille, relation avec les Brûleurs −5), refus, ou seulement les plus utiles (moitié des familles, 2-3 adultes sans enfants ; Brûleurs −2 ; les habitants les plus altruistes −3).
  - **Une carte à vendre** : révèle une ville en ruine inconnue de la région (15 à 25 j, payés à l'extérieur) ; marchander : une chance sur deux d'obtenir 40 % de rabais, sinon le voyageur part.
  - **Une merveille d'avant** (une escroquerie) : l'acheter (25 à 40 j perdus ; trois jours plus tard, la supercherie éclate, adultes −1), la faire examiner par la forge ou l'atelier (adultes +1), ou refuser.
  - **Des Ignifères dans la forge** : les tuer (chaque forgeron a une chance sur quatre d'y laisser la vie, deux morts au plus), les laisser (pendant 20 jours, chaque forgeron a chaque jour 3,5 % de risque d'être brûlé et 0,5 % d'en mourir), ou payer le joueur de flûte (15 à 25 j).
  - **Une petite bête** (une seule fois par partie) : un petit chien bâtard ou une petite marmotte ; l'adopter (3 à 6 j) donne +2 de soutien à tous et devient la mascotte du bastion.
  - **Un ultimatum** (à partir du jour 20) : les habitants exigent un bâtiment de service absent (relais, atelier d'artistes, forge, dispensaire, atelier du bois, séchoir, comptoir, atelier polyvalent) sous 20 jours. Construit à temps : adultes +3 (+2 sans promesse) ; délai dépassé : −6 si promis, −3 sinon.
  - **Des fantômes** : un éclaireur a vu des formes luisantes au fond d'une grotte. Enquêter (5 j : ce sont des Verriers, la case inconnue est révélée, adultes +2), parler de superstition (adultes −1) ou interdire la zone (croyants +1, les autres −1).
  - **La maison de passe** (si elle existe) : légale et encadrée (ponction +10 %, croyants −2, clients +2), interdite et fermée (pègre −10, clients −3, croyants +2), ou tolérée (croyants −1).
  - **Querelle de croyants** (maison des assemblées et au moins deux cultes) : liberté des cultes réaffirmée (les deux camps −1), un seul culte officiel, le plus suivi (ses fidèles +4, les autres −6, relations des autres cultes −25, leurs temples fermés), tout culte public interdit (croyants −8, relations −30, lieux de culte fermés), ou réparations à 10 j (croyants +1).
  - **Protection** (pègre installée, à partir du jour 25) : la combattre (contrôle au plus bas, relation −20, ses partisans −5), négocier (ponction +15 %, relation −5) ou laisser faire (contrôle élevé, relation +10, les autres habitants −2).
  - **La peur de l'autre** (une fois par partie, à partir du jour 18) : une rumeur dit que les arrivants à la peau sombre ramèneraient la Mort Blanche dans leurs habits (croyance fausse : le mycélium voyage dans la boue des bottes et des fourrures, pas dans les gens). Les refouler (environ 40 % d'arrivants en moins, les habitants apeurés +2, les autres −3, Témoins de la Cendre −15), refuser cette exigence (les apeurés −3), imposer une quarantaine à tous les arrivants, comme dans The Bastion (environ 10 % d'arrivants en moins, apeurés +1), ou faire examiner la rumeur par le dispensaire (elle est fausse, adultes +1).
  - **L'eau de mycélium** (à partir du jour 15) : eau sombre pressée des plaques de mycélium des caves et des Rondes, officiellement un remède, qui rend dépendant et docile (SOUPIR III, The Bastion). La réserver aux soins (consommateurs −3 et −5 de santé : le manque), laisser faire (consommateurs +2) ou la faire distribuer par le dispensaire (consommateurs +1, croyants −2). Tolérée ou distribuée, chaque consommateur (environ 30 % des adultes) paie une dose de 2 j tous les deux jours (à la pègre, à des passeurs extérieurs sans pègre, ou au Conseil si le dispensaire la distribue) ; tous les 5 jours, +1 de soutien et −2 de santé (−1 si distribuée).
  - **Une chasse aux Voilards** (forêt connue) : chasser (40 % abondante : 30 à 60 de nourriture brute et 4 à 8 peaux ; 35 % modeste ; 25 % bredouille), refuser, ou les laisser en paix (croyants +1).
  - **Événements tirés des romans et de The Bastion** (0.0.90) :
    - **La Mort Blanche dans les murs** (à partir du jour 12, un logement) : gratter et brûler les joints (3 j, occupants −1), brosser et graisser (1 j ; elle revient 15 jours plus tard, état du logement −10), ou se taire (5 jours plus tard, les occupants perdent 25 de santé et les adultes −2).
    - **Tempête de cendre** (à partir du jour 10) : couvrir les citernes (points d'eau fermés 2 jours), continuer de puiser (30 % de l'eau potable perdue, ouvriers −5 de santé), ou des foulards pour tous (1 vêtement pour 4 adultes, 10 % de l'eau perdue, adultes +1).
    - **Les Cendriers dans les réserves** (à partir du jour 15) : brûler la réserve (25 % des vivres bruts), trier à la main (8 %, 1 à 3 trieurs mordus, −20 de santé) ou enfumer au carburant (10 L, 5 %).
    - **Un sabotage** : remplacé en 0.0.129 par les attentats de la Racine patiente (§ 12 septies).
    - **Des entrepôts scellés** (à partir du jour 15, case inconnue) : les ouvrir (5 j, case révélée, 10 à 30 de métal et 2 à 5 outils, 25 % de risque qu'un ouvrier meure), vendre l'emplacement à la pègre (15 j, si elle existe) ou les laisser.
    - **Des sillons sous le plancher** (Crocheuses, à partir du jour 12) : le chant des Auditeurs du Bourdon appris aux enfants (relation +15, leurs fidèles +4, parents +1), brûler le secteur (15 L de carburant, adultes +1) ou étouffer l'affaire (adultes −1).
    - **Un Offert** (à partir du jour 30, au moins 3 fidèles du Cercle et un habitant de 65 ans ou plus) : respecter son choix (il meurt hors des murs, Cercle +15, ses fidèles +4, les autres −2), interdire (Cercle −15, ses fidèles −5) ou lui parler (une chance sur deux qu'il renonce).
    - **Les colis des Brûleurs** (une fois, à partir du jour 40, après une visite) : un membre du Conseil renseigne les Brûleurs, qui retiennent sa fille. Le démettre (remplacé, Brûleurs −10, adultes +2), le garder (Brûleurs +10, confiance des autres conseillers −10) ou racheter sa fille (20 j, Brûleurs +5, sa confiance à 100).
    - **Un restaurant de viande** (pègre installée et non combattue, à partir du jour 20) : « surtout du rat ». Fermer (pègre −10), faire inspecter par le dispensaire (pègre +5, adultes +2) ou laisser faire (adultes +1, 20 % de risque d'une mauvaise fournée : 2 à 4 malades).
    - **Le prêteur** (au moins 5 travailleurs sous 1 j) : interdire l'usure (pègre −10, pauvres +2), avance de 3 j à chacun (10 au plus, pauvres +3) ou laisser faire (pauvres −3).
    - **La pomme du comptoir** (à partir du jour 8) : un marchand accuse une jeune femme d'avoir volé une pomme ; elle dit qu'il se venge d'un refus. Croire le marchand (amende de 3 j pour elle, jeunes femmes −2), la croire (amende de 3 j pour lui), ou enquêter (2 j : il a menti, amende de 5 j, adultes +2).
    - **La dernière dose** (dispensaire, à partir du jour 15) : un enfant et un travailleur, une seule dose. Celui qui n'est pas soigné meurt (sa famille −6) ; avec la pègre, on peut acheter une seconde dose aux contrebandiers (15 j).
    - **Une exigence de plus** (entre deux visites des Brûleurs) : vivres et carburant demandés sans explication. Tout livrer (+5 si complet), marchander la moitié (−5 si incomplet), ou refuser (−10).
  - **Le bestiaire** (0.0.125 ; toutes les sources de SOUPIR comptent) :
    - **La Mange-Douce** : une expédition vers des ruines, un bâtiment en ruine, un marais ou une forêt dense a 6 % de chances de tomber sur un repaire et de disparaître entièrement. Ses membres restent portés manquants, vivants, 20 jours, puis meurent. Une lettre propose trois choix : envoyer une équipe de recherche (lancée aussitôt si le chantier, l'argent et les volontaires le permettent), « plus tard, il faut que je m'organise » (rien ne part ; une équipe peut être envoyée depuis la carte) ou refuser (les familles des disparus −4). Chaque expédition suivante sur la case disparaît à son tour (une chance sur deux) ou revient : chaque disparu est sauvé avec une chance de 1 − jours d'attente/20 (90 % au plus), santé −30 ; les autres meurent. Ensuite : la brûler (15 L, trois chances sur quatre ; sinon un porteur de flamme est blessé et elle reste) ou condamner la case (plus aucune expédition).
    - **Les Criquets aux ailes dentelées** (dans les 3 jours après un retour de plaine, 5 de vivres bruts au moins) : enfumer (10 L, 5 % perdus), les faire attraper par les enfants (12 % perdus, 20 à 40 lots d'insectes gagnés) ou laisser faire (30 % perdus).
    - **Le Mange-Fer** (dans les 3 jours après un retour de montagne, forêt brûlée, mine ou failles) : trier (8 % du métal perdu, atelier fermé un jour), passer au feu (10 L, 4 %) ou rien (25 %).
    - **La Vipère de suie** (dans les 2 jours après un retour de plaine, colline, forêt ou marais) : 2 doses de médicaments (santé −10), inciser et brûler (santé −30, 25 % de mort) ou repos (50 % de mort, sinon santé −20).
    - **Les Frelons-fumée** (dans les 4 jours après un retour de colline ou de montagne, s'il y a une forge, une scierie ou une manufacture) : enfumer (fermé un jour), feu de la Dernière Flamme (5 L, fermé un jour, ses fidèles +3) ou attendre (fermé trois jours, employés santé −10).
    - **Les Tisseurs gris** (forêt connue, à partir du jour 12) : brûler (10 L, 40 % du bois de la case perdu, danger −1), couper quand même (20 à 40 de bois, un bûcheron santé −20) ou éviter (danger +2).
    - **Les Fleurs de verre** (dans les 3 jours après un retour de plaine, colline ou plaine brûlée) : en les cueillant, 1 ou 2 membres de l'équipe se sont déjà entaillé les mains (santé −10). Vendre (15 à 30 j), les confier aux artistes (adultes +1) ou les rapporter (chaque membre de l'équipe a une chance sur deux de s'entailler encore, santé −10).
    - **Les Poche-Noires** (dans les 3 jours après un retour de marais) : en faire des appâts (10 lots d'insectes, 15 à 30 de viande), les vendre (5 à 12 j) ou les jeter.
    - **Les scarabées des Rondes** (un champ de Rondes connu, à partir du jour 10) : les laisser faire (60 % des Rondes de la case perdues), brûler les nappes (10 L, 10 % perdues) ou en ramasser pour l'élevage (30 % perdues, 20 à 40 lots d'insectes, 20 % de risque qu'une Ronde rongée éclate et tue un ramasseur).
    - **L'encyclopédie se découvre** : ses créatures sont cachées (« ??? ») tant qu'aucune partie ne les a rencontrées, sauf les insectes d'élevage. Un événement qui montre une créature (ou une coupe de Rondes) révèle sa fiche, avec une ligne « Nouvelle fiche dans l'encyclopédie » au journal. Les découvertes valent pour toutes les parties suivantes (fichier `user://encyclopedia.cfg`). Les fantômes ne deviennent des Verriers que si l'on enquête ; l'animal errant révèle le chien s'il s'agit du chien ; l'expédition disparue ne révèle rien, la Mange-Douce n'apparaît qu'une fois trouvée.
    - **Les rongeurs gris** (colline ou montagne connue, à partir du jour 8) : pièges (5 à 12 de viande), appâts de Poche-Noire si un marais est connu (10 lots d'insectes, 15 à 30) ou rongeurs vivants confiés au Cercle (5, ses fidèles +2).
    - **Les Broutemousses** (colline connue, à partir du jour 10) : chasser (3 à 6 de cuir, 1 à 2 vêtements), les laisser en paix (croyants +1) ou ne pas y aller.

## 12 ter. Orientation de la société (cachée)

- **Neuf axes cachés**, de −100 à +100, partent de 0 : pouvoir (république ↔ dictature), armée (civil ↔ militaire), foi (laïc ↔ théocratie), égalité (égalitaire ↔ ségrégation), genre (matriarcal ↔ patriarcal), marché (contrôlé ↔ libre), savoir (obscurantisme ↔ culture), plaisir (ascétisme ↔ hédonisme), propriété (communautaire ↔ capitalisme).
- **Chaque choix d'événement** les pousse de quelques points (3 à 20), selon `game/content/society.json`. Le joueur ne voit ni les axes ni les poussées.
- **Identités** : un axe à 60 ou plus (dans un sens ou l'autre) donne au bastion l'identité de ce côté, annoncée par un message et listée dans l'onglet Politiques avec ses effets. Elle se perd sous 40. Chaque semaine, chaque axe revient d'un point vers 0 : une identité s'entretient.
- **Effets chaque semaine** :
  - dictature : adultes −1, environ 20 % d'arrivants en moins ;
  - république : adultes +1, confiance des conseillers +1, environ 10 % d'arrivants en plus ;
  - militaire : un garde compte 4 en défense au lieu de 3, défense +10, gardes +3, autres travailleurs −1 ;
  - civil : travailleurs +1, défense −5 ;
  - théocratie : croyants +2, non-croyants −2, relations des cultes +3 ;
  - laïc : croyants −1, relations des cultes −2 ;
  - ségrégation : habitants des logements aisés +2, les autres −1, environ 10 % d'arrivants en moins ;
  - égalitaire : habitants des logements aisés −1, les autres +1 ;
  - patriarcat : femmes −2, hommes +1 ; matriarcat : hommes −1, femmes +2 ;
  - marché libre : pègre +2, habitants à 20 j ou plus +1, pauvres −1 ; économie contrôlée : pègre −2, pauvres +1 ;
  - culture : moins de 30 ans +1, santé de tous +1, relations des cultes −1 ; obscurantisme : croyants +1, moins de 30 ans −1, relations des cultes +2 ;
  - hédonisme : adultes +1, pègre +1, santé des gros buveurs −1 ; ascétisme : croyants +1, buveurs et clients des maisons de passe −2, pègre −2 ;
  - communautaire : 5 % de l'argent au-delà de 20 j de chacun (au moins 1 j) revient au Conseil, pauvres +1, riches −1 ; capitalisme : habitants des logements aisés +2, pauvres −2.
- **Événements propres à chaque identité** (seulement tant qu'elle est tenue) : purge des mécontents (dictature), élection d'un conseiller (république), la garde veut le pouvoir (militaire), les murs oubliés (civil), inquisition (théocratie), les fidèles protestent (laïc), révolte des quartiers bas (ségrégation), les aisés menacent de partir (égalitaire), les femmes s'organisent (patriarcat), les hommes réclament (matriarcat), monopole (marché libre), marché noir (économie contrôlée), salle de lecture (culture), bûcher des livres (obscurantisme), nuits d'excès (hédonisme), zélotes contre les lieux de plaisir (ascétisme), ceux qui ne travaillent plus (communautaire), grève (capitalisme).
- **Deuxième série d'événements** (tirés de The Bastion) : rations fantômes, balance truquée, doses manquantes, réserve de tribut cachée, conduites coupées, eau droguée, doux sommeil, garde servi d'abord, bols propres des logements aisés, paie coupée après un accident, nom effacé du registre de la Porte, boîte de viande rose, femmes à la garde, maison de la veuve. S'y ajoutent l'école, les livres de l'Avant-Monde, le soir de fête, le prêcheur du jeûne, les cuisines communes et l'atelier à vendre (un atelier vendu rapporte 2 j par semaine à son propriétaire et revient au Conseil à sa mort ou à son départ). Chacun règle l'incident et oriente la société.
- **Les cultes dans les événements** : chaque événement religieux est porté par le culte dont la doctrine le justifie (Cercle = 0, Témoins de la Cendre = 1, Auditeurs du Bourdon = 2, Dernière Flamme = 3 ; la Racine patiente reste secrète).
  - Le bol commun (un jour par semaine, chaque famille verse une part au bol commun) et les zélotes contre le bar et la maison de passe viennent du Cercle.
  - La fouille (événement de théocratie) vient de la Dernière Flamme, qui traque ceux qu'elle croit au service du champignon : la Racine, mais aussi le Cercle ; si on l'autorise, deux fidèles du Cercle fuient. Elle n'arrive que si la Flamme a au moins 3 fidèles.
  - Le bûcher des livres est lancé par des fidèles, sur un fil blanc de la Racine ; les Témoins de la Cendre défendent les livres et peuvent les garder.
  - Le doux sommeil frappe le rassemblement d'un culte précis, qui peut enquêter lui-même.
  - Événements propres à chaque culte (au moins 3 fidèles) : la Matrice du Cercle (garder une jeune Ronde dans une cave : 60 % de chair partagée, 40 % d'éclatement suivi d'une attaque de Crocheuses), les noms des absents (les Témoins veulent lire les noms des morts, disparus et livrés aux Brûleurs), le Bourdon se resserre (les Auditeurs demandent d'évacuer un logement ; une chance sur deux qu'une Ronde éclate dessous, avec 2 morts s'il n'est pas évacué), le combustible sacré (la Dernière Flamme demande 10 mesures pour son brasier).
- **Le Bourdon** : trois événements de présage.
  - Silence (environ trois heures) : sans effet matériel ; le Conseil l'annonce comme bon ou mauvais présage, ou laisse les Auditeurs le mesurer.
  - Ralentissement : pendant 10 jours, le risque mortel de la coupe des Rondes est divisé par 2.
  - Emballement : pendant 10 jours, ce risque est doublé, et il y a 40 % de chances que les Crocheuses attaquent. On peut renforcer les murs (+20 de défense, 10 j) ou laisser les Auditeurs fredonner accordés au Bourdon le long des murs (+10).
- **Attaque de Crocheuses** : se calcule comme un assaut des Brûleurs (défense contre attaque de 20 + jour/5 + 0 à 30). Repoussée : 0 à 2 gardes morts ; tenue : 2 à 6 habitants morts ; débordée : 20 à 35 % des habitants meurent, mais la partie continue. Une Matrice du Cercle qui éclate déclenche une attaque.
- **Le signal** (une fois par partie, Auditeurs présents) : un bastion lointain demande environ 30 % du trésor. Si on envoie tout ou la moitié, une chance sur deux qu'il rembourse trois fois la somme 30 à 60 jours plus tard ; sinon on n'en entend plus jamais parler.
- **Arrivées** : les réductions (lois et identités) s'appliquent en probabilité, pour qu'un petit nombre d'arrivants ne soit pas arrondi à zéro (avant, la quarantaine en coupait bien plus que 10 %).

## 12 quater. Son et musique

- Sons et musiques repris de The Bastion (58 fichiers, `game/audio/`), avec leurs usages dans `game/content/audio.json` et leurs crédits dans `docs/CREDITS_AUDIO.md` et dans le jeu (Options → Crédits).
- **Musique selon l'état du bastion** : menu ; jour ; nuit (20 h – 6 h) ; tension (moins de 5 jours d'eau ou de vivres, Brûleurs méfiants) ; crise (moins de 2 jours, Brûleurs hostiles, Bourdon emballé) ; deuil (3 morts ou plus d'un coup, pendant 2 min 30) ; défaite. Chaque ambiance a sa liste de morceaux (2 à 6, un seul pour le deuil) : un changement d'ambiance enchaîne sur un morceau tiré au hasard, et un morceau terminé laisse la place à un autre de la même ambiance.
- **Le Bourdon** vibre en fond : il se tait pendant l'événement du silence, accélère quand il s'emballe, ralentit quand il ralentit. Le vent de cendre souffle avec la cendre affichée, plus fort pendant une tempête.
- **Ambiance du bâtiment ouvert** : boucle et petits sons ponctuels (bar, tripot, ateliers, restaurant, entrepôt, caserne, cour des expéditions, maison des assemblées, salle du Cercle, dispensaire, logements…). On ne les entend que lorsque le joueur a cliqué sur le bâtiment et tant que sa fiche est ouverte ; un bâtiment commandé dont la fiche s'ouvre d'elle-même reste muet, comme tout chantier. Commander un bâtiment ne joue aucun son. Fermer la fiche, changer d'onglet ou ouvrir un autre bâtiment coupe aussitôt la boucle et les sons ponctuels en cours, même en pause.
- **Musique et sons séparés** : la musique, les sons d'ambiance (Bourdon, vent, bâtiments) et les effets passent chacun par leur propre canal (bus Music, Ambience, Effects). Un son ne coupe ni ne remplace jamais la musique.
- **Effets** : maillet à l'arrivée d'un événement (chuchotements pour un sabotage de la Racine), plume à la décision, chaîne au départ d'une expédition, papiers à la sauvegarde. Les sons d'une lettre (maillet, foule, radio, plume) s'arrêtent dès que la lettre se ferme.
- **Volumes** (musique, sons d'ambiance, effets) réglables séparément dans les options et gardés d'une session à l'autre.

## 12 quater bis. Élections et demandes des conseillers

- **Calendrier** : une élection par an, soit tous les 30 jours (jour 31, puis 61…). Une dictature n'en tient pas : l'année passe sans vote.
- **Le rival** : dix jours avant, une lettre ouvre la campagne. Se présente le conseiller qui attirerait le plus d'habitants : pour chaque adulte, une attirance de 0 à 1 selon l'orientation du conseiller (militaire : les gardes ; pègre : ses partisans ; marchand : les aisés ; fervent : les fidèles de son culte ; traditionaliste : les croyants et les anciens ; humaniste : les plus pauvres ; pragmatique : ceux qui ont faim). Un conseiller qui vous fait pleinement confiance (75 ou plus) ne se présente pas ; si aucun ne se présente, c'est un vote de confiance.
- **Le vote** : chaque adulte vote seul. Pour vous : son soutien, ±4 pour chaque autre conseiller dont il partage l'orientation (+4 si ce conseiller vous fait confiance, 60 ou plus ; −4 s'il vous est hostile, 30 ou moins). Contre vous : 30 + 45 × son attirance pour le rival, ou 50 dans un vote de confiance. Un peu de hasard propre à chacun (±8). Il faut plus de la moitié des voix.
- **Sondage** : une estimation, à ± 12 points près ; la marge se resserre jusqu'à ± 2 avec les informateurs sur le Conseil ou les dissidents.
- **Campagne** (Politiques → Élections, chaque action une fois) : fête publique (une portion de vivres par adulte, soutien +3 pour tous) ; jetons aux plus pauvres (2 jetons à chaque adulte de la moitié la plus pauvre, +4) ; discours (gratuit, +2 aux indécis, soutien entre 35 et 65) ; promesse d'une baisse d'impôt de 5 points dans les 10 jours suivant l'élection (+3 pour tous) ; promesse de rations complètes pendant 15 jours (+3 pour tous) ; envoyer la garde chez les amis du rival (il faut un garde fidèle ; vers la dictature ; le rival perd 12 points d'attrait, mais 30 % de chances que cela se sache : soutien −4 pour tous, colère +10, le rival gagne 6 points).
- **Le jour du vote**, vous choisissez : laisser voter (en cas de victoire, soutien +2, le bastion penche vers la république ; en cas de défaite, **fin du règne**, avec son écran de fin) ; truquer (vous gagnez toujours, le bastion penche vers la dictature ; 30 % de chances que cela se sache : soutien −6 pour tous, colère +20) ; annuler (soutien −4, colère +15, le bastion penche nettement vers la dictature ; les promesses tombent, comme rompues). Les promesses tenues donnent +2 à tous ; rompues, −5 et la colère monte.
- **Demandes des conseillers** : tous les 6 à 10 jours (dès le jour 10), un conseiller écrit une lettre avec une demande selon son orientation : un militaire veut plus de soldats (s'il y a des postes) ou un impôt plus haut ; un marchand un impôt plus bas ; un traditionaliste un impôt plus haut ; un humaniste des rations complètes ou un impôt plus bas ; un pragmatique 6 jours de vivres en réserve ; un proche de la pègre 40 jetons pour ses amis ; un fervent 30 jetons pour son culte. Délai : 5 jours pour l'impôt, 10 pour le reste. Accepter et tenir parole : confiance +15 (un don payé tout de suite : +12) ; laisser passer le délai : −15 ; refuser : −8. La confiance pèse sur les élections (rival ou pas, consignes de vote).
- Les engagements (élection, promesses de campagne, parole donnée) apparaissent dans Gestion → Projets et promesses.

## 12 quinquies. Révolution

La seule façon de perdre le bastion de l'intérieur est d'être renversé. Deux chemins y mènent, et ils peuvent se rejoindre.

**1. La colère.** Chaque jour, la colère du peuple (0 à 100) évolue :
- elle monte avec la part d'adultes mécontents (soutien de 30 ou moins), la faim, les promesses rompues des dix derniers jours et la répression passée ;
- elle baisse avec la part d'adultes fidèles (soutien de 60 ou plus) ; si moins de 10 % des adultes sont mécontents, elle baisse d'au moins 3 par jour ;
- la répression s'efface de 5 points par semaine.

Elle franchit quatre paliers, et chaque palier ouvre une décision (avant tout événement tiré au sort) :

| Palier | Colère | Effet | Réponses |
|---|---|---|---|
| Murmures | 25 | aucun | écouter (colère −8) ; promettre (colère −12, mais si la colère remonte aux grèves dans les 20 jours, la promesse est rompue : colère +10) ; ignorer |
| Grèves | 45 | les travailleurs mécontents (hors garde) cessent le travail | céder (1 j par gréviste, 10 jours sans grève, colère −15) ; briser avec la garde fidèle (10 jours sans grève, colère +5, répression) ; attendre |
| Émeutes | 65 | une nuit sur deux (une sur quatre sous couvre-feu) : un bâtiment abîmé de 10 à 20 points, 2 à 8 rations volées, 1 à 3 émeutiers blessés | couvre-feu 7 jours ; distribuer des vivres (colère −15) ; faire charger la garde (1 à 3 morts, colère −20, forte répression) |
| Insurrection | 85 | le peuple marche sur le Conseil | tenir (combat) ; céder (impôt −10 points, retour aux grèves) ; abdiquer (fin de partie) |

Un palier se perd quand la colère redescend 10 points sous son seuil. Sans garde fidèle, briser une grève, charger ou arrêter échoue et la colère monte.

**2. Les complots.** Une faction qui réunit assez de partisans pendant 5 jours prépare un coup, qui éclate 5 à 10 jours plus tard :
- **la garde** : au moins 3 gardes, soutien moyen sous 40 ;
- **la pègre** ou **un culte** : influence de 50 ou plus et au moins 20 % des adultes parmi ses partisans mécontents ;
- **les quartiers bas** : seulement dans un bastion ségrégué, si la moitié des habitants modestes sont en colère.

Le dirigeant n'en est averti que s'il lui reste au moins un garde fidèle. Il peut alors arrêter les meneurs (influence de la faction −20), négocier (influence +10) ou ignorer la rumeur. Un complot ignoré ou secret éclate en combat.

**Le combat.** Seuls les soldats fidèles (soutien de 45 ou plus) défendent le pouvoir ; les autres rejoignent les insurgés. Les habitants fidèles (soutien de 60 ou plus) aident, beaucoup plus faiblement.

| Combattant | Force |
|---|---|
| Soldat (fidèle ou rebelle) | 3 fois sa force d'armée (§ 11 bis) : de 5,4 pour une recrue sans équipement à 25 pour un soldat d'élite armé et cuirassé |
| Habitant fidèle | 1 |
| Insurgé | 1,5 |

Chaque camp est tiré entre 80 % et 120 % de sa force. Si la défense tient : 10 à 25 % des insurgés meurent, les soldats rebelles sont chassés de la garde, la colère retombe aux murmures et le bastion glisse vers la dictature. Sinon, la partie se termine, avec le nom de ceux qui ont pris le pouvoir. Le dirigeant affronte l'insurrection seul : le Conseil ne peut pas trancher à sa place.

L'onglet Politiques affiche le climat social (calme, murmures, grèves, émeutes, insurrection) et le dernier soulèvement.

**3. Les conseillers qui complotent.** Les conseillers donnent toujours leur avis sincère, quelle que soit leur confiance. Mais un conseiller dont la confiance reste à 20 ou moins pendant 7 jours a ensuite 20 % de chances par jour de se ranger secrètement aux côtés de la faction proche de son orientation : militaire → la garde ; pègre et marchand → la pègre ; pieux → son culte ; traditionaliste → le culte le plus influent ; humaniste et pragmatique → les quartiers bas. Chaque conseiller complice :
- facilite le complot de sa faction (influence demandée −15, part de partisans demandée −5 points ; garde : seuil de soutien +5 ; quartiers bas : −10 points) ;
- rend son coup plus fort (+15 % de force).

Chaque jour, un complice peut être démasqué : 5 %, plus 3 % s'il reste un garde fidèle, plus un quart de la connaissance du Conseil (§ 12 sexies). Une lettre propose alors : l'exiler (il est remplacé, influence de sa faction −10) ; un procès public (remplacé, influence −20, colère +5, répression, confiance des autres conseillers −5) ; lui pardonner (confiance remise à 45, il quitte le complot) ; ou ne rien dire et laisser le piège se refermer (si sa faction se soulève, la défense loyaliste compte 50 % de plus). Le Conseil ne peut pas trancher à la place du dirigeant. Si un soulèvement est maté, les conseillers complices sont démasqués et remplacés.

## 12 sexies. Renseignement

Politiques → Renseignement, depuis la maison du Conseil. Pas d'espions en personne : le dirigeant fixe un **budget quotidien** (0 à 10 j) pour chaque cible : le Conseil, les dissidents et complots, la pègre, chacun des quatre cultes, la Racine patiente, les Brûleurs, chaque bastion partenaire.

Le budget est versé chaque jour à des informateurs tirés parmi les habitants (3 par cible) : l'argent reste dans le bastion. Il fixe un **plafond de connaissance** (10 % par jeton, 100 % à 10 j). La connaissance monte vers ce plafond de 2 points plus 0,8 point par jeton payé chaque jour (10 j : environ deux semaines pour tout savoir). Si le budget baisse, elle redescend de 2 points par jour jusqu'au nouveau plafond.

Les rapports s'affinent par paliers :

| Cible | 25 % | 50 % | 75 % | 100 % |
|---|---|---|---|---|
| Conseil | humeur d'ensemble | avis de chacun sur vous (en mots) | confiance exacte de chacun | qui complote, et pour qui |
| Dissidents | colère | nombre de mécontents, groupes qui recrutent | partisans de chaque faction | coup d'État en préparation et sa date |
| Pègre, cultes | influence (en mots) | amis ou fidèles, bourse (en mots) | chiffres exacts | coup en préparation, conseillers complices |
| Racine patiente | présente ou non, fidèles (en mots) | bourse (en mots), action en préparation | chiffres exacts, nature de la prochaine action et jour approximatif | cible et jour exacts, noms des membres, arrestation possible |
| Brûleurs | humeur | relation exacte, prochaine visite | force d'un assaut contre votre défense | seuil d'attaque |
| Partenaire | comment il vous voit | date du renouvellement | risque des caravanes −25 % | risque −50 % |

Sans informateurs, la **confiance des conseillers est cachée** (« inconnue ») ; à 50 % on la connaît en mots, à 75 % en chiffres. Un complot de faction est aussi éventé si la connaissance des dissidents atteint 75 %, même sans garde fidèle.

## 12 septies. La Racine patiente

Un culte caché qui veut que le mycélium reprenne tout. Il est là dès le premier jour, avec 2 fanatiques, même sans aucune religion. S'il lui reste moins de 2 membres (morts, départs), il en retrouve 2, gratuitement, 5 à 10 jours plus tard.

- **Dons** : chaque membre donne 1 j par jour (s'il l'a). Plus elle a de membres, plus elle s'enrichit.
- **Recrutement** : elle paie 25 j à la recrue, qui devient fanatique (croyance à 100 %). Elle recrute lentement (15 % de chance par jour quand il lui manque des bras pour son projet, 5 % sinon), de préférence les mécontents et les fervents, rarement les gardes. Ses membres ne la quittent jamais d'eux-mêmes.
- **Actions** : elle a toujours un projet en tête et économise jusqu'à avoir l'argent et les membres nécessaires, puis frappe 3 à 6 jours plus tard. Ensuite elle attend 10 à 15 jours.

| Action | Coût | Membres | Risque de mort par membre | Effet |
|---|---|---|---|---|
| Fermer un bâtiment | 20 j | 2 | 5 % | fermé 3 à 6 jours |
| Saboter un bâtiment | 40 j | 3 | 8 % | état −25 à −50 |
| Détruire des réserves | 50 j | 3 | 8 % | 25 à 50 % de la nourriture, de l'eau potable, des outils, des médicaments, du carburant ou du métal |
| Tuer des habitants | 80 j | 4 | 15 % | 1 à 3 morts dans un lieu fréquenté |
| Assassiner un conseiller | 120 j | 5 | 20 % | un autre, tiré au hasard, prend sa place |
| Détruire un bâtiment | 150 j | 6 | 25 % | le bâtiment disparaît |

  Elle ne vise jamais la maison du Conseil, la porte, l'enceinte ni les logements. L'argent dépensé va à des habitants (matériel, complicités) : il reste dans le bastion. Elle garde toujours au moins 2 membres.
- **Cible disparue** : si la cible n'existe plus avant le jour prévu (bâtiment détruit, réserve épuisée, conseiller remplacé), la Racine en choisit une autre, du même genre si elle peut, sinon une action moins chère ; le jour ne change pas. Le rapport des informateurs montre la nouvelle cible.
- **Après un attentat**, une lettre : enquêter (5 j, connaissance de la Racine +15), accuser le culte le plus suivi, ou réparer en silence (elle revient plus vite).
- **Prévision** : à 50 % de connaissance, on sait qu'elle prépare une action ; à 75 %, sa nature et le jour approximatif ; à 100 %, la cible et le jour exacts. La prévision n'est juste qu'avec une probabilité égale à la connaissance : à 75 %, une fois sur quatre elle annonce une autre action, ailleurs, un autre jour.
- **Déjouer** : le jour de l'attentat, la garde l'arrête avec une chance de 75 % × la connaissance (75 % au plus). Elle perd alors la moitié du coût, et 1 à la moitié de l'équipe sont pris. Lettre : interroger les prisonniers (connaissance +20), les exécuter ou les relâcher (ils renient la Racine).
- **Arrestation** (Politiques → Renseignement : le bouton « Arrêter la Racine patiente » n'apparaît que lorsque la ligne de la Racine est sélectionnée, en bas à droite sous son rapport) : à 100 % de connaissance, s'il y a des soldats, au plus une fois tous les 20 jours. Combat : chaque soldat vaut 3 fois sa force (comme en révolution), chaque fanatique 2. Un garde membre de la Racine se bat dans son camp et vaut 3. Morts des deux côtés. Gagnée : la garde prend tous les membres sauf 2, et saisit 40 à 70 % du trésor (il reste au moins 5 j). Perdue : peu de prisonniers, plus de gardes tués. Dans les deux cas, la Racine change de caches (connaissance ramenée à 50 %) et recommence doucement. Lettre : exécuter les prisonniers, les chasser du bastion avec leur famille, ou les relâcher.
- **Biens des prisonniers** (après un attentat déjoué ou une rafle) : le Conseil confisque leur argent et leurs objets (outils, vêtements, meubles, reliques, qui rejoignent les réserves) : tout s'ils sont exécutés, 75 % s'ils sont chassés, 50 % s'ils sont relâchés. Relâchés, ils ne font plus partie de la Racine.


## 12 octies. Statistiques et succès

- **Statistiques** (Journal → Statistiques, et bouton « Statistiques » sur l'écran de fin) :
  - courbes jour par jour : population, trésor, soutien moyen, jours de vivres et d'eau (un relevé chaque soir) ;
  - records : plus d'habitants, plus gros trésor, plus haut soutien, plus longue période sans un mort ;
  - totaux du règne : naissances, arrivées, départs, morts par cause, bâtiments, expéditions, lettres, élections, soulèvements, assauts, tributs refusés, pactes, partenaires tombés ;
  - moments marquants : premier mort, identités atteintes, élections, assauts, chutes et renaissances de partenaires, alliances, créatures découvertes… (80 au plus).
- **Succès** : 34, dont 7 cachés (« ??? » tant qu'ils ne sont pas obtenus). Ils valent pour toutes les parties et sont gardés sur l'ordinateur du joueur (`user://achievements.cfg`). Une bannière les annonce en jeu ; la page « Succès » de l'écran d'accueil les liste avec leur date. Les parties bac à sable et scénario en donnent, les parties DEBUG jamais.
- **Bouton DEBUG « Tempête de cendre »** : en partie DEBUG seulement, il lance ou arrête une tempête de cendre de 6 heures.

## 13. Pas encore implémenté (prévu)


- **Équilibrage** : identités, révolution, Brûleurs, armée, complots et renseignement mesurés sur de longues parties (plus tard).
- **Sauvegardes** : aucune compatibilité avec les anciennes sauvegardes avant la version 1.0.0.
