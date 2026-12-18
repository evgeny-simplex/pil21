#!/bin/bash
set -euxo pipefail

pil=$1
sysroot=$2
builtins=$3
out=picolib/wasm/out
arm=armv7a-linux-gnueabihf
export LC_ALL=C
mkdir -p $out

(cd src && $pil lib/llvm.l -ptr32 -quiche ../picolib/picolib.l main.l ../picolib/wasm/wasm.l -bye) > $out/base32.ll
grep -n 'define .*@wasm' $out/base32.ll
awk '/^define i1 @wasmInit/,/^}/' $out/base32.ll | grep -c 'call i64 @repl'
opt -O2 -mtriple=$arm -o $out/base.bc $out/base32.ll
sed -E 's/^int (chance|isLowc|isUppc|isLetterOrDigit|fseekOfs|fseek0|seek0|truncate0|reopenTty|readyIn|readyOut)\(/_Bool \1(/' \
   src/lib.so.c > $out/lib.so.c
clang --target=$arm -O3 -w -c -fPIC -Isrc -D_OS='"Linux"' -D_CPU='"armv7l"' -emit-llvm -o $out/lib.so.bc $out/lib.so.c
make -C picolib sandbox.bc TARGET=$arm
llvm-link $out/base.bc $out/lib.so.bc picolib/sandbox.bc |
   opt -passes=internalize,globaldce -internalize-public-api-list=wasmInit,wasmEval,stoplisp -o $out/picolib.bc
llvm-dis -o $out/arm.ll $out/picolib.bc
sed -E -e '/^target (datalayout|triple)/d' -e 's/"target-(cpu|features)"="[^"]*"//g' -e 's/ arm_aapcs(_vfp)?cc//g' \
   -e 's/ range\(i[0-9]+ -?[0-9]+, -?[0-9]+\)//g' \
   -e 's/^(define internal [^@]*@_[A-Za-z0-9_]+\(i64[^,)]*)\)/\1, i64 %wasmFun)/' $out/arm.ll > $out/neutral.ll
grep -c 'i64 %wasmFun)' $out/neutral.ll
grep -oE '^declare [^@]*@[A-Za-z0-9_.]+' $out/neutral.ll | sed 's/.*@//' | sort -u | tee $out/declared

wcc=(clang --target=wasm32-wasip1 --sysroot=$sysroot)
for v in legacy exnref
do
   case $v in
      legacy) eh=-wasm-use-legacy-eh=true ;;
      exnref) eh=-wasm-use-legacy-eh=false ;;
   esac
   llc -O2 -mtriple=wasm32-wasip1 -mattr=+exception-handling -wasm-enable-sjlj $eh -filetype=obj \
      -o $out/picolib-$v.o $out/neutral.ll || continue
   llvm-nm $out/picolib-$v.o | grep -i bitcast || true
   for h in test run
   do
      "${wcc[@]}" -O2 -c picolib/wasm/$h.c -o $out/$h.o
      "${wcc[@]}" -nodefaultlibs -o $out/$h-$v.wasm $out/$h.o $out/picolib-$v.o -lc -lsetjmp $builtins \
         -Wl,-z,stack-size=8388608 -Wl,--stack-first || true
   done
done
llvm-objdump -d $out/run-legacy.wasm | grep -cE '^\s+[0-9a-f]+:.*\b(try|catch|rethrow|delegate)\b' || true
llvm-objdump -d $out/run-exnref.wasm | grep -cE '^\s+[0-9a-f]+:.*\b(try_table|throw_ref)\b' || true

sed -n 's/^ *([^ ]* "\([^"]*\)" *\(_[A-Za-z0-9_]*\)).*/\1 \2/p' src/glob.l | sort > $out/glob
sort picolib/whitelist > $out/whitelist
awk '/^`/ {nextfile} sub(/^\(de /, "") {sub(/[ )].*/, ""); print}' lib.l lib/misc.l | sort > $out/runtime
{
   echo "(setq \"Whitelist\" (quote $(tr '\n' ' ' < picolib/whitelist)))"
   echo "(setq \"LeftOut\" (quote $(cut -d' ' -f1 $out/glob | sort - $out/runtime | comm -23 - $out/whitelist | tr '\n' ' ')))"
   cat picolib/test/runtime.l
   awk '/^`/ {nextfile} {sub(/^\(de /, "(\"de\" "); print}' lib.l lib/misc.l
} > $out/runtime.l
sed -n 's/^ *"@\(test\/src\/.*\.l\)".*/\1/p' lib/test.l > $out/files

make -C host/picolib
cp host/lib/picolib.so $out/
clang -O2 -o $out/run-native picolib/wasm/run.c $out/picolib.so -Wl,-rpath,'$ORIGIN'
ls -l $out/*.wasm $out/*.o $out/picolib.so
for f in $out/*.wasm $out/picolib.so
do
   echo "$f gzip $(gzip -9 -c $f | wc -c)"
done
