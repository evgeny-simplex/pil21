#!/bin/bash
set -uo pipefail

out=$1
name=$2
shift 2
export LC_ALL=C
start=$(date +%s)
files=(picolib/test/sandbox.l $(cat $out/files))
bash picolib/wasm/file.sh $out $name "$@" 00 picolib/test/sandbox.l
for i in "${!files[@]}"
do
   [ $i = 0 ] || printf '%02d %s\n' $i ${files[$i]}
done | xargs -P 4 -L 1 bash picolib/wasm/file.sh $out $name "$@"
echo "suite took $(( $(date +%s) - start )) s"
echo "outcomes of runtime.l forms: $(grep -c "^$out/runtime.l: " $out/suite-$name/00/all)"
cat $out/suite-$name/*/outcomes > $out/outcomes-$name
diff picolib/test/outcomes $out/outcomes-$name > $out/diff-$name
echo "lines only in picolib/test/outcomes: $(grep -c '^<' $out/diff-$name)"
echo "lines only in the wasm outcomes: $(grep -c '^>' $out/diff-$name)"
cat $out/diff-$name
