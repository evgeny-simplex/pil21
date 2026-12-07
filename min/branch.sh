#!/bin/bash
set -euo pipefail

p=$1
shift
src=gen1/src
make -C "$src" lib.so.bc
(cd "$src" && ../pil lib/llvm.l -quiche "../../min/$p.l" main.l -bye > "base.$p.ll")
rm "$src/base.map"
for f in "$@"; do
   echo "$f in base.$p.ll"
   awk "/^define .* @$f\\(/,/^}/" "$src/base.$p.ll" | grep -n -B6 -A6 'llvm.donothing' || true
done
opt -O2 -o "$src/base.$p.bc" "$src/base.$p.ll"
llvm-link -o "$src/$p.so.bc" "$src/base.$p.bc" "$src/lib.so.bc"
llc "$src/$p.so.bc" -relocation-model=pic -o "$src/$p.so.s"
mkdir -p "$p/lib"
clang "$src/$p.so.s" -o "$p/$p.so" -shared
cp pil21/lib.l "$p/"
cp pil21/lib/misc.l "$p/lib/"
clang -O2 -o "$p/sotest" v8/armv7/sotest.c -L "$p" -l:"$p.so" -ldl -lm -Wl,-rpath,"$PWD/$p"
cd "$p"
./sotest
