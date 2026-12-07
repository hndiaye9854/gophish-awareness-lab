# 4. Éthique, données et nettoyage

Ce dossier résume les règles à tenir. Le détail opérationnel du consentement est dans
[`../CONSENT.md`](../CONSENT.md).

## 4.1 Les règles non négociables

- **Volontaires informés uniquement.** On n'envoie l'exercice qu'à des camarades qui ont
  accepté. Pas d'envoi à des inconnus, pas de liste récupérée ailleurs.
- **Aucun mot de passe réel.** `Capture Passwords` reste désactivé. On rappelle aux testeurs
  de taper un mot de passe bidon.
- **Pas d'usurpation réelle.** Identité interne fictive, jamais une vraie marque ou un vrai
  service (banque, opérateur, université…).
- **Durée limitée.** La stack ne reste en ligne que le temps du test et de la démo.

## 4.2 Les données manipulées

| Donnée | Où | Combien de temps |
|--------|-----|------------------|
| Adresses des volontaires | base Gophish (`/data/gophish.db`) | le temps du test |
| Clics et soumissions | base Gophish | le temps du test |
| Logs d'accès nginx | sur le VPS | selon ta rotation de logs |
| Mots de passe | **jamais stockés** | sans objet |

## 4.3 Protection des données

Même entre camarades, on manipule des données personnelles (adresses, comportement face à un
email). On applique l'esprit du RGPD : finalité claire (exercice pédagogique), minimisation
(rien de superflu), durée courte, information des personnes, suppression à la fin.

## 4.4 Tout supprimer après la démo

```bash
bash deploy/backup-results.sh   # si tu veux garder les chiffres pour le rapport
bash deploy/teardown.sh         # supprime conteneurs, base, volumes, image
```

Vérifie ensuite :

```bash
docker ps -a        # aucune ligne gophish
docker volume ls    # aucun volume gophish-data
```

Pense aussi à retirer le vhost nginx et le certificat d'origine si tu ne les réutilises pas.

Supprime aussi le dossier `exports/` s'il contient des sauvegardes, une fois le rapport rendu.

## 4.5 Si le projet devenait réel

Pour une vraie campagne en entreprise, il faudrait en plus : un mandat écrit de la direction,
l'information des représentants du personnel, une inscription au registre des traitements, et
l'accord sur la durée de conservation. Voir le chapitre 7 du dossier de programme.
