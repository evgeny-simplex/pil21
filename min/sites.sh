#!/bin/bash
set -uo pipefail

s=$1
f=$2
c=$3
body=$(mktemp)
awk -v f="$f:" '$1 == f { on = 1 } on { print } on && /^\.Lfunc_end/ { exit }' "$s" > "$body"
for n in $(grep -n -E "^\s+bl\s+$c\b" "$body" | cut -d: -f1); do
   echo "== bl $c in $f: $(sed -n "$((n > 6 ? n - 6 : 1)),$((n + 4))p" "$body" | sed -E 's/@.*//; s/^\s+//; s/\s+/ /g; s/ $//' | grep -vE '^$|:$' | paste -sd ';' | sed 's/;/; /g')"
done
