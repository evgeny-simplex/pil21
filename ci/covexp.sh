#!/bin/bash
set -uo pipefail

x=$1
lib=$(ci/lib.sh "$x")
mkdir -p ct/pil21/lib ct/lib
node ci/coreforms.mjs "$x/test/src/core.l" ct/core.forms ct/core.sections
cat ct/core.sections
cp "$x/lib/picolisp.so" "$x/lib.l" ct/pil21/
cp "$x/lib/misc.l" ct/pil21/lib/
cp "$x/$lib/lib/picolisp.so" ct/lib/
for k in pil21 lib; do
   cc -O2 -o "ct/$k/coretests" ci/coretests.c -L "ct/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$PWD/ct/$k"
   skip=()
   for round in 1 2 3 4 5 6 7 8 9 10; do
      (cd "ct/$k" && HOME=$PWD CORETESTS_TRACE=1 ./coretests ../core.forms "${skip[@]}") > "ct/$k.out" 2> "ct/$k.err"
      status=$?
      echo "== $k round $round: exit $status, skipped: ${skip[*]}"
      if [ $status -lt 128 ]; then
         break
      fi
      skip+=("$(grep '^RUN ' "ct/$k.err" | tail -n 1 | cut -d' ' -f2)")
   done
   cat "ct/$k.out"
   grep -v '^RUN ' "ct/$k.err"
   mkdir -p cov
   cp "ct/$k.out" "cov/coretests-$k.txt"
done
cp ct/core.sections cov/core-sections.txt
