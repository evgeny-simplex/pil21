#!/bin/sh
# At pil21's root, with Minlib's tarball unpacked in MINLIB and the key list KEYS:
#   sh split.sh pil21 MINLIB KEYS   moves the shared items of src/ to src/core/
#   sh split.sh lib MINLIB KEYS     after src/core became core/, makes picolisp-lib/
# An item is a column-0 line starting a form or C declaration, with the comment
# lines right above it, to the next item. It is shared when Minlib's file of the
# same name holds it with the same text, or its form starts with a key of KEYS.
set -eu
mode=$1 M=$2 K=$3
split() {  # split CORE PRE NAME ITEM COMMENT HEAD WRITTEN FILE...
   c=$1 p=$2 x=$3 i=$4 m=$5 h=$6 w=$7 y=$(sed -n "s|^$3 ||p" "$K"); shift 7
   awk -v core="$c" -v pre="$p" -v x="$x" -v item="$i" -v com="$m" -v head="$h" -v w="$w" -v mode="$mode" -v keys="$y" '
   function name(k) { return x != "main.l" || k == 1 ? x : "main" k ".l" }
   function keyed(j,   a, z, k, q) { a = t[1, fl[1, j]]; z = t[1, fl[1, j] + 1]; sub(/[ \t]#.*$/, "", a); sub(/[ \t]#.*$/, "", z)
      a = a " " z; gsub(/[ \t]+/, " ", a)
      for (k = 1; k <= nk; k++) { z = kk[k]; sub(/^!/, "", z); q = substr(a, length(z) + 1, 1)
         if (index(a, z) == 1 && q ~ /^[ ()]?$/) return z == kk[k] ? 1 : -1 }
      return 0 }
   BEGIN { nk = split(keys, kk, "\n") }
   FNR == 1 { n++; f[n] = FILENAME; lead = 0; sec = 0; fix = -1
      if (n > w && mode == "lib") { fix = match(FILENAME, /main[0-9]*\.l$/) ? substr(FILENAME, RSTART + 4, RLENGTH - 6) + (RLENGTH == 6) : 0; used[fix] = 1 } }
   { t[n, FNR] = $0; len[n] = FNR }
   $0 ~ com { if (!lead) lead = FNR; next }
   $0 ~ item && $0 !~ /^#(if|else|elif|endif)/ { m[n]++; b[n, m[n]] = lead ? lead : FNR; fl[n, m[n]] = FNR; s[n, m[n]] = fix < 0 ? sec : fix
      if ($0 ~ /^\((begin|load) /) lo[n, m[n]] = ++sec; else if ($0 ~ /^\((symbols|end) |^#include "/) lo[n, m[n]] = -1
      else if ($0 ~ /^\(local\)/) lo[n, m[n]] = -2 }
   { lead = 0 }
   END {
      for (i = 1; i <= n; i++) for (j = 1; j <= m[i]; j++) {
         e = j < m[i] ? b[i, j + 1] - 1 : len[i]; y = ""; for (l = b[i, j]; l <= e; l++) y = y t[i, l] "\n"
         sub(/\n+$/, "\n", y); k[i, j] = s[i, j] SUBSEP y; if (i > 1) hv[i, k[i, j]]++ }
      for (j = 1; j <= m[1]; j++) if (!lo[1, j]) { y = k[1, j]; ok = mode != "lib"
         for (i = 2; i <= n; i++) if (mode == "lib") { if (hv[i, y] > 0) ok = 1 } else if (hv[i, y] < 1) ok = 0
         q = keyed(j); if (q < 0) continue
         if (ok || q) { mv[1, j] = 1; used[s[1, j]] = 1 }
         if (ok && mode != "lib") for (i = 2; i <= n; i++) { hv[i, y]--; need[i, y]++ } }
      for (i = 2; i <= w; i++) for (j = 1; j <= m[i]; j++) if (!lo[i, j] && need[i, k[i, j]] > 0) { mv[i, j] = 1; need[i, k[i, j]]-- }
      for (i = 1; i <= w; i++) { j = 0; o = ""
         for (l = 1; l <= len[i]; l++) { if (j < m[i] && l == b[i, j + 1]) j++
            if (i == 1 && core != "" && j && (mv[i, j] || lo[i, j] == -2)) cs[s[i, j]] = cs[s[i, j]] t[i, l] "\n"
            if (!j || !mv[i, j]) o = o t[i, l] "\n"
            if (j && lo[i, j] > 0 && used[lo[i, j]] && (l == len[i] || t[i, l + 1] == "" || l + 1 == b[i, j + 1]) && !done[i, j]++) o = o "\n(load \"" pre name(lo[i, j]) "\")\n" }
         sub(/\n+$/, "\n", o); printf "%s", o > f[i]; close(f[i]) }
      for (sc in cs) if (used[sc]) { y = cs[sc]; sub(/\n+$/, "\n", y); h = t[1, 1] ~ com ? t[1, 1] "\n\n" : ""
         printf "%s%s%s", h, head ? head "\n\n" : "", y > (core "/" name(sc)); close(core "/" name(sc)) } }' "$@"
}
edit() { sed "$1" "$2" > "$2.new"; mv "$2.new" "$2"; }
lisp() { split "$1" "$2" "$3" '^[(]' '^#' "$4" 1 "$5" $6; }
if [ "$mode" = pil21 ]; then
   mkdir -p src/core
   for f in src/*.l; do x=${f#src/}; [ ! -f "$M/src/$x" ] || lisp src/core core/ "$x" "(symbols '(llvm))" "$f" "$M/src/$x"; done
   split src/core "" pico.h '^[A-Za-z_#]' '^//' '' 1 src/pico.h "$M/src/pico.h"
   split src/core "" lib.c '^[A-Za-z_#]' '^//' '' 2 src/lib.so.c src/lib.c "$M/src/lib.so.c"
   C=src/core L=src u= l='"lib.c")' r='"lib.c" "core/lib.c")'; set -- src/main.l src/ext.l src/ht.l
else
   mkdir picolisp-lib; cp -R "$M/." picolisp-lib; L=picolisp-lib/src
   for f in $L/*.l; do x=${f#$L/}; r=core/$x; [ "$x" != main.l ] || r='core/main.l core/main2.l core/main3.l'
      [ ! -f "core/$x" ] || lisp "" ../../core/ "$x" "" "$f" "$r"; done
   split "" "" pico.h '^[A-Za-z_#]' '^//' '' 1 $L/pico.h core/pico.h
   split "" "" lib.c '^[A-Za-z_#]' '^//' '' 1 $L/lib.so.c core/lib.c
   C=core u=../../ l= r=; set -- $L/main.l
fi
for c in $C/*.l; do x=${c##*/}; case $x in main*|decl.l) continue;; esac
   for f; do if [ $x = glob.l ]; then edit "s|\"$x\"|\"$x\" \"${u}core/$x\"|" $f; else edit "s|\"$x\"|\"${u}core/$x\" \"$x\"|" $f; fi; done; done
edit "1a\\
\\
#include \"${u}core/pico.h\"" $L/pico.h
for f in $L/lib.c $L/lib.so.c; do [ ! -f $f ] || edit "/^#include \"pico.h\"/a\\
#include \"${u}core/lib.c\"" $f; done
[ -z "$l" ] || edit "s|^(end \"base.map\" $l$|(end \"base.map\" $r|" src/main.l
for f in $L/Makefile*; do edit "s|^\(INC = .*\)|\1 \$(wildcard ${u}core/*.l)|;s|^\(lib\.s*o*\.*bc: pico\.h lib\.s*o*\.*c\)$|\1 ${u}core/pico.h ${u}core/lib.c|" $f; done
