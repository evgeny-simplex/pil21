#!/bin/bash
# Runs the coverage measurement N times and lists the blocks executed in some runs but not in all
set -euo pipefail
n=${1:-8}
for i in $(seq $n)
do
   .github/coverage.sh .
   rm -rf cov$i
   mv cov cov$i
   cat cov$i/functions cov$i/blocks
done
awk -v n=$n '
   FILENAME ~ /symbols$/ {
      sub(/^0+/, "", $1)
      symbol[$1] = $3
      next
   }
   {
      split(FILENAME, d, "/")
      r = substr(d[1], 4)
      hit[r, FNR] = hit[r, FNR] || $3
      pc[FNR] = $1
      entry[FNR] = $2 % 2
      if (FNR > rows)
         rows = FNR
   }
   END {
      for (i = 1; i <= rows; ++i) {
         if (entry[i]) {
            fn = symbol[pc[i]]
            b = 0
         }
         ++b
         s = ""
         for (r = 1; r <= n; ++r)
            s = s (hit[r, i] ? 1 : 0)
         if (s ~ /1/ && s ~ /0/)
            print fn, "block " b, "pc " pc[i], "runs " s
      }
   }
' cov1/symbols cov[0-9]*/[0-9]*
