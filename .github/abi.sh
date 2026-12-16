#!/bin/bash
set -euo pipefail

target=$1
shift
lib=$(realpath ${ABI_C:-"$(dirname "$0")/../src/lib.c"})
tmp=$(mktemp -d)
export LC_ALL=C

sig='
   function type(t) {
      return t ~ /\*$/ ? "ptr" : t == "i1" ? "i32" : t
   }

   function sig(   i, n, w, r, a, s) {
      match($0, /@[^(]+\(/)
      name = substr($0, RSTART + 1, RLENGTH - 2)
      n = split(substr($0, 1, RSTART - 1), w, " ")
      for (r = ""; n > 0 && r == ""; --n)
         if (w[n] ~ /^(void|ptr|i[0-9]+|float|double)$|\*$/)
            r = type(w[n])
      a = substr($0, RSTART + RLENGTH)
      sub(/\).*/, "", a)
      n = split(a, w, ", ")
      s = r "("
      for (i = 1; i <= n; ++i)
         s = s (i > 1 ? "," : "") type(substr(w[i], 1, index(w[i] " ", " ") - 1))
      return s ")"
   }
'

awk -v ir="$tmp/ir" -v def="$tmp/def" "$sig"'
   /^define / {
      s = sig()
      defined[name] = s
      print name, s > def
   }
   /^declare / && !/@llvm\./ {
      s = sig()
      declared[name] = s
   }
   END {
      for (f in declared)
         if (!(f in defined))
            print f, declared[f] > ir
   }
' "$@"
sort -o "$tmp/ir" "$tmp/ir"
sort -o "$tmp/def" "$tmp/def"

{
   echo '#define _GNU_SOURCE'
   printf '#include "%s"\n' $lib
   echo '#include <pty.h>'
   echo '#include <utmp.h>'
   echo 'int main(int, char**);'
   echo 'void sig(int), sigTerm(int);'
   for i in $(seq 24)
   do
      echo "unsigned long _Cb$i(unsigned long, unsigned long, unsigned long, unsigned long, unsigned long);"
   done
   echo 'void *Abi[] = {'
   echo '   (void*)&main, (void*)&sig, (void*)&sigTerm,'
   for i in $(seq 24)
   do
      echo "   (void*)&_Cb$i,"
   done
   for f in ${ABI_API-}
   do
      echo "   (void*)&$f,"
   done
   awk '{ print "   (void*)&" $1 "," }' "$tmp/ir"
   echo '};'
} > "$tmp/abi.c"

clang --target="$target" -S -emit-llvm -O0 -w -D_OS='""' -D_CPU='""' $(pkg-config --cflags libffi) -o "$tmp/abi.ll" "$tmp/abi.c"

awk -v c="$tmp/c" -v cdecl="$tmp/cdecl" "$sig"'
   /^(define|declare) / {
      s = sig()
      print name, s > c
      if (/^declare /)
         print name, s > cdecl
   }
' "$tmp/abi.ll"
sort -o "$tmp/c" "$tmp/c"
sort -o "$tmp/cdecl" "$tmp/cdecl"

{
   join -a 1 -e - -o 0,1.2,2.2 "$tmp/ir" "$tmp/c"
   join -o 0,2.2,1.2 "$tmp/cdecl" "$tmp/def"
} |
   awk '
      $2 != $3 {
         print $1 ": IR " $2 ", C " $3
         ++bad
      }
      END {
         print (NR - bad) " of " NR " functions match C"
         exit (bad > 0)
      }
   '
