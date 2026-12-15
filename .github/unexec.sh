#!/bin/bash
set -euo pipefail

awk '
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
      } else if (/^}/)
         fn = ""
      else if (fn != "" && /^[^ ;]/) {
         b = ++labels[fn]
         line[fn, b] = FNR
         label[fn, b] = $1
      } else if (fn != "" && /^  / && $3 != "phi") {
         if (!((fn, b) in first))
            first[fn, b] = $1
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
         }
         do
            ++b
         while (first[fn, b] == "unreachable")
         executed += hit[i]
         if (!hit[i])
            printf "unexecuted: %s %s block %d %s src/base.ll:%d\n", source[fn], fn, b, label[fn, b], line[fn, b]
      }
      printf "blocks: %d / %d\n", executed, rows
   }
' src/*.l src/base.ll cov/symbols "$@"
