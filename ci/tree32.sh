#!/bin/bash
set -euo pipefail

t=$1
mkdir "$t"
git -C orig archive HEAD | tar -x --one-top-level="$t/pil21"
patch -p1 -d "$t/pil21" < ci/armv7.patch
cp -a minlib-orig/minlib "$t/minlib"
for p in v8/armv7/minlib/*.patch; do
   patch -p1 -d "$t/minlib" < "$p"
done
node split/split.mjs "$t/pil21" "$t/minlib" "$t/out" > "$t/split.txt"
node -e 'const r = require(process.argv[1]); console.log(JSON.stringify({ core: r.core, pil: r.pil, min: r.min, changed: r.changed, cross: r.cross, problems: r.problems }))' "$PWD/$t/out/split.json"
cp -a "$t/pil21" "$t/core"
cp -a "$t/out/core" "$t/core/core"
cp -a "$t/out/src/." "$t/core/src/"
cp -a "$t/minlib" "$t/core/picolisp-lib"
cp -a "$t/out/picolisp-lib/src/." "$t/core/picolisp-lib/src/"
for f in $(node -e 'for (const f of require(process.argv[1]).removed.pil) console.log(f)' "$PWD/$t/out/split.json"); do
   rm "$t/core/src/$f"
done
for f in $(node -e 'for (const f of require(process.argv[1]).removed.min) console.log(f)' "$PWD/$t/out/split.json"); do
   rm "$t/core/picolisp-lib/src/$f"
done
