# SOUPIR : Beyond Survival — règles en vigueur

Version du jeu : **0.0.122** (14 décembre 2026).

Ce document décrit ce que le jeu **fait réellement** aujourd'hui. Il prime sur le GDD, le TDD et la Fondation (`reference/`), qui restent les documents de vision. Il est mis à jour à chaque version. L'historique détaillé de chaque changement est dans `JOURNAL_DES_VERSIONS.md`.

Les valeurs marquées *(provisoire)* fonctionnent mais ne sont pas encore équilibrées.

---

## 1. Le joueur et la partie

- **Le dirigeant est le joueur.** C'est un profil à part (nom, âge, genre, passé, traits), pas un habitant : il ne mange pas, ne meurt pas, n'a ni logement, ni emploi, ni argent personnel.
- **Défaite** : la partie se termine si le joueur perd le pouvoir : un assaut des Brûleurs qui submerge le bastion, une révolution ou un coup que la garde fidèle ne peut pas tenir, ou une abdication (§ 12 quinquies).
- **Départ normal** : 50 habitants, le départ conseillé.
- **Départs à 75 et 100 habitants** : présentés comme « départ plus difficile » sur l'écran de création, avec leur explication. Leurs bâtiments vitaux sont de niveau plus élevé (pompe, filtration, élevage d'insectes, restaurant) : 75 → niveaux 2, 2, 2, 2 ; 100 → niveaux 2, 2, 3, 3. Ils ne suffisent pas tout à fait : à 75, les vivres manquent dès les deux premières semaines sans nouvel élevage ou restaurant ; à 100, l'eau s'épuise lentement et la filtration doit grandir vers le 40e jour (mesuré sur 3 graines, 50 jours).
- **Fin de partie** : quand le dirigeant perd le pouvoir, un écran de fin raconte la chute selon le vainqueur (le peuple, les quartiers bas, la garde, la pègre, chacun des quatre cultes, les Brûleurs, l'abdication), puis dresse le bilan du règne : durée, habitants au départ, au plus fort et à la fin, naissances, arrivées, départs, morts, bâtiments achevés, expéditions revenues, soulèvements matés, assauts repoussés, trésor laissé, et l'identité que le bastion a prise (cachée pendant la partie, révélée à la fin).
- **Temps** : la simulation avance heure par heure ; une année dure 30 jours.
- **Pas de tutoriel** : le joueur apprend par l'expérience. Une nouvelle partie s'ouvre sur la lettre de bienvenue : un jeune homme du Conseil, sans nom, s'adresse directement au joueur. Elle propose de lire les rapports (écran Gestion), de rencontrer les conseillers (Politiques → Conseil) ou d'aller voir le bastion. Elle n'a aucun effet, ne passe pas par le vote du Conseil et retarde le premier événement tiré au sort tant qu'elle n'est pas lue. Pas de lettre en mode débogage.

### Interfaces en partie

- Le sélecteur de langue des options propose l’anglais, le français, le hongrois et l’espagnol. Le jeu mémorise le choix sur cet appareil.
- Le **bandeau permanent** présente l’eau potable et les vivres en jours de réserve, le trésor, les habitants, le soutien estimé, le bois, le métal, la pierre, le combustible et les pièces mécaniques. Une alerte de réserve ouvre les stocks. Une alerte de tribut ouvre les Brûleurs dans Politiques.
- Les **écrans de gestion** s’ouvrent depuis le bandeau inférieur. Bastion, Plan et Région ont leurs propres commandes de vue. Une parcelle sélectionnée sur le Plan ouvre une fiche qui mène au catalogue ou aux chantiers.
- Les **registres** permettent de sélectionner un habitant, un établissement, un stock, une expédition, un partenaire ou un fait du journal. Les filtres et sous-sections donnent accès aux détails et aux commandes correspondantes.
- **Projets et promesses** réunit les échéances et les chantiers actifs. Une entrée ouvre directement le tribut, le projet de l’organisation, la fiche de construction ou le chantier concerné. Dans le **Journal**, les faits associés à une action renvoient à leur écran de gestion.
- Lors d’un **événement**, le joueur confirme son choix ou délègue au Conseil. La partie reste en pause pendant la décision. Le refus et la livraison du tribut demandent également confirmation.

## 2. Besoins vitaux

- **Repas** : deux par jour, de 4 quarts de portion chacun. La politique de rations (0 à 125 %) règle ce qui est réellement distribué.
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
- **Impôt sur le revenu** : choisi par le joueur, de 0 à 80 % (20 % au départ), dans l'onglet Politiques. Il est prélevé sur chaque salaire.
  - **Effet sur l'opinion des travailleurs adultes** : neutre à 20 %. Chaque point d'impôt en dessous de 20 % rapporte +0,03 point d'opinion par jour, chaque point au-dessus en coûte autant. Exemples : +0,6 par jour à 0 %, −0,6 à 40 %, −1,8 à 80 %.
  - **Risque** : un impôt bas peut vider le trésor ; c'est au joueur de l'équilibrer.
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
- **Relation** (0 à 100, 50 au départ) : cordiale à partir de 60, tendue de 35 à 59, hostile de 15 à 34, chaotique en dessous de 15.
- **Assaut** : quand la relation est chaotique, la visite suivante est un assaut.
  - **Attaque** : 30, plus 1 par tranche de 6 jours écoulés, plus 2 par visite.
  - Le combat se règle comme toute bataille (§ 11 bis). Assaut **repoussé** : relation remise à 30. **Tenu au prix fort** : relation à 20 et un tiers des stocks de vivres, de carburant et de métal pillé. **Submergé** : la partie est perdue.

## 11 bis. Armée et combat

- **Soldats** : les habitants en poste de garde, dans la porte et caserne (B04), la caserne (B21) et la tour de guet (B22), 5 à 12 postes selon le niveau. Le Conseil les paie. Les postes vides se remplissent avec les chômeurs ; on peut aussi **recruter tout de suite** (Politiques → Armée), en prenant d'abord les chômeurs, puis les employés des bâtiments publics non vitaux (jamais l'eau, les vivres, l'entretien ni le dispensaire).
- **Force d'un soldat** : 3 (4 dans un bastion militaire), multipliée par son entraînement (maîtrise de garde : 0,6 pour une recrue, jusqu'à 1,5 pour l'élite ; elle s'acquiert en service et à la caserne), puis ×1,5 avec une arme et ×1,25 avec une armure. Les armes (R12) et les armures (R13) de la forge sont réparties dans l'ordre entre les soldats. Une armure réduit de moitié le risque de mourir au combat.
- **Milice** : un ordre donné à l'avance. Quand le bastion est attaqué, tous les adultes valides (18 à 59 ans, santé d'au moins 50) montent aux murs, avec une force de **0,5** chacun, bien moins qu'un soldat. Les ateliers s'arrêtent ce jour-là.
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
    - **Un sabotage** (à partir du jour 25) : un point d'eau, une filtration, une ferme, le restaurant, la forge ou l'atelier mycélium perd 35 d'état. Enquêter (5 j : traces de la Racine patiente, adultes +1), accuser le culte le plus suivi (relation −20, ses fidèles −5, les autres +1) ou réparer en silence (nouveau sabotage 8 à 12 jours plus tard).
    - **Des entrepôts scellés** (à partir du jour 15, case inconnue) : les ouvrir (5 j, case révélée, 10 à 30 de métal et 2 à 5 outils, 25 % de risque qu'un ouvrier meure), vendre l'emplacement à la pègre (15 j, si elle existe) ou les laisser.
    - **Des sillons sous le plancher** (Crocheuses, à partir du jour 12) : le chant des Auditeurs du Bourdon appris aux enfants (relation +15, leurs fidèles +4, parents +1), brûler le secteur (15 L de carburant, adultes +1) ou étouffer l'affaire (adultes −1).
    - **Un Offert** (à partir du jour 30, au moins 3 fidèles du Cercle et un habitant de 65 ans ou plus) : respecter son choix (il meurt hors des murs, Cercle +15, ses fidèles +4, les autres −2), interdire (Cercle −15, ses fidèles −5) ou lui parler (une chance sur deux qu'il renonce).
    - **Les colis des Brûleurs** (une fois, à partir du jour 40, après une visite) : un membre du Conseil renseigne les Brûleurs, qui retiennent sa fille. Le démettre (remplacé, Brûleurs −10, adultes +2), le garder (Brûleurs +10, confiance des autres conseillers −10) ou racheter sa fille (20 j, Brûleurs +5, sa confiance à 100).
    - **Un restaurant de viande** (pègre installée et non combattue, à partir du jour 20) : « surtout du rat ». Fermer (pègre −10), faire inspecter par le dispensaire (pègre +5, adultes +2) ou laisser faire (adultes +1, 20 % de risque d'une mauvaise fournée : 2 à 4 malades).
    - **Le prêteur** (au moins 5 travailleurs sous 1 j) : interdire l'usure (pègre −10, pauvres +2), avance de 3 j à chacun (10 au plus, pauvres +3) ou laisser faire (pauvres −3).
    - **La pomme du comptoir** (à partir du jour 8) : un marchand accuse une jeune femme d'avoir volé une pomme ; elle dit qu'il se venge d'un refus. Croire le marchand (amende de 3 j pour elle, jeunes femmes −2), la croire (amende de 3 j pour lui), ou enquêter (2 j : il a menti, amende de 5 j, adultes +2).
    - **La dernière dose** (dispensaire, à partir du jour 15) : un enfant et un travailleur, une seule dose. Celui qui n'est pas soigné meurt (sa famille −6) ; avec la pègre, on peut acheter une seconde dose aux contrebandiers (15 j).
    - **Une exigence de plus** (entre deux visites des Brûleurs) : vivres et carburant demandés sans explication. Tout livrer (+5 si complet), marchander la moitié (−5 si incomplet), ou refuser (−10).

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
- **Musique selon l'état du bastion** : menu ; jour ; nuit (20 h – 6 h) ; tension (moins de 5 jours d'eau ou de vivres, Brûleurs méfiants) ; crise (moins de 2 jours, Brûleurs hostiles, Bourdon emballé) ; deuil (3 morts ou plus d'un coup, pendant 2 min 30) ; défaite.
- **Le Bourdon** vibre en fond : il se tait pendant l'événement du silence, accélère quand il s'emballe, ralentit quand il ralentit. Le vent de cendre souffle avec la cendre affichée, plus fort pendant une tempête.
- **Ambiance du bâtiment ouvert** : boucle et petits sons ponctuels (bar, tripot, ateliers, restaurant, entrepôt, caserne, cour des expéditions, maison des assemblées, salle du Cercle, dispensaire, logements…). On ne les entend que tant que la fiche du bâtiment est ouverte : fermer la fiche, changer d'onglet ou ouvrir un autre bâtiment coupe aussitôt la boucle et les sons ponctuels en cours, même en pause.
- **Musique et sons séparés** : la musique, les sons d'ambiance (Bourdon, vent, bâtiments) et les effets passent chacun par leur propre canal (bus Music, Ambience, Effects). Un son ne coupe ni ne remplace jamais la musique.
- **Effets** : maillet à l'arrivée d'un événement (chuchotements pour un sabotage de la Racine), plume à la décision, outils à la construction, chaîne au départ d'une expédition, papiers à la sauvegarde. Les sons d'une lettre (maillet, foule, radio, plume) s'arrêtent dès que la lettre se ferme.
- **Volumes** (musique, sons d'ambiance, effets) réglables séparément dans les options et gardés d'une session à l'autre.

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
| Racine patiente | active ou en sommeil | bourse (en mots) | bourse exacte | date du prochain sabotage |
| Brûleurs | humeur | relation exacte, prochaine visite | force d'un assaut contre votre défense | seuil d'attaque |
| Partenaire | comment il vous voit | date du renouvellement | risque des caravanes −25 % | risque −50 % |

Sans informateurs, la **confiance des conseillers est cachée** (« inconnue ») ; à 50 % on la connaît en mots, à 75 % en chiffres. Un complot de faction est aussi éventé si la connaissance des dissidents atteint 75 %, même sans garde fidèle.

## 13. Pas encore implémenté (prévu)

- **Équilibrage** : identités, révolution, Brûleurs, armée, complots et renseignement mesurés sur de longues parties (plus tard).
- **Sauvegardes** : aucune compatibilité avec les anciennes sauvegardes avant la version 1.0.0.
