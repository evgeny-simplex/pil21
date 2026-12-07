#!/bin/bash
set -uo pipefail

p=$1
x=$2
mode=$3
status=0
for f in base.ll base.so.ll ext.ll ht.ll; do
   echo "== pil21 src/$f"
   node ci/llcanon.mjs "$p/src/$f" "$x/src/$f" || status=1
done
plib=$(ci/lib.sh "$p")
lib=$(ci/lib.sh "$x")
if [ -n "$plib" ]; then
   echo "== $lib src/base.so.ll"
   node ci/llcanon.mjs "$p/$plib/src/base.so.ll" "$x/$lib/src/base.so.ll" || status=1
fi
if [ "$mode" = report ]; then
   echo "generated code may differ in this commit"
   exit 0
fi
exit $status
