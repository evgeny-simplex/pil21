#!/bin/bash
set -uo pipefail

out=$1
name=$2
idx=${@: -2:1}
file=${@: -1}
cmd=("${@:3:$#-4}")
d=$out/suite-$name/$idx
mkdir -p $d
if [ $file = picolib/test/sandbox.l ]
then
   files=($out/runtime.l $file)
   : > $d/skip
else
   files=($out/runtime.l picolib/test/sandbox.l $file)
   cp $out/suite-$name/00/skip $d/skip
fi
start=$(date +%s)
for round in $(seq 1 60)
do
   timeout 120 "${cmd[@]}" $d/all $d/skip "${files[@]}" > $d/stdout 2> $d/stderr
   code=$?
   if grep -q '^picolib ran' $d/stdout
   then
      grep -a "^$file: " $d/all > $d/outcomes
      echo "$file: $(cat $d/stdout), $round rounds, $(( $(date +%s) - start )) s"
      exit 0
   fi
   last=$(grep -a $'^\001FORM ' $d/stderr | tail -1 | cut -d' ' -f2)
   if [ -z "$last" ]
   then
      echo "$file: no form ran; exit $code; $(tail -3 $d/stderr | tr '\n' ' ')"
      exit 1
   fi
   msg=$(grep -aE 'wasm trap:|Wasm exception|Exception:' $d/stderr | tail -1 | sed 's/^ *[0-9]*: *//' | tr '\t' ' ' | cut -c1-160)
   if [ $code = 124 ]
   then
      o="timeout"
   elif [ -n "$msg" ]
   then
      o="trap: $msg"
   else
      o="exit $code"
   fi
   printf '%s\t%s\n' "$last" "$o" >> $d/skip
   echo "$file: round $round: form $last: $o"
done
