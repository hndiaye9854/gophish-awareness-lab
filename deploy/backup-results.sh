#!/usr/bin/env bash
# Sauvegarde la base Gophish (résultats de campagne) AVANT suppression.
# À lancer depuis la racine du projet, sur le VPS.
# Usage : bash deploy/backup-results.sh
set -euo pipefail

STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="exports/gophish-${STAMP}.db"
mkdir -p exports

echo "==> Copie de la base Gophish depuis le volume du conteneur"
docker compose cp gophish:/data/gophish.db "${OUT}"

echo "==> Sauvegardé : ${OUT}"
echo "   Pense à exporter aussi les CSV de résultats depuis la console Gophish"
echo "   (bouton Export Results sur la campagne) pour un rendu lisible."
echo
echo "   Rappel : ce fichier peut contenir des données issues du test."
echo "   Garde-le hors du dépôt Git et supprime-le une fois le projet rendu."
