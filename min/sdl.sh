#!/bin/bash
set -uo pipefail

m=x86/minlib
mkdir -p sdl/minlib sdl/min shots
cp "$m/lib/picolisp.so" sdl/minlib/
cp x86/pil21/lib/minlib.so sdl/min/
cp -a pil21/lib sdl/min/
cp pil21/lib.l sdl/min/
cp "$m/lib/gui.l" sdl/min/lib/
for k in minlib min; do
   cp "$m/test1.l" "$m/test2.l" "sdl/$k/"
   lib=$(basename "sdl/$k"/*.so)
   cc -O2 -w -o "sdl/$k/sdl2gui" "$m/sdl2gui.c" $(sdl2-config --cflags --libs) -L "sdl/$k" -l:"$lib" -Wl,-rpath,"$PWD/sdl/$k"
done
Xvfb :99 -screen 0 1024x768x24 > shots/xvfb.log 2>&1 &
export DISPLAY=:99
sleep 2
for k in minlib min; do
   echo "$k: $(cd "sdl/$k" && timeout 5 ./sdl2gui "(getd 'clear)" 2>&1 | head -n 3)"
   for t in test1 test2; do
      (cd "sdl/$k" && exec timeout 10 ./sdl2gui "(co 'gui (load \"$t.l\"))") > "shots/$k-$t.log" 2>&1 &
      sleep 6
      import -window root "shots/$k-$t.png"
      wait $!
      echo "$k $t: exit status $?, $(convert "shots/$k-$t.png" -format '%k colours' info:)"
      cat "shots/$k-$t.log"
   done
done
