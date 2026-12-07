#!/bin/bash
set -euo pipefail

run=$1
rpath=$2
shift 2
declare -A lib=(
   [orig-so]=orig/lib/picolisp.so
   [core-so]=lib/picolisp.so
   [orig-lib]=minlib-orig/minlib/lib/picolisp.so
   [core-lib]=picolisp-lib/lib/picolisp.so
)
for k in orig-so core-so orig-lib core-lib; do
   mkdir -p "$run/$k/lib"
   cp "${lib[$k]}" "$run/$k/"
   flags=(-DFB -DLIB)
   if [ "${k#*-}" = so ]; then
      home=.
      if [ "$k" = orig-so ]; then
         home=orig
      fi
      cp "$home/lib.l" "$run/$k/"
      cp "$home/lib/misc.l" "$run/$k/lib/"
      flags=()
   fi
   "$@" -O2 -o "$run/$k/sotest" v8/armv7/sotest.c -L "$run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$rpath/$k"
   "$@" -O2 "${flags[@]}" -o "$run/$k/calls" ci/calls.c -L "$run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$rpath/$k"
done
