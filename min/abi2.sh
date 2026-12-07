#!/bin/bash
set -uo pipefail

s=arm/pil21/src/picolisp.so.s
for f in _Ctty _Sync; do
   echo "== $f: instructions after bl read and bl write"
   awk -v f="$f:" '$1 == f { on = 1 } on { print } on && /^\.Lfunc_end/ { exit }' "$s" | grep -A4 -E '^\s+bl\s+(read|write)\b'
done
