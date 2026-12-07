#!/bin/bash
set -euo pipefail

cp -a pil21 gen0
cp -a pil21 gen1
git show "$GENERATOR:src/lib/llvm.l" > gen0/src/lib/llvm.l
for g in gen0 gen1; do
   make -C "$g/src" -B base.ll base.so.ll ext.ll ht.ll
   grep -v '"@src/lib/llvm.l"' "$g/lib/map" > "$g/map.src"
done
for f in src/base.ll src/base.so.ll src/ext.ll src/ht.ll map.src; do
   cmp "gen0/$f" "gen1/$f"
   echo "identical with and without include: $f, $(wc -c < "gen1/$f") bytes, sha256 $(sha256sum < "gen1/$f" | cut -c1-16)"
done
echo "lib/map lines that differ, all of them src/lib/llvm.l's own definitions: $(diff gen0/lib/map gen1/lib/map | grep -c '^>')"
echo "src/lib/llvm.l lines in lib/map without and with include: $(grep -c '"@src/lib/llvm.l"' gen0/lib/map), $(grep -c '"@src/lib/llvm.l"' gen1/lib/map); entries named include: $(grep -c '^llvm~include ' gen1/lib/map)"
echo "committed base.ll against the regenerated one"
diff pil21/src/base.ll gen1/src/base.ll | head -n 60 || true
