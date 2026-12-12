#!/bin/bash
# Runs the coverage measurement 3 times and lists the blocks executed in some runs but not in all
set -euo pipefail
for i in 1 2 3
do
   .github/coverage.sh .
   rm -rf cov$i
   mv cov cov$i
done
awk '
   FILENAME ~ /symbols$/ {
      sub(/^0+/, "", $1)
      symbol[$1] = $3
      next
   }
   {
      split(FILENAME, d, "/")
      r = d[1]
      hit[r, FNR] = hit[r, FNR] || $3
      pc[FNR] = $1
      entry[FNR] = $2 % 2
      if (FNR > rows)
         rows = FNR
      runs[r] = 1
   }
   END {
      for (i = 1; i <= rows; ++i) {
         if (entry[i]) {
            fn = symbol[pc[i]]
            b = 0
         }
         ++b
         s = hit["cov1", i] hit["cov2", i] hit["cov3", i]
         if (s != "111" && s != "000")
            print fn, "block " b, "pc " pc[i], "runs " s
      }
   }
' cov1/symbols cov1/[0-9]* cov2/[0-9]* cov3/[0-9]*
for i in 1 2 3
do
   cat cov$i/functions cov$i/blocks
done
