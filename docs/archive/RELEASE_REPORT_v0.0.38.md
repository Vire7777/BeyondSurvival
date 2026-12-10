# v0.0.38 — Connaissances et recrutement
Base requise : v0.0.37, après les patches v0.0.35c et v0.0.36. Extraire par-dessus la racine du projet. Aucune suppression.
- Connaissances indépendantes par domaine professionnel, conservées lors des changements d'emploi. Garde, soins (médecin/aide-soignant), expéditions (éclaireur/récupérateur/coureur/chauffeur) partagent leurs connaissances respectives entre métiers apparentés.
- Seuils cumulés : 0, 10, 25, 45, 70, 100 jours de 8 heures effectivement travaillées. Les 5 rangs ont des coefficients 0,6 / 0,8 / 1 / 1,2 / 1,5 ; à 100 % le maître a terminé sa progression.
- Nouveaux adultes : historiques variés déterministes selon la graine et l'âge, spécialistes ou généralistes. Mineurs : départ sans expérience. Sauvegardes anciennes : connaissances existantes migrées vers les domaines (maximum des anciennes valeurs pour un même domaine), plafonnées à 800 heures, sans nouvelle génération d'historique.
- Recrutement sur postes vacants uniquement, priorité au meilleur niveau de connaissance, puis ordre stable en cas d'égalité ; les personnes sans expérience peuvent également être recrutées. Aucun remplacement automatique des salariés.
- Fiche citoyen : connaissances non nulles triées par niveau, rang et pourcentage. Bouton de licenciement manuel, hors dirigeant. Délai de 24 heures avant de pouvoir être recruté de nouveau.
- Politique de spécialisation automatique : non implémentée, réservée à une future décision politique.
- Salaires et anciens systèmes économiques : inchangés.
## Validation Godot 4.7.2
Suite principale : 73 PASS / 0 FAIL. Smoke production : réussi. Smoke maîtrise et recrutement (historique, présence, seuils, concurrence, repli, licenciement, sauvegarde) : réussi. Smoke interface citoyen : réussi. Ancien smoke graphique : obsolète (démarrage, puis largeur de tour L2 si le démarrage est adapté), inchangé.
