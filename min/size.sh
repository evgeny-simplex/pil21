#!/bin/bash
set -euo pipefail

run=$1/run
for k in minlib so min; do
   f=$(ls "$run/$k"/*.so)
   echo "$k: $f, $(wc -c < "$f") bytes, $(llvm-nm -D --defined-only "$f" | wc -l) exported symbols"
   llvm-size -A "$f"
   echo "$k: relocations by type"
   llvm-readelf -r "$f" | awk '$3 ~ /^R_/ { print $3 }' | sort | uniq -c
done
echo "Lisp files read at start by so and min"
wc -c "$run/so/lib.l" "$run/so/lib/misc.l"
