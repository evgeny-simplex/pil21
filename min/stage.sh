#!/bin/bash
set -euo pipefail

v=$1
rpath=$2
shift 2
run=$v/run
mkdir -p "$run/minlib" "$run/so/lib" "$run/min/lib"
cp "$v/minlib/lib/picolisp.so" "$run/minlib/"
cp "$v/pil21/lib/picolisp.so" "$run/so/"
cp "$v/pil21/lib/minlib.so" "$run/min/"
for k in so min; do
   cp pil21/lib.l "$run/$k/"
   cp pil21/lib/misc.l "$run/$k/lib/"
done
cp min/rounds.sh "$run/"
for k in minlib so min; do
   lib=$(basename "$run/$k"/*.so)
   "$@" -O2 -c -Devaluate=timedEvaluate -Dstoplisp=timedStoplisp -o "$run/$k/sotest.o" v8/armv7/sotest.c
   "$@" -O2 -o "$run/$k/sotest" "$run/$k/sotest.o" min/timing.c -L "$run/$k" -l:"$lib" -ldl -lm -Wl,-rpath,"$rpath/$k"
   "$@" -O2 -o "$run/$k/empty" min/empty.c -L "$run/$k" -Wl,--no-as-needed -l:"$lib" -ldl -lm -Wl,-rpath,"$rpath/$k"
   rm "$run/$k/sotest.o"
done
"$@" -O2 -o "$run/so/calls" min/calls.c -L "$run/so" -l:picolisp.so -ldl -lm -Wl,-rpath,"$rpath/so"
"$@" -O2 -DFB -o "$run/min/calls" min/calls.c -L "$run/min" -l:minlib.so -ldl -lm -Wl,-rpath,"$rpath/min"
