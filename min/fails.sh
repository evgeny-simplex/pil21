#!/bin/bash
set -uo pipefail

pats=()
while [ "$1" != -- ]; do
   pats+=("$1")
   shift
done
shift
log=$(mktemp)
"$@" 2>&1 | tee "$log"
if [ "${PIPESTATUS[0]}" -eq 0 ]; then
   echo "FAIL: the command passed, a failure was expected"
   exit 1
fi
status=0
for p in "${pats[@]}"; do
   if grep -qE -- "$p" "$log"; then
      echo "ok   $p"
   else
      echo "FAIL: no line matches $p"
      status=1
   fi
done
exit $status
