#!/bin/bash
set -uo pipefail

declare -A tree=([orig]=minlib-orig/minlib [core]=picolisp-lib)
mkdir -p sdl shots
c=$(cat picolisp-lib/sdl2gui.c)
printf '%s\n' "${c/\"gui\", \"+\"/\"gui\"}" > sdl/nodbg.c
grep -n 'static char \*init' sdl/nodbg.c
for k in orig core; do
   t=${tree[$k]}
   mkdir -p "sdl/$k"
   cp "$t/lib/picolisp.so" "$t/test1.l" "$t/test2.l" "sdl/$k/"
   cc -O2 -w -o "sdl/$k/sdl2gui" "$t/sdl2gui.c" $(sdl2-config --cflags --libs) -L "sdl/$k" -l:picolisp.so -Wl,-rpath,"$PWD/sdl/$k"
   cc -O2 -w -o "sdl/$k/nodbg" sdl/nodbg.c $(sdl2-config --cflags --libs) -L "sdl/$k" -l:picolisp.so -Wl,-rpath,"$PWD/sdl/$k"
done
Xvfb :99 -screen 0 1024x768x24 > shots/xvfb.log 2>&1 &
export DISPLAY=:99
sleep 2
for k in orig core; do
   for g in sdl2gui nodbg; do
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
      if cmp -s "shots/orig-$g-$t.png" "shots/core-$g-$t.png"; then
         echo "$g $t: picolisp-lib identical to Minlib"
      else
         echo "$g $t: picolisp-lib differs from Minlib"
         status=1
      fi
   done
done
exit $status
