#!/usr/bin/env bash
# install-xppen.sh — usato dal recipe (modulo "script"): installa nell'immagine
# l'ultimo driver Linux XP-Pen (.rpm) trovato da xppen-latest.sh.
# La pagina del modello si cambia qui sotto (XPPEN_PAGE).
#
# L'RPM di XP-Pen è costruito per el7 e non contiene digest: l'rpm di Fedora (>= 45)
# lo rifiuta con "does not verify: no digest". Si abbassa il livello di verifica SOLO
# per questa installazione (macro temporanea), poi lo si ripristina. Il file arriva
# comunque via HTTPS dal sito ufficiale XP-Pen.
set -euo pipefail

XPPEN_PAGE="https://www.xp-pen.com/download/artist-15-6-pro-v2.html"
HERE="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
MACRO=/etc/rpm/macros.zz-xppen-nodigest

cleanup() { rm -f "$MACRO"; rm -rf "$TMP"; }
trap cleanup EXIT

rpm_path="$(bash "$HERE/xppen-latest.sh" -p "$XPPEN_PAGE" -t rpm -d "$TMP")"
echo "Driver XP-Pen: $(basename "$rpm_path")"

mkdir -p /etc/rpm
echo '%_pkgverify_level none' > "$MACRO"
dnf5 -y install "$rpm_path"
rpm -q XPPenLinux
