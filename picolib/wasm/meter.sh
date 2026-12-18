#!/bin/bash
set -uo pipefail

m=$1
w="(de layout (N) (make (for I N (link (list 'row I (cons (* I 8) (+ I 16)) (pack \"w\" I) (if (gt0 (% I 3)) 'text 'image))))))"
b="(let S 0 (do 2000 (inc 'S (length (layout 200)))) S)"
p=(wasmtime run --target pulley64 --dir .)

echo "== fuel: endless loop"
time timeout 300 "${p[@]}" -W exceptions=y,fuel=2000000000 $m "(let N 0 (loop (inc 'N)))"
echo "exit $?"
echo "== fuel: the bench at three limits"
for f in 1000000000 10000000000 100000000000
do
   timeout 300 "${p[@]}" -W exceptions=y,fuel=$f $m "$w" "$b"
   echo "fuel $f: exit $?"
done
echo "== memory limit 64 MiB"
timeout 300 "${p[@]}" -W exceptions=y,max-memory-size=67108864 $m "(let L NIL (loop (push 'L (need 100000 0))))"
echo "exit $?"
echo "== the same form under a 256 MiB limit"
timeout 300 "${p[@]}" -W exceptions=y,max-memory-size=268435456 $m "(let L NIL (loop (push 'L (need 100000 0))))"
echo "exit $?"
echo "== wall-clock timeout 2 s"
time timeout 300 "${p[@]}" -W exceptions=y,timeout=2s $m "(loop)"
echo "exit $?"
for s in 4194304 67108864
do
   echo "== deep recursion under max-wasm-stack=$s"
   timeout 300 "${p[@]}" -W exceptions=y,max-wasm-stack=$s $m "(catch '(NIL) (any (pack (need 1000000 \"(\"))))" "(+ 1 2)" 2>&1 |
      grep -vE '^ +[0-9]+: +0x'
   echo "exit $?"
done
echo "== bench under Cranelift, for reference"
for i in 1 2 3
do
   timeout 300 wasmtime run -W exceptions=y --dir . $m "$w" "$b" "$b" "$b"
done
