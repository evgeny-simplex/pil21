#!/bin/bash
set -euo pipefail

cp -a pil21 gen0
cp -a pil21 gen1
git show "$GENERATOR:src/lib/llvm.l" > gen0/src/lib/llvm.l
for g in gen0 gen1; do
   make -C "$g/src" -B base.ll base.so.ll ext.ll ht.ll
done
for f in src/base.ll src/base.so.ll src/ext.ll src/ht.ll lib/map; do
   cmp "gen0/$f" "gen1/$f"
   echo "identical with and without extra: $f, $(wc -c < "gen1/$f") bytes, sha256 $(sha256sum < "gen1/$f" | cut -c1-16)"
done
echo "committed base.ll against the regenerated one"
diff pil21/src/base.ll gen1/src/base.ll | head -n 60 || true
