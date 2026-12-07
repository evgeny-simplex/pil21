#!/bin/bash
set -euo pipefail

v=$1
make -C "$v/minlib/src" PIL="$PWD/$v/pil21" TARGET=armv7a-linux-gnueabihf PTR32=1 OS=Linux CPU=armv7l STRIP=arm-linux-gnueabihf-strip
armv7/report.sh "$v"
clang --target=armv7a-linux-gnueabihf -O2 -o "$v/sotest" armv7/sotest.c -L "$v/minlib/lib" -l:picolisp.so -Wl,-rpath,"$PWD/$v/minlib/lib"
time timeout 600 qemu-arm -L /usr/arm-linux-gnueabihf "$v/sotest"
if [ "$v" = full ]; then
  clang --target=armv7a-linux-gnueabihf -O2 -o "$v/probe" armv7/probe.c -L "$v/minlib/lib" -l:picolisp.so -ldl -Wl,-rpath,"$PWD/$v/minlib/lib"
  timeout 600 qemu-arm -L /usr/arm-linux-gnueabihf "$v/probe"
fi
