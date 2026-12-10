#!/usr/bin/env bash
# install-xppen.sh — usato dal recipe (modulo "script"): installa nell'immagine
# l'ultimo driver Linux XP-Pen (.rpm) trovato da xppen-latest.sh.
# La pagina del modello si cambia qui sotto (XPPEN_PAGE).
set -euo pipefail

XPPEN_PAGE="https://www.xp-pen.com/download/artist-15-6-pro-v2.html"
HERE="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"

rpm_path="$(bash "$HERE/xppen-latest.sh" -p "$XPPEN_PAGE" -t rpm -d "$TMP")"
echo "Driver XP-Pen: $(basename "$rpm_path")"
dnf5 -y install "$rpm_path"
rm -rf "$TMP"
