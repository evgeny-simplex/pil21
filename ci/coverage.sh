#!/bin/bash
set -euo pipefail

x=$1
to=$2
first=$3
root=$PWD
cov=$root/cov
mkdir -p "$cov/prof" "$cov/dumps"
defs=(-D_OS="\"$(uname)\"" -D_CPU="\"$(uname -m)\"")
ffi=$(pkg-config --cflags libffi)
pgo=(-O2 -fprofile-generate -mllvm -disable-preinline -mllvm -pgo-instrument-entry -Wno-override-module)
san=(-passes=sancov-module -sanitizer-coverage-level=2 -sanitizer-coverage-inline-bool-flag -sanitizer-coverage-pc-table -sanitizer-coverage-prune-blocks=0)
lib=$(ci/lib.sh "$x")
node ci/corefns.mjs "$to" > "$cov/corefns.txt"
git show "$BASE:lib/test.l" > "$cov/test.l"

clang -O3 -w -c "${defs[@]}" $ffi "$x/src/lib.c" -o "$cov/lib.o"
clang -O3 -w -fPIC -c "${defs[@]}" $ffi "$x/src/lib.so.c" -o "$cov/lib.so.o"
clang -O3 -w -fPIC -c "${defs[@]}" "$x/$lib/src/lib.so.c" -o "$cov/lib.lib.o"
clang -O3 -w -fPIC -c "$x/$lib/src/lib.fb.c" -o "$cov/lib.fb.o"
clang -O2 -fPIC -c ci/sancov.c -o "$cov/sancov.o"

build() {
   local kind=$1 dir=$cov/$1
   mkdir -p "$dir/so/lib" "$dir/lib"
   if [ "$kind" = pgo ]; then
      clang "${pgo[@]}" -c "$x/src/base.ll" -o "$dir/base.o"
      clang "${pgo[@]}" -fPIC -c "$x/src/base.so.ll" -o "$dir/base.so.o"
      clang "${pgo[@]}" -fPIC -c "$x/$lib/src/base.so.ll" -o "$dir/lib.base.o"
      rt=(-fprofile-generate)
   else
      opt "${san[@]}" "$x/src/base.ll" -o "$dir/base.bc"
      opt "${san[@]}" "$x/src/base.so.ll" -o "$dir/base.so.bc"
      opt "${san[@]}" "$x/$lib/src/base.so.ll" -o "$dir/lib.base.bc"
      clang -O2 -c "$dir/base.bc" -o "$dir/base.o"
      clang -O2 -fPIC -c "$dir/base.so.bc" -o "$dir/base.so.o"
      clang -O2 -fPIC -c "$dir/lib.base.bc" -o "$dir/lib.base.o"
      rt=("$cov/sancov.o")
   fi
   clang "$dir/base.o" "$cov/lib.o" "${rt[@]}" -o "$dir/picolisp" -rdynamic -lc -lutil -lm -ldl $(pkg-config --libs readline libffi)
   clang -shared "$dir/base.so.o" "$cov/lib.so.o" "${rt[@]}" -o "$dir/so/picolisp.so" -ldl
   clang -shared "$dir/lib.base.o" "$cov/lib.lib.o" "$cov/lib.fb.o" "${rt[@]}" -o "$dir/lib/picolisp.so" -ldl
   cp "$x/lib.l" "$dir/so/"
   cp "$x/lib/misc.l" "$x/lib/pilog.l" "$dir/so/lib/"
   for k in so lib; do
      flags=(-DFB -DLIB)
      if [ $k = so ]; then
         flags=()
      fi
      cc -O2 -o "$dir/$k/sotest" v8/armv7/sotest.c -L "$dir/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$dir/$k"
      cc -O2 "${flags[@]}" -o "$dir/$k/calls" ci/calls.c -L "$dir/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$dir/$k"
      cc -O2 -o "$dir/$k/reflect" ci/reflect.c -L "$dir/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$dir/$k"
      cc -O2 -o "$dir/$k/coretests" ci/coretests.c -L "$dir/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$dir/$k"
   done
}
build pgo
build sc

run() {
   local kind=$1 group=$2
   shift 2
   if [ "$kind" = pgo ]; then
      env LLVM_PROFILE_FILE="$cov/prof/$group-%4m.profraw" "$@"
   else
      mkdir -p "$cov/dumps/$group"
      env SANCOV_DIR="$cov/dumps/$group" "$@"
   fi
}

cp "$x/bin/picolisp" "$cov/picolisp.plain"
for kind in pgo sc; do
   cp "$cov/$kind/picolisp" "$x/bin/picolisp.new"
   mv -f "$x/bin/picolisp.new" "$x/bin/picolisp"
   (cd "$x" && run $kind suite bin/picolisp lib.l @ext.l "$cov/test.l" -bye + < /dev/null) > "$cov/$kind-suite.log" 2>&1 || echo "$kind suite: exit status $?"
   tail -n 1 "$cov/$kind-suite.log"
   if [ -f "$x/test/src/core.l" ]; then
      (cd "$x" && run $kind proposed bin/picolisp lib.l @ext.l "$root/ci/coretests.l" -bye + < /dev/null) > "$cov/$kind-proposed.log" 2>&1 || echo "$kind proposed tests: exit status $?"
      tail -n 1 "$cov/$kind-proposed.log"
   fi
   for k in so lib; do
      d=$cov/$kind/$k
      (cd "$d" && HOME=$PWD run $kind $k ./sotest) > "$cov/$kind-$k-sotest.log" 2>&1 || echo "$kind $k sotest: exit status $?"
      (cd "$d" && HOME=$PWD run $kind $k ./calls) > "$cov/$kind-$k-calls.log" 2>&1 || echo "$kind $k calls: exit status $?"
      (cd "$d" && HOME=$PWD run $kind reflect-$k ./reflect) > "$cov/$kind-$k-reflect.log" 2>&1 || echo "$kind $k reflect: exit status $?"
      if [ -f "$x/test/src/core.l" ]; then
         product=pil21
         if [ $k = lib ]; then
            product=picolisp-lib
         fi
         run $kind coretests-$k node ci/coretests.mjs "$x/test/src/core.l" $product "$d" > "$cov/$kind-$k-coretests.log" 2>&1 || echo "$kind $k core.l: exit status $?"
         grep "^$product: " "$cov/$kind-$k-coretests.log" || true
      fi
   done
done
cp "$cov/picolisp.plain" "$x/bin/picolisp.new"
mv -f "$x/bin/picolisp.new" "$x/bin/picolisp"

for g in suite proposed so reflect-so coretests-so lib reflect-lib coretests-lib; do
   if ls "$cov/prof/$g"-*.profraw > /dev/null 2>&1; then
      llvm-profdata merge --failure-mode=all -o "$cov/$g.profdata" "$cov/prof/$g"-*.profraw
      llvm-profdata show --all-functions --counts "$cov/$g.profdata" > "$cov/$g.txt"
   fi
done
s=$cov/dumps
c=$cov
node ci/blocks.mjs "$cov/corefns.txt" "$cov/blocks.json" \
   "pil21 executable" "$cov/sc/picolisp" "$x/src/base.ll" "$s/suite" "$s/proposed" "$c/suite.txt" "$c/proposed.txt" \
   "pil21 shared library" "$cov/sc/so/picolisp.so" "$x/src/base.so.ll" "$s/so" "$s/reflect-so,$s/coretests-so" "$c/so.txt" "$c/reflect-so.txt,$c/coretests-so.txt" \
   "picolisp-lib shared library" "$cov/sc/lib/picolisp.so" "$x/$lib/src/base.so.ll" "$s/lib" "$s/reflect-lib,$s/coretests-lib" "$c/lib.txt" "$c/reflect-lib.txt,$c/coretests-lib.txt" | tee "$cov/blocks.txt"
node ci/coverage.mjs "$cov/corefns.txt" "$cov/coverage.json" "$BASE" "$first" "$cov" | tee "$cov/coverage.txt"
