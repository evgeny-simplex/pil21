#!/bin/bash
set -uo pipefail

p=$1
src=gen1/src
ll=$src/base.$p.ll
so=$(cat "$src/lib/so.l")
printf '%s\n' "${so/   main )/   main $(cat "min/$p.txt") )}" > "$src/lib/$p.l"
echo "excluded beyond so.l: $(wc -w < "min/$p.txt") names"
(cd "$src" && ../pil lib/llvm.l -quiche "lib/$p.l" main.l -bye > "base.$p.ll")
gen=$?
echo "generator exit status $gen, $(grep -c '^define ' "$ll") functions"
rm -f "$src/base.map"
echo "phi call void: $(grep -c 'phi call void' "$ll") lines, in: $(awk '/^define / { match($0, /@[^(]+/); f = substr($0, RSTART, RLENGTH) } /phi call void/ { print f }' "$ll" | sort | xargs)"
other=$(awk '/^define / { match($0, /@[^(]+/); f = substr($0, RSTART, RLENGTH) } /^}/ { f = "" } f && /@llvm\.donothing\(\)/ && !/^  call void @llvm\.donothing\(\)$/ && !/phi call void/ { n[f]++ } f && / (i1|i8|i32|i64|i8\*) void([, ]|$)/ { n[f]++ } END { for (k in n) print k, n[k] }' "$ll" | sort | xargs)
echo "other operands that are an excluded call or void, by function: ${other:-none}"
echo "opt:"
opt -O2 -o /dev/null "$ll" 2>&1 | head -n 4
exit $((gen || PIPESTATUS[0]))
