#!/bin/bash
set -uo pipefail

a=$1
b=$2
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
status=0
echo "llvm-diff, the functions:"
llvm-diff "$a" "$b" 2>&1 | cut -c1-200
if [ "${PIPESTATUS[0]}" != 0 ]; then
   status=1
fi
for k in a b; do
   f=${!k}
   grep '^define ' "$f" | LC_ALL=C sort > "$dir/$k.headers"
   grep ' = private constant ' "$f" | sed 's/^@\$[0-9]* = //' | LC_ALL=C sort > "$dir/$k.strings"
   awk '
      /^define / { fn = 1 }
      fn { if ($0 == "}") fn = 0; next }
      / = private constant / { next }
      /^@[^ ]* = .*\[$/ {
         e = $0
         while ((getline l) > 0) { e = e " " l; if (l ~ /^\]/ || l ~ /\]$/) break }
         print e
         next
      }
      NF { print }
   ' "$f" | LC_ALL=C sort > "$dir/$k.rest"
   grep '^define ' "$f" | sed 's/(.*//' > "$dir/$k.order"
done
for p in headers strings rest; do
   if diff "$dir/a.$p" "$dir/b.$p" > "$dir/$p.diff"; then
      echo "same $p"
   else
      echo "DIFF $p:"
      cut -c1-200 "$dir/$p.diff"
      status=1
   fi
done
if cmp -s "$dir/a.order" "$dir/b.order"; then
   echo "definitions in the same order"
else
   echo "definitions in another order"
fi
exit $status
