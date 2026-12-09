#!/bin/bash
set -uo pipefail

entries() {
   sed -n 's/^\([^ ]*\) (\([0-9]*\) "@src\/\([^"]*\)" llvm pico)$/\1 \2 \3/p' "$1/lib/map" |
      while read -r sym n file; do
         printf '%s\t%s\n' "$sym" "$(sed -n "${n}p" "$1/src/$file")"
      done | LC_ALL=C sort
}
entries "$1" > "$1.map"
entries "$2" > "$2.map"
echo "lib/map: $(wc -l < "$1.map") and $(wc -l < "$2.map") symbols, each with the text of its source line"
diff "$1.map" "$2.map" | cut -c1-200
exit "${PIPESTATUS[0]}"
