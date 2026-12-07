#!/bin/bash
set -uo pipefail

x=$1
cov=$PWD/cov
inst=(-O2 -mllvm -disable-preinline -mllvm -pgo-instrument-entry -Wno-override-module)
ci/coverage.sh "$x" "$2" "$3" > "$cov.log" 2>&1
tail -n 30 "$cov.log"
ls -la cov
clang "${inst[@]}" -fprofile-use="$cov/suite.profdata" -mllvm -pgo-view-counts=text -c "$x/src/base.ll" -o /dev/null 2> cov/viewcounts.txt
echo "view-counts: exit $?, $(wc -l < cov/viewcounts.txt) lines"
head -n 40 cov/viewcounts.txt
clang "${inst[@]}" -fprofile-use="$cov/suite.profdata" -mllvm -pgo-view-raw-counts=text -c "$x/src/base.ll" -o /dev/null 2> cov/rawcounts.txt
echo "raw-counts: exit $?, $(wc -l < cov/rawcounts.txt) lines"
head -n 40 cov/rawcounts.txt
clang "${inst[@]}" -fprofile-generate -mllvm -print-before=pgo-instr-gen -c "$x/src/base.ll" -o /dev/null 2> cov/before.txt
echo "print-before: exit $?, $(wc -l < cov/before.txt) lines"
head -n 20 cov/before.txt
clang -O2 -fprofile-generate -mllvm -pgo-block-coverage -mllvm -disable-preinline -Wno-override-module -c "$x/src/base.ll" -o cov/blockcov.o
echo "block coverage build: exit $?"
mkdir -p ct
node ci/coreforms.mjs "$x/test/src/core.l" ct/core.forms
for k in so lib; do
   cc -O2 -o "cov/run/$k/coretests" ci/coretests.c -L "cov/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$cov/run/$k"
   cp ct/core.forms "cov/run/$k/"
   (cd "cov/run/$k" && HOME=$PWD ./coretests core.forms) > "cov/coretests-$k.txt" 2>&1
   echo "== coretests $k: exit $?"
   cat "cov/coretests-$k.txt"
done
