#!/bin/bash
# Lists the blocks the suite did not execute: source file, function, block label, base.ll line, first source comment
set -euo pipefail
.github/coverage.sh . "$1"
missed() {
ref=$1
shift
awk -v ref="$ref" '
   FILENAME ~ /\.l$/ {
      if (/^\(de / && split($0, o, "(") > split($0, c, ")"))
         source[$3 ~ /^\(/ ? $2 : $3] = FILENAME ":" FNR
      next
   }
   FILENAME ~ /\.ll$/ {
      if (/^define /) {
         fn = $0
         sub(/^[^@]*@/, "", fn)
         sub(/\(.*/, "", fn)
      } else if (/^}/)
         fn = ""
      else if (fn != "" && /^[^ ;]/) {
         b = ++labels[fn]
         lbl[fn, b] = $1
         line[fn, b] = FNR
      } else if (fn != "" && /^; # / && !((fn, b) in cmt))
         cmt[fn, b] = substr($0, 5)
      else if (fn != "" && /^  / && $3 != "phi" && !((fn, b) in first))
         first[fn, b] = $1
      next
   }
   FILENAME == "cov/symbols" {
      sub(/^0+/, "", $1)
      symbol[$1] = $3
      next
   }
   FILENAME == ref || ref == "" {
      pc[FNR] = $1
      entry[FNR] = $2 % 2
      rows = FNR
   }
   FILENAME != ref {
      hit[FNR] = hit[FNR] || $3
   }
   END {
      for (i = 1; i <= rows; ++i) {
         if (entry[i]) {
            fn = symbol[pc[i]]
            b = 0
         }
         do
            ++b
         while (first[fn, b] == "unreachable")
         if (!hit[i])
            print source[fn] "\t" fn "\t" lbl[fn, b] "\t" line[fn, b] "\t" cmt[fn, b]
      }
   }
' src/*.l src/base.ll cov/symbols ${ref:+"$ref"} "$@"
}
missed "" cov/[0-9]* > cov/missed.txt
missed "" cov/[1-9]* > cov/missed-x86.txt
x86=(cov/[1-9]*)
missed "${x86[0]}" cov/0* > cov/missed-arm64.txt
wc -l cov/missed*.txt
