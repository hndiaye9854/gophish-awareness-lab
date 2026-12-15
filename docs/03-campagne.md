# 3. Monter la campagne dans Gophish

Avant tout : lis [`../CONSENT.md`](../CONSENT.md) et préviens les participants.

On construit quatre briques, puis la campagne. Tout se fait dans la console admin,
accessible par tunnel SSH sur **http://localhost:8400** (voir docs/02-deploiement.md).

## 3.1 Sending Profile (envoi des emails via Gmail)

Gophish a besoin d'un serveur SMTP pour envoyer les emails. L'exemple ci-dessous utilise un
compte **Gmail**, gratuit et suffisant pour un exercice de quelques dizaines d'envois. Le
principe est le même avec un autre fournisseur (Brevo, Mailgun, Amazon SES).

> **Point important.** Gmail n'accepte pas ton mot de passe habituel pour le SMTP. Il faut
> d'abord activer la **validation en deux étapes (2FA)**, puis créer un **mot de passe
> d'application** dédié de 16 caractères. C'est ce mot de passe que l'on met dans Gophish,
> jamais ton mot de passe Google normal.

### a. Activer la validation en deux étapes (2FA)

La 2FA est obligatoire : sans elle, l'option « mot de passe d'application » n'apparaît pas.

1. Ouvre https://myaccount.google.com/security (connecté à ton compte Gmail).
2. Rubrique **« Comment vous connecter à Google »**, clique sur **Validation en deux
   étapes**, puis **Commencer**.
3. Suis les étapes (numéro de téléphone ou application d'authentification). À la fin, l'écran
   affiche **« Activée »**.

### b. Créer un mot de passe d'application

1. Ouvre https://myaccount.google.com/apppasswords (ou tape « mots de passe des
   applications » dans la barre de recherche des paramètres Google).
2. Dans **« Nom de l'application »**, mets par exemple `Gophish`, puis clique **Créer**.
3. Google affiche un code de **16 lettres** en 4 groupes de 4, par exemple
   `abcd efgh ijkl mnop`. **Copie-le tout de suite** : il ne s'affiche qu'une seule fois.
4. Les espaces ne comptent pas : tu peux saisir `abcdefghijklmnop`. C'est ce code qui sert de
   mot de passe SMTP.

> Garde ce code uniquement le temps de la campagne. Après la démo, reviens sur la même page
> et **supprime** le mot de passe d'application `Gophish`.

### c. Renseigner le Sending Profile dans Gophish

Dans la console : **Sending Profiles > New Profile**

| Champ | Valeur |
|-------|--------|
| Name | `Gmail projet` |
| From | `Ressources Humaines <ton.adresse@gmail.com>` |
| Host | `smtp.gmail.com:587` |
| Username | `ton.adresse@gmail.com` (l'adresse complète) |
| Password | le mot de passe d'application de 16 caractères (étape b) |

- Laisse **Ignore Certificate Errors** décoché.
- Clique **Send Test Email**, mets ta propre adresse, puis **Send**. Tu dois recevoir le
  message (regarde aussi le dossier spam). S'il arrive, le profil est bon.

> Les identifiants se saisissent **ici**, dans Gophish, jamais dans le dépôt Git.

**À savoir avec Gmail :**

- L'adresse **From** reste ton adresse Gmail : Gmail ne laisse pas usurper un autre domaine.
  Pour l'exercice c'est accepté, on reste entre volontaires et le but est de montrer les
  indices (voir [`04-ethique-nettoyage.md`](04-ethique-nettoyage.md)).
- Gmail limite à environ **500 destinataires par jour** sur un compte gratuit. C'est
  largement suffisant pour l'exercice.
- Port **587** (STARTTLS) recommandé ; le **465** (SSL) fonctionne aussi selon les cas.

**Si le test échoue :**

| Message | Cause / remède |
|---------|----------------|
| `Username and Password not accepted` | Tu as mis ton mot de passe Google habituel : utilise le mot de passe d'application (étape b). Ou la 2FA n'est pas activée (étape a). |
| `535 5.7.8` / authentification refusée | Même cause : mot de passe d'application manquant ou mal recopié (recopie les 16 lettres sans faute). |
| Rien ne part, erreur de connexion | Vérifie `smtp.gmail.com:587` dans **Host** (le port est collé à l'hôte, séparé par deux-points). |
| L'email arrive en spam | Normal avec une adresse Gmail « grand public ». Pour l'exercice entre volontaires, préviens-les de regarder leurs spams. |

## 3.2 Landing Page (la fausse page)

**Landing Pages > New Page.** Donne un nom, puis colle le contenu de
[`../templates/landing/portail-intranet.html`](../templates/landing/portail-intranet.html).

> **Piège fréquent.** L'éditeur est en mode visuel par défaut : si tu colles le HTML tel
> quel, Gophish l'enregistre comme du texte et la page s'affiche en code brut. Clique d'abord
> sur le bouton **`<>` (Source)** dans la barre d'outils, efface ce qu'il y a, puis colle le
> HTML en mode Source. Reclique sur `<>` pour vérifier que la vraie page s'affiche.

- Coche **Capture Submitted Data** (on mesure que le formulaire a été soumis).
- Laisse **Capture Passwords** décoché (choix éthique : aucun mot de passe stocké).
- **Redirect to** : l'URL de la page d'explication affichée après la soumission. **En local**,
  lance le petit conteneur nginx fourni (voir
  [`01-installation-locale.md`](01-installation-locale.md), section 1.7) et mets :

  ```
  http://localhost:8402
  ```

  Sur le VPS, héberge [`page-exercice.html`](../templates/landing/page-exercice.html) sur une
  URL publique et mets cette URL à la place.

## 3.3 Email Template

**Email Templates > New Template**, objet :
`Action requise : accusé de lecture de la charte télétravail avant le 19 mars`
puis colle [`../templates/email/charte-teletravail.html`](../templates/email/charte-teletravail.html).
Les variables `{{.FirstName}}`, `{{.URL}}`, `{{.Tracker}}` sont déjà en place.

## 3.4 Users & Groups (les volontaires)

**Users & Groups > New Group**. Ajoute uniquement les camarades qui ont dit oui, avec leur
vraie adresse (puisqu'on envoie de vrais emails) et un prénom.

## 3.5 Lancer la campagne

**Campaigns > New Campaign** :

| Champ | Valeur |
|-------|--------|
| Name | Test sensibilisation |
| Email Template | celui créé |
| Landing Page | celle créée |
| URL | `https://kalao.hamidnd.me` |
| Sending Profile | Gmail projet |
| Groups | ton groupe de volontaires |

Le champ **URL** est l'adresse que verront les participants : celle de la fausse page, pas la
console admin. Clique **Launch Campaign** (ou programme l'envoi).

- **Sur le VPS** : `https://kalao.hamidnd.me`, servi par nginx.
- **En local** (pour tester toi-même) : `http://localhost:8401`. Le lien ne fonctionne alors
  que depuis ta propre machine, ce qui suffit pour vérifier le parcours de bout en bout.

## 3.6 Suivre les résultats

La page de campagne montre un entonnoir en direct : *Sent → Opened → Clicked → Submitted Data*.
Pour le rapport : **Export Results** (CSV).

| État Gophish | KPI du dossier |
|--------------|----------------|
| Email Opened | taux d'ouverture |
| Clicked Link | taux de clic |
| Submitted Data | taux de saisie |
| Email Reported | taux de signalement (indicateur principal) |
