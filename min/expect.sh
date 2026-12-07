#!/bin/bash
set -uo pipefail

outcome=$1
shift
counts=()
pats=()
while [ "$1" != -- ]; do
   counts+=("$1")
   pats+=("$2")
   shift 2
done
shift
log=$(mktemp)
"$@" 2>&1 | tee "$log"
if [ "${PIPESTATUS[0]}" -eq 0 ]; then
   result=pass
else
   result=fail
fi
status=0
if [ "$result" != "$outcome" ]; then
   echo "FAIL: outcome $result, expected $outcome"
   status=1
fi
for i in "${!pats[@]}"; do
   n=$(grep -cE -- "${pats[i]}" "$log")
   if [ "$n" -eq "${counts[i]}" ]; then
      echo "ok   $n × ${pats[i]}"
   else
      echo "FAIL: $n lines match ${pats[i]}, expected ${counts[i]}"
      status=1
   fi
done
exit $status
