#!/bin/bash
set -euo pipefail

here=$(dirname "$(realpath "$0")")
cd "$1"
make -C src
rm src/base.bc
make -C src ../bin/picolisp CC="clang $here/coverage.c" \
   ASM="opt -passes='sancov-module,default<O2>' -sanitizer-coverage-level=2 -sanitizer-coverage-prune-blocks=0 -sanitizer-coverage-inline-bool-flag -sanitizer-coverage-pc-table"
rm -rf cov
mkdir cov
COVERAGE_DIR=$PWD/cov ./pil lib/test.l -bye +
for f in ${2:+"$2"/[0-9]*}; do
   cmp <(cut -d' ' -f2 "$f") <(cut -d' ' -f2 "$(ls cov/[1-9]* | head -1)")
   cp "$f" "cov/0${f##*/}"
done
nm -D --defined-only bin/picolisp > cov/symbols
awk '
   function pct(n, total) {
      return sprintf("%.1f%%", 100 * n / total)
   }

   function row(label, f) {
      printf "| %s | %d / %d | %d / %d |\n", label, entered[f], functions[f], executed[f], blocks[f]
   }

   function badge(label, n, total, file,   p, q, color) {
      p = sprintf("%.1f", 100 * n / total)
      q = p + 0
      color = q <= 0 ? "red" : q < 80 ? "yellow" : q < 90 ? "yellowgreen" : q < 100 ? "green" : "brightgreen"
      printf "{\"schemaVersion\": 1, \"label\": \"%s\", \"message\": \"%s%%\", \"color\": \"%s\"}\n", label, p, color > file
   }

   FNR == 1 && FILENAME ~ /\.l$/ {
      sources[++count] = FILENAME
   }

   FILENAME ~ /\.l$/ {
      if (/^\(de / && split($0, o, "(") > split($0, c, ")"))
         source[$3 ~ /^\(/ ? $2 : $3] = FILENAME
      next
   }

   FILENAME ~ /\.ll$/ {
      if (/^define /) {
         fn = $0
         sub(/^[^@]*@/, "", fn)
         sub(/\(.*/, "", fn)
         defined[++defs] = fn
      } else if (/^}/)
         fn = ""
      else if (fn != "" && /^[^ ;]/)
         b = ++labels[fn]
      else if (fn != "" && /^  / && $3 != "phi") {
         if (!((fn, b) in first))
            first[fn, b] = $1
         last[fn, b] = $1
         if (match($0, /call [^@]*@[^(]+\(/)) {
            callee = substr($0, RSTART, RLENGTH - 1)
            sub(/.*@/, "", callee)
            calls[fn, b] = calls[fn, b] " " callee
         }
      }
      next
   }

   FILENAME == "cov/symbols" {
      sub(/^0+/, "", $1)
      symbol[$1] = $3
      next
   }

   {
      pc[FNR] = $1
      entry[FNR] = $2 % 2
      hit[FNR] = hit[FNR] || $3
      rows = FNR
   }

   END {
      for (i = 1; i <= rows; ++i) {
         if (entry[i]) {
            fn = symbol[pc[i]]
            b = 0
            reached[fn] = hit[i]
         }
         do
            ++b
         while (first[fn, b] == "unreachable")
         if (hit[i])
            for (k = split(calls[fn, b], names, " "); k > 0; --k)
               called[names[k]] = 1
         ++blocks[source[fn]]
         executed[source[fn]] += hit[i]
         allExecuted += hit[i]
      }
      for (d = 1; d <= defs; ++d) {
         fn = defined[d]
         e = last[fn, 1] == "unreachable" ? called[fn] : reached[fn]
         ++functions[source[fn]]
         entered[source[fn]] += e
         allEntered += e
      }
      print "| Source | Functions entered | Blocks executed |"
      print "|:--|--:|--:|"
      for (k = 1; k <= count; ++k)
         if (sources[k] in functions)
            row(sources[k], sources[k])
      if ("" in functions)
         row("other", "")
      printf "| all | %d / %d (%s) | %d / %d (%s) |\n", allEntered, defs, pct(allEntered, defs), allExecuted, rows, pct(allExecuted, rows)
      print allEntered, defs > "cov/functions"
      print allExecuted, rows > "cov/blocks"
      badge("functions entered", allEntered, defs, "cov/functions.json")
      badge("blocks executed", allExecuted, rows, "cov/blocks.json")
   }
' src/*.l src/base.ll cov/symbols cov/[0-9]* > cov/summary.md
