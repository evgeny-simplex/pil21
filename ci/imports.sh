#!/bin/bash
set -uo pipefail

old=$1
new=$2
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
for k in old new; do
   nm -D --undefined-only "${!k}" > "$dir/$k.nm" || exit 2
   awk '{ print $NF }' "$dir/$k.nm" | LC_ALL=C sort -u > "$dir/$k"
   test -s "$dir/$k" || exit 2
done
printf '%-36s %-36s\n' "Minlib 26.8.6 ($(wc -l < "$dir/old"))" "picolisp-lib ($(wc -l < "$dir/new"))"
LC_ALL=C join -a1 -a2 -e - -o 1.1,2.1 "$dir/old" "$dir/new" | while read -r a b; do
   printf '%-36s %-36s\n' "$a" "$b"
done
extra=$(LC_ALL=C comm -13 "$dir/old" "$dir/new")
if [ -n "$extra" ]; then
   echo "imports only picolisp-lib has: $extra"
   exit 1
fi
echo "picolisp-lib's imports are a subset of Minlib 26.8.6's"
