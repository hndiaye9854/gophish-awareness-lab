# Cadre du test et consentement

Ce projet est un **exercice pédagogique**. Il ne vise que des participants **volontaires et informés** (les membres du groupe et des camarades qui ont dit oui), dans le cadre du mini-projet de formation. Il n'est pas destiné à piéger des personnes à leur insu.

## Avant d'envoyer quoi que ce soit

1. **Demander l'accord de chaque participant.** On n'ajoute dans la liste Gophish que des personnes qui ont accepté de servir de testeurs.
2. **Prévenir qu'un exercice aura lieu**, sans donner la date exacte ni le contenu. Un court message suffit (voir modèle ci-dessous).
3. **Ne jamais utiliser de vrais mots de passe.** La fausse page n'enregistre pas les mots de passe (`Capture Passwords` désactivé), et on demande aux testeurs de taper un mot de passe bidon s'ils vont jusque-là.
4. **Pas d'usurpation de marque réelle.** On reste sur une identité interne fictive (RH de « Kalao »), jamais le logo ou le domaine d'une vraie entreprise ou d'un vrai service.
5. **Prévenir l'enseignant** que la démo utilise un outil de simulation de phishing sur des volontaires.

## Message type à envoyer aux participants (avant)

> Salut ! Dans le cadre de notre projet de cybersécurité, on va faire un petit exercice de
> sensibilisation au phishing cette semaine. Tu vas peut-être recevoir un email de test.
> Rien de piégeux : c'est pour la démo devant les profs, et on supprime tout juste après.
> Si tu es d'accord pour participer, dis-le moi. Et surtout : ne tape jamais ton vrai mot
> de passe, même sur une page qui en demande un.

## Après la démo

- Exporter les résultats agrégés pour le rapport (sans donnée nominative sensible).
- **Tout supprimer** : `bash deploy/teardown.sh` détruit les conteneurs, la base et les certificats.
- Confirmer aux participants que c'est terminé et que rien n'a été conservé.

## Ce qu'on ne fait pas

- Pas d'envoi à des personnes non prévenues ou hors du groupe de volontaires.
- Pas de collecte de mots de passe réels.
- Pas de réutilisation des données en dehors du projet.
