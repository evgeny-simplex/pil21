#!/bin/bash
set -uo pipefail

x=$1
root=$PWD
cov=$root/cov
sc=$root/sc
lib=$(ci/lib.sh "$x")
ci/coverage.sh "$x" "$2" "$3" > cov.log 2>&1
echo "coverage.sh: exit $?"
tail -n 12 cov.log

mkdir -p ct
node ci/coreforms.mjs "$x/test/src/core.l" ct/core.forms
for k in so lib; do
   cc -O2 -o "$cov/run/$k/coretests" ci/coretests.c -L "$cov/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$cov/run/$k"
   cp ct/core.forms "$cov/run/$k/"
   (cd "$cov/run/$k" && HOME=$PWD LLVM_PROFILE_FILE="$cov/prof/coretests-$k-%4m.profraw" ./coretests core.forms) > "$cov/coretests-$k.txt" 2>&1
   echo "== coretests $k (profile build): exit $?"
   cat "$cov/coretests-$k.txt"
   llvm-profdata merge --failure-mode=all -o "$cov/coretests-$k.profdata" "$cov/prof/coretests-$k"-*.profraw
   llvm-profdata show --all-functions --counts "$cov/coretests-$k.profdata" > "$cov/coretests-$k.show"
done

san=(-O0 -fsanitize-coverage=bb,no-prune,inline-bool-flag,pc-table -Wno-override-module)
mkdir -p "$sc/run/so/lib" "$sc/run/lib" "$sc/d"
clang -O2 -fPIC -c ci/sancov.c -o "$sc/sancov.o"
clang "${san[@]}" -c "$x/src/base.ll" -o "$sc/base.o"
clang "$sc/base.o" "$cov/lib.o" "$sc/sancov.o" -o "$sc/picolisp" -rdynamic -lc -lutil -lm -ldl $(pkg-config --libs readline libffi)
clang "${san[@]}" -fPIC -c "$x/src/base.so.ll" -o "$sc/base.so.o"
clang -shared "$sc/base.so.o" "$cov/lib.so.o" "$sc/sancov.o" -o "$sc/run/so/picolisp.so" -ldl
clang "${san[@]}" -fPIC -c "$x/$lib/src/base.so.ll" -o "$sc/lib.base.o"
clang -shared "$sc/lib.base.o" "$cov/lib.lib.o" "$cov/lib.fb.o" "$sc/sancov.o" -o "$sc/run/lib/picolisp.so" -ldl
echo "sancov builds: $(ls -la "$sc/picolisp" "$sc/run/so/picolisp.so" "$sc/run/lib/picolisp.so" | wc -l) binaries"
cp "$x/lib.l" "$sc/run/so/"
cp "$x/lib/misc.l" "$sc/run/so/lib/"
for k in so lib; do
   flags=(-DFB -DLIB)
   if [ $k = so ]; then
      flags=()
   fi
   for h in sotest calls reflect coretests; do
      src=ci/$h.c
      if [ $h = sotest ]; then
         src=v8/armv7/sotest.c
      fi
      f=()
      if [ $h = calls ]; then
         f=("${flags[@]}")
      fi
      cc -O2 "${f[@]}" -o "$sc/run/$k/$h" "$src" -L "$sc/run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$sc/run/$k"
   done
   cp ct/core.forms "$sc/run/$k/"
done

cp "$x/bin/picolisp" "$sc/picolisp.plain"
cp "$sc/picolisp" "$x/bin/picolisp"
mkdir -p "$sc/d/suite" "$sc/d/proposed"
start=$SECONDS
(cd "$x" && SANCOV_DIR="$sc/d/suite" bin/picolisp lib.l @ext.l "$cov/test.l" -bye + < /dev/null) > "$sc/suite.log" 2>&1
echo "sancov suite: exit $?, $((SECONDS - start)) s, $(ls "$sc/d/suite" | wc -l) dumps"
tail -n 5 "$sc/suite.log"
(cd "$x" && SANCOV_DIR="$sc/d/proposed" bin/picolisp lib.l @ext.l "$root/ci/coretests.l" -bye + < /dev/null) > "$sc/proposed.log" 2>&1
echo "sancov proposed: exit $?, $(ls "$sc/d/proposed" | wc -l) dumps"
tail -n 3 "$sc/proposed.log"
cp "$sc/picolisp.plain" "$x/bin/picolisp"
for k in so lib; do
   mkdir -p "$sc/d/$k" "$sc/d/reflect-$k" "$sc/d/coretests-$k"
   (cd "$sc/run/$k" && HOME=$PWD SANCOV_DIR="$sc/d/$k" ./sotest) > "$sc/$k-sotest.log" 2>&1
   echo "sancov $k sotest: exit $?"
   (cd "$sc/run/$k" && HOME=$PWD SANCOV_DIR="$sc/d/$k" ./calls) > "$sc/$k-calls.log" 2>&1
   echo "sancov $k calls: exit $?"
   (cd "$sc/run/$k" && HOME=$PWD SANCOV_DIR="$sc/d/reflect-$k" ./reflect) > "$sc/$k-reflect.log" 2>&1
   echo "sancov $k reflect: exit $?"
   (cd "$sc/run/$k" && HOME=$PWD SANCOV_DIR="$sc/d/coretests-$k" ./coretests core.forms) > "$sc/coretests-$k.txt" 2>&1
   echo "sancov $k coretests: exit $?"
   diff "$cov/coretests-$k.txt" "$sc/coretests-$k.txt" > /dev/null
   echo "coretests $k output equal in both builds: $?"
done

node ci/blocks.mjs "$cov/corefns.txt" "$sc/blocks.json" \
   "pil21 executable" "$sc/picolisp" "$sc/d/suite" "$sc/d/proposed" \
   "pil21 shared library" "$sc/run/so/picolisp.so" "$sc/d/so" "$sc/d/reflect-so,$sc/d/coretests-so" \
   "picolisp-lib shared library" "$sc/run/lib/picolisp.so" "$sc/d/lib" "$sc/d/reflect-lib,$sc/d/coretests-lib" | tee "$sc/blocks.txt"
echo "blocks.mjs: exit $?"
node ci/xcheck.mjs "$sc/blocks.json" \
   "pil21 executable" "$cov/suite.txt" "$cov/suite.txt,$cov/proposed.txt" \
   "pil21 shared library" "$cov/so.txt" "$cov/so.txt,$cov/reflect-so.txt,$cov/coretests-so.show" \
   "picolisp-lib shared library" "$cov/lib.txt" "$cov/lib.txt,$cov/reflect-lib.txt,$cov/coretests-lib.show" | tee "$sc/xcheck.txt"
echo "xcheck.mjs: exit $?"
cp "$sc/blocks.txt" "$sc/blocks.json" "$sc/xcheck.txt" "$sc/coretests-so.txt" "$sc/coretests-lib.txt" "$sc/suite.log" "$sc/proposed.log" "$cov/"
