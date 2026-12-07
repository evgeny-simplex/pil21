#!/bin/bash
set -euo pipefail

v=$1
src=$v/minlib/src

llvm-nm -D "$v/minlib/lib/picolisp.so" | grep ' \$Cell$' | while read -r adr typ sym; do
  echo "$v: $sym at 0x$adr, $((16#$adr % 16)) mod 16"
done
grep -A 5 '^@\$Cell = ' "$src/base.so.ll"
grep '^define .* @serve(' "$src/base.so.ll"

awk '/^picolisp:/ { on = 1 } on { print } on && /^\.Lfunc_end/ { exit }' "$src/picolisp.so.s" > "$v/picolisp.s"
echo "$v: picolisp has $(wc -l < "$v/picolisp.s") lines and calls $(grep -oE '^\s+(bl|blx|call|callq)\s+[^ ]+' "$v/picolisp.s" | awk '{ print $2 }' | sort -u | tr '\n' ' ')"
cat -n "$v/picolisp.s"
grep -nE 'setjmp|Spill|Reload' "$v/picolisp.s" || true
echo "$v: functions in Thumb mode: $(grep -c '^\s*\.thumb_func' "$src/picolisp.so.s" || true)"
