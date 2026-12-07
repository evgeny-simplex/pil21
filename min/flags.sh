#!/bin/bash
set -uo pipefail

src=gen1/src
ll=$src/base.flags.ll
so=$(cat "$src/lib/so.l")
printf '%s\n' "${so/   main )/   main $(cat min/flags.txt) )}" > "$src/lib/flags.l"
echo "excluded beyond so.l: $(wc -w < min/flags.txt) names"
(cd "$src" && ../pil lib/llvm.l -quiche lib/flags.l main.l -bye > base.flags.ll)
echo "generator exit status $?, $(grep -c '^define ' "$ll") functions"
rm -f "$src/base.map"
echo "phi call void: $(grep -c 'phi call void' "$ll") lines, in:"
awk '/^define / { match($0, /@[^(]+/); f = substr($0, RSTART, RLENGTH) } /phi call void/ { print f }' "$ll" | sort | uniq -c
echo "other operands that are an excluded call or void, by function:"
awk '/^define / { match($0, /@[^(]+/); f = substr($0, RSTART, RLENGTH) } /@llvm\.donothing\(\)/ && !/^  call void @llvm\.donothing\(\)$/ && !/phi call void/ { n[f]++ } / (i1|i8|i32|i64|i8\*) void([, ]|$)/ { n[f]++ } END { for (k in n) print n[k], k }' "$ll" | sort -k2
echo "opt:"
opt -O2 -o /dev/null "$ll" 2>&1 | head -n 4
