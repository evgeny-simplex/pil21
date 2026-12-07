#!/bin/bash
set -euo pipefail

for d in picolisp-lib minlib; do
   if [ -d "$1/$d/src" ]; then
      echo "$d"
      exit 0
   fi
done
