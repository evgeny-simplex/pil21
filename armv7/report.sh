#!/bin/bash
set -euo pipefail

v=$1
src=$v/minlib/src

llvm-nm -D "$v/minlib/lib/picolisp.so" | grep ' \$Cell$' | while read -r adr typ sym; do
  echo "$v: $sym at 0x$adr, $((16#$adr % 16)) mod 16"
done
echo "$v: dynamic section"
llvm-readelf -d "$v/minlib/lib/picolisp.so"
echo "$v: relocations by type"
llvm-readelf -r "$v/minlib/lib/picolisp.so" | awk '$3 ~ /^R_/ { print $3 }' | sort | uniq -c
echo "$v: symbols at page offsets 0x7b8 and 0x7c0"
llvm-nm -D --defined-only "$v/minlib/lib/picolisp.so" | awk '$1 ~ /7(b8|c0)$/' || true
llvm-nm -D --defined-only "$v/minlib/lib/picolisp.so" | grep -E ' (SymTab|gcData|env|\$JumpTab|\$Version)$' || true
grep -A 5 '^@\$Cell = ' "$src/base.so.ll"
grep '^define .* @serve(' "$src/base.so.ll"

awk '/^picolisp:/ { on = 1 } on { print } on && /^\.Lfunc_end/ { exit }' "$src/picolisp.so.s" > "$v/picolisp.s"
echo "$v: picolisp has $(wc -l < "$v/picolisp.s") lines and calls $(grep -oE '^\s+(bl|blx|call|callq)\s+[^ ]+' "$v/picolisp.s" | awk '{ print $2 }' | sort -u | tr '\n' ' ')"
cat -n "$v/picolisp.s"
grep -nE 'setjmp|Spill|Reload' "$v/picolisp.s" || true
echo "$v: functions in Thumb mode: $(grep -c '^\s*\.thumb_func' "$src/picolisp.so.s" || true)"
