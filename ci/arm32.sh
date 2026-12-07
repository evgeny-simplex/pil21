#!/bin/bash
set -euo pipefail

ci/tree32.sh t32
make -C orig/src ../lib/sysdefs ../bin/picolisp
vars=(TARGET=armv7a-linux-gnueabihf PTR32=1 OS=Linux CPU=armv7l STRIP=arm-linux-gnueabihf-strip)
make -C t32/pil21/src so "${vars[@]}" PIL="$PWD/orig/pil"
make -C t32/core/src so "${vars[@]}" PIL="$PWD/orig/pil"
make -C t32/minlib/src "${vars[@]}" PIL="$PWD/orig"
make -C t32/core/picolisp-lib/src "${vars[@]}" PIL="$PWD/orig"
