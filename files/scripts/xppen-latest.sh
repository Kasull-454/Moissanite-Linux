#!/usr/bin/env bash
# xppen-latest.sh — trova l'ultimo driver Linux XP-Pen dalla pagina download di un modello.
#
# Come funziona il sito (verificato il 10/12/2026):
#   1) la pagina del modello elenca i driver in blocchi "driver_item" con il nome file
#      in <h3 class="driver_item_title"> e un link <a data-id=.. data-pid=.. data-ext=..>;
#   2) il link vero è /download/file.html?id=ID&pid=PID&ext=EXT, che risponde con un
#      redirect 302 al file su download01.xp-pen.com (il percorso cambia a ogni versione,
#      quindi non si può indovinare: va sempre letto dal redirect).
#
# Uso:
#   xppen-latest.sh [-p URL_PAGINA] [-t rpm|deb|tar.gz] [-d CARTELLA]
#     senza -d: stampa "NOME_FILE<TAB>URL" e non scarica nulla
#     con   -d: scarica il file nella cartella e stampa il percorso
# Esempio in un recipe (containerfile):
#   RUN dnf5 -y install "$(/tmp/xppen-latest.sh | cut -f2)"
set -euo pipefail

PAGE="https://www.xp-pen.com/download/artist-15-6-pro-v2.html"
TYPE="rpm"
DEST=""
UA="Mozilla/5.0 (X11; Linux x86_64)"

while getopts "p:t:d:h" opt; do
  case "$opt" in
    p) PAGE="$OPTARG" ;;
    t) TYPE="$OPTARG" ;;
    d) DEST="$OPTARG" ;;
    *) sed -n '2,17p' "$0"; exit 0 ;;
  esac
done

html="$(curl -fsSL -A "$UA" "$PAGE")"

# Estrae "nome_file id pid ext" per ogni driver Linux, tiene il tipo voluto,
# e sceglie la versione più alta (sort -V sul nome file).
line="$(printf '%s' "$html" | python3 -I -c '
import re, sys
s = sys.stdin.read()
pat = r"<h3 class=\"driver_item_title\">\s*(XPPenLinux[^<]*?)\s*</h3>.*?data-id=\"(\d+)\" data-pid=\"(\d+)\" data-ext=\"([^\"]+)\""
for m in re.finditer(pat, s, re.S):
    print(*m.groups())
' | awk -v t=".${TYPE}" 'substr($1, length($1)-length(t)+1) == t' | sort -V -k1,1 | tail -n1)"

if [ -z "$line" ]; then
  echo "Nessun pacchetto .$TYPE trovato su $PAGE (la struttura della pagina è cambiata?)" >&2
  exit 1
fi
read -r name id pid ext <<<"$line"

# Segue solo il primo redirect per leggere l'URL finale, senza scaricare.
loc="$(curl -fsS -o /dev/null -A "$UA" -w '%{redirect_url}' \
  "https://www.xp-pen.com/download/file.html?id=${id}&pid=${pid}&ext=${ext}")"
[ -n "$loc" ] || { echo "Nessun redirect per id=$id: il sito ha cambiato meccanismo?" >&2; exit 1; }
case "$loc" in //*) loc="https:$loc" ;; esac

if [ -z "$DEST" ]; then
  printf '%s\t%s\n' "$name" "$loc"
else
  mkdir -p "$DEST"
  curl -fL --retry 3 -A "$UA" -o "$DEST/$name" "$loc"
  echo "$DEST/$name"
fi
