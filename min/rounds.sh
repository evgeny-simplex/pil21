#!/bin/sh
set -e

n=$1
shift
r=1
while [ "$r" -le "$n" ]; do
   for k in minlib so min; do
      cd "$k"
      echo "$k empty"
      ../wall "$@" ./empty 2>&1
      echo "$k sotest"
      if [ "$r" -eq 1 ]; then
         ../wall "$@" ./sotest 2>&1
      else
         ../wall "$@" ./sotest 2>&1 > /dev/null
      fi
      cd ..
   done
   r=$((r + 1))
done
