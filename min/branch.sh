#!/bin/bash
set -euo pipefail

p=$1
x=$2
shift 2
src=gen1/src
so=$(cat "$src/lib/so.l")
printf '%s\n' "${so/   main )/   main $x )}" > "$src/lib/$p.l"
cat "$src/lib/$p.l"
make -C "$src" lib.so.bc
(cd "$src" && ../pil lib/llvm.l -quiche "lib/$p.l" main.l -bye > "base.$p.ll")
rm "$src/base.map"
for f in "$@"; do
   echo "$f in base.$p.ll"
   awk "/^define .* @$f\\(/,/^}/" "$src/base.$p.ll" | grep -n -B6 -A6 'llvm.donothing' || true
done
echo "phi call void: $(grep -c 'phi call void' "$src/base.$p.ll") lines, in: $(awk '/^define / { match($0, /@[^(]+/); f = substr($0, RSTART, RLENGTH) } /phi call void/ { print f }' "$src/base.$p.ll" | sort | xargs)"
if ! opt -O2 -o "$src/base.$p.bc" "$src/base.$p.ll" 2> "$src/opt.$p.txt"; then
   cat "$src/opt.$p.txt"
   n=$(grep -o -m 1 "base\.$p\.ll:[0-9]*" "$src/opt.$p.txt" | cut -d: -f2)
   echo "in: $(head -n "$n" "$src/base.$p.ll" | grep '^define' | tail -n 1)"
   exit 1
fi
llvm-link -o "$src/$p.so.bc" "$src/base.$p.bc" "$src/lib.so.bc"
llc "$src/$p.so.bc" -relocation-model=pic -o "$src/$p.so.s"
mkdir -p "$p/lib"
clang "$src/$p.so.s" -o "$p/$p.so" -shared
cp pil21/lib.l "$p/"
cp pil21/lib/misc.l "$p/lib/"
clang -O2 -o "$p/sotest" v8/armv7/sotest.c -L "$p" -l:"$p.so" -ldl -lm -Wl,-rpath,"$PWD/$p"
cd "$p"
./sotest
