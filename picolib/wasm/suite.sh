#!/bin/bash
set -uo pipefail

out=$1
name=$2
shift 2
export LC_ALL=C
start=$(date +%s)
files=(picolib/test/sandbox.l $(cat $out/files))
for i in "${!files[@]}"
do
   printf '%02d %s\n' $i ${files[$i]}
done | xargs -P 4 -L 1 bash picolib/wasm/file.sh $out $name "$@"
echo "suite took $(( $(date +%s) - start )) s"
cat $out/suite-$name/*/outcomes | grep -v "^$out/runtime.l: " > $out/outcomes-$name
echo "outcomes of runtime.l forms: $(cat $out/suite-$name/*/outcomes | grep -c "^$out/runtime.l: ")"
diff picolib/test/outcomes $out/outcomes-$name > $out/diff-$name
echo "lines only in picolib/test/outcomes: $(grep -c '^<' $out/diff-$name)"
echo "lines only in the wasm outcomes: $(grep -c '^>' $out/diff-$name)"
cat $out/diff-$name
