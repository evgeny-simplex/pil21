#!/bin/bash
set -euo pipefail

t=t32
mkdir "$t"
git -C orig archive HEAD | tar -x --one-top-level="$t/pil21"
patch -p1 -d "$t/pil21" < ci/armv7.patch
cp -a minlib-orig/minlib "$t/minlib"
for p in v8/armv7/minlib/*.patch; do
   patch -p1 -d "$t/minlib" < "$p"
done
node split/split.mjs "$t/pil21" "$t/minlib" "$t/out" | tee "$t/split.txt"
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
make -C orig/src ../lib/sysdefs ../bin/picolisp
vars=(TARGET=armv7a-linux-gnueabihf PTR32=1 OS=Linux CPU=armv7l STRIP=arm-linux-gnueabihf-strip)
make -C "$t/pil21/src" so "${vars[@]}" PIL="$PWD/orig/pil"
make -C "$t/core/src" so "${vars[@]}" PIL="$PWD/orig/pil"
make -C "$t/minlib/src" "${vars[@]}" PIL="$PWD/orig"
make -C "$t/core/picolisp-lib/src" "${vars[@]}" PIL="$PWD/orig"
