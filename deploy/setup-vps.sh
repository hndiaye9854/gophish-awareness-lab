#!/usr/bin/env bash
# Prepare un VPS Ubuntu/Debian pour la stack : Docker, puis rappels pare-feu.
# Le reverse proxy (nginx) et le TLS (Cloudflare) sont geres par toi, hors de ce script.
# Usage : bash deploy/setup-vps.sh
set -euo pipefail

echo "==> Mise a jour du systeme"
sudo apt-get update -y && sudo apt-get upgrade -y

echo "==> Installation de Docker Engine + plugin Compose"
if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sudo sh
fi
sudo usermod -aG docker "$USER" || true

echo
echo "==> Pare-feu : rappels"
echo "   - Ouvre uniquement 22 (SSH), 80 et 443 (servis par ton nginx)."
echo "   - N'ouvre PAS 8400 ni 8401 : ils sont lies a 127.0.0.1 et ne doivent"
echo "     rester accessibles que localement, via nginx et le tunnel SSH."
if command -v ufw >/dev/null 2>&1; then
  echo "   Exemple :"
  echo "     sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable"
fi

echo
echo "==> Termine. Deconnecte-toi puis reconnecte-toi (groupe docker),"
echo "   puis suis docs/01-deploiement.md."
