#!/bin/sh
# Run at the root of pil21 with Minlib in picolisp-lib/. An item is a column-0 line
# starting a form or C declaration, with the comments right above, to the next item.
# Items both products hold with the same text move to core/; (local) items are copied.
set -eu; L=picolisp-lib/src
mkdir -p core
split() {  # split CORE ITEM COMMENT HEAD FILE...
   c=$1 i=$2 m=$3 h=$4; shift 4
   awk -v core="$c" -v item="$i" -v com="$m" -v head="$h" '
   function name(k) { return core != "core/main.l" || k == 1 ? core : "core/main" k ".l" }
   FNR == 1 { n++; f[n] = FILENAME; lead = 0; sec = 0; up[n] = ""; x = FILENAME; while (sub(/\//, "", x)) up[n] = up[n] "../" }
   { t[n, FNR] = $0; len[n] = FNR }
   $0 ~ com { if (!lead) lead = FNR; next }
   $0 ~ item && $0 !~ /^#(if|else|elif|endif)/ { m[n]++; b[n, m[n]] = lead ? lead : FNR; s[n, m[n]] = sec
      if ($0 ~ /^\((begin|load) /) lo[n, m[n]] = ++sec; else if ($0 ~ /^\((symbols|end) |^#include "/) lo[n, m[n]] = -1
      else if ($0 ~ /^\(local\)/) lo[n, m[n]] = -2 }
   { lead = 0 }
   END {
      for (i = 1; i <= n; i++) for (j = 1; j <= m[i]; j++) {
         e = j < m[i] ? b[i, j + 1] - 1 : len[i]; x = ""; for (l = b[i, j]; l <= e; l++) x = x t[i, l] "\n"
         sub(/\n+$/, "\n", x); k[i, j] = s[i, j] SUBSEP x; if (i > 1) have[i, k[i, j]]++ }
      for (j = 1; j <= m[1]; j++) if (!lo[1, j]) { ok = 1; for (i = 2; i <= n; i++) if (have[i, k[1, j]] < 1) ok = 0
         if (ok) { mv[1, j] = 1; used[s[1, j]] = 1; for (i = 2; i <= n; i++) { have[i, k[1, j]]--; need[i, k[1, j]]++ } } }
      for (i = 2; i <= n; i++) for (j = 1; j <= m[i]; j++) if (!lo[i, j] && need[i, k[i, j]] > 0) { mv[i, j] = 1; need[i, k[i, j]]-- }
      for (i = 1; i <= n; i++) { j = 0; o = ""
         for (l = 1; l <= len[i]; l++) { if (j < m[i] && l == b[i, j + 1]) j++
            if (i == 1 && j && (mv[i, j] || lo[i, j] == -2)) cs[s[i, j]] = cs[s[i, j]] t[i, l] "\n"
            if (!j || !mv[i, j]) o = o t[i, l] "\n"
            if (j && lo[i, j] > 0 && used[lo[i, j]] && (l == len[i] || t[i, l + 1] == "" || l + 1 == b[i, j + 1]) && !done[i, j]++) o = o "\n(load \"" up[i] name(lo[i, j]) "\")\n" }
         sub(/\n+$/, "\n", o); printf "%s", o > f[i]; close(f[i]) }
      for (sc in cs) if (used[sc]) { x = cs[sc]; sub(/\n+$/, "\n", x); h = t[1, 1] ~ com ? t[1, 1] "\n\n" : ""
         printf "%s%s%s", h, head ? head "\n\n" : "", x > name(sc); close(name(sc)) } }' "$@"
}
edit() { sed "$1" "$2" > "$2.new"; mv "$2.new" "$2"; }
up() { case $1 in $L/*) echo ../../;; *) echo ../;; esac; }
for x in src/*.l; do x=${x#src/}; [ ! -f $L/$x ] || split core/$x '^[(]' '^#' "(symbols '(llvm))" src/$x $L/$x; done
split core/pico.h '^[A-Za-z_#]' '^//' '' src/pico.h $L/pico.h
split core/lib.c '^[A-Za-z_#]' '^//' '' src/lib.so.c src/lib.c $L/lib.so.c
for c in core/*.l; do x=${c#core/}; case $x in main*) continue;; esac
   for f in src/main.l src/ext.l src/ht.l $L/main.l; do u=$(up $f)
      if [ $x = glob.l ]; then edit "s|\"$x\"|\"$x\" \"$u$c\"|" $f; else edit "s|\"$x\"|\"$u$c\" \"$x\"|" $f; fi; done; done
for f in src/pico.h $L/pico.h; do edit "1a\\
\\
#include \"$(up $f)core/pico.h\"" $f; done
for f in src/lib.c src/lib.so.c $L/lib.so.c; do edit "/^#include \"pico.h\"/a\\
#include \"$(up $f)core/lib.c\"" $f; done
edit 's|^(end "base.map" "lib.c")|(end "base.map" "lib.c" "../core/lib.c")|' src/main.l
for f in src/Makefile src/Makefile.macos src/Makefile.openbsd $L/Makefile; do u=$(up $f)
   edit "s|^\(INC = .*\)|\1 \$(wildcard ${u}core/*.l)|;s|^\(lib\.s*o*\.*bc: pico\.h lib\.s*o*\.*c\)$|\1 ${u}core/pico.h ${u}core/lib.c|" $f; done
