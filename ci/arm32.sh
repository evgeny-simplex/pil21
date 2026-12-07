#!/bin/bash
set -euo pipefail

x=$1
p=$2
vars=(TARGET=armv7a-linux-gnueabihf PTR32=1 OS=Linux CPU=armv7l STRIP=arm-linux-gnueabihf-strip)
make -C "$x/src" ../lib/sysdefs ../bin/picolisp
make -C "$x/src" so "${vars[@]}" PIL="$PWD/$x/pil"
lib=$(ci/lib.sh "$x")
make -C "$x/$lib/src" "${vars[@]}" PIL="$PWD/$x"
mkdir -p sj/pil21 sj/lib
rm "$x/src/picolisp.so.bc" "$x/$lib/src/picolisp.so.bc"
make -C "$x/src" so "${vars[@]}" PIL="$PWD/$x/pil" ARM32= LIB="$PWD/sj/pil21"
make -C "$x/$lib/src" "${vars[@]}" PIL="$PWD/$x" ARM32= LIB="$PWD/sj/lib"
make -C "$p/src" base.so.ll PTR32=1 PIL="$PWD/$x/pil"
plib=$(ci/lib.sh "$p")
make -C "$p/$plib/src" base.so.ll PTR32=1 PIL="$PWD/$x"
