# Corrections du 10 décembre 2026

Sauvegarde du code avant modifications : `_sauvegarde_avant_corrections_2026-12-10/`.

## Décision [V] : le dirigeant est le joueur

Le dirigeant n'est plus un habitant. Il devient un profil séparé, `state.player`, qui contient le nom, l'âge, le genre, le passé et les traits.

- Il n'a ni corps, ni besoins, ni logement, ni emploi, ni salaire, ni portefeuille.
- Il ne peut pas mourir. La partie ne se termine que par la perte du pouvoir : `Simulation.lose_power(raison)`, à appeler depuis la future révolution.
- Les postes de fonctionnaire de B01 sont pourvus par le recrutement ordinaire.
- Les traits n'agissent plus que sur l'état du bastion (soutien initial et relations). Les effets corporels et les habitudes (robuste, buveur…) n'ont plus de support.
- **Anciennes sauvegardes :** l'ancien dirigeant-habitant est retiré de la liste des habitants et de son foyer. Son identité passe dans `state.player`, son argent revient au trésor public (la masse monétaire est conservée). Une partie perdue à cause de sa mort est rouverte.
- **Interface :**
  - la vue d'ensemble affiche « Dirigeant (vous) » avec son passé et ses traits ;
  - les messages de fin de partie parlent de perte du pouvoir.

## Bugs corrigés

1. **Déterminisme après chargement.** Les clés de production fractionnaire et la graine des expéditions utilisaient `str()` sur des nombres devenus décimaux après le passage en JSON. Elles sont désormais converties en entiers, et les anciennes clés sont fusionnées au chargement. Le nouveau test `determinism_smoke` le vérifie : une partie sauvegardée avec une expédition en cours se déroule ensuite pendant 5 jours exactement comme la partie non interrompue.
2. **Entretien de B23 (Assemblée).** Il n'était payé par personne. Il est maintenant réparti entre les quatre cultes (`faith0` à `faith3`).
3. **Comptage de la population.** Les calculs économiques comptaient les morts et les partis. Ils utilisent maintenant `living_count()`.
4. **Rations réduites.** Un repas à 2/4 comptait comme un repas complet. La faim est maintenant proportionnelle aux quarts de portion reçus. Note : c'est aussi un changement d'équilibrage.
5. **Trésor de départ à 50 habitants.** Il ignorait la difficulté. Il est maintenant modulé.
6. **Performances.** Les fichiers JSON (règles d'expédition, prix, politique de stockage, catalogue régional) ne sont plus relus à chaque appel.

## Tests

- `tests/test_base.gd` remplace les `assert`, qui bloquaient Godot indéfiniment. Il ajoute un chien de garde de 10 minutes et un résultat PASS/FAIL.
- `TESTS_WINDOWS.bat` :
  - trouve Godot sur le Bureau ;
  - lance les 14 tests sans s'arrêter au premier échec ;
  - affiche le bilan à la fin.
- Les tests périmés ont été mis à jour :
  - capacités de tour et de logement, stockage de base ;
  - démarrage par le menu ;
  - aperçu de construction devenu une construction réelle ;
  - tours L2 et L3 plus larges ;
  - canevas calibré de B21.
- **Résultat sous Godot 4.7.2 : les 14 tests passent.** Les sept suites qui affichent un compte totalisent 334 vérifications réussies et 0 échec. Les sept autres signalent leur réussite par leur code de sortie.

## Benchmark de viabilité (50 jours, 36 parties)

Toutes les parties atteignent J50, mais la population s'effondre souvent :

- la stratégie passive termine avec 37 à 48 habitants ;
- à 100 habitants, les stratégies qui construisent tombent à 11 à 18 habitants, sans aucune réserve de vivres ;
- seule la stratégie « survie » à 50 et 75 habitants reste stable.

La pénurie alimentaire de début de partie reste le principal chantier d'équilibrage.

## Points restants (non corrigés, à décider)

- Les sprites B21 L1 et L2 ont un canevas de 435 et 455 px au lieu de 500 px. Leur ancrage calibré compense l'écart, et le test le tolère.
- L'historique est plafonné à 200 faits et les transactions à 160.
- Les numéros de version sont incohérents (`VERSION = "0.0.1"` dans le code).
- Les tests du Lab Python n'ont pas pu être lancés, faute de Python sur ce PC.

---

# Version 0.0.54 : boucle monétaire, jetons entiers et viabilité du départ

Le numéro de version est maintenant unique : `game/version.gd`, repris par `project.godot`, l'écran titre et les sauvegardes. Il augmente à chaque livraison.

## Pourquoi la population mourait

1. **Les bâtiments vitaux étaient dimensionnés trop bas.** Au départ, l'élevage d'insectes (B09) et le restaurant (B10) produisaient moins que ce que 50 habitants mangent.
2. **L'immigration arrivait sans limite** (0 à 3 personnes par jour), même sans lits, sans vivres et sans eau.
3. **Les membres d'une expédition ne mangeaient pas** le jour du départ et celui du retour.
4. **Les familles s'appauvrissaient.** Un parent finançait les repas de ses enfants, puis n'avait plus de quoi manger lui-même. Affaibli, il cessait de travailler, et la production d'eau ou de vivres tombait.
5. **Le recrutement ne donnait pas la priorité aux postes vitaux.** Avec une main-d'œuvre courte, une station d'eau pouvait rester en sous-effectif.

## Ce qui a changé

- **Départ à 50 habitants** : B09 et B10 démarrent au niveau 2 (B06 et B07 au niveau 1).
- **Recrutement** : les postes vitaux (eau, vivres, entretien, soins) sont pourvus avant tous les autres.
- **Immigration** : limitée aux lits libres. Elle s'arrête si les stocks couvrent moins de 3 jours de vivres ou d'eau.
- **Expéditions** :
  - les membres reçoivent leurs rations le jour du départ et celui du retour ;
  - un membre qui a un emploi **garde son salaire** pendant l'expédition, et la paie d'expédition s'ajoute à son retour ;
  - les éclaireurs du chantier B20 sont aussi salariés.
- **Factions dormantes au départ** : sans bâtiment de la mafia, il n'y a ni marché noir, ni prêt, ni casino. Sans sanctuaire, il n'y a ni dons ni incidents religieux.
- **Allocation de subsistance** : chaque jour, après la paie, le Conseil complète l'argent de quiconque n'a pas de quoi payer une journée de besoins de base. Les enfants passent en premier : les parents paient d'abord, et le Conseil comble le reste. L'argent revient au Conseil le jour même, par les repas, l'eau et le loyer.
- **Impôt adaptatif** : entre 15 % et 80 %. Il monte quand le trésor passe sous son niveau de départ et redescend quand le trésor le dépasse de 20 %. Le Conseil ne peut donc pas se vider durablement.

## Jetons entiers

Plus aucun montant ne comporte de fraction de jeton. Chaque transfert est arrondi au jeton entier, et les anciennes sauvegardes sont nettoyées au chargement : les centimes restants partent vers l'extérieur, ce qui conserve le total.

| Poste | Avant | Maintenant |
|---|---|---|
| Repas (toute ration) | 0,75 j | 1 j |
| Repas premium | 1,75 j | 2 j |
| Eau (par boisson) | 0,25 j | 1 j |
| Loyer, logement populaire / aisé | 0,35 / 0,9 j par jour | 1 / 2 j par jour |
| Importation officielle | 0,38 j le quart, 0,25 j le litre | 2 j le repas (4 quarts), 1 j le litre |
| Marché noir | 2 fois le prix, par unité | 2 j l'achat (coût extérieur : 1 j) |
| Salaires | grille actuelle | **+3 j à chaque échelon** (débutant : 7 à 10 j) |

Les besoins de base coûtent maintenant 5 j par jour et par habitant : 2 repas, 2 eaux et 1 j de loyer. La grille des salaires a été relevée pour qu'un débutant les couvre.

## Résultats (8 graines, 50 jours, départ à 50 habitants, sans construction)

| | Avant | Maintenant |
|---|---|---|
| Morts en 50 jours (8 parties) | 321 à 49 selon le réglage | **7** |
| Habitants au jour 50 | 1 à 50 | 49 à 50 dans chaque partie |
| Trésor du Conseil au jour 50 | — | 1 043 à 1 189 j (départ : environ 1 000 j) |
| Impôt au jour 50 | — | 58 % à 68 % |

## Points ouverts

- **Impôt élevé (environ 60 %).** Les habitants épargnent une partie de leur salaire au lieu de la dépenser en aspirations, et l'impôt compense. Pour le faire baisser, il faudrait soit plus de dépenses d'aspiration, soit des salaires plus bas.
- **Départs à 75 et 100 habitants** : ils s'effondrent encore. Le dimensionnement de leurs bâtiments vitaux n'a pas été refait, puisque le départ normal est à 50.
- **Atelier B15** : sans lui, l'état des bâtiments baisse d'environ 1 point par jour. La production chute vers le jour 60, ce qui laisse quelques semaines pour le construire.
- **Expéditions** : le benchmark n'en lance pas. Les ressources récoltées (vente, construction, bonus de production) ne sont donc pas mesurées.
- **Lab Python** : 151 tests sur 159 passent. Les 8 échecs sont d'anciens tests de parité ou de référence, périmés. Le Lab n'a pas été mis à jour avec ces nouvelles règles.

---

# Version 0.0.55 : cycle quotidien des aspirations

## La règle mise en place

C'est la règle déjà écrite dans le GDD (section v0.0.49v), qui n'avait été que partiellement portée dans Godot.

Chaque jour, pendant son temps libre, un habitant qui travaille :

1. **tire une aspiration**, pondérée par ses traits ;
2. si elle est **indisponible**, il en tire une autre (jamais la même deux fois dans la journée), **jusqu'à 3 fois**. Après 3 tirages impossibles, il s'arrête jusqu'au lendemain et perd 0,5 point d'opinion, une fois par jour ;
3. si elle est disponible mais **trop chère**, il la **garde et économise** pour se l'offrir ;
4. s'il a **assez d'argent**, il l'achète (en se rendant sur place si l'achat se fait en personne), puis **recommence le cycle** avec 3 nouveaux tirages.

Avant, l'habitant choisissait une seule aspiration au coucher et la gardait même quand elle était impossible : au jour 30, 27 habitants sur 50 attendaient ainsi indéfiniment.

## Autres changements

- **Sortie au restaurant** : le restaurant public (B10) propose maintenant une sortie détente (2 j), disponible dès le départ. L'argent revient au Conseil.
- **Impôt adaptatif proportionnel** :
  - il varie de +3 points par jour au plus quand le trésor est sous son niveau de départ, et de −2 points au plus quand il le dépasse ;
  - il reste borné entre 15 % et 80 % ;
  - il n'a plus de zone morte, ce qui l'empêchait de redescendre après un creux.

## Résultats (8 graines, 50 jours, 50 habitants, sans construction)

| | v0.0.54 | v0.0.55 |
|---|---|---|
| Morts | 7 | 2 |
| Trésor du Conseil au jour 50 | 1 043 à 1 189 j | 748 à 1 047 j |
| Impôt au jour 50 | 58 % à 68 % | 32 % à 48 % |
| Achats d'aspiration (graine 711, 45 jours) | environ 300 en 30 jours, puis presque plus rien | 1 343 |

## Ce que cela révèle

Au départ, seules 3 aspirations sur 13 sont accessibles : le repas premium, le cadeau et la sortie au restaurant. Les autres demandent un bâtiment que le bastion n'a pas encore : comptoir B36 pour les outils, vêtements et meubles, clinique, culture, bar, casino, sanctuaires.

Les habitants les mieux payés accumulent donc de l'argent (jusqu'à environ 190 j), et c'est l'impôt qui le ramène au Conseil. Construire des commerces et des services est la réponse du joueur : l'argent est alors dépensé plutôt que taxé, et l'impôt baisse.

---

# Version 0.0.56 : désirs courants et désirs de riches

- **Deux familles de désirs** :
  - *courants* (3 j ou moins) : repas premium, cadeau, sortie, bar, casino, culture, soins, don, épargne ;
  - *de riches* : outils, vêtements, meubles, relique.
- **Qui tire quoi** :
  - un habitant modeste ne tire que des désirs courants ;
  - un habitant aisé (au moins 8 j d'épargne au-delà de sa réserve vitale, ou de classe aisée) tire dans les deux familles réunies ;
  - ses traits pondèrent toujours le tirage.
- **Variante écartée** : imposer une chance sur deux entre les deux familles. Elle faisait rater davantage de tirages, puisqu'aucun désir de riche n'est disponible au départ (impôt au jour 50 : 35 à 55 %).

**Résultats** (8 graines, 50 jours, 50 habitants, sans construction) :
- 2 morts ;
- Conseil entre 593 et 988 j ;
- impôt entre 15 et 52 %.

L'effet est neutre au départ. Le blocage principal des plus riches vient de leurs traits : des traits comme « cultivé », « studieux » ou « ambitieux » donnent jusqu'à 7 fois plus de poids à la culture ou aux meubles, qui n'existent pas encore. Leurs 3 tirages du soir tombent donc souvent sur ces désirs, et le cycle ne se joue qu'une fois par jour, pendant les heures de loisir.

---

# Version 0.0.57 : le cycle des aspirations se joue au coucher

Le cycle se joue maintenant **au moment où l'habitant se couche**, et règle sa journée du lendemain :

- **Au coucher**, il tire une aspiration :
  - indisponible : il en tire une autre, jusqu'à 3 tirages différents. Après 3 échecs, le cycle s'arrête et il perd 0,5 point d'opinion ;
  - disponible mais trop chère pour l'argent qui lui reste au-delà de sa réserve vitale : il la garde comme **objectif d'épargne** et le cycle s'arrête. Les soirs suivants, il la retente en premier ;
  - disponible et payable : elle s'ajoute à sa **liste d'achats du lendemain**, son budget diminue d'autant, et le cycle recommence avec 3 nouveaux tirages.
- **Le lendemain**, pendant son temps libre, il exécute sa liste. Il se rend sur place pour les achats en personne (sortie, culture, bar…). Il retire de la liste ce qui est devenu indisponible ou qu'il ne peut plus payer.

**Résultats** (8 graines, 50 jours, 50 habitants, sans construction) :
- 3 morts ;
- Conseil entre 715 et 973 j ;
- impôt entre 33 et 46 %.

---

# Version 0.0.58 : partage du surplus dans le foyer

- **Règle** : chaque jour après la paie, un habitant qui détient plus de **35 j** donne le surplus aux autres membres de son foyer qui ont moins de 35 j. Le partage se fait à parts égales, chacun recevant au plus jusqu'au plafond.
- **Pourquoi 35 j** : c'est le prix de l'objet le plus cher (la relique, 30 j) plus la réserve vitale.
- **Exceptions** : si tout le foyer est déjà au-dessus du plafond, ou si l'habitant vit seul, il garde son argent. Cette épargne sera dépensée quand le dirigeant construira les bâtiments qui manquent.
- **Mécontentement** : un habitant dont les goûts ne trouvent rien à acheter perd toujours 0,5 point d'opinion chaque soir où ses 3 tirages échouent.

**Ce qui a été observé** (graine 715, jours 30 à 45) : seuls 2 foyers dépassent le plafond. Ce sont deux couples d'éleveurs d'insectes bien payés (11 j par jour), dont chaque trait vise un bâtiment absent au départ (culture, outils, meubles, casino, dons). Ils achètent environ une chose tous les 2 à 3 jours et épargnent environ 1,3 j de plus par jour chacun.

**Chaîne des désirs de biens** : les outils (forge B12), les vêtements (séchoir B11) et les meubles (atelier bois B13) ne s'achètent qu'au comptoir B36. Construire l'atelier de production ne suffit donc pas : il faut aussi le comptoir.

**Résultats** (8 graines, 50 jours, avec un plafond de 30 j au-delà de la réserve, très proche de 35 j) :
- 3 morts ;
- Conseil entre 682 et 942 j ;
- impôt entre 15 et 38 %, contre 33 à 46 % en 0.0.57.

---

# Version 0.0.59 : chaque atelier vend ce qu'il fabrique

Le comptoir B36 sert aux échanges avec l'extérieur ; il n'est plus le point de vente unique des biens.

| Bien | Vendu par |
|---|---|
| Outils | la forge (B12) |
| Vêtements | le séchoir (B11) |
| Meubles | l'atelier bois (B13) |
| Biens importés dont le bastion n'a pas l'atelier | le comptoir (B36) |
| Reliques | le chantier d'expéditions (B20) et le comptoir (B36), sur le stock public ; le comptoir des contrebandiers (B28), sur son propre stock de contrebande quand le stock public est vide |

L'argent d'une vente revient au propriétaire du bâtiment, c'est-à-dire au Conseil pour les ateliers publics.

**Point ouvert** : aucune région ne contient de reliques (R21) dans `regional_resources.json`. Les expéditions n'en rapportent donc jamais pour l'instant.

---

# Version 0.0.60 : les contrebandiers vendent tout, plus cher

- **Les contrebandiers (B28) vendent tous les biens** (outils, vêtements, meubles, reliques), **au double du prix officiel**, à partir de leur propre stock de contrebande.
- **Un habitant n'achète chez eux que si aucun vendeur officiel ne peut le servir dans le bastion**, que ce soit parce que l'atelier n'existe pas, qu'il n'y a pas de comptoir ou que le stock public est vide. Il paie alors le double.
- **Vendeurs officiels**, au prix normal :
  - l'atelier qui fabrique le bien ;
  - le chantier d'expéditions (B20) pour les reliques ;
  - le comptoir (B36) pour les biens importés.

Avant, les contrebandiers ne vendaient que quand le stock public était vide. Un bien présent en stock mais sans vendeur officiel dans le bastion ne pouvait donc être acheté nulle part.

---

# Version 0.0.61 : commerce extérieur et prix de contrebande variables

Le fichier `game/simulation/external_market.gd` est nouveau.

## Commerce extérieur (via le comptoir B36)

- **Trois bastions partenaires** : Ferrecombe, les Salines et Hautevent. Chacun vend les outils, les vêtements, les meubles et les reliques.
- **Prix** : environ 1,125 fois le prix du bastion en moyenne (un meuble à 16 j coûte en moyenne 18 j à l'extérieur). Il dérive chaque jour entre 0,90 et 1,35 fois, différemment selon le partenaire et le bien. Un bien est donc parfois moins cher chez un partenaire qu'au bastion.
- **Stock** : limité, au plus 15 à 60 unités par bien et par partenaire. Ce plafond dérive avec les ressources du partenaire. Le stock se reconstitue doucement, d'environ 1/40 du plafond par jour.
- **Importations du Conseil** : chaque semaine, il complète son stock jusqu'à 8 unités par bien. Il achète chez le partenaire le moins cher qui a du stock, **seulement si ce prix ne dépasse pas le prix du bastion**. Sinon il attend une meilleure offre, car fabriquer sur place reste plus avantageux.

## Contrebande (B28)

- **Prix de vente** : entre **1,5 et 2 fois** le prix du bastion, avec une dérive dans le temps (meuble : 24 à 32 j).
- **Coût d'achat** : la mafia achète son stock à l'extérieur à **0,75 fois** le prix du bastion (meuble : 12 j). Cet argent sort du bastion.
- **Marge** : le reste de la vente (entre 0,75 et 1,25 fois le prix du bastion) va à la mafia. Le Conseil en prélève une part par la **ponction hebdomadaire** qu'il fixe sur le bénéfice net de la mafia. L'ancienne règle du Lab, qui reversait la moitié de la marge au Conseil en cas de commerce restreint, est supprimée : la ponction joue désormais ce rôle.

Tous les prix sont des jetons entiers.

## Limites

- **Pas d'interface** : on ne peut pas encore consulter les offres des partenaires ni décider d'un achat. Le Conseil importe automatiquement selon la règle ci-dessus.
- **Périmètre limité aux biens d'aspiration** : les importations d'urgence de vivres et d'eau, les commandes industrielles (pièces, métal, carburant, bois) et les exportations gardent leurs prix fixes.

---

# Version 0.0.62 : bastions étrangers sur la carte, plafonds de stock, ponction

- **Bastions sur la carte régionale** : les trois partenaires (Ferrecombe, les Salines, Hautevent) et le bastion des Brûleurs sont placés à partir de la graine, entre 4 et 7 cases du bastion principal et à au moins 4 cases les uns des autres. Chacun est entouré d'une couronne de terrain brûlé, comme le bastion principal. Seule leur propre case est connue au départ ; la couronne reste à explorer. Leur nom s'affiche sur la carte, et le panneau de la case indique si c'est un partenaire commercial (achats par le comptoir B36) ou les Brûleurs, qui ne commercent pas. On ne peut pas y envoyer d'expédition. Les anciennes sauvegardes reçoivent ces bastions au chargement.
- **Plafonds de stock des partenaires, par bien** : outils et vêtements 10 à 40 unités, meubles 5 à 30, reliques 1 à 8.
- **Ponction** : l'argent que le Conseil verse lui-même à la mafia ou à un culte (par exemple un achat chez les contrebandiers) ne compte plus dans leur bénéfice. Le Conseil ne prélève donc jamais de ponction sur ses propres achats.
- **Déterminisme** : le compteur de réapprovisionnement des partenaires est un entier, pour qu'une partie rechargée reste identique.

---

# Version 0.0.63 : reliques dans les ruines, impôt choisi par le joueur, Lab supprimé

- **Reliques** : seules les ruines peuvent en contenir, et rarement. Chaque ruine de l'ancien monde a 35 % de chances d'en abriter 1 à 3 ; un bâtiment en ruine a 15 % de chances d'en abriter une. Elles se récupèrent par une expédition de fouille, et le rapport d'expédition affiche leur nombre exact. Les anciennes sauvegardes reçoivent leurs reliques au chargement.
- **Salaires des factions** : vérifiés, ils sont conformes au GDD. La mafia paie les employés de B28, B30, B31, B43 et B45 ; chaque culte paie ceux de son lieu (B24 à B27) ; la maison des assemblées (B23) est payée à parts égales par les quatre cultes.
- **Impôt sur le revenu** : l'impôt automatique est supprimé. Le joueur choisit le taux, de 0 à 80 %, dans l'onglet Politiques (20 % au départ). Chaque jour, un travailleur adulte gagne 0,03 point d'opinion par point d'impôt sous 20 %, et en perd autant par point au-dessus (+0,6 par jour à 0 %, −0,6 à 40 %, −1,8 à 80 %). À 20 % fixe, sur 8 parties de 50 jours sans construction, le Conseil passe d'environ 1 000 j à 400–800 j.
- **Lab Python** (`SOUPIR_Economic_Lab/`) : supprimé du projet. Il reste récupérable dans l'historique git.

---

# Version 0.0.64 : commerce par caravanes avec les bastions partenaires

Tout le commerce extérieur passe maintenant par les partenaires ou par la contrebande : biens d'aspiration, vivres et eau d'urgence, commandes industrielles et exportations.

- **Biens propres à chaque partenaire** : vivres et eau chez les trois ; outils, vêtements, meubles, métal, carburant et bois chez deux ; reliques et pièces mécaniques chez un seul. La répartition dépend de la graine.
- **Offres par cycle** : tous les 5 à 10 jours (la durée varie), chaque partenaire met en vente un lot fixe de chacun de ses biens, à un prix de 0,90 à 1,35 fois le prix du bastion. Rien n'est réapprovisionné entre deux cycles : ce qui n'est pas commandé avant le changement d'offre est perdu.
- **Confiance** (de 0 à 100, 10 au départ) : chaque caravane arrivée la fait monter (+1, plus 1 par tranche de 50 j échangés). Elle baisse les prix d'achat, jusqu'à −20 % à 100, et augmente le prix payé pour les exportations.
- **Caravanes** : un achat est payé à la commande et livré par caravane. Le trajet dure la distance moins 2 jours (2 à 5 jours). Le risque d'incident en chemin vaut 2 % par case de distance (8 à 14 %) : la moitié de la cargaison est perdue, ou toute la cargaison une fois sur trois. Si l'entrepôt est plein, la caravane attend à la porte.
- **Exportations** : les biens partent tout de suite vers le partenaire qui a la plus grande confiance, et l'argent arrive avec la caravane.
- **Commandes automatiques du Conseil** (via le comptoir B36) :
  - vivres et eau : de quoi tenir 3 jours, en comptant ce qui est déjà en route ;
  - biens d'aspiration : jusqu'à 8 unités par bien, seulement si le prix ne dépasse pas celui du bastion ;
  - commandes industrielles : comme avant, mais auprès des partenaires.
- **Interface** : la case d'un partenaire sur la carte affiche sa confiance, la durée du trajet, le risque et son offre en cours avec le jour où elle change. Le panneau Économie liste les caravanes en route.

---

# Version 0.0.65 : construction payée et démographie

## Construction (`game/simulation/construction.gd`, `game/content/construction.json`)

- **Coût** : construire coûte du bois, du métal, de la pierre et des journées de travail. Les coûts du niveau 1 reprennent les valeurs d'exemple du GDD (03 §6) ; les autres bâtiments prennent le coût de leur famille (logement, atelier, bâtiment civique, culte, pègre). Le niveau 2 coûte 2 fois le niveau 1, et le niveau 3 coûte 3,5 fois. Exemple : forge N1 = 25 bois, 30 métal, 35 pierre, 30 journées de travail.
- **Chantier** : les matériaux sont pris dans les stocks publics à l'ouverture du chantier. Le bâtiment apparaît sur sa parcelle mais reste fermé, sans embaucher. Chaque jour, jusqu'à 6 chômeurs adultes en bonne santé y travaillent ; le Conseil paie à chacun un salaire d'ouvrier (7 j, imposé comme les autres). La durée dépend donc de l'équipe : 30 journées de travail = 5 jours à 6 ouvriers. Sans chômeurs, le chantier n'avance pas.
- **Stock de départ** : 120 bois, 80 métal et 100 pierre (contre 30, 30 et 0 avant), de quoi lancer 2 ou 3 premiers bâtiments.
- **Mode debug** : la construction y reste gratuite et immédiate. Les projets des organisations et le projet automatique de comptoir gardent leurs propres règles.
- **Interface** : le catalogue affiche le coût. Un manque de matériaux est signalé. La fiche d'un bâtiment en chantier indique l'avancement et le nombre d'ouvriers de la veille.

## Démographie (1 an = 30 jours)

- **Âge** : chaque habitant a un jour d'anniversaire dans l'année de 30 jours. À 12 ans, un enfant devient apprenti ; à 18 ans, il cherche du travail.
- **Mort de vieillesse** : à partir de 60 ans, chaque anniversaire comporte un risque de mourir de vieillesse de 2 % par année au-dessus de 55 (10 % à 60 ans, 30 % à 70, 50 % à 80, 90 % au plus). Son argent disparaît avec lui.
- **Naissances** : un foyer qui compte une femme de 18 à 42 ans et un homme adulte, tous deux présents et bien nourris, peut avoir un enfant. La chance est de 1 % par jour (environ 26 % par an), avec au plus une naissance par an et par foyer, et seulement s'il reste un lit libre dans le bastion. Le nouveau-né a deux parents et pas d'argent.
- **Genre** : il est déduit du prénom pour les habitants existants. Un nouveau-né reçoit un prénom qui correspond à son genre.
- **Ancien test** : « aucun mort en 30 jours » ne compte plus que les morts de faim ou de soif.

---

# Version 0.0.66 : les Brûleurs

Règles détaillées dans `REGLES_EN_VIGUEUR.md` §11. Fichier : `game/simulation/burners.gd`.

- **Visites** : la première arrive entre le jour 20 et le jour 30, puis une tous les 20 à 40 jours. Les Brûleurs apportent des dons (rations, carburant, vêtements, outils), dans la limite de la place en entrepôt.
- **Tribut** : ils exigent des enfants, des adultes et des vivres et du métal. Le Conseil a 3 jours pour livrer ou refuser, dans l'onglet Politiques ; sans réponse, c'est un refus.
- **Relation** : un tribut complet donne +15, un tribut incomplet −15, un refus −30.
- **Assaut** : en dessous de 15 de relation, la visite suivante est un assaut. La défense (gardes, tours, porte, caserne, enceinte) est comparée à la force des Brûleurs. L'assaut est repoussé, tenu avec des morts et un pillage, ou le bastion est submergé et la partie est perdue.
- **Tests** : 84 vérifications dans `economy_loop_smoke`. La suite complète passe.

---

# Version 0.0.67 : immigration libre, achats vitaux débloqués

Mesure sur 8 parties de 120 jours (départ à 50 habitants) : le bastion s'effondrait après le jour 70 sans que le joueur puisse rien y faire.
- **Usure** : les bâtiments perdent 1 point d'état par jour ; seul l'atelier B15 les entretient.
- **Chantier bloqué** : construire l'atelier demandait des chômeurs. Il n'y en avait aucun, car l'immigration exigeait un lit libre (50 lits pour 50 habitants) et 3 jours de vivres en stock (jamais atteints).
- **Achats vitaux bloqués** : le Conseil ne commandait vivres, eau et pièces qu'au-delà d'une réserve de 7 jours de salaires essentiels (environ 2 040 j), plus grande que tout son trésor. Il ne commandait donc jamais rien.

Changements :
- **Immigration** : les deux conditions sont retirées (décision du créateur). Les arrivants sans lit sont sans-abri.
- **Réserve du Conseil** : un jour de salaires essentiels pour les vivres, l'eau et les pièces d'entretien, trois jours pour les autres fournitures.

Résultat, avec un joueur scripté qui lance l'atelier B15 au jour 1 :
- **Chantier** : l'atelier est fini entre le jour 13 et le jour 19.
- **Immigration** : la population double en 45 à 60 jours, alors que la production de vivres reste dimensionnée pour 50 habitants. Des famines en vagues suivent. Le contrôle par le relais B41 reste à implémenter.
- **Usure** : l'état moyen des bâtiments baisse encore, car le Conseil, appauvri par les importations de vivres, manque souvent d'argent pour les pièces.

---

# Version 0.0.68 : immigration ralentie

- **Immigration** : 0 ou 1 adulte par jour au lieu de 0 à 3 (décision du créateur), pour laisser au Conseil le temps de s'adapter. La population passe de 50 à environ 55-65 habitants en 45 jours, au lieu d'environ 100.
- **Ce que montre la mesure** (le joueur scripté construit l'atelier B15 au jour 1) : la partie s'effondre encore entre le jour 45 et le jour 120. *(Correction en 0.0.69 : j'avais comparé à tort les importations aux salaires. Les salaires tournent en boucle, alors que les importations sortent du bastion pour de bon ; ce sont elles qui vident le Conseil.)* La cause est que l'argent s'accumule chez les habitants : ils détiennent 455 j au jour 5 et 1 168 j au jour 45, pendant que le Conseil passe de 1 114 j à 124 j après la paie et que la masse salariale monte de 355 à 621 j par jour. Un habitant gagne environ 10 j par jour et n'en dépense qu'environ 5. Le trésor est donc vide à la clôture du jour. Les salariés non essentiels et l'aide de subsistance ne reçoivent plus rien, et ces habitants meurent de faim alors que les stocks sont pleins. Le levier pour rééquilibrer la boucle reste à choisir.

---

# Version 0.0.69 : importations de vivres réservées aux urgences, chantiers sans embauche

Mesure sur 70 jours sans construction (graine 711) : le Conseil verse 29 951 j et en récupère 28 995 j. Les salaires tournent bien en boucle avec les habitants. Le déficit de 956 j correspond aux sorties vers l'extérieur : 602 j d'importations de vivres et 407 j de biens. Une fois ce fonds de roulement vidé, le Conseil ne peut plus payer toute la paie du soir, et les salariés non payés meurent de faim alors que les stocks sont pleins.

Changements :
- **Importations de vivres** : le Conseil ne commande plus que de quoi remonter le stock à **1 jour** de consommation (8 quarts de portion et 3 L d'eau par habitant), au lieu de 3 jours. La production de départ couvre tout juste les besoins, donc le stock restait toujours sous 3 jours et le Conseil importait en continu. Nourrir une ville qui grandit relève maintenant du joueur (élevages, expéditions).
- **Chantiers** : un bâtiment en chantier n'embauche plus son personnel. Avant, l'embauche était lancée avant que le bâtiment soit marqué comme chantier, et elle pouvait prendre les chômeurs qui devaient le construire. Le personnel embauché sur un chantier dans une ancienne sauvegarde est libéré au chargement.

Résultat sur 70 jours sans construction (graine 711) : 5 morts au lieu de 33, et 0 j d'importations de vivres au lieu de 602 j.

Ce que montre un joueur actif scripté (atelier B15, comptoir, forge, atelier bois, séchoir, logement ; expéditions de récolte et de fouille), graines 711 et 712, sur 120 jours :
- **Chantiers lents** : seuls 1 ou 2 bâtiments sont finis en 120 jours. Les immigrants (environ 1 tous les 2 jours) prennent les postes vacants des bâtiments existants, puis ceux des bâtiments neufs, et les chômeurs restants partent en expédition. Il ne reste presque jamais de bras pour les chantiers.
- **Expéditions** : elles rapportent bois, pierre et métal, et environ 1 000 j de l'extérieur en 120 jours.
- **Argent bloqué chez les habitants** : ils détiennent jusqu'à 2 000 j, faute de biens à acheter, pendant que le Conseil reste entre 150 et 250 j. Les morts par manque de paie reprennent après le jour 50.
- **Pièces d'entretien** : l'état des bâtiments remonte après la construction de l'atelier B15, puis rebaisse quand les pièces manquent.

---

# Version 0.0.70 : ouvriers prêtés aux chantiers, immigration 0 à 3 par jour

Changements (décisions du créateur) :
- **Immigration** : de nouveau 0 à 3 adultes par jour, pour donner de la main-d'œuvre.
- **Ouvriers prêtés** : dans le panneau d'un chantier, le joueur choisit combien d'ouvriers il y prête (0 à 6). Ils sont pris d'abord dans les postes non vitaux, puis dans les bâtiments les mieux pourvus ; les employés des cultes et de la mafia ne sont pas pris. Ils gardent leur poste et leur salaire, passent leurs heures de travail sur le chantier (leur atelier produit moins pendant ce temps), ne partent pas en expédition, et reprennent leur poste à la fin du chantier. Le Conseil ne leur verse pas de salaire de chantier en plus.
- **Tests** : 7 vérifications de plus dans `economy_loop_smoke` (91 en tout).

Mesure avec un joueur actif scripté (6 ouvriers prêtés à chaque chantier, expéditions), graines 711 à 714, 120 jours :
- **Chantiers** : l'atelier B15 est fini au jour 5 (au lieu de 24 à 44), le comptoir vers le jour 9, puis l'eau entre les jours 13 et 33. Ensuite les chantiers s'arrêtent faute de métal : les cases connues autour du bastion n'en contiennent pas.
- **Avec des matériaux donnés** (test) : forge, atelier bois, séchoir et atelier artistique sont finis avant le jour 26. Les habitants achètent alors outils et meubles, mais les ateliers ne tournent qu'à 7 à 12 % de leur capacité, faute de personnel, et l'atelier artistique ne reçoit personne.
- **Argent** : il continue de s'accumuler chez les habitants (1 200 à 3 200 j), pendant que le Conseil reste entre 100 et 400 j pour une paie d'environ 700 j par jour. Au jour 60 (graine 711), 20 habitants gardent chacun plus de 35 j, et 16 ont 0 j, surtout des travailleurs de l'eau et des vivres non payés. Les morts par manque de paie reprennent après le jour 50.

---

# Version 0.0.71 : aspirations tirées au départ et après réussite, œuvres de l'atelier artistique

Diagnostic de la version 0.0.70 :
- **Ateliers « à 7–12 % »** : erreur de mesure. Le chiffre lu ne portait que sur la dernière heure (12,5 % au plus). L'atelier bois tournait normalement ; la forge était vide parce que le joueur scripté avait prêté ses forgerons au chantier suivant.
- **Atelier artistique sans visiteurs payants** : ses places de service n'existaient que pendant les heures de travail des artistes, et les aspirations étaient tirées au coucher, quand aucun artiste ne travaillait. La culture était donc toujours jugée indisponible.

Changements (décisions du créateur) :
- **Aspirations** : tirées au début de la partie, après chaque réussite, et changées quand elles sont payables mais introuvables. Le cycle se joue pendant le temps libre, plus au coucher. Au plus 3 aspirations introuvables par jour.
- **Atelier artistique** : les artistes produisent des œuvres dont la qualité moyenne du jour remplace celle de la veille à 17 h. La visite se fait à toute heure, et son prix (1 à 5 j) dépend de la qualité. Les promenades gratuites à l'atelier sont supprimées.

Ajustements de ma part :
- **Places de service par jour** : soins, bar, tripot et comptoirs accumulent leurs places pendant la journée, jusqu'à minuit, au lieu de les perdre à chaque heure.
- **Une expérience par jour** : repas premium, sortie, culture, bar, casino, soins, cadeau et don, une fois par jour chacun. Sans cette limite, le cycle relancé après chaque réussite faisait racheter les mêmes expériences toute la journée.
- **Repas premium** : seulement si le bastion garde un jour de vivres pour tous.
- **Panneau de l'atelier artistique** : il affiche la qualité des œuvres, le jour de leur création et le prix de la visite.

Mesure (graines 711 et 712, 20 jours, atelier artistique construit avec 5 artistes) : 84 à 96 visites payantes, le matin avant le travail (7 h–8 h) et le soir (18 h–22 h). La qualité passe de 0,60 à 0,80–0,84 à mesure que les artistes apprennent, et le prix de 1 à 2 j. En 30 jours sans construction (graine 712), aucun mort de faim ou de soif.

---

# Version 0.0.72 : plus de limite d'une expérience par jour

- **Décision du créateur** : un habitant peut refaire la même expérience (repas premium, sortie, culture, bar, casino, soins, cadeau, don) plusieurs fois dans la journée. La limite d'une fois par jour ajoutée en 0.0.71 est retirée ; l'argent reste la seule limite.
- **Repas premium** : la condition d'un jour de vivres en stock est confirmée.
- Mesure (graine 712, 30 jours sans construction) : aucun mort de faim ou de soif ; Conseil à 706 j au jour 30.

---

# Version 0.0.73 : emplois du temps par métier

Avant, tous les habitants (sauf les clercs des cultes) travaillaient de 9 h à 16 h, en même temps que les clients des services : le bar ou les comptoirs servaient le soir sans personnel.

- Nouveau fichier `game/content/schedules.json` : par métier, une ou plusieurs variantes avec sommeil, plages de travail et heures de repas. Les variantes sont décalées pour étaler les pauses.
- `agents.plan` suit cet emploi du temps : travail pendant les plages, sommeil, puis repas à la première heure libre après chaque heure de repas, soins si santé < 60, visites.
- L'ancien roulement 3×8 des clercs est remplacé par l'horaire « faith ».
- Les places de service retombent à 0 dès qu'aucun employé n'est présent (elles s'accumulaient jusqu'à minuit depuis 0.0.71).
- Les visites payantes (bar, tripot, maison close, sanctuaires) ne sont plus limitées à 17 h–21 h : elles se font à toute heure libre où le lieu est servi.
- Mairie, chantier d'expéditions et boutiques : entre 8 h et 18 h.
- Vérification : chaque variante a au moins une heure libre pendant l'ouverture de chaque service.
- Opinion d'aspiration arrondie au centième à chaque baisse : une erreur d'arrondi (48,5999… contre 48,6) faisait diverger une partie rechargée.

---

# Version 0.0.74 : 8 h de sommeil, 8 h de travail, 8 h libres

- Tous les horaires de `game/content/schedules.json` sont refaits sur cette règle. En 0.0.73, le barman travaillait 11 h et le prêtre 10 h, et les sommeils allaient de 7 à 8 h.
- Le bar, le tripot et la maison close servent de 13 h à 2 h du matin (avec une coupure de 16 h à 18 h), les sanctuaires de 7 h à 22 h, le dispensaire de 6 h à 23 h, les comptoirs de 10 h à 21 h.
- Nouveau contrôle dans `economy_loop_smoke` : chaque variante fait exactement 8 h de sommeil et 8 h de travail sans chevauchement, et garde une heure libre pendant l'ouverture de chaque service.

---

# Version 0.0.75 : pas d'aspiration pour son propre lieu de travail

- `Aspirations.OWN_SERVICE` : bar (B31), tripot (B30), atelier artistique (B32), dispensaire (B17), sortie au restaurant (B10), dons aux sanctuaires (B23–B27). Ces aspirations sont retirées du tirage d'un employé du lieu, sans compter d'échec ; un rêve en cours pour son nouveau lieu de travail est abandonné.
- Visites payantes (`economy.visit_plan`) : jamais vers son propre lieu de travail.
- Les collègues d'un même lieu de service alternent entre les variantes d'horaire (avant : selon leur numéro, donc deux barmen pouvaient avoir le même horaire et laisser le bar fermé pendant leur pause commune).
- 3 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.76 : retour sur l'exclusion du propre lieu de travail

- Décision 2026-12-11 : un employé peut de nouveau aspirer au service de son propre établissement et y faire une visite payante, pendant ses pauses, servi par l'autre équipe. `Aspirations.OWN_SERVICE` et l'exclusion dans `economy.visit_plan` sont retirés.
- L'alternance des variantes d'horaire entre collègues d'un même lieu de service (0.0.75) est conservée : c'est elle qui fait servir l'autre équipe pendant la pause.
- Test : deux barmen d'un même bar ont des horaires différents, et l'un a une pause pendant que l'autre sert.

---

# Version 0.0.77 : plus d'épargne, poids selon les bâtiments existants

- L'aspiration « reserve » (épargne) est supprimée : elle n'était jamais réalisable et comptait comme un essai raté (décision : pas d'argent mis de côté volontairement). Le trait « peureux », qui la favorisait, pousse vers les soins. Un rêve « reserve » d'une ancienne sauvegarde est effacé.
- `Aspirations.VENUES` / `MISSING_WEIGHT` : une aspiration dont l'établissement n'existe pas est tirée avec un poids ×0,1 ; poids normal dès que le bâtiment est construit (chantier terminé).
- Constat qui a motivé ces changements (graine 714, jour 60) : les 10 habitants les plus riches épuisaient leurs 3 essais du jour avant midi, surtout sur « reserve », bar, tripot, dons (ni mafia ni culte), relique, meubles et outils (stocks vides).
- 4 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.78 : production de vêtements ×4

- Séchoir (B11), recette « chasse » : 2 vêtements par jour au niveau 1 (avant 0,5), 4 au niveau 2 (avant 1), 6,7 au niveau 3 (avant 1,7). Avant, il en fallait 1,1 par jour rien que pour l'usure de 100 adultes. Le supplément en cuir est inchangé (le cuir se trouve en plaine et en forêt par expédition).

---

# Version 0.0.79 : amélioration des bâtiments et relais des Passeurs

- **Constat** : le bastion n'a que 16 parcelles, dont 8 occupées au départ. Après 8 constructions, plus aucune place ; sans amélioration ni contrôle de l'immigration, la population dépassait ce que le bastion pouvait nourrir et loger.
- `Simulation.command_upgrade(id)` et `Construction.upgrade_cost` / `can_upgrade` / `works` : travaux d'amélioration (`building.upgrade`) payés à la différence de coût entre les niveaux ; le bâtiment reste ouvert à son niveau actuel ; ouvriers prêtés et chômeurs y travaillent comme sur un chantier ; passage au niveau supérieur à la fin, puis embauche.
- Effectifs des niveaux 2 et 3 réduits dans `catalog.json` (41 postes) et `production.json` (80 effectifs) : niveau 1 × 4/3 et × 5/3 au lieu d'environ × 2 et × 3 ; capacités de production inchangées. Exception : porte (B04), caserne (B21) et tours (B22) gardent 5/8/12 gardes, chaque garde comptant dans la défense.
- Relais des Passeurs (B41) : `Simulation.command_immigration_quota(0..3)` une fois le relais construit ; sans relais, 0 à 3 arrivées par jour comme avant.
- Interface : panneau d'un bâtiment, bouton « Améliorer » avec le coût et suivi des travaux ; panneau du relais, quota d'arrivées.
- 17 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.80 : émigration organisée par le relais des Passeurs

- `Simulation.command_emigration(open)`, possible seulement avec le relais (B41) construit : chaque jour, 0 à 2 adultes de satisfaction inférieure à 50 partent, les plus mécontents d'abord (`agents.MAX_EMIGRANTS`, `EMIGRATION_THRESHOLD`). Fermée par défaut.
- Le départ suit la même règle que l'émigration spontanée (`agents.emigrate`) : l'argent part vers l'extérieur, la personne reste dans l'historique.
- Interface : case « Émigration organisée » dans le panneau du relais.
- 7 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.81 : le dernier parent emmène les enfants

- `agents.emigrate` renvoie tous les partants : quand le dernier adulte d'un foyer part (émigration spontanée ou organisée), les enfants du foyer présents au bastion partent avec lui. Tant qu'un adulte reste, les enfants restent.
- Le compte « 0 à 2 départs par jour » de l'émigration organisée porte sur les adultes ; les enfants emmenés s'y ajoutent.
- 3 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.82 : l'enfant en expédition suit sa famille au retour

- Quand le dernier adulte d'un foyer émigre, un enfant du foyer parti en expédition (récolte de rondes) est marqué `follow_family` ; à son retour, il reçoit sa paie puis quitte le bastion (`agents.leave`), avec un fait « emigration » au journal.
- 4 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.83 : postes vacants et mutation d'employés

- **Constat** : avec l'immigration fermée, les bâtiments construits après le départ (atelier B15, forge, nouvelles fermes) restaient sans un seul employé toute la partie, car tous les adultes de départ ont déjà un poste.
- `agents.vacancies` / `vacant_total` ; affichage des postes vacants dans le panneau du bâtiment et des postes vacants et chômeurs dans le panneau de l'économie.
- `Simulation.command_transfer(from, to, count)` / `agents.transfer` : mutation d'employés entre bâtiments du Conseil, les moins expérimentés d'abord, dans la limite des postes vacants ; contrôle « Muter des employés ici » dans le panneau du bâtiment.
- 6 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.84 : réserves d'eau et de vivres en jours

- **Constat** : avec une immigration soutenue, la population doublait en 40 jours et l'eau tombait à 0 sans que rien n'avertisse le joueur.
- `Simulation.supply_report()` : jours de réserve d'eau et de vivres (brut + cuisiné), production et consommation de la veille, besoin quotidien.
- Barre du haut : jours de réserve à côté des portions et de l'eau, en rouge sous 5 jours. Panneau de l'économie : bilan détaillé et avertissements quand la production ne couvre pas le besoin.
- 3 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.85 : défrichage des friches dans les murs

- **Constat** : les 16 parcelles du bastion sont pleines vers le jour 25-30 ; il ne restait qu'à améliorer.
- Nouveau module `simulation/clearing.gd` : friches tirées au hasard (graine) dans le terrain libre des murs, le long d'une rue reliée à la porte ; 3 à 5 parcelles par friche ; travail, rendement en bois, pierre ou métal.
- `Simulation.command_clear_land()` ; le défrichage est un chantier (`state.clearing`) traité par `Construction.daily` avec les mêmes règles d'équipe (`Construction.staff_site`), ouvriers prêtés compris (`command_site_crew("clearing", n)`).
- Interface : section « Agrandir le bastion » dans l'onglet Bâtiments (friches restantes, avancement, ouvriers prêtés).
- 11 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.86 : événements, Conseil, collecte de Rondes, arrivée de la mafia et des cultes

- Nouveau module `simulation/events.gd` et catalogue `content/events.json` : un événement tous les 3 à 6 jours, 11 événements, pause du jeu, réponse du Conseil après 5 jours.
- Conseil de 6 conseillers abstraits (orientation et deux traits tirés au hasard), avis motivés, choix majoritaire, confiance envers le dirigeant.
- Bâtiments des cultes et de la mafia réservés aux événements ; la mafia arrive par les propositions d'un notable, les cultes par la demande d'une maison des assemblées (promesse à 20 jours).
- Nouvelle mission « Collecte de Rondes » : jeunes de l'âge minimum (politique, 7 par défaut) à 19 ans, risque qui croît avec l'âge.
- Fenêtre de décision et section « Le Conseil » dans l'onglet Politiques.
- 19 contrôles de plus dans `economy_loop_smoke`.

---

# Version 0.0.87 : réponse immédiate et nouveaux événements

- Un événement doit être tranché à son arrivée : plus de décision du Conseil au bout de 5 jours ; le temps ne reprend pas tant qu'il attend.
- Retrait des « insectes malades ».
- 8 nouveaux événements : rescapés d'un bastion détruit, carte d'une ville abandonnée, escroquerie, Ignifères dans la forge (et joueur de flûte), petite bête (une par partie), ultimatum des habitants, fantômes (Verriers), chasse aux Voilards.
- Résultat de certains choix affiché après la décision ; notice différée pour l'escroquerie.

---

# Version 0.0.88 : lois de société

- État `laws` : prostitution, cultes, pègre, arrivants d'autres origines, cendrine (plus l'âge de la coupe des Rondes).
- 5 événements qui fixent ces lois : la maison de passe, querelle de croyants, protection, la peur de l'autre, la cendrine.
- Effets quotidiens : lieux fermés par la loi, commerce de la cendrine (argent, soutien, santé), arrivants réduits de 40 % si refoulés.
- Lois listées dans l'onglet Politiques.

---

# Version 0.0.89 : retour au canon de SOUPIR

- La « cendrine » inventée devient l'**eau de mycélium** des romans : pressée des bandes de mycélium, soin et drogue à la fois ; dose à 2 j tous les deux jours.
- Rumeur de « la peur de l'autre » : plus de « Terres Basses » ni de « Mort Blanche dans le sang » ; la crainte porte sur la contamination ramenée dans les habits, croyance fausse dans les romans.
- Ignifères (s'agrippent aux vêtements et aux chairs, avancent par à-coups) et Verriers (hybrides collés aux parois) décrits comme dans SOUPIR III ; noms anglais conformes au registre de The Bastion (Ignifères, Verriers).

---

# Version 0.0.90 : tribut, coupe des Rondes et événements du canon

- Coupe des Rondes : à partir de 10 ans (SOUPIR I) ; l'option « moins de 10 ans » disparaît, les anciennes parties passent à 10 ans.
- Tribut des Brûleurs : enfants de 8 à 15 ans pour leurs Rondes, jeunes femmes de 16 à 25 ans, parfois un jeune homme, et un adulte de 40 ans ou plus pour accompagner les enfants (The Bastion, SOUPIR III).
- Canon : les « fantômes » sont des lueurs au fond d'une grotte ; l'eau de mycélium est la version des bastions (plaques des caves, remède officiel, dépendance et docilité, manque à l'interdiction) ; « la peur de l'autre » propose une quarantaine pour tous à la porte.
- 13 nouveaux événements tirés des romans et de The Bastion (36 au total).

---

# Version 0.0.91 : orientation de la société

- Six axes cachés (pouvoir, armée, foi, égalité, genre, marché), poussés par chaque choix d'événement (`content/society.json`, `simulation/society.gd`).
- Douze identités (dictature, république, militaire, civil, théocratie, laïc, ségrégation, égalitaire, patriarcat, matriarcat, marché libre, économie contrôlée) : gagnées à 60, perdues sous 40, effets hebdomadaires, annoncées et listées dans l'onglet Politiques.
- 14 incidents tirés de The Bastion et 12 événements propres aux identités (`simulation/events_politics.gd`) : 62 événements au total.
- Les conseillers peuvent être remplacés (élection, coup de la garde, femmes ou hommes au Conseil, dénonciation).
- Arrivées réduites par les lois et les identités : fraction tirée au hasard au lieu d'être arrondie à zéro.
- Un message différé passe maintenant après le résultat d'un choix, au lieu d'être effacé avec lui.

---

# Version 0.0.92 : culture, plaisir et propriété

- Trois axes cachés de plus : savoir (obscurantisme ↔ culture), plaisir (ascétisme ↔ hédonisme), propriété (communautaire ↔ capitalisme) ; 18 identités en tout.
- Six nouveaux événements (école, livres de l'Avant-Monde, soir de fête, prêcheur du jeûne, cuisines communes, atelier à vendre) et six événements d'identité (salle de lecture, bûcher, nuits d'excès, zélotes, ceux qui ne travaillent plus, grève) : 74 événements.
- Les choix existants poussent aussi ces trois axes (enquêter, financer un artiste, tolérer la drogue, plafonner les prêts…).
- Un atelier vendu à un habitant lui rapporte 2 j par semaine et revient au Conseil à sa mort ou à son départ.

---

# Version 0.0.93 : capitalisme et quartiers hauts

- Le capitalisme profite chaque semaine aux habitants des logements aisés (+2), et non plus aux habitants à 20 j ou plus, dont la liste change sans cesse.

---

# Version 0.0.94 : les quatre cultes dans les événements

- Les événements religieux sont rattachés au culte dont la doctrine les justifie : bol commun et zélotes (Cercle), fouille contre les « serviteurs du champignon » (Dernière Flamme contre la Racine et le Cercle), bûcher des livres défendu par les Témoins de la Cendre, doux sommeil pendant le rassemblement d'un culte nommé.
- Un événement propre à chaque culte : la Matrice (Cercle), les noms des absents (Témoins de la Cendre), le Bourdon se resserre (Auditeurs du Bourdon), le combustible sacré (Dernière Flamme). 78 événements.

---

# Version 0.0.95 : le Bourdon, les Crocheuses et le signal

- Attaques de Crocheuses (repoussées, tenues, ou bastion décimé sans fin de partie) ; une Matrice qui éclate en déclenche une.
- Le Bourdon se tait, ralentit (coupe deux fois moins risquée pendant 10 jours) ou s'emballe (coupe deux fois plus risquée, attaque possible ; les Auditeurs peuvent fredonner accordés à lui).
- Le signal d'un bastion lointain : envoyer des marchandises, avec une chance sur deux d'être remboursé trois fois, plus tard. 82 événements.

---

# Version 0.0.96 : son et musique

- 58 sons et musiques de The Bastion : musique selon l'état du bastion, Bourdon en fond (silence, emballement, ralentissement), vent de cendre, ambiance du bâtiment sélectionné, effets pour les événements, décisions, constructions, expéditions et sauvegardes.
- Volumes réglables (musique, ambiances, effets) dans les options et le panneau de partie ; crédits complets dans le jeu et dans `docs/CREDITS_AUDIO.md`.

---

# Version 0.0.97 — interfaces de gestion

- Nouveau bandeau des ressources et alertes cliquables. La navigation Bastion, Plan et Région conserve les vues existantes.
- Panneaux de gestion, population, construction, économie, politiques, journal et expéditions restructurés avec des sous-sections, des registres sélectionnables et des commandes contextuelles.
- Modales pour les décisions, les avis du Conseil, le stockage, les confirmations et la fin de partie. Les commandes utilisent les opérations existantes de la simulation et les sauvegardes gardent leur format.
- Vérification de l’interface dans `management_ui_smoke`, notamment les réserves, l’allocation de l’entrepôt et la confirmation des événements.

---

# Version 0.0.98 — finition des parcours de gestion

- Les fiches de bâtiment affichent le niveau, l’état et l’occupation en tête. L’onglet Fonctionnement donne accès aux commandes, et l’onglet Rapport présente la production et les comptes.
- Les engagements rassemblent les échéances et les chantiers actifs. Les liens depuis les engagements et le Journal ouvrent la fiche ou l’écran concerné.
- Le registre du Conseil affiche les orientations et la confiance. La consultation présente le décompte des voix, le choix qui sera appliqué si le joueur délègue et le motif complet du conseiller sélectionné.
- Les diagnostics disposent de vues pour la simulation, les stocks, les transactions et le rendu. Le contrôle des invariants affiche son résultat dans le même panneau.

---

# Version 0.0.99 : écrans réinitialisés à chaque partie

- Une nouvelle partie ou une partie chargée s’ouvre sur la vue du bastion, tous les panneaux fermés (gestion, paramètres, confirmations) et chaque écran de gestion revenu à sa première section.

---

# Version 0.0.100 — échelle du point d’eau

- Les trois niveaux du point d’eau (B06) sont réduits à la même échelle. Le niveau 3 atteint la hauteur des logements populaires (B02) de niveau 3, mesurée depuis l’ancrage au sol.

---

# Version 0.0.101 — hongrois et espagnol

- Sélecteur de langue dans les options du menu principal et de la partie. Le choix est mémorisé sur l’appareil.
- Catalogues hongrois et espagnol pour les interfaces, les événements et les données de jeu, avec reprise des traductions existantes dans les archives.

---

# Version 0.0.102 — la révolution

- **La colère du peuple** (0 à 100) monte avec les mécontents, la faim, les promesses rompues et la répression, et baisse avec les fidèles. Elle franchit quatre paliers, chacun avec sa décision : murmures, grèves (les mécontents cessent le travail), émeutes (bâtiments abîmés, vivres volées, blessés), insurrection.
- **Les complots** : la garde, la pègre, un culte ou les quartiers bas d’un bastion ségrégué peuvent préparer un coup. Le dirigeant n’en est averti que s’il lui reste un garde fidèle.
- **Le combat** : seuls les soldats fidèles défendent le pouvoir ; les soldats déloyaux rejoignent les insurgés ; les habitants fidèles aident, beaucoup plus faiblement. Si la défense cède, la partie est perdue et le récit nomme ceux qui ont pris le pouvoir. L’abdication met aussi fin à la partie.
- Le climat social s’affiche dans l’onglet Politiques.

---

# Version 0.0.103 — l’écran de commerce

- **Acheter aux partenaires** : choisir un bastion, un bien de son offre et un nombre de lots ; le prix, le trajet et le risque s’affichent avant de commander.
- **Vendre aux partenaires** : vivres brutes, matériaux, outils, vêtements, meubles et reliques, au partenaire choisi ; l’argent arrive avec la caravane.
- **Acheter aux contrebandiers** : n’importe quel bien, livré tout de suite, 1,5 à 2 fois plus cher, si leur comptoir existe.
- **Commerce automatique réglable** : vivres et eau d’urgence, biens d’atelier, fournitures industrielles et exportation des surplus peuvent chacun être coupés.

---

# Version 0.0.104 — l’armée et le combat

- **Soldats** : la force de chaque soldat dépend de son entraînement, de son arme et de son armure, tirées de l’armurerie de la forge. Recrutement immédiat depuis les chômeurs et les emplois publics non vitaux.
- **Milice** : ordre donné à l’avance ; en cas d’attaque, tous les adultes valides montent aux murs, avec une force bien moindre que les soldats, et les ateliers s’arrêtent ce jour-là.
- **Bataille en trois phases**, avec un rapport : les murs émoussent l’attaque, puis la mêlée, puis le bilan (morts, dégâts à la porte et à l’enceinte, armes perdues). Elle sert contre les Brûleurs et les Crocheuses ; dans une révolution, les soldats pèsent selon leur force.
- Nouvelle page Politiques → Armée.
- **Départ** : le bastion commence avec sa porte (B04) et au moins 4 gardes.
- **Corrigé** : les gardes ne sont plus prêtés aux chantiers.

---

# Version 0.0.105 — plus de parcelle réservée pour les factions

- Une proposition ou une demande de faction n’arrive que s’il existe une parcelle libre. À la fin du chantier, l’établissement prend n’importe quelle parcelle encore libre ; s’il n’y en a plus, il attend qu’une se libère. Avant, la parcelle était choisie dès la proposition, et le projet échouait si elle était prise entre-temps.

---

# Version 0.0.106 — l’agrandissement au-delà des murs

- **Carte** : une nouvelle partie se joue sur 29 × 29 cases, la ville au centre, entourée d’une couronne de forêt brûlée.
- **Agrandir** : quand il ne reste plus de friche dans les murs, on défriche une bande de forêt contre le mur (surtout du bois), puis on bâtit une nouvelle enceinte (pierre, bois, métal et journées de travail). L’ancien mur devient une rue, et la bande ouvre 3 à 5 parcelles. Deux à trois agrandissements possibles selon la carte.
- Les anciennes parties gardent leur carte de 21 × 21.
- **Essai de la version web** : `tester_web.bat` lance le jeu exporté dans le navigateur (ouvrir `index.html` directement affiche « Failed to fetch »).

---

# Version 0.0.107 — la lettre de bienvenue

- **Pas de tutoriel** : une nouvelle partie s'ouvre sur une lettre du doyen du Conseil, le conseiller le plus âgé. Il accueille le dirigeant au lendemain de la fête, évoque l'organisation du bastion et les Brûleurs, et propose trois réponses : lire les rapports (ouvre Gestion), faire entrer les conseillers (ouvre Politiques → Conseil) ou aller d'abord voir le bastion.
- La lettre n'a aucun effet, ne passe pas par le vote du Conseil et ne pousse aucun axe de la société. Elle survit à une sauvegarde. Pas de lettre en mode débogage.
- **Documentation** : feuille de route remise à jour (elle s'arrêtait à la 0.0.66) ; nouveau `BRIEF_INTERFACE_CHATGPT.md`, qui décrit les écrans et la direction artistique pour la refonte graphique.
- Tests : le test du profil du dirigeant vérifie la lettre (doyen, trois choix, texte complet, sauvegarde, absence en débogage) ; le test de l'interface vérifie qu'elle s'affiche et mène aux rapports. Suite complète verte.

---

# Version 0.0.108 — la lettre parle directement au joueur

- La lettre de bienvenue n'est plus signée : un jeune homme du Conseil, sans nom, s'adresse directement au dirigeant, comme un conseiller qui parle au joueur. Elle n'est plus attribuée au doyen, et les accords sont au masculin.

---

# Version 0.0.109 — choix d’événement toujours visibles

- Les choix sont affichés sous la lettre dès l’ouverture. Seul le texte sur papier défile. Les choix et la confirmation restent en place pendant la lecture.

---

# Version 0.0.110 — habillage des écrans

- Les menus, la création de partie, les archives et les fenêtres de jeu utilisent le même kit brun et bronze. Les lettres utilisent un papier clair et l’action principale se distingue par un bouton ambré.
- Les registres alternent des teintes discrètes, signalent la sélection et alignent les colonnes chiffrées à droite. La fenêtre de gestion est centrée au-dessus de la navigation.
- Le bandeau des réserves, les registres et plusieurs commandes utilisent de nouveaux pictogrammes. Le niveau d’alerte des réserves apparaît directement sur les valeurs et le défrichage en cours dispose d’une jauge.

---

# Version 0.0.111 — cour des expéditions industrielle

- Les trois visuels de la cour des expéditions (B20) adoptent des tôles récupérées, une jeep puis des camions militaires. La cendre couvre les toits et les cours. Les sprites gardent leur cadrage, leur échelle et leurs ancrages d’origine.

---

# Version 0.0.112 — essai de sol cendré et logements B02

- La texture du sol du bastion reprend la teinte et le grain de la cendre du B20. Les chemins montrent deux ornières avec des empreintes de pneus, composées sur le tracé existant au chargement du sol.
- Les trois visuels des logements populaires (B02) adoptent les mêmes matériaux patinés et la même finesse que le B20. Les volumes, l’orientation et les ancrages de la famille sont conservés.

---

# Version 0.0.113 — cendre et empreintes au zoom rapproché

- Les trois niveaux du B02 portent des dépôts de cendre sur les toits, toiles et rebords, ainsi que sur les marches et paliers exposés.
- Le sol du bastion reçoit une texture de détail calibrée sur la cour du B20. Les traces de pneus disposent de leur propre couche à trois pixels par unité du monde et dessinent des empreintes de crampons sur le tracé existant.

---

# Version 0.0.114 — retour à l’habillage d’origine

- Le menu et la création retrouvent leurs cadres biseautés, leurs filets de bronze et leur papier texturé. En partie, les fenêtres de gestion reprennent la largeur du bandeau de ressources et s’ouvrent au-dessus du dock. Les choix d’événement restent visibles pendant le défilement de la lettre.
- Le sol cendré et les chemins reprennent leurs textures d’avant le pilote. Les six sprites B02 et B20 gardent leurs dernières versions. Le pilote de sol et son code restent consultables dans la sauvegarde locale de la version 0.0.113.

---

# Version 0.0.115 — les traces des camions du B20

- La cendre de la cour du B20 sert de référence au sol de toute la vue Bastion. Les empreintes joignent la rampe du B20 à la porte puis se prolongent dans la forêt. Leur écartement est ajusté aux véhicules de chacun des trois niveaux de la cour.
- Les départs et les retours des expéditions font passer un camion sur ce trajet. Ses roues assombrissent les deux ornières à mesure qu’il avance. Le trafic est visuel et utilise les expéditions existantes.

---

# Version 0.0.116 — les pas dans la cendre

- Le camion est agrandi et suit la vitesse de l’horloge, y compris la pause. La largeur des ornières augmente progressivement à la sortie du B20.
- Les habitants laissent des empreintes en marchant. Les passages répétés renforcent les marques, qui s’effacent en douze heures de jeu environ par temps calme. Une tempête recouvre les traces en moins d’une heure de jeu. Le vent de la tempête dure six heures après la décision.

---

# Version 0.0.117 — les sons des bâtiments s'arrêtent avec leur fiche

- Les sons d'un bâtiment ne jouent que tant que sa fiche est ouverte. Fermer la fiche, passer à un autre onglet ou ouvrir un autre bâtiment arrête aussitôt sa boucle et ses sons ponctuels (pompe, enclume, respirations…), même quand le jeu est en pause. Auparavant, le changement n'était pris en compte qu'au passage du temps, et les sons ponctuels allaient jusqu'au bout.
- La musique, les sons d'ambiance et les effets ont chacun leur canal audio : un son ne peut plus couper la musique. Les options proposent trois volumes séparés : Musique, Sons d'ambiance, Effets.

---

# Version 0.0.118 — une lettre fermée se tait

- Les sons d'une lettre du Conseil (maillet à l'ouverture, foule ou radio de certains événements, plume de la décision) s'arrêtent dès que la lettre se ferme. Auparavant, la plume de la décision jouait encore ses 9 secondes après la fermeture, par exemple sur la lettre de bienvenue.

---

# Version 0.0.119 — gabarit du camion d’expédition

- Le camion en mouvement gagne environ 57 % en largeur et en hauteur aux trois niveaux du B20. L’écartement de ses traces et son ombre suivent son gabarit.

---

# Version 0.0.120 — reprise des matériaux des bâtiments

- B01, Maison du Conseil. Les trois niveaux reprennent les matériaux industriels du B02 et du B20, avec des dépôts de cendre sur les toits, marches, paliers, auvents et conduites. Les canevas, la projection et les ancrages d’origine servent au placement en jeu.
- B03, Logements aisés. La cendre se dépose aussi sur les toitures vitrées, les balcons, les toiles et les cuves. Les reliefs, les luminaires et les ornements différencient toujours les trois niveaux.
- B06, Point d’eau. Les citernes, les filtres et les vannes gagnent en lisibilité. La cendre ternit les bâches, les rebords des bassins et les surfaces exposées de la tuyauterie.
- B07, Filtration. Les trois bâtiments reprennent le grain du bois récupéré et les tôles patinées des autres ateliers. La cendre reste visible jusque sur les réservoirs, les plateformes et les marches.
- B08, Réserve. Les étagères, les ballots, les portes d’entrepôt et le quai gardent leur place, avec une texture plus nette et des dépôts sur les rampes et les auvents.
- B09, Couvées d’insectes. Les étagères chauffées, les foyers et la tuyauterie se détachent davantage. La cendre couvre les tôles, la toile et les passerelles, avec les cheminées et leurs panaches d’origine comme repères.
- B10, Cuisine commune. Les toiles, les foyers, les comptoirs et les murs de récupération gagnent en détail. Les dépôts de cendre suivent les plis des auvents et s’accumulent sur les parties exposées des toits et des conduites.
- B11, Séchoir. Les claies et les denrées suspendues sont plus lisibles. La cendre s’accumule sur les toiles, la tôle et les rebords, avec les évents et les ouvertures d’origine.

---

# Version 0.0.121 — fins de partie, grands départs, demandes des partenaires, complots et renseignement

- **Écrans de fin** : chaque façon de perdre le pouvoir a son récit (le peuple, les quartiers bas, la garde, la pègre, chacun des quatre cultes, les Brûleurs, l'abdication), suivi du bilan du règne. L'identité prise par le bastion, cachée pendant la partie, y est enfin révélée.
- **Départs à 75 et 100 habitants** : la filtration de niveau 3 ne filtrait jamais rien (un lot de 689 L pour une réserve d'eau brute de 600 L) ; elle traite maintenant des lots fractionnables (690 L → 620 L). Les bâtiments vitaux de départ sont ajustés (75 : 2-2-2-2 ; 100 : 2-2-3-3) pour un départ viable mais plus exigeant, expliqué sur l'écran de création.
- **Demandes des partenaires** : chaque bastion demande 2 ou 3 biens à chaque cycle ; on ne lui vend que cela. Une demande entière livrée donne 5 points de confiance, une partie sa part.
- **Complots de conseillers** : un conseiller durablement hostile peut rejoindre la faction proche de son orientation. Démasqué, il peut être exilé, jugé, pardonné ou laissé faire pour piéger ses complices.
- **Renseignement** : un budget quotidien par cible remplit des barres de connaissance et donne des rapports de plus en plus précis. La confiance des conseillers est désormais cachée sans informateurs.

---

# Version 0.0.122 — des étals qui changent

- Les biens que vend chaque bastion partenaire sont tirés au hasard à chaque renouvellement de son offre (tous les 5 à 10 jours), comme ses demandes. Vivres et eau restent toujours en vente ; outils, vêtements, meubles, métal, carburant et bois deux fois sur trois ; reliques et pièces mécaniques une fois sur trois.

---

# Version 0.0.123 — reprise des ateliers et des services du bastion

- B12, Forge. Les enclumes, les foyers et la tuyauterie gagnent en détail. Des dépôts de cendre grise couvrent les toiles, les toits, les marches et les rebords de la plateforme.
- B13, Atelier bois. La sciure et le bois brut se distinguent des dépôts de cendre sur les auvents, les conduites, les escaliers et les machines.
- B14, Atelier mycélium. Les plateaux de culture abrités, les gaines et les ventilateurs gagnent en relief. La cendre se voit sur les tôles, les grilles et les bords des panneaux translucides.
- B15, Atelier polyvalent. Les établis, le bois ravivé, la tôle et les conduites conservent leurs volumes. La cendre s’accumule sur les auvents, les gouttières et les surfaces de l’atelier exposées.
- B16, Atelier de réparation. Les fosses, les établis et la grue conservent leurs ouvertures. La cendre se dépose sur les paliers, la tôle et le bras de la grue.
- B17, Dispensaire. Les toiles, les lits abrités, le bois de récupération et les tôles gagnent en détail. Les dépôts de cendre suivent les plis et les bords exposés.
- B18, Pharmacie. Les rayonnages, les vitres, les conduites et les planches sont plus nets. La cendre souligne les recouvrements de tôle et les plis de la toile.
- B19, Marché. Les comptoirs, les charpentes et les denrées se détachent davantage. La cendre reste visible sur les toiles et la toiture des halles.
- B21, Caserne. La cendre couvre les toitures, les coursives et les rebords. Les trois cours d’exercice laissent apparaître le sol du bastion autour des cibles.
- B23, Maison des assemblées. Les charpentes, les bancs et les tôles de la halle sont plus lisibles. La cendre se dépose sur les marches, les bancs et les toits.
- B24, Salle du Cercle. Les volumes circulaires, les contreforts et les emblèmes gardent leur place. Les pans de tôle et les marches portent des dépôts de cendre.
- B25, Salle de mémoire. La cendre se dépose sur le sommet des stèles. Les inscriptions d’origine et les espaces ouverts entre les pierres sont préservés.
- B26, Salle d’écoute. Les paraboles, les mâts et les appareils radio gardent leur silhouette. La cendre se voit sur les tôles, les marches et les fixations exposées.
- B27, Chapelle de la Flamme. La cendre reste visible sur les toiles, les sommets des dalles et les marches, jusque dans la lueur des braseros.
- B28, Cellule clandestine. Les volets, grilles et raccords de tôle gagnent en détail. Les toits, marches et toiles reçoivent leurs dépôts de cendre.
- B29, Cantine associative. La cendre souligne les couvertures, les bancs à découvert et les marches, tandis que les comptoirs conservent leurs volumes par niveau.
- B30, Maison de jeu. Les dés, les enseignes et les lumières restent lisibles. La cendre se dépose sur les marches, les toits, l’auvent bordeaux et la citerne.
- B31, Taverne. Les enseignes à la chope et les terrasses ouvertes conservent leurs formes et leur éclairage, avec un dépôt sec sur les toiles, les fûts et les marches.
- B32, Atelier d’art. Les verrières restent lumineuses sous la cendre accumulée dans les jointures. Les palettes, chevalets et toiles gardent leur place.
- B33, École. La cloche et l’ardoise restent visibles. La cendre se pose sur les tôles, la conduite, les auvents et les marches.
- B34, Bibliothèque et archives. Le coffre métallique, le coin lecture et les rangées de livres restent visibles, avec de la cendre sur les auvents, la citerne et les conduites.
- B35, Laboratoire. La verrière et les passerelles gardent leurs proportions, avec un dépôt visible aux joints du verre, sur les conduites, les rebords et les marches.
- B36, Comptoir. Le palan et la grue gardent leur silhouette ajourée, avec des dépôts de cendre sur la flèche, les caisses, l’auvent et la passerelle.
- B37, Réseau de crédit. Le coffre riveté et les grilles des guichets restent lisibles. Cendre sur les auvents, les conduites, le balcon et les marches.
- B38, Coopérative. La cour et les établis restent ouverts. La cendre suit les toiles, les passerelles, la tuyauterie et le grand escalier extérieur.
- B39, Jardin protégé de racines. Les cultures restent visibles derrière les vitrages. La cendre se pose sur les montants, les rebords des bacs et l’escalier.
- B40, Lieu de justice. Les emblèmes, les grilles et les accès séparés restent en place, avec de la cendre sur les paliers, les escaliers et les toits.
- B41, Relais des Passeurs. Les quais abrités et l’escalier restent lisibles. De la cendre sèche recouvre les toiles, les passerelles, les caisses et les tôles.
- B42, Place publique. Les bancs et le panneau détachés, les vides aux entrées et le sol à ciel ouvert sont conservés. La cendre suit les marches, les bancs et les garde-corps.
- B43, Établissement de services privés. Les lanternes rouges et les volets gardent leur caractère, avec de la cendre sur les auvents, les conduites, le balcon et les marches.
- B44, Lieu de sanction publique. Les cours ouvertes, les escaliers et les clôtures conservent leurs dimensions. La cendre se pose sur les planchers, les toiles et les rebords.
- B45, Maison du parrain. Les garde-corps, la clôture et les balcons restent ajourés, avec de la cendre sur les auvents, les conduites, les escaliers et les rebords.
- B22, Tour de guet. Trois tours de même gabarit et ancrage, avec des mâts, échelles et croisillons ajourés. La cendre souligne les cabines, les garde-corps et les appuis.
- B04, Porte principale. Les trois évolutions et leurs 53 modules sont retouchés, y compris les versions ouvertes, fermées et compactes. Les raccords et le passage du camion conservent leur découpe d’origine.
- B05, Enceinte. Les trois évolutions et leurs 134 modules de rempart reprennent les matériaux des bâtiments. Les deux orientations, les trois longueurs et les jointures gardent exactement leur découpe.

---

# Version 0.0.124 — les scénarios

- **Moteur de scénarios** : départ imposé (graine, population, difficulté), règles propres (bâtiment interdit, assaut annoncé, événements plus fréquents, vivres réduits, bâtiment endommagé, conversions, influence, relation aux Brûleurs), lettre d'ouverture et lettres datées, objectif principal avec échéance, 2 ou 3 objectifs secondaires, de 1 à 3 étoiles.
- **Victoire** : écran de victoire avec récit, étoiles et bilan du règne, puis « Continuer librement » ou retour au menu. Rater l'échéance fait perdre la partie, avec une fin propre au scénario.
- **Panneau « Objectifs du scénario »** sur la carte : l'objectif principal et sa progression, les secondaires cochés ou non, et la jauge de l'axe de société visé (les autres restent cachés).
- **12 scénarios** : La Guerre annoncée, Les Jours de cendre, L'Âge des marchands, Tous pour un, Le Conseil des ombres, La Foi nouvelle, Les Portes ouvertes, Le Poing de fer, Les Affamés, La Mort Blanche, Le Grand Désert, Le Dernier Tribut. Le scénario pilote disparaît.
- L'immigration fonctionne aussi en scénario.

# Version 0.0.125 — le bestiaire

Toutes les sources de SOUPIR comptent : romans, The Bastion, In Search of Haven et Beyond Survival. Chaque créature a maintenant au moins un événement.

- **La Mange-Douce** (ruines, bâtiments en ruine, marais, forêt dense) : une expédition peut disparaître entièrement. Ses membres restent portés manquants, vivants, 20 jours. Le Conseil peut envoyer une équipe de recherche, remettre à plus tard (« il faut que je m'organise ») ou refuser (les familles des disparus lui en veulent). Chaque expédition suivante sur la case a une chance sur deux de disparaître à son tour ou de revenir avec les survivants (d'autant moins qu'on a attendu). On brûle alors la Mange-Douce (15 L de carburant, trois chances sur quatre) ou on condamne la case.
- **Les Criquets aux ailes dentelées** (retour d'une plaine) : ils dévorent les vivres bruts.
- **Le Mange-Fer** (retour de montagne, de forêt brûlée, de mine ou de failles) : il ronge le métal en réserve.
- **La Vipère de suie** (retour d'une plaine, d'une colline, d'une forêt ou d'un marais) : un membre de l'expédition est mordu.
- **Les Frelons-fumée** (retour des collines ou des montagnes) : un essaim ferme un atelier.
- **Les Tisseurs gris** (forêt connue) : une colonie barre la forêt.
- **Les Fleurs de verre** (plaine ou colline connue) : un bouquet à vendre, à confier aux artistes ou à rapporter.
- **Les rongeurs gris et la Poche-Noire** (hauteurs connues) : pièges, appâts, ou rongeurs vivants confiés au Cercle.
- **Les Broutemousses** (colline connue) : chasse pour les peaux et les couvertures, ou les laisser en paix.
- Une case condamnée n'accepte plus d'expédition.
- Nouveau test : `bestiary_smoke` (182 vérifications).

# Version 0.0.126 — trois choix pour l'expédition disparue

- La lettre de l'expédition disparue propose trois choix : envoyer une équipe de recherche, « plus tard, il faut que je m'organise » (on peut l'envoyer depuis la carte), ou refuser (les familles des disparus −4).

# Version 0.0.127 — l'encyclopédie se découvre

- **Créatures cachées** : dans l'encyclopédie, les créatures jamais rencontrées s'affichent « ??? ». Un événement qui en montre une révèle sa fiche (ligne « Nouvelle fiche dans l'encyclopédie » au journal). Les découvertes s'additionnent d'une partie à l'autre et sont gardées sur l'ordinateur du joueur.
- **Les Fleurs de verre** sont rapportées par une expédition : 1 ou 2 membres sont déjà blessés en les cueillant, et les rapporter peut en blesser d'autres.
- **Les Poche-Noires** ont leur propre événement (retour de marais) : appâts, vente ou les jeter.
- **Les scarabées des Rondes** ont leur événement : ils vident un champ de Rondes connu.
- Chaque créature de l'encyclopédie peut maintenant être révélée par un événement. Test `bestiary_smoke` : 254 vérifications.

# Version 0.0.128 — tenues des habitants

- Les 40 bâtiments qui emploient des habitants ont chacun une tenue de travail. Quatre autres habillent les enfants, les adolescents, les adultes sans emploi et les habitants sans logement. La carte choisit la tenue à partir de la situation actuelle de chaque habitant. Chez les adultes, l’absence de logement prime sur la tenue de travail.
- Les tenues reprennent les quatre directions et les cinq images par direction. Les manteaux, toiles et cuirs de récupération portent des dépôts de cendre sur les épaules, les coiffes et les bottes. Le suivi des tenues intégrées se trouve dans `docs/art/REFONTE_PERSONNAGES.json`.

# Version 0.0.129 — la Racine patiente

- **La Racine patiente** devient un vrai danger (règles § 12 septies). Elle s'éveille avec la première religion, vit des dons quotidiens de ses membres et paie ses recrues, qui deviennent fanatiques.
- **Attentats** : fermer, saboter ou détruire un bâtiment, détruire des réserves, tuer des habitants, assassiner un conseiller. Chacun a son prix et son nombre de membres, et peut coûter des morts à la Racine.
- **Renseignement** : la prévision de la prochaine action devient de plus en plus fiable avec la connaissance, et la garde peut déjouer l'attentat (75 % au plus).
- **Arrestation** : à 100 % de connaissance, un bouton dans Renseignement lance une rafle. Combat entre gardes et fanatiques, prisonniers, trésor saisi ; la Racine ne disparaît jamais tout à fait.
- L'ancien événement « Un sabotage » et l'incident hebdomadaire de la Racine sont retirés : les attentats les remplacent.
- Nouveau test `root_smoke` : 190 vérifications.

# Version 0.0.130 — la Racine dès le départ, biens confisqués

- La Racine patiente est là dès le premier jour, avec 2 fanatiques, sans attendre une religion.
- Si la cible prévue disparaît (par exemple un bâtiment que le Conseil détruit après l'avoir appris), la Racine en choisit une autre pour le même jour.
- Les prisonniers perdent leurs biens (argent et objets) au profit du Conseil : tout s'ils sont exécutés, 75 % s'ils sont chassés, 50 % s'ils sont relâchés.
- Correction : un habitant affaibli (santé 25 ou moins) restait couché à toute heure et ne prenait plus ses repas ; il mourait de faim. Il va maintenant manger aux heures des repas, puis se recouche.
- Test `root_smoke` : 205 vérifications.

# Version 0.0.131 — la Racine renaît

- Si les morts et les départs laissent la Racine patiente avec moins de 2 membres, elle en retrouve 2, sans payer, 5 à 10 jours plus tard.
- Test `root_smoke` : 208 vérifications.

# Version 0.0.132 — les gardes de la Racine

- Lors d'une rafle, un garde membre de la Racine patiente se bat dans son camp et compte 3 au lieu de 2.
- Test `root_smoke` : 210 vérifications.

# Version 0.0.133 — des habitants qui marchent

- À l'écran, les habitants marchent tous au même pas : 8 cases par heure de jeu. Avant, chaque trajet était rejoué en trois quarts d'heure quelle que soit sa longueur, soit 16 à 32 cases par heure pour les trajets ordinaires.
- Un long trajet se prolonge sur l'heure suivante ; les trajets de l'heure suivante s'ajoutent à la suite. Un habitant qui a plus de 12 cases de retard presse le pas pour rattraper.
- La simulation ne change pas : seul l'affichage est ralenti. À l'écran, un habitant arrive simplement un peu après l'heure où la simulation le compte arrivé.
- Les traces de pas dans la cendre suivent la marche à l'écran.
- Nouveau test `walk_smoke`.

# Version 0.0.134 — pas de son à la construction

- Commander un bâtiment ne joue plus de son. Avant, un bruit d'outils de 36 secondes partait à chaque commande, et l'ambiance du nouveau bâtiment démarrait parce que sa fiche s'ouvre d'elle-même.
- Un bâtiment ne s'entend que lorsque le joueur clique dessus ; un chantier ne fait aucun bruit. Le son s'arrête dès qu'on ouvre un autre bâtiment ou qu'on ferme la fenêtre.
- Le bruit d'outils qui servait à la commande passe à l'atelier artistique (B32), jusque-là muet, avec le bruit de caisse à outils. Comme les autres sons de bâtiment, il s'arrête dès que la fiche se ferme.
- Nouveau test `building_sound_smoke`.

# Version 0.0.135 — chantiers visibles

- La vue du bastion montre la livraison des matériaux, les fondations et la charpente, puis la palissade et l’échafaudage. Le visuel change au premier et au deuxième tiers des travaux et cède la place au bâtiment à l’ouverture.
- Pendant une amélioration, un échafaudage ajouré apparaît devant le bâtiment. Les passerelles et les bâches portent la même cendre que les constructions du bastion.

# Version 0.0.136 — chaque atelier a sa voix

- Neuf nouveaux sons (Freesound, crédités dans le jeu et dans `docs/CREDITS_AUDIO.md`), et le bruit d'outils n'est plus partout :

| Bâtiment | Ambiance de fond | Petits sons |
|---|---|---|
| Séchoir (B11) | soufflerie | soufflerie plus forte |
| Forge (B12) | atelier | enclume seule |
| Fabrique (B13) | atelier | machine à coudre, caisse à outils |
| Atelier polyvalent (B15) | atelier | outils, caisse à outils, perceuse |
| Atelier de réparation (B16) | atelier | perceuse grippée, meuleuse, outils |
| Atelier artistique (B32) | aucune | burin, piton frappé, sculpture sur bois |

- Comme les autres, ces sons ne s'entendent que fiche ouverte et s'arrêtent à sa fermeture.

# Version 0.0.137 — un temps plus lent

- **Normale** : deux fois plus lente qu'avant (une heure de jeu en 7,5 s au lieu de 3,75 s, une journée en 3 min). Les habitants et les camions vont deux fois moins vite à l'écran.
- **Rapide** : inchangée (l'ancienne ×2, une heure en 1,9 s). Elle s'affiche maintenant ×4, par rapport à la vitesse normale.
- **Très rapide** : deux fois plus rapide que l'ancienne ×4 (une heure en 0,47 s). Elle s'affiche ×16.
- Une heure de simulation coûte environ 12 ms à 100 habitants : la vitesse très rapide reste fluide.

# Version 0.0.138 — l'écran des bâtiments ne s'ouvre plus tout seul

- Correction : l'écran des bâtiments s'ouvrait parfois de lui-même. Quand une ligne du registre changeait (état, ouvriers…), le tableau se reconstruisait et resélectionnait le dernier bâtiment choisi, et cette resélection était prise pour un clic.
- Une sélection faite par le jeu (reconstruction d'un tableau, lien vers une fiche) ne compte plus comme un clic, dans tous les tableaux des écrans de gestion.
- Le test `building_sound_smoke` le vérifie.

# Version 0.0.139 — plus de musiques

- 14 nouveaux morceaux : 12 de Tsorthan Grove et *Horror Atmosphere* de Juhani Junkala (CC0), *Aftermath* d'Oldcornist (licence libre de droits). Crédités dans le jeu et dans `docs/CREDITS_AUDIO.md`.
- Chaque ambiance a maintenant sa liste de morceaux, tirés au hasard ; à la fin d'un morceau, un autre de la même ambiance enchaîne.

| Ambiance | Morceaux |
|---|---|
| Menu | Title, Aftermath |
| Jour | Empty City, The World Fell Silent, Outpost, Safe Space, Daydream, Lights |
| Nuit | Cavern, Echoes of Yesterday, Osmotic Memory, Iridescent Deep |
| Tension | Ghost Piano, Confined Spaces, Laboratory X11, Dirty Rain |
| Crise | Insistent, Gates to Infinity |
| Deuil | Bleeding Out |
| Défaite | Shadows, Horror Atmosphere |

# Version 0.0.140 — comprendre ce qui se passe

- Chaque variation du soutien est enregistrée avec sa cause (repas, santé, envies, impôt, tribut, identité, soulèvement, décisions d'événements).
- Le survol de la jauge du soutien donne les causes de la semaine ; sous la valeur, l'évolution sur sept jours.
- La fiche d'un habitant dit ce qui lui pèse et ce qui a fait bouger son soutien.
- Nouvelles alertes avant la crise : colère, soutien en baisse, bâtiment en ruine, sans-abri. Un clic ouvre l'écran où agir.
- Tous les sept jours, une lettre du Conseil fait le bilan de la semaine.
- Nouveau test `readability_smoke`.

# Version 0.0.141 — traductions du jeu

- Les scénarios, les événements, les rapports et les écrans de gestion utilisent la langue sélectionnée.
- Les données de référence des bâtiments et des métiers de l’encyclopédie sont disponibles en français, en anglais, en hongrois et en espagnol.
- Le test du menu vérifie l’archive des scénarios dans les quatre langues et le changement de langue pendant une lettre.

# Version 0.0.142 — une lettre de la semaine rédigée

- Le bilan de la semaine est écrit en phrases plutôt qu'en chiffres : ton qui suit la population, cause des morts, trésor décrit en mots, part des habitants qui soutiennent le dirigeant, ce qui les a réjouis et ce qui mérite un coup d'œil, niveau des réserves.
- La lettre se termine par « Je reste à votre disposition, mon dirigeant » (ou « ma dirigeante »).

# Version 0.0.143 — la lettre de la semaine en espagnol et en hongrois

- La lettre de la semaine, les causes du soutien, la fiche des habitants et les alertes sont traduites en espagnol et en hongrois.
- La lettre est construite en phrases entières (plus de morceaux de phrase), pour que chaque langue puisse les tourner à sa façon.
- Les textes du rapport d'armée et du bilan d'assaut, qui manquaient, sont traduits aussi.
- Le test `readability_smoke` vérifie que la lettre est entièrement traduite dans les deux langues.

# Version 0.0.144 — la recherche

- Au départ, seul le strict nécessaire se construit ; les autres bâtiments et le niveau 3 des bâtiments de départ demandent une technologie.
- 22 technologies en six domaines, avec prérequis (`content/research.json`).
- Points de science chaque soir : Maison du Conseil, école, bibliothèque et laboratoire, selon le travail réel de leur personnel.
- Les fouilles et reconnaissances peuvent rapporter des plans (25 points).
- Nouvelle page Bâtiments → Recherche ; les bâtiments verrouillés sont grisés dans le catalogue et disent quelle recherche les ouvre ; une lettre annonce chaque découverte.
- Textes traduits en espagnol et en hongrois.
- Nouveau test `research_smoke`.


# Version 0.0.145 — science à l'heure, nuit et lampadaires, événements sur la carte, icônes d'état

- **Recherche** : les points de science tombent à chaque heure travaillée, comme la production des autres bâtiments, et non plus le soir. La Maison du Conseil est passée à 8 points pour une journée complète, pour garder environ 4 points par jour avec les heures réelles de ses commis.
- **Atelier de réparation (B16)** ouvert dès le départ ; la mécanique de récupération (T14) ouvre maintenant son niveau 3.
- **Nuit** : la carte s'assombrit au crépuscule et s'éclaircit à l'aube. Les fenêtres des bâtiments restent telles quelles.
- **Lampadaires à huile** le long des rues : deux allumeurs partent de la porte à la tombée du jour et les allument un par un ; chaque lampe s'éteint au matin à un moment un peu différent, faute d'huile (`presentation/night_lights.gd`).
- **Événements sur la carte** : un « ! » orange au-dessus du bâtiment dont parle l'événement en attente, un « × » gris au-dessus d'un bâtiment fermé par un événement.
- **Icônes d'état** au-dessus des habitants (soif, faim, maladie, sans logement, colère), masquables dans Options et gardées d'une partie à l'autre.
- Textes traduits en espagnol et en hongrois.
- Nouveau test `night_smoke` (25 vérifications).

# Version 0.0.146 — fiche de bâtiment, jauges d'impôt et de prélèvement, avis des conseillers, arrivée des migrants

- **Bouton Bâtiments** : un second appui referme l'écran, comme les autres boutons du bandeau.
- **Fiche de bâtiment** : un clic sur un bâtiment de la carte ouvre une fiche à droite, sous « À surveiller » (niveau, état, personnel, postes vacants, logement, présents, gestion), au lieu de l'écran Bâtiments. Un second clic, la croix ou un bouton du bandeau la referme ; « Gérer ce bâtiment » ouvre l'écran complet. Le son du bâtiment joue tant que la fiche est ouverte.
- **Expéditions** : la mission sélectionnée a le même cadre dans En cours et dans Historique.
- **Impôt** : plafonné à 50 % (au lieu de 80 %). Il se règle sur une jauge verte puis rouge, avec un visage content et un visage fâché ; avant d'appliquer, le jeu donne l'effet attendu sur l'opinion par semaine et la recette estimée.
- **Pègre et cultes** : chaque organisation a sa carte, avec son attitude, une jauge de prélèvement et l'effet attendu sur sa relation, affichée en mots.
- **Brûleurs** : la relation ne s'affiche plus qu'en mots, y compris pour ce que deviendrait la relation selon la réponse au tribut.
- **Conseil** : nouveau bouton « Demander son avis sur le bastion ». Le conseiller sélectionné écrit les deux choses qu'il ferait ensuite, selon l'état du bastion, son orientation et ses traits (`presentation/advisor_counsel.gd`).
- **Milice** : tant que l'ordre est donné, les adultes concernés perdent 0,25 point d'opinion par jour (nouvelle cause de soutien « Ordre de milice »).
- **Recrutement** : seulement parmi les chômeurs, au plus le nombre de postes de garde libres ou de chômeurs.
- **Arrivée des migrants** : les nouveaux arrivants remontent le chemin extérieur jusqu'à la porte, qui s'ouvre à leur passage. Ils portent des habits de sans-abri (ou d'enfant) jusqu'à leur première heure de travail.
- Correction : l'alerte « bâtiment en ruine » ne se déclenchait jamais (l'état était lu sur une échelle de 0 à 1 au lieu de 0 à 100).
- Textes traduits en espagnol et en hongrois.
- Nouveau test `arrival_smoke` (30 vérifications) ; tests `army_smoke` et `ui_smoke` complétés.

# Version 0.0.148 — retouches d'interface (menus, rations, organisations, renseignement, expéditions)

- **Menus d'accueil** : le numéro de version n'apparaît plus que sur l'écran d'accueil.
- **Rations** : les textes ne donnent plus de valeurs chiffrées d'opinion, seulement l'effet en mots (la durée des vivres reste).
- **Organisations** : seules les organisations implantées dans le bastion apparaissent ; sans aucune, une phrase dit qu'il n'y a personne à taxer.
- **Renseignement** : « Arrêter la Racine patiente » n'apparaît qu'avec la Racine sélectionnée, en bas à droite sous le rapport.
- **Boutons secondaires** : « Voir les stocks publics » (Vue d'ensemble), « Localiser » (Population) et « Gérer le stockage » (Économie) prennent le style de « Voir les comptes ».
- **Expéditions** : « Localiser la destination » n'apparaît qu'avec une mission sélectionnée ; « Choisir une destination » devient « Créer une expédition », sous le cadre de la mission sélectionnée, et seulement dans l'onglet En cours.
- Traductions espagnole et hongroise ; tests `arrival_smoke` (51 vérifications) et `menu_smoke` complétés.

# Version 0.0.147 — fiche de bâtiment complète, retours de menus, rations expliquées, avis des conseillers

- **Fiche de bâtiment** : elle reprend tout ce que l'écran Bâtiments montre pour le bâtiment (localiser, Fonctionnement, Rapport, amélioration, prêt d'ouvriers, mutation, démolition). Les commandes de l'écran Bâtiments sont déplacées dans la fiche tant qu'elle est ouverte, puis rendues : l'écran Bâtiments ne change pas. Le bouton « Gérer ce bâtiment » disparaît.
- **Menus d'accueil** : le retour est partout un petit bouton « ‹ RETOUR » en bas à gauche (nouvelle partie, scénarios, fiche de scénario, paramètres, crédits) ; « Commencer ce scénario » passe en bas à droite.
- **Rations** : chaque taux explique son effet sur l'opinion et la santé, et la durée des vivres à ce taux (même réserve que l'en-tête). La phrase « Distribution quotidienne théorique » disparaît. **La ration à 125 % donne désormais +2 points d'opinion par jour** au lieu de +1.
- **Avis des conseillers** : la lettre a la taille de son texte. Nouveaux sujets (faim, soif, malades, expéditions, science, bâtiment souhaité) et convictions qui se contredisent d'un conseiller à l'autre (impôt, porte ouverte ou fermée, laisser le Bourdon nous porter). « Nous nous portons bien » quand rien ne presse.
- **Organisations** : la phrase « Ce prélèvement coûte à lui seul… » disparaît ; seule reste l'évolution de la relation.
- **Milice** : le texte ne donne plus la force chiffrée, seulement « bien moins forts qu'un soldat ».
- **Brûleurs** : la confirmation du refus du tribut donne aussi la relation en mots.
- Textes traduits en espagnol et en hongrois.
- Tests : `arrival_smoke` (41 vérifications) et `menu_smoke` complétés.

# Version 0.0.149 — lampadaires et tournées du soir

- Lampadaires à huile en fer patiné, avec un halo ambré autour de la lanterne et sur la cendre au pied du poteau.
- Au crépuscule, des allumeurs partent des résidences, empruntent les rues, allument les lampes une à une puis rentrent. Leur apparence est tirée chaque soir parmi les personnages existants, sans effet sur la population ou les stocks.
- Les tournées et la lumière suivent l’horloge de la partie. Les lampes s’éteignent progressivement à l’aube.

# Version 0.0.157 — les trois derniers scénarios et un premier réglage

- **S07 Le Bastion des savants** : achever 8 recherches dans au moins 3 domaines avant le jour 90.
- **S09 La République** : gagner deux élections libres avant le jour 70 ; un scrutin truqué, annulé ou suspendu fait perdre.
- **S15 La Grande Alliance** : partenaires à confiance 30 ; pactes de défense avec deux d'entre eux lors de la horde du jour 80, et la repousser. Objectifs secondaires : ne trahir aucun pacte, conclure une alliance complète, au plus 5 défenseurs tués.
- Nouveaux types d'objectifs (recherches, élections libres, pactes à l'assaut) et nouvelle règle de départ des axes.
- **Réglages après parties automatiques** :
  - S04 part penchée vers le communautaire (propriété −30, égalité −15) ;
  - S10 part penchée vers l'ordre (armée +25, pouvoir +15) ;
  - S13 demande 40 % de la carte avant le jour 150 au lieu de toute la carte avant le jour 180.
- Test `scenario_smoke` complété.
- **Traits et passé du dirigeant** : tous ont maintenant un effet réel (nouveau module `leader_effects.gd`). Avant, 12 traits sur 22 et 14 passés sur 15 n'étaient que décrits, avec la mention « Prévu ». Robuste et Maladif, qui parlaient de la santé du dirigeant (il n'a pas de corps), agissent sur la force des soldats. La mention « Appliqué / Prévu » disparaît des infobulles. Détail dans les règles, § 1.
- **S05 Le Conseil des ombres** : départ avec un établissement de la pègre de niveau 1 déjà bâti, deux conseillers déjà achetés par la pègre (seuil du coup abaissé à 20, affiché dans l'objectif), 15 % des adultes déjà acquis à la pègre, et ses partisans suivent le coup même contents.
- **Export Windows** : l'icône `icon.ico` contient maintenant les six tailles attendues (16, 32, 48, 64, 128 et 256 px) ; les avertissements « Icon size … is missing » disparaissent.

# Version 0.0.156 — vie des bastions partenaires, statistiques et succès

- **Bouton DEBUG « Tempête de cendre »** sur l'écran du bastion : lance ou arrête une tempête de 6 heures (parties DEBUG seulement).
- **Bastions partenaires vivants** : prospérité qui évolue et change leurs prix et leurs lots ; crises par lettre (famine, épidémie, siège des Brûleurs) où l'on aide ou non ; chute (ruine sur la carte, terres brûlées qui repoussent, rescapés à accueillir) puis renaissance au même endroit ou ailleurs ; quatre pactes (commercial, défense, accueil, alliance complète). La situation s'affiche dans le commerce, en rumeur sans informateurs.
- **Statistiques** : courbes jour par jour, records, totaux du règne et moments marquants, dans Journal → Statistiques et depuis l'écran de fin.
- **Succès** : 34 succès (dont 7 cachés), gardés d'une partie à l'autre, annoncés par une bannière, listés sur l'écran d'accueil. Aucun en DEBUG ; les tests automatiques n'écrivent jamais dans le fichier du joueur.
- Correction : une seule lettre en attente à la fois entre élections, demandes et partenaires (elles étaient toutes retirées de leur file d'un coup) ; les titres d'événements remplissent maintenant leurs noms (« Les rescapés de {town} »).
- Textes en quatre langues. Nouveaux tests `partner_life_smoke` (44 vérifications) et `stats_smoke` (31).

# Version 0.0.155 — élections et demandes des conseillers

- Une élection par an (tous les 30 jours), sauf en dictature. Dix jours avant, le conseiller le plus populaire se présente contre vous ; sans candidat, vote de confiance.
- Chaque adulte vote selon son soutien, son attirance pour le rival et les consignes des autres conseillers.
- Sondage avec marge d'erreur (resserrée par les informateurs), six actions de campagne dont deux promesses et l'intimidation par la garde.
- Le jour du vote : laisser voter, truquer ou annuler. Une défaite honnête met fin au règne (écran de fin « Le bastion vous a remercié »).
- Lettres de demande des conseillers selon leur orientation, avec délai ; tenir, refuser ou manquer sa parole change leur confiance.
- Nouvel onglet Politiques → Élections ; engagements dans Projets et promesses. Textes en quatre langues.
- Nouveau test `elections_smoke` (43 vérifications).

# Version 0.0.154 — commandes tactiles

- Pincer à deux doigts zoome sur le Bastion, le Plan et la Région ; glisser d'un doigt déplace la carte (comme la souris).
- Un appui long affiche l'infobulle de ce qui est sous le doigt (rations, impôt, jauges…) sans activer le bouton.
- Sur téléphone et petite tablette, l'interface est agrandie (×1,35 et ×1,15) selon la taille réelle de l'écran.
- Nouveau test `touch_smoke` (13 vérifications).

# Version 0.0.153 — flocons en points, cendre à la vitesse du jeu

- Les traînées disparaissent : les flocons de cendre sont de simples points, le vent se voit à leur dérive.
- La cendre suit la vitesse du jeu : immobile en pause, ×4 et ×16 plus rapide en vitesse rapide et très rapide (redessinée plus souvent pour rester fluide).
- Test `night_smoke` : 49 vérifications.

# Version 0.0.152 — lune et météo de cendre

- **Cycle de lune** sur quatre nuits : claire, demi-claire, vraiment noire, demi-claire. Les lampadaires sont redessinés par-dessus la nuit : plus elle est noire, plus ils ressortent.
- **Cendre variable** : par périodes de trois heures, chute fine, ordinaire ou épaisse, temps calme, brise ou vent fort ; traînées obliques par vent. Les flocons ne sont plus alignés en grille.
- **Tempête de cendre** : voile gris, nuages de cendre qui roulent et masquent la ville, flocons nombreux, gros et chassés par le vent.
- Test `night_smoke` : 46 vérifications.

# Version 0.0.151 — les sans-logis dorment dans leur tente

- À l'heure du coucher, un habitant sans logement rejoint à pied la tente de sa famille (deux familles par tente) au lieu de rester devant une résidence ; il y dort hors de vue et en ressort le matin. C'est de l'affichage : la simulation ne change pas.
- Vérifié sur cinq cartes (50, 75 et 100 habitants) : aucun objet de décor ni aucune tente sur une parcelle, une friche à défricher ou la bande prévue au-delà des murs.
- Le test `ui_smoke` vérifie le nouveau décor au lieu des anciens objets ; `scenery_smoke` passe à 19 vérifications.

# Version 0.0.150 — décors de rue et abris de fortune

- Le décor des rues se compose de ferraille, de matériel industriel et d’une épave couverte de cendre, avec des ombres au contact du sol.
- Une tente apparaît pour deux familles sans logement. Une famille seule compte pour une tente et les abris excédentaires disparaissent quand des familles retrouvent un logement ou quittent le bastion.
- Les objets occupent du terrain libre, en dehors des parcelles, des futures parcelles déjà réservées et du trajet du camion.
