#!/bin/bash
set -uo pipefail

m=x86/minlib
mkdir -p sdl/minlib sdl/min shots
cp "$m/lib/picolisp.so" sdl/minlib/
cp x86/pil21/lib/minlib.so sdl/min/
cp -a pil21/lib sdl/min/
cp pil21/lib.l sdl/min/
cp "$m/lib/gui.l" sdl/min/lib/
c=$(cat "$m/sdl2gui.c")
printf '%s\n' "${c/\"gui\", \"+\"/\"gui\"}" > sdl/nodbg.c
grep -n 'static char \*init' sdl/nodbg.c
for k in minlib min; do
   cp "$m/test1.l" "$m/test2.l" "sdl/$k/"
   lib=$(basename "sdl/$k"/*.so)
   cc -O2 -w -o "sdl/$k/sdl2gui" "$m/sdl2gui.c" $(sdl2-config --cflags --libs) -L "sdl/$k" -l:"$lib" -Wl,-rpath,"$PWD/sdl/$k"
   cc -O2 -w -o "sdl/$k/nodbg" sdl/nodbg.c $(sdl2-config --cflags --libs) -L "sdl/$k" -l:"$lib" -Wl,-rpath,"$PWD/sdl/$k"
done
Xvfb :99 -screen 0 1024x768x24 > shots/xvfb.log 2>&1 &
export DISPLAY=:99
sleep 2
for k in minlib min; do
   for g in sdl2gui nodbg; do
      echo "$k $g, clear: $(cd "sdl/$k" && timeout 5 "./$g" "(getd 'clear)" 2>&1 | head -n 3)"
      for t in test1 test2; do
         s=$k-$g-$t
         (cd "sdl/$k" && exec timeout 10 "./$g" "(co 'gui (load \"$t.l\"))") > "shots/$s.log" 2>&1 &
         sleep 6
         import -window root "shots/$s.png"
         wait $!
         echo "$s: exit status $?, $(convert "shots/$s.png" -format '%k colours' info:)"
         cat "shots/$s.log"
      done
   done
done
status=0
for g in sdl2gui nodbg; do
   for t in test1 test2; do
      if cmp -s "shots/minlib-$g-$t.png" "shots/min-$g-$t.png"; then
         echo "$g $t: make min identical to Minlib"
      else
         echo "$g $t: make min differs from Minlib"
         status=1
      fi
   done
done
exit $status
