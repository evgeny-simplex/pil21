#!/bin/bash
set -uo pipefail

run=$1
shift
status=0
for k in orig-so core-so orig-lib core-lib; do
   echo "== $k: sotest"
   (cd "$run/$k" && "$@" ./sotest) || status=1
   echo "== $k: calls"
   (cd "$run/$k" && HOME=$PWD "$@" ./calls) || status=1
done
exit $status
