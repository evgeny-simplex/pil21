#!/bin/bash
set -euo pipefail

root=$PWD
cov=$root/cov
mkdir -p "$cov/prof" "$cov/run"
defs=(-D_OS="\"$(uname)\"" -D_CPU="\"$(uname -m)\"")
ffi=$(pkg-config --cflags libffi)
inst=(-O2 -fprofile-generate -mllvm -disable-preinline -mllvm -pgo-instrument-entry -Wno-override-module)

clang "${inst[@]}" -c src/base.ll -o "$cov/base.o"
clang -O3 -w -c "${defs[@]}" $ffi src/lib.c -o "$cov/lib.o"
clang -fprofile-generate "$cov/base.o" "$cov/lib.o" -o "$cov/picolisp" -rdynamic -lc -lutil -lm -ldl $(pkg-config --libs readline libffi)

clang "${inst[@]}" -fPIC -c src/base.so.ll -o "$cov/base.so.o"
clang -O3 -w -fPIC -c "${defs[@]}" $ffi src/lib.so.c -o "$cov/lib.so.o"
mkdir -p "$cov/run/core-so/lib"
clang -fprofile-generate -shared "$cov/base.so.o" "$cov/lib.so.o" -o "$cov/run/core-so/picolisp.so"

clang "${inst[@]}" -fPIC -c picolisp-lib/src/base.so.ll -o "$cov/lib.base.o"
clang -O3 -w -fPIC -c "${defs[@]}" picolisp-lib/src/lib.so.c -o "$cov/lib.lib.o"
clang -O3 -w -fPIC -c picolisp-lib/src/lib.fb.c -o "$cov/lib.fb.o"
mkdir -p "$cov/run/core-lib"
clang -fprofile-generate -shared "$cov/lib.base.o" "$cov/lib.lib.o" "$cov/lib.fb.o" -o "$cov/run/core-lib/picolisp.so"

cp lib.l "$cov/run/core-so/"
cp lib/misc.l "$cov/run/core-so/lib/"
for k in core-so core-lib; do
   flags=(-DFB -DLIB)
   if [ $k = core-so ]; then
      flags=()
   fi
   cc -O2 -o "$cov/run/$k/sotest" v8/armv7/sotest.c -L "$cov/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$cov/run/$k"
   cc -O2 "${flags[@]}" -o "$cov/run/$k/calls" ci/calls.c -L "$cov/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$cov/run/$k"
done

cp bin/picolisp "$cov/picolisp.plain"
cp "$cov/picolisp" bin/picolisp
LLVM_PROFILE_FILE="$cov/prof/suite-%4m.profraw" ci/suite.sh . || echo "suite: exit status $?"
LLVM_PROFILE_FILE="$cov/prof/proposed-%4m.profraw" bin/picolisp lib.l @ext.l ci/coretests.l -bye + < /dev/null || echo "proposed tests: exit status $?"
cp "$cov/picolisp.plain" bin/picolisp
for k in core-so core-lib; do
   (cd "$cov/run/$k" && LLVM_PROFILE_FILE="$cov/prof/$k-%4m.profraw" ./sotest) || echo "$k sotest: exit status $?"
   (cd "$cov/run/$k" && HOME=$PWD LLVM_PROFILE_FILE="$cov/prof/$k-%4m.profraw" ./calls) || echo "$k calls: exit status $?"
done

for g in suite core-so core-lib proposed; do
   ls "$cov/prof/$g"-*.profraw | wc -l
   llvm-profdata merge --failure-mode=all -o "$cov/$g.profdata" "$cov/prof/$g"-*.profraw
   llvm-profdata show --all-functions --counts "$cov/$g.profdata" > "$cov/$g.txt"
done
node ci/coverage.mjs split/partition.json "$cov/suite.txt" "$cov/core-so.txt" "$cov/core-lib.txt" "$cov/proposed.txt" > "$cov/coverage.txt"
cat "$cov/coverage.txt"
