#!/bin/bash
set -euo pipefail

x=$1
p=$2
make -C "$x/src" ../lib/sysdefs ../bin/picolisp
rm "$x"/src/*.ll
make -C "$x/src"
make -C "$x/src" so
lib=$(ci/lib.sh "$x")
if [ -n "$lib" ]; then
   make -C "$x/$lib/src" PIL="$PWD/$x"
fi
rm -f "$p"/src/*.ll
make -C "$p/src" base.ll base.so.ll ext.ll ht.ll PIL="$PWD/$x/pil"
plib=$(ci/lib.sh "$p")
if [ -n "$plib" ]; then
   make -C "$p/$plib/src" base.so.ll PIL="$PWD/$x"
fi
