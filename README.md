# Awareness Lab : démo de phishing contrôlée

Stack conteneurisée pour **monter, déployer et démontrer** une campagne de sensibilisation
au phishing avec [Gophish](https://getgophish.com/), dans le cadre du mini-projet 2 de
formation en cybersécurité.

> **Cadre.** Exercice pédagogique, sur des **participants volontaires et informés**.
> Lire [`CONSENT.md`](CONSENT.md) avant tout envoi. La fausse page **n'enregistre pas les
> mots de passe**. Tout se supprime après la démo (`deploy/teardown.sh`).

## Ce que ça fait

- Gophish prêt à l'emploi, en conteneur, construit à partir d'une release officielle épinglée.
- Publié sur la boucle locale uniquement : le TLS et le reverse proxy restent gérés par toi
  (nginx + Cloudflare sur le VPS).
- Déployable en quelques commandes, reproductible à l'identique.
- Modèles fournis : email d'exercice, fausse page de connexion, page d'explication.
- Scripts de préparation du VPS, de sauvegarde des résultats et de suppression complète.

## Architecture

```
            Internet (participants volontaires)
                         |
                   Cloudflare (TLS public)
                         |
                   nginx (443, certificat d'origine Cloudflare)
                         |
            127.0.0.1:8401  ->  Gophish (fausse page)
            127.0.0.1:8400  ->  Gophish (console admin, via tunnel SSH)
                         |
                   conteneur gophish
                   base SQLite dans un volume
```

- `kalao.hamidnd.me` : fausse page vue par les participants, proxifiée par nginx.
- Console d'administration : non publiée, accessible par tunnel SSH sur `localhost:8400`.
- Gophish n'écoute que sur `127.0.0.1` : rien n'est exposé directement à Internet.

## Démarrage rapide (local, pour répéter)

```bash
cp .env.example .env
docker compose up -d --build
docker compose logs gophish | grep -i password   # mot de passe admin initial
```

- Console : http://localhost:8400
- Fausse page : http://localhost:8401

## Déploiement sur le VPS

Résumé (détails dans [`docs/01-deploiement.md`](docs/01-deploiement.md)) :

```bash
git clone https://github.com/<ton-compte>/<ton-repo>.git awareness-lab && cd awareness-lab
bash deploy/setup-vps.sh                 # Docker
cp .env.example .env && nano .env        # PHISH_DOMAIN, ADMIN_DOMAIN
docker compose up -d --build
docker compose logs gophish | grep -i password
# puis nginx : voir deploy/nginx-kalao.conf.example
```

Pré-requis : un enregistrement DNS Cloudflare `kalao` vers l'IP du VPS, et un certificat
d'origine Cloudflare installé pour nginx.

## Documentation

| Fichier | Contenu |
|---------|---------|
| [`docs/05-installation-locale.md`](docs/05-installation-locale.md) | installer et lancer Gophish en local, pas à pas (pour un coéquipier) |
| [`docs/01-deploiement.md`](docs/01-deploiement.md) | DNS Cloudflare, Docker, nginx, tunnel SSH, dépannage |
| [`docs/02-campagne.md`](docs/02-campagne.md) | SMTP, fausse page, email, groupe, lancement |
| [`docs/03-demo-jour-j.md`](docs/03-demo-jour-j.md) | déroulé minuté des 15 minutes |
| [`docs/04-ethique-nettoyage.md`](docs/04-ethique-nettoyage.md) | règles, données, suppression |
| [`CONSENT.md`](CONSENT.md) | consentement et message type aux participants |

## Arborescence

```
.
├── docker-compose.yml           Gophish en conteneur (ports 127.0.0.1:8400/8401)
├── .env.example                 variables (domaines, version)
├── gophish/                     Dockerfile + entrypoint (config au démarrage)
├── templates/
│   ├── email/charte-teletravail.html
│   └── landing/{portail-intranet,page-exercice}.html
├── deploy/
│   ├── setup-vps.sh             installation de Docker
│   ├── nginx-kalao.conf.example vhost nginx d'exemple
│   ├── backup-results.sh        sauvegarde de la base avant suppression
│   └── teardown.sh              suppression complète
├── docs/                        guides détaillés
├── CONSENT.md                   cadre éthique et consentement
└── LICENSE                      MIT + usage pédagogique
```

## Note sur la base de données

Gophish utilise son propre stockage interne (SQLite). Le projet n'ajoute aucune base de
données applicative. Si une base propre au projet devenait nécessaire, ce serait PostgreSQL.

## Après la démo

```bash
bash deploy/backup-results.sh   # garder les chiffres pour le rapport
bash deploy/teardown.sh         # supprimer conteneurs, base, volumes
```

## Avertissement

Projet à but **éducatif** et de **test autorisé** uniquement. N'envoie l'exercice qu'à des
personnes qui ont donné leur accord. Tu es responsable du respect des lois applicables et de
la vie privée des participants.
