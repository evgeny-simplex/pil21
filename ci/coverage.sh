#!/bin/bash
set -euo pipefail

x=$1
to=$2
first=$3
root=$PWD
cov=$root/cov
mkdir -p "$cov/prof" "$cov/run"
defs=(-D_OS="\"$(uname)\"" -D_CPU="\"$(uname -m)\"")
ffi=$(pkg-config --cflags libffi)
inst=(-O2 -fprofile-generate -mllvm -disable-preinline -mllvm -pgo-instrument-entry -Wno-override-module)
lib=$(ci/lib.sh "$x")
node ci/corefns.mjs "$to" > "$cov/corefns.txt"
git show "$BASE:lib/test.l" > "$cov/test.l"

clang "${inst[@]}" -c "$x/src/base.ll" -o "$cov/base.o"
clang -O3 -w -c "${defs[@]}" $ffi "$x/src/lib.c" -o "$cov/lib.o"
clang -fprofile-generate "$cov/base.o" "$cov/lib.o" -o "$cov/picolisp" -rdynamic -lc -lutil -lm -ldl $(pkg-config --libs readline libffi)

clang "${inst[@]}" -fPIC -c "$x/src/base.so.ll" -o "$cov/base.so.o"
clang -O3 -w -fPIC -c "${defs[@]}" $ffi "$x/src/lib.so.c" -o "$cov/lib.so.o"
mkdir -p "$cov/run/so/lib"
clang -fprofile-generate -shared "$cov/base.so.o" "$cov/lib.so.o" -o "$cov/run/so/picolisp.so"

clang "${inst[@]}" -fPIC -c "$x/$lib/src/base.so.ll" -o "$cov/lib.base.o"
clang -O3 -w -fPIC -c "${defs[@]}" "$x/$lib/src/lib.so.c" -o "$cov/lib.lib.o"
clang -O3 -w -fPIC -c "$x/$lib/src/lib.fb.c" -o "$cov/lib.fb.o"
mkdir -p "$cov/run/lib"
clang -fprofile-generate -shared "$cov/lib.base.o" "$cov/lib.lib.o" "$cov/lib.fb.o" -o "$cov/run/lib/picolisp.so"

cp "$x/lib.l" "$cov/run/so/"
cp "$x/lib/misc.l" "$cov/run/so/lib/"
for k in so lib; do
   flags=(-DFB -DLIB)
   if [ $k = so ]; then
      flags=()
   fi
   cc -O2 -o "$cov/run/$k/sotest" v8/armv7/sotest.c -L "$cov/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$cov/run/$k"
   cc -O2 "${flags[@]}" -o "$cov/run/$k/calls" ci/calls.c -L "$cov/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$cov/run/$k"
   cc -O2 -o "$cov/run/$k/reflect" ci/reflect.c -L "$cov/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$cov/run/$k"
done

cp "$x/bin/picolisp" "$cov/picolisp.plain"
cp "$cov/picolisp" "$x/bin/picolisp"
(cd "$x" && LLVM_PROFILE_FILE="$cov/prof/suite-%4m.profraw" bin/picolisp lib.l @ext.l "$cov/test.l" -bye + < /dev/null) || echo "suite: exit status $?"
if [ -f "$x/test/src/core.l" ]; then
   (cd "$x" && LLVM_PROFILE_FILE="$cov/prof/proposed-%4m.profraw" bin/picolisp lib.l @ext.l "$root/ci/coretests.l" -bye + < /dev/null) || echo "proposed tests: exit status $?"
fi
cp "$cov/picolisp.plain" "$x/bin/picolisp"
for k in so lib; do
   (cd "$cov/run/$k" && HOME=$PWD LLVM_PROFILE_FILE="$cov/prof/$k-%4m.profraw" ./sotest) || echo "$k sotest: exit status $?"
   (cd "$cov/run/$k" && HOME=$PWD LLVM_PROFILE_FILE="$cov/prof/$k-%4m.profraw" ./calls) || echo "$k calls: exit status $?"
   (cd "$cov/run/$k" && HOME=$PWD LLVM_PROFILE_FILE="$cov/prof/reflect-$k-%4m.profraw" ./reflect) || echo "$k reflect: exit status $?"
done

shows=()
for g in suite so lib proposed reflect-so reflect-lib; do
   if ls "$cov/prof/$g"-*.profraw > /dev/null 2>&1; then
      llvm-profdata merge --failure-mode=all -o "$cov/$g.profdata" "$cov/prof/$g"-*.profraw
      llvm-profdata show --all-functions --counts "$cov/$g.profdata" > "$cov/$g.txt"
   fi
   shows+=("$cov/$g.txt")
done
node ci/coverage.mjs "$cov/corefns.txt" "$cov/coverage.json" "$BASE" "$first" "${shows[@]}" | tee "$cov/coverage.txt"
