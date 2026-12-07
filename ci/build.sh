#!/bin/bash
set -euo pipefail

make -C orig/src ../lib/sysdefs ../bin/picolisp
rm orig/src/base.ll orig/src/ext.ll orig/src/ht.ll
make -C orig/src
make -C orig/src so
rm src/base.ll src/ext.ll src/ht.ll
make -C src PIL="$PWD/orig/pil"
make -C src so PIL="$PWD/orig/pil"
make -C minlib-orig/minlib/src PIL="$PWD/orig"
make -C picolisp-lib/src PIL="$PWD/orig"
