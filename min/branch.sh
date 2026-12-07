#!/bin/bash
set -euo pipefail

src=gen1/src
make -C "$src" lib.so.bc
(cd "$src" && ../pil lib/llvm.l -quiche ../../min/branch.l main.l -bye > base.branch.ll)
rm "$src/base.map"
for f in _Zap _Put _Prop _SetCol _PropCol _Def rdOpen wrOpen; do
   echo "$f in base.branch.ll"
   awk "/^define .* @$f\\(/,/^}/" "$src/base.branch.ll" | grep -n -B6 -A6 'llvm.donothing' || true
done
opt -O2 -o "$src/base.branch.bc" "$src/base.branch.ll"
llvm-link -o "$src/branch.so.bc" "$src/base.branch.bc" "$src/lib.so.bc"
llc "$src/branch.so.bc" -relocation-model=pic -o "$src/branch.so.s"
mkdir -p branch/lib
clang "$src/branch.so.s" -o branch/branch.so -shared
cp pil21/lib.l branch/
cp pil21/lib/misc.l branch/lib/
clang -O2 -o branch/sotest v8/armv7/sotest.c -L branch -l:branch.so -ldl -lm -Wl,-rpath,"$PWD/branch"
cd branch
./sotest
