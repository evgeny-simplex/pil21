#!/bin/bash
set -euo pipefail

run=$1
rpath=$2
x=$3
shift 3
lib=$(ci/lib.sh "$x")
declare -A so=([pil21]=$x/lib/picolisp.so [lib]=$x/$lib/lib/picolisp.so)
for k in pil21 lib; do
   if [ $k = lib ] && [ -z "$lib" ]; then
      continue
   fi
   mkdir -p "$run/$k/lib"
   cp "${so[$k]}" "$run/$k/"
   flags=(-DFB -DLIB)
   if [ $k = pil21 ]; then
      cp "$x/lib.l" "$run/$k/"
      cp "$x/lib/misc.l" "$x/lib/pilog.l" "$run/$k/lib/"
      flags=()
   fi
   for t in sotest calls reflect libtests; do
      src=ci/$t.c
      if [ $t = sotest ]; then
         src=v8/armv7/sotest.c
      fi
      if [ -f "$src" ]; then
         "$@" -O2 "${flags[@]}" -o "$run/$k/$t" "$src" -L "$run/$k" -l:picolisp.so -ldl -lm -Wl,-rpath,"$rpath/$k"
      fi
   done
done
