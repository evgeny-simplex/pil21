#!/bin/bash
set -euo pipefail

h=$1
shift
root=$PWD
cov=$root/cov
mkdir -p "$cov/prof" "$cov/dumps"
defs=(-D_OS="\"$(uname)\"" -D_CPU="\"$(uname -m)\"")
ffi=$(pkg-config --cflags libffi)
pgo=(-O2 -fprofile-generate -mllvm -disable-preinline -mllvm -pgo-instrument-entry -Wno-override-module)
san=(-passes=sancov-module -sanitizer-coverage-level=2 -sanitizer-coverage-inline-bool-flag -sanitizer-coverage-pc-table -sanitizer-coverage-prune-blocks=0)

make -C "$h/src" ../lib/sysdefs ../bin/picolisp
rm "$h"/src/*.ll
make -C "$h/src"
clang -O3 -w -c "${defs[@]}" $ffi "$h/src/lib.c" -o "$cov/lib.o"
clang -O2 -fPIC -c ci/sancov.c -o "$cov/sancov.o"
clang "${pgo[@]}" -c "$h/src/base.ll" -o "$cov/pgo.o"
clang "$cov/pgo.o" "$cov/lib.o" -fprofile-generate -o "$cov/pgo" -rdynamic -lc -lutil -lm -ldl $(pkg-config --libs readline libffi)
opt "${san[@]}" "$h/src/base.ll" -o "$cov/sc.bc"
clang -O2 -c "$cov/sc.bc" -o "$cov/sc.o"
clang "$cov/sc.o" "$cov/lib.o" "$cov/sancov.o" -o "$cov/sc" -rdynamic -lc -lutil -lm -ldl $(pkg-config --libs readline libffi)
cp "$h/bin/picolisp" "$cov/plain"
(cd "$h" && timeout 900 ./pil "$root/ci/nofail.l" lib/test.l -bye + < /dev/null) > "$cov/diag.log" 2>&1 || echo "all tests with failures listed: exit status $?"
grep -E "^FAIL|^OK$" "$cov/diag.log" || true
tail -n 5 "$cov/diag.log"

for t in "$@"; do
   if [ "$t" != "$h" ]; then
      cp "$h"/lib/sysdefs "$h"/lib/ext.so "$h"/lib/ht.so "$t/lib/"
      mkdir -p "$t/bin"
   fi
   for kind in pgo sc; do
      cp "$cov/$kind" "$t/bin/picolisp.new"
      mv -f "$t/bin/picolisp.new" "$t/bin/picolisp"
      mkdir -p "$cov/dumps/$t"
      (cd "$t" && env LLVM_PROFILE_FILE="$cov/prof/$t-%4m.profraw" SANCOV_DIR="$cov/dumps/$t" timeout 900 ./pil lib/test.l -bye + < /dev/null) > "$cov/$kind-$t.log" 2>&1 || echo "$kind $t: exit status $?"
      tail -n 3 "$cov/$kind-$t.log"
   done
   llvm-profdata merge --failure-mode=all -o "$cov/$t.profdata" "$cov/prof/$t"-*.profraw
   llvm-profdata show --all-functions --counts "$cov/$t.profdata" > "$cov/$t.txt"
done
cp "$cov/plain" "$h/bin/picolisp.new"
mv -f "$h/bin/picolisp.new" "$h/bin/picolisp"
node ci/execov.mjs "$cov" "$h/src/base.ll" "$h/src" "$@" | tee "$cov/execov.txt"
