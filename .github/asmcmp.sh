#!/bin/bash
old=$1
new=$2
shift 2
body() {
   awk -v f="$2" '$0 == f":" {p = 1; next} p && /^\.Lfunc_end/ {exit} p && /^\t[a-z]/ {print}' "$1"
}
for f in "$@"; do
   echo "$f: $(body "$old" "$f" | wc -l) -> $(body "$new" "$f" | wc -l) instructions"
done
for f in "$@"; do
   if ! diff -q <(body "$old" "$f") <(body "$new" "$f") > /dev/null; then
      echo "### $f"
      diff <(body "$old" "$f") <(body "$new" "$f") | head -30
   fi
done
