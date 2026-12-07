#!/bin/bash
set -uo pipefail

m=$1
x=$2
declare -A tree=([minlib]=$m/$(ci/lib.sh "$m") [this]=$x/$(ci/lib.sh "$x"))
make -C "${tree[minlib]}/src" PIL="$PWD/$x"
mkdir -p sdl shots
c=$(cat "${tree[this]}/sdl2gui.c")
printf '%s\n' "${c/\"gui\", \"+\"/\"gui\"}" > sdl/nodbg.c
grep -n 'static char \*init' sdl/nodbg.c
for k in minlib this; do
   t=${tree[$k]}
   mkdir -p "sdl/$k"
   cp "$t/lib/picolisp.so" "$t/test1.l" "$t/test2.l" "sdl/$k/"
   cc -O2 -w -o "sdl/$k/sdl2gui" "$t/sdl2gui.c" $(sdl2-config --cflags --libs) -L "sdl/$k" -l:picolisp.so -Wl,-rpath,"$PWD/sdl/$k"
   cc -O2 -w -o "sdl/$k/nodbg" sdl/nodbg.c $(sdl2-config --cflags --libs) -L "sdl/$k" -l:picolisp.so -Wl,-rpath,"$PWD/sdl/$k"
done
Xvfb :99 -screen 0 1024x768x24 > shots/xvfb.log 2>&1 &
export DISPLAY=:99
until import -window root shots/blank.png 2> /dev/null; do
   sleep 1
done
for k in minlib this; do
   for g in sdl2gui nodbg; do
      for t in test1 test2; do
         s=$k-$g-$t
         (cd "sdl/$k" && exec timeout 40 "./$g" "(co 'gui (load \"$t.l\"))") > "shots/$s.log" 2>&1 &
         pid=$!
         rm -f "shots/$s.png"
         for i in $(seq 30); do
            sleep 1
            import -window root shots/next.png
            if [ "$(convert shots/next.png -format '%k' info:)" -gt 1 ] && cmp -s shots/next.png "shots/$s.png"; then
               break
            fi
            mv shots/next.png "shots/$s.png"
         done
         kill "$pid"
         wait "$pid"
         echo "$s: stable after $i s, exit status $?, $(convert "shots/$s.png" -format '%k colours' info:)"
         cat "shots/$s.log"
      done
   done
done
status=0
for g in sdl2gui nodbg; do
   for t in test1 test2; do
      for k in minlib this; do
         if [ "$(convert "shots/$k-$g-$t.png" -format '%k' info:)" -le 1 ]; then
            echo "$k $g $t: the screenshot holds one colour"
            status=1
         fi
      done
      if cmp -s "shots/minlib-$g-$t.png" "shots/this-$g-$t.png"; then
         echo "$g $t: identical to Minlib 26.8.6"
      else
         echo "$g $t: differs from Minlib 26.8.6"
         status=1
      fi
   done
done
exit $status
