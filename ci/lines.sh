#!/bin/bash
set -uo pipefail

base=$1
head=$2
files() {
   local lib
   lib=$(git ls-tree --name-only "$1" picolisp-lib minlib | head -n 1)
   case $2 in
      "pil21 Lisp") git ls-tree --name-only "$1" src/ core/ | grep '\.l$' ;;
      "pil21 lib.c") echo src/lib.c core/lib.c ;;
      "pil21 lib.so.c") echo src/lib.so.c core/lib.c ;;
      "pil21 pico.h") echo src/pico.h core/pico.h ;;
      "picolisp-lib Lisp") [ -z "$lib" ] || git ls-tree --name-only "$1" "$lib/src/" core/ | grep '\.l$' ;;
      "picolisp-lib lib.so.c") [ -z "$lib" ] || echo "$lib/src/lib.so.c" core/lib.c ;;
      "picolisp-lib pico.h") [ -z "$lib" ] || echo "$lib/src/pico.h" core/pico.h ;;
   esac
}
lines() {
   local sha=$1 f
   shift
   for f in "$@"; do
      if git cat-file -e "$sha:$f" 2> /dev/null; then
         git show "$sha:$f"
      fi
   done | grep -v '^[[:space:]]*$' | LC_ALL=C sort
}
status=0
for u in "pil21 Lisp" "pil21 lib.c" "pil21 lib.so.c" "pil21 pico.h" "picolisp-lib Lisp" "picolisp-lib lib.so.c" "picolisp-lib pico.h"; do
   d=$(diff <(lines "$base" $(files "$base" "$u")) <(lines "$head" $(files "$head" "$u")))
   gone=$(grep -c '^<' <<< "$d")
   added=$(grep -c '^>' <<< "$d")
   if [ "$gone" = 0 ] && [ "$added" = 0 ]; then
      echo "same $u"
   else
      echo "DIFF $u: lines -$gone +$added"
      status=1
   fi
done
exit $status
