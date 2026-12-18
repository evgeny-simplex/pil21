#!/bin/bash
set -uo pipefail

out=$1
name=$2
shift 2
export LC_ALL=C
: > $out/skip-$name
start=$(date +%s)
for round in $(seq 1 100)
do
   t=$(date +%s)
   timeout 900 "$@" $out/outcomes-$name $out/skip-$name $out/runtime.l picolib/test/sandbox.l $(cat $out/files) \
      > $out/stdout-$name 2> $out/stderr-$name
   code=$?
   if grep -q '^picolib ran' $out/stdout-$name
   then
      cat $out/stdout-$name
      echo "round $round completed in $(( $(date +%s) - t )) s"
      break
   fi
   last=$(grep -a $'^\001FORM ' $out/stderr-$name | tail -1 | cut -d' ' -f2)
   if [ -z "$last" ]
   then
      echo "no form ran; exit $code"
      tail -20 $out/stderr-$name
      exit 1
   fi
   msg=$(grep -av $'^\001FORM ' $out/stderr-$name | tail -1 | tr '\t' ' ' | cut -c1-160)
   if [ $code = 124 ]
   then
      o="timeout"
   elif echo "$msg" | grep -qiE 'trap|exception|error|unreachable|exhausted|out of bounds|overflow'
   then
      o="trap: $msg"
   else
      o="exit $code"
   fi
   printf '%s\t%s\n' "$last" "$o" >> $out/skip-$name
   echo "round $round ($(( $(date +%s) - t )) s): form $last: $o"
done
echo "suite took $(( $(date +%s) - start )) s"
diff picolib/test/outcomes $out/outcomes-$name > $out/diff-$name
echo "outcomes differing from picolib/test/outcomes: $(grep -c '^[<>]' $out/diff-$name)"
cat $out/diff-$name
