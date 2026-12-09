#!/bin/bash
set -uo pipefail

base=$(git rev-parse --verify "$1^{commit}") || exit 2
head=$(git rev-parse --verify "$2^{commit}") || exit 2
dir=$(mktemp -d)
trap 'git worktree remove --force "$dir/p"; git worktree remove --force "$dir/x"; rm -rf "$dir"' EXIT
git worktree add --detach "$dir/p" "$base" || exit 2
git worktree add --detach "$dir/x" "$head" || exit 2
make -C "$dir/x/src" ../lib/sysdefs ../bin/picolisp || exit 2
for t in p x; do
   rm -f "$dir/$t"/src/*.ll
   make -C "$dir/$t/src" base.ll base.so.ll ext.ll ht.ll PIL="$dir/x/pil" || exit 2
   lib=$(ci/lib.sh "$dir/$t")
   if [ -n "$lib" ]; then
      make -C "$dir/$t/$lib/src" base.so.ll PIL="$dir/x" || exit 2
   fi
done

echo "== Generated code of ${base:0:10} and ${head:0:10}, both by the generator of ${head:0:10}"
ci/compare.sh "$dir/p" "$dir/x" equal
code=$?
echo "== lib/map, by symbol"
node ci/mapcheck.mjs "$dir/p" "$dir/x" equal
map=$?
echo "== Top-level forms and non-blank lines, in each product"
node ci/forms.mjs "$base" "$head" report | tee "$dir/forms.txt"
forms=0
if grep -q '^DIFF' "$dir/forms.txt"; then
   forms=1
fi
echo "== Tracked generated files of ${head:0:10}"
ci/generated.sh "$dir/x" equal
gen=$?

word() {
   if [ "$1" = 0 ]; then
      echo "$2"
   else
      echo "$3"
   fi
}
echo "generated code: $(word $code same differs); lib/map: $(word $map same differs); forms and lines: $(word $forms same differs); tracked generated files: $(word $gen current stale)"
exit $((code || map || forms))
