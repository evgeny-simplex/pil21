#!/bin/bash
set -euo pipefail

run=$1
shift
status=0
for k in so min; do
   echo "== $k"
   (cd "$run/$k" && HOME=$PWD "$@" ./calls) || status=$?
done
exit $status
