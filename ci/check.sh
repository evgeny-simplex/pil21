#!/bin/bash
set -uo pipefail

run=$1
shift
status=0
for k in pil21 lib; do
   for t in sotest calls reflect; do
      if [ -f "$run/$k/$t" ]; then
         echo "== $k: $t"
         (cd "$run/$k" && HOME=$PWD "$@" "./$t") || status=1
      fi
   done
done
exit $status
