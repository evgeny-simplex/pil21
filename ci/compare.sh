#!/bin/bash
set -uo pipefail

status=0
for f in base.ll base.so.ll ext.ll ht.ll; do
   echo "== pil21 src/$f"
   node ci/llcanon.mjs "orig/src/$f" "src/$f" || status=1
done
echo "== Minlib src/base.so.ll"
node ci/llcanon.mjs minlib-orig/minlib/src/base.so.ll picolisp-lib/src/base.so.ll || status=1
exit $status
