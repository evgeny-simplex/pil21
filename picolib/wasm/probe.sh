#!/bin/bash
set -uo pipefail

out=$1
shift
w="(de layout (N) (make (for I N (link (list 'row I (cons (* I 8) (+ I 16)) (pack \"w\" I) (if (gt0 (% I 3)) 'text 'image))))))"
b="(let S 0 (do 2000 (inc 'S (length (layout 200)))) S)"

echo "== smoke: eval, catch/throw, error recovery, bignum, deep recursion"
timeout 120 "$@" "(+ 1 2)" "(catch 'x (throw 'x 7))" "(car 1)" "(* 99999999999 99999999999)" \
   "(length (pack (need 100000 \"a\")))" "(length (any (pack (need 5000 \"(\"))))" "(+ 3 4)"
echo "exit $?"
echo "== smoke: coroutine that runs to its end"
timeout 120 "$@" "(co 'a 5)" "(+ 1 1)"
echo "exit $?"
echo "== smoke: coroutine resumed after yield"
timeout 120 "$@" "(co 'a (yield 1) (yield 2))" "(co 'a (yield 1) (yield 2))" "(+ 1 1)"
echo "exit $?"
echo "== bench: native"
for i in 1 2 3
do
   $out/run-native "$w" "$b" "$b" "$b"
done
echo "== bench: wasm"
for i in 1 2 3
do
   timeout 600 "$@" "$w" "$b" "$b" "$b"
done
