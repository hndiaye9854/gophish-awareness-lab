# 1. Installation et lancement en local

Objectif : permettre a un coequipier de lancer Gophish sur sa propre machine, pour
s'entrainer ou rejouer la demo, sans VPS, sans nginx et sans Cloudflare. Tout reste sur
la machine locale : Gophish n'ecoute que sur `127.0.0.1`, rien n'est expose a Internet.

Les commandes sont donnees pour Git Bash (fournis avec Git pour Windows), qui fonctionne
aussi sur macOS et Linux. Les equivalents PowerShell sont indiques quand c'est utile.

## 1.1 Ce dont tu as besoin

| Outil | Role | Ou l'obtenir |
|-------|------|--------------|
| Git | Recuperer le projet | https://git-scm.com/downloads |
| Docker Desktop (Windows, macOS) ou Docker Engine (Linux) | Construire et lancer le conteneur | https://docs.docker.com/get-docker/ |

Details selon le systeme :

- **Windows 10/11** : installe Docker Desktop. Il active WSL 2 tout seul si besoin
  (accepte le redemarrage). Lance Docker Desktop et attends que l'icone indique
  "Engine running" avant les commandes `docker`.
- **macOS** : installe Docker Desktop (version Apple Silicon ou Intel selon ton Mac),
  puis lance-le.
- **Linux** : installe Docker Engine et le plugin Compose, puis ajoute ton utilisateur
  au groupe `docker` (deconnexion/reconnexion ensuite).

Pour verifier que tout est pret :

```bash
git --version
docker --version
docker compose version
```

Les trois commandes doivent repondre une version. Si `docker` repond une erreur de
connexion au daemon, c'est que Docker n'est pas demarre (voir 1.9).

## 1.2 Recuperer le projet

Si tu as l'URL du depot :

```bash
git clone <url-du-depot> awareness-lab
cd awareness-lab
```

Sinon, si on t'a fourni le dossier en archive, decompresse-le et place-toi dedans :

```bash
cd chemin/vers/gophish-awareness-lab
```

Tu dois voir, a la racine, le fichier `docker-compose.yml` et le dossier `gophish/`.

## 1.3 Preparer la configuration

Copie le fichier d'exemple en `.env` :

```bash
cp .env.example .env
```

Sous PowerShell : `Copy-Item .env.example .env`

Pour un usage local, aucune modification n'est necessaire. Les valeurs par defaut
conviennent :

- `ADMIN_DOMAIN=localhost` : la console d'admin s'ouvre sur `localhost`, l'origine de
  confiance est donc correcte.
- `PHISH_DOMAIN` sert seulement de rappel ; en local on ouvre la fausse page par
  `localhost:8401`.
- Les identifiants SMTP ne se mettent jamais dans `.env` : ils se saisissent dans Gophish
  (voir `docs/03-campagne.md`).

## 1.4 Demarrer Gophish

Assure-toi que Docker tourne (icone Docker Desktop active sous Windows et macOS), puis :

```bash
docker compose up -d --build
```

La premiere fois, Docker telecharge l'image de base et le binaire Gophish, puis construit
l'image. Cela prend quelques minutes. Les fois suivantes, le demarrage est immediat.

Verifie que le conteneur tourne :

```bash
docker compose ps
```

La colonne d'etat doit afficher `running` (ou `Up`).

## 1.5 Recuperer le mot de passe admin initial

Au tout premier demarrage, Gophish genere un mot de passe pour le compte `admin` et
l'ecrit dans les logs. Affiche-le :

```bash
docker compose logs gophish | grep -i "please login"
```

Si cette ligne ne s'affiche pas, c'est que le conteneur a deja demarre une fois (le mot de
passe n'apparait qu'au premier lancement). Dans ce cas, deux options : te servir du mot de
passe deja note, ou repartir d'une base vierge (voir 1.8, suppression complete).

## 1.6 Ouvrir Gophish

Deux adresses, dans ton navigateur :

| Adresse | Ce que c'est |
|---------|--------------|
| http://localhost:8400 | Console d'administration (creation des campagnes) |
| http://localhost:8401 | Serveur de la fausse page, vu par les participants |

Dans la console :

1. Connecte-toi avec l'identifiant `admin` et le mot de passe recupere en 1.5.
2. Gophish demande de changer le mot de passe au premier acces : choisis-en un.
3. La fausse page (`localhost:8401`) renvoie une erreur 404 tant qu'aucune campagne n'est
   lancee. C'est normal : la page n'est servie que pendant une campagne active.

La suite (profil d'envoi SMTP, modele d'email, fausse page, groupe de cibles, lancement)
est decrite dans `docs/03-campagne.md`.

## 1.7 Page d'explication en local (cible du Redirect to)

Apres avoir soumis le faux formulaire, le participant est renvoye vers une page qui explique
que c'etait un exercice. En local, on sert cette page avec un petit conteneur nginx separe de
Gophish, grace au fichier `deploy/redirect-local.yml` fourni.

Depuis la racine du projet :

```bash
docker compose -f deploy/redirect-local.yml up -d
```

- Page d'explication : http://localhost:8402
- C'est cette adresse que tu mettras dans Gophish, champ **Redirect to** de la Landing Page
  (voir `docs/03-campagne.md`, section 3.2).

Le fichier `templates/landing/page-exercice.html` est monte en lecture seule : si tu le
modifies, recharge simplement la page dans le navigateur, sans reconstruire le conteneur.

Pour l'arreter :

```bash
docker compose -f deploy/redirect-local.yml down
```

Tu as maintenant les trois adresses locales du projet :

| Adresse | Role |
|---------|------|
| http://localhost:8400 | Console d'administration Gophish |
| http://localhost:8401 | Fausse page vue par les participants |
| http://localhost:8402 | Page d'explication (cible du Redirect to) |

## 1.8 Arreter, relancer, supprimer

Arreter sans rien perdre (les donnees restent dans le volume `gophish-data`) :

```bash
docker compose stop
```

Relancer plus tard :

```bash
docker compose start
```

Tout supprimer (conteneur, image locale et donnees) pour repartir de zero :

```bash
docker compose down -v
```

Le drapeau `-v` efface aussi le volume, donc la base Gophish et le compte admin. Sans lui,
les donnees sont conservees pour la prochaine fois.

## 1.9 Problemes courants

| Symptome | Cause / remede |
|----------|----------------|
| `Cannot connect to the Docker daemon` | Docker n'est pas demarre. Lance Docker Desktop (Windows, macOS) et attends "Engine running", ou demarre le service sur Linux. |
| `port is already allocated` sur 8400 ou 8401 | Un autre programme occupe le port. Ferme-le, ou change le port cote hote dans `docker-compose.yml` (par exemple `127.0.0.1:8500:3333`), puis relance. |
| La ligne du mot de passe n'apparait pas dans les logs | Le conteneur a deja demarre avant. Utilise le mot de passe deja note, ou fais `docker compose down -v` pour regenerer une base vierge. |
| Erreur CSRF a la connexion admin | L'origine ne correspond pas a `ADMIN_DOMAIN`. En local, garde `ADMIN_DOMAIN=localhost` et ouvre bien `http://localhost:8400`. |
| Le build echoue au telechargement de Gophish | Coupure reseau ou version introuvable. Verifie ta connexion et la valeur `GOPHISH_VERSION` du `.env` par rapport aux releases du projet Gophish. |
| `docker compose` repond "command not found" | Version de Docker trop ancienne. Mets Docker a jour (Compose v2 est integre), ou utilise `docker-compose` (avec le tiret) selon ton installation. |

## 1.10 A retenir

- Rien n'est publie sur Internet : les ports sont lies a `127.0.0.1`, donc accessibles
  seulement depuis la machine locale.
- La fausse page n'enregistre pas les mots de passe : seul le geste (clic, soumission) est
  mesure.
- Cet environnement est reserve a un exercice pedagogique entre participants volontaires et
  informes. Lire `CONSENT.md` avant tout envoi reel.
