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
