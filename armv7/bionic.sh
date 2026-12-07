#!/bin/bash
set -uo pipefail

root=$RUNNER_TEMP/bionic
mkdir -p "$root/system/bin"
adb pull /system/bin/arm/linker "$root/system/bin/linker"
adb pull /system/lib/arm "$root/system/"
mv "$root/system/arm" "$root/system/lib"
file "$root/system/bin/linker" "$root/system/lib/libc.so"

run() {
  echo "== $1"
  time timeout 300 qemu-arm -L "$root" "$1" || echo "exit status $?"
}

for p in switch0 switch switch2; do
  run "switch/$p"
done
for v in full noalign inline marm; do
  mkdir -p "$root/data/local/tmp/$v"
  cp "$v/minlib/lib/picolisp.so" "$root/data/local/tmp/$v/"
  run "$v/sotest"
done
run full/probe
