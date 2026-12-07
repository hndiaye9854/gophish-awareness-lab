# 2. Monter la campagne dans Gophish

Avant tout : lis [`../CONSENT.md`](../CONSENT.md) et préviens les participants.

On construit quatre briques, puis la campagne. Tout se fait dans la console admin,
accessible par tunnel SSH sur **http://localhost:8400** (voir docs/01-deploiement.md).

## 2.1 Sending Profile (envoi réel via SMTP)

Tu as choisi d'envoyer de vrais emails. Il faut un fournisseur SMTP. Un compte gratuit
suffit pour quelques dizaines d'envois (ex. Brevo, Mailgun, Amazon SES). Récupère chez lui :
un **hôte SMTP**, un **port**, un **login** et une **clé**.

Dans Gophish : **Sending Profiles > New Profile**

| Champ | Valeur |
|-------|--------|
| Name | SMTP projet |
| From | `Ressources Humaines <rh@ton-domaine-verifie>` |
| Host | `smtp-relay.brevo.com:587` (exemple) |
| Username | le login fourni par le fournisseur |
| Password | la clé SMTP fournie |

> Les identifiants SMTP se saisissent **ici**, jamais dans le dépôt Git.

Pour que les emails arrivent (et pas en spam), le domaine de l'adresse `From` doit être
vérifié chez le fournisseur, avec les enregistrements **SPF** et **DKIM** qu'il indique.
Clique **Send Test Email** vers ta propre adresse pour vérifier.

## 2.2 Landing Page (la fausse page)

**Landing Pages > New Page > Import / coller** le contenu de
[`../templates/landing/portail-intranet.html`](../templates/landing/portail-intranet.html).

- Coche **Capture Submitted Data**.
- Laisse **Capture Passwords** décoché (choix éthique).
- **Redirect to** : l'URL de ta page d'explication (tu peux héberger
  [`page-exercice.html`](../templates/landing/page-exercice.html) où tu veux, ou mettre une
  page neutre).

## 2.3 Email Template

**Email Templates > New Template**, objet :
`Action requise : accusé de lecture de la charte télétravail avant le 19 mars`
puis colle [`../templates/email/charte-teletravail.html`](../templates/email/charte-teletravail.html).
Les variables `{{.FirstName}}`, `{{.URL}}`, `{{.Tracker}}` sont déjà en place.

## 2.4 Users & Groups (les volontaires)

**Users & Groups > New Group**. Ajoute uniquement les camarades qui ont dit oui, avec leur
vraie adresse (puisqu'on envoie de vrais emails) et un prénom.

## 2.5 Lancer la campagne

**Campaigns > New Campaign** :

| Champ | Valeur |
|-------|--------|
| Name | Test sensibilisation |
| Email Template | celui créé |
| Landing Page | celle créée |
| URL | `https://kalao.hamidnd.me` |
| Sending Profile | SMTP projet |
| Groups | ton groupe de volontaires |

Le champ **URL** est l'adresse que verront les participants : c'est `kalao.hamidnd.me`,
servi par nginx, pas la console admin. Clique **Launch Campaign** (ou programme l'envoi).

## 2.6 Suivre les résultats

La page de campagne montre un entonnoir en direct : *Sent → Opened → Clicked → Submitted Data*.
Pour le rapport : **Export Results** (CSV).

| État Gophish | KPI du dossier |
|--------------|----------------|
| Email Opened | taux d'ouverture |
| Clicked Link | taux de clic |
| Submitted Data | taux de saisie |
| Email Reported | taux de signalement (indicateur principal) |
