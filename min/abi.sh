#!/bin/bash
set -euo pipefail

target=armv7a-linux-gnueabihf
cp -a pil21 p12
patch -p1 -d p12 < min/p12.patch
make -C p12/src picolisp.so.bc TARGET=$target PTR32=1 OS=Linux CPU=armv7l
s=p12/src/picolisp.so.s
llc -mtriple=$target p12/src/picolisp.so.bc -relocation-model=pic -o "$s"
grep -E "^declare .* @(realloc|read|write|pread|pwrite|fread|fwrite|getcwd|strlen)\(" p12/src/base.so.ll || true
min/sites.sh "$s" stdRead strlen
min/sites.sh "$s" _Ctty read
min/sites.sh "$s" _Sync write
min/sites.sh "$s" _Blk pread
min/sites.sh "$s" _Journal fread
