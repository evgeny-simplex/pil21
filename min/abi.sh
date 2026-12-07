#!/bin/bash
set -euo pipefail

target=armv7a-linux-gnueabihf
cp -a pil21 p12
patch -p1 -d p12 < min/p12.patch
make -C p12/src picolisp.so.bc TARGET=$target PTR32=1 OS=Linux CPU=armv7l
s=p12/src/picolisp.so.s
llc -mtriple=$target p12/src/picolisp.so.bc -relocation-model=pic -o "$s"
grep -E "^declare .* @(realloc|read|write|pread|pwrite|fread|fwrite|getcwd|strlen)\(" p12/src/base.so.ll || true
for f in realloc read write pread fread strlen; do
   for n in $(grep -n -E "^\s+bl\s+$f\b" "$s" | head -n 2 | cut -d: -f1); do
      echo "== bl $f, line $n, in $(head -n "$n" "$s" | grep -E '^[A-Za-z_$][^ ]*:' | tail -n 1)"
      sed -n "$((n - 10)),$((n + 5))p" "$s"
   done
done
