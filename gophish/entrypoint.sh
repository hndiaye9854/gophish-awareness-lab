#!/bin/sh
# Genere la config Gophish au demarrage a partir des variables d'environnement.
# Gophish tourne en clair ; le TLS est gere en amont par nginx et Cloudflare.
set -eu

ADMIN_DOMAIN="${ADMIN_DOMAIN:-localhost}"

cat > /opt/gophish/config.json <<EOF
{
  "admin_server": {
    "listen_url": "0.0.0.0:3333",
    "use_tls": false,
    "trusted_origins": ["${ADMIN_DOMAIN}"]
  },
  "phish_server": {
    "listen_url": "0.0.0.0:8080",
    "use_tls": false
  },
  "db_name": "sqlite3",
  "db_path": "/data/gophish.db",
  "migrations_prefix": "db/db_",
  "logging": {
    "filename": "",
    "level": "info"
  }
}
EOF

echo "[entrypoint] Gophish configure. Origin admin de confiance : ${ADMIN_DOMAIN}"
echo "[entrypoint] Le mot de passe admin initial s'affiche ci-dessous au tout premier demarrage."

exec /opt/gophish/gophish
