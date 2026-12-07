#!/usr/bin/env bash
# Supprime TOUT : conteneurs, volumes (base de données incluse), images, réseaux.
# À lancer après la démo et le rendu. Action irréversible.
# Usage : bash deploy/teardown.sh
set -euo pipefail

echo "Ceci va supprimer les conteneurs, la base Gophish et les volumes."
read -r -p "Confirmer la suppression complète ? (tape OUI) : " ans
if [ "$ans" != "OUI" ]; then
  echo "Annulé."
  exit 1
fi

echo "==> Arrêt et suppression des conteneurs + volumes"
docker compose down -v --remove-orphans

echo "==> Suppression de l'image Gophish construite"
docker image rm "awareness-lab/gophish:${GOPHISH_VERSION:-0.12.1}" 2>/dev/null || true

echo "==> Nettoyage terminé."
echo "   Vérifie qu'il ne reste rien :  docker ps -a   et   docker volume ls"
echo "   Supprime aussi le dossier exports/ s'il contient des sauvegardes de test."
