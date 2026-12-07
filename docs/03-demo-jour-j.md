# 3. Le jour J : démo de 15 minutes

## La veille

- Stack en ligne et testée (un email de test reçu, un clic visible dans le dashboard).
- Deux onglets prêts : la console admin et la page de campagne.
- Un ou deux volontaires prévenus qu'ils cliqueront **en direct** pendant la démo.
- Une capture d'écran du dashboard rempli, en secours si le réseau de la salle lâche.

## Déroulé minuté

| Durée | Séquence | À montrer |
|-------|----------|-----------|
| 2 min | Contexte et cadre éthique | volontaires informés, aucun mot de passe réel, suppression après |
| 3 min | L'architecture | le schéma du README : Gophish en conteneur, derrière nginx et Cloudflare |
| 3 min | Les quatre briques | profil SMTP, fausse page, email, groupe, dans la console |
| 3 min | En direct | un volontaire reçoit l'email sur son téléphone, clique, arrive sur la page |
| 3 min | Le dashboard | l'entonnoir qui bouge, le lien avec les KPI du dossier |
| 1 min | Conclusion | le signalement compte plus que le clic ; puis questions |

## Phrases utiles

- Au lancement : « Tout tourne sur notre VPS, en conteneurs Docker. On pourrait redéployer
  la même stack ailleurs en une commande. »
- Sur la fausse page : « Elle enregistre que la personne a soumis le formulaire, mais pas
  le mot de passe. C'est un choix : on mesure le geste, on ne collecte rien de sensible. »
- En conclusion : « Ce qu'on voit sur quelques volontaires, une vraie entreprise le fait sur
  tous ses salariés, chaque mois. L'outil ne juge personne, il donne une courbe. »

## Juste après

- `bash deploy/backup-results.sh` puis **Export Results** pour garder les chiffres du rapport.
- `bash deploy/teardown.sh` pour tout supprimer.
- Un message aux volontaires : « C'est fini, merci, rien n'a été conservé. »
