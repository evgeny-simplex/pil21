#!/bin/bash
set -euo pipefail

run=$1
rpath=$2
pil=$3
core=$4
minlib=$5
shift 5
declare -A lib=(
   [orig-so]=$pil/lib/picolisp.so
   [core-so]=$core/lib/picolisp.so
   [orig-lib]=$minlib/lib/picolisp.so
   [core-lib]=$core/picolisp-lib/lib/picolisp.so
)
declare -A home=([orig-so]=$pil [core-so]=$core)
for k in orig-so core-so orig-lib core-lib; do
   mkdir -p "$run/$k/lib"
   cp "${lib[$k]}" "$run/$k/"
   flags=(-DFB -DLIB)
   if [ -n "${home[$k]:-}" ]; then
      cp "${home[$k]}/lib.l" "$run/$k/"
      cp "${home[$k]}/lib/misc.l" "$run/$k/lib/"
      flags=()
   fi
   "$@" -O2 -o "$run/$k/sotest" v8/armv7/sotest.c -L "$run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$rpath/$k"
   "$@" -O2 "${flags[@]}" -o "$run/$k/calls" ci/calls.c -L "$run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$rpath/$k"
done
