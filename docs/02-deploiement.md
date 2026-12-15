# 2. Deploiement sur le VPS

Objectif : Gophish en conteneur sur le VPS, la fausse page servie en HTTPS sur
`kalao.hamidnd.me` via ton nginx et Cloudflare, la console d'administration accessible
uniquement par tunnel SSH.

## 2.1 Pre-requis

- Un VPS Ubuntu 22.04 ou Debian 12, avec acces SSH.
- nginx deja installe sur le VPS (ton reverse proxy).
- Le domaine `hamidnd.me` gere dans Cloudflare.

## 2.2 Chaine reseau

```
Cloudflare (TLS public)
      |
   nginx (443, certificat d'origine Cloudflare)
      |
Gophish  127.0.0.1:8401  (fausse page)
         127.0.0.1:8400  (console admin, tunnel SSH)
```

Gophish ne publie ses ports que sur `127.0.0.1`. Rien n'est joignable directement depuis
Internet : seul nginx expose le 443.

## 2.3 DNS Cloudflare

Dans Cloudflare, ajoute un enregistrement pour le sous-domaine :

| Type | Nom   | Contenu (IP du VPS) | Proxy |
|------|-------|---------------------|-------|
| A    | kalao | 203.0.113.10        | Proxy active (orange) |

Puis genere un certificat d'origine (SSL/TLS > Origin Server) et dépose les deux fichiers
sur le VPS, par exemple dans `/etc/ssl/cloudflare/`. Regle le mode SSL/TLS sur **Full
(strict)** une fois le certificat en place.

> Si Cloudflare bloque la page (categorie phishing), passe l'enregistrement en DNS only
> (nuage gris) le temps de l'exercice, ou cree une regle d'exception. L'exercice reste
> entre volontaires.

## 2.4 Installer Docker

En SSH sur le VPS :

```bash
git clone https://github.com/<ton-compte>/<ton-repo>.git awareness-lab
cd awareness-lab
bash deploy/setup-vps.sh
# deconnecte-toi puis reconnecte-toi (groupe docker)
```

## 2.5 Configurer l'environnement

```bash
cp .env.example .env
nano .env
```

Laisse `PHISH_DOMAIN=kalao.hamidnd.me` et `ADMIN_DOMAIN=localhost` (acces admin par tunnel).

### (Optionnel) Verrouiller la version de Gophish

```bash
curl -fsSL -o /tmp/g.zip \
  https://github.com/gophish/gophish/releases/download/v0.12.1/gophish-v0.12.1-linux-64bit.zip
sha256sum /tmp/g.zip
# colle l'empreinte dans GOPHISH_SHA256 du .env
```

## 2.6 Lancer Gophish

```bash
docker compose up -d --build
docker compose ps
```

## 2.7 Recuperer le mot de passe admin initial

```bash
docker compose logs gophish | grep -i "please login"
```

## 2.8 Configurer nginx pour la fausse page

Copie l'exemple fourni, adapte les chemins du certificat, active le site :

```bash
sudo cp deploy/nginx-kalao.conf.example /etc/nginx/sites-available/kalao.hamidnd.me
sudo ln -s /etc/nginx/sites-available/kalao.hamidnd.me /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

Ouvre `https://kalao.hamidnd.me` : tu dois voir la page servie par Gophish (404 tant
qu'aucune campagne n'est lancee, c'est normal).

## 2.9 Acceder a la console admin (tunnel SSH)

La console n'est pas publiee. Depuis ta machine :

```bash
ssh -N -L 8400:127.0.0.1:8400 <user>@<ip-du-vps>
```

Puis ouvre `http://localhost:8400`, connecte-toi avec `admin` + le mot de passe des logs,
et change-le. Comme l'Origin est `localhost`, garde `ADMIN_DOMAIN=localhost` dans le `.env`.

## 2.10 Problemes courants

| Symptome | Cause / remede |
|----------|----------------|
| 502 sur kalao.hamidnd.me | Gophish pas demarre, ou nginx pointe sur le mauvais port. Verifie `docker compose ps` et `proxy_pass` sur 127.0.0.1:8401. |
| Erreur CSRF a la connexion admin | L'Origin ne correspond pas a `ADMIN_DOMAIN`. En tunnel SSH, garde `localhost`. |
| Erreur certificat Cloudflare | Mode SSL/TLS incoherent. Avec un certificat d'origine, utilise Full (strict). |
| Build echoue au telechargement | Verifie `GOPHISH_VERSION` et l'URL de l'archive sur GitHub Releases. |

## 2.11 Repeter en local

Sur ta machine, la meme commande fonctionne :

```bash
cp .env.example .env
docker compose up -d --build
docker compose logs gophish | grep -i password
```

- Console : http://localhost:8400
- Fausse page : http://localhost:8401
