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
code=0
for f in base.ll base.so.ll ext.ll ht.ll; do
   echo "== pil21 src/$f"
   ci/irdiff.sh "$dir/p/src/$f" "$dir/x/src/$f" || code=1
done
plib=$(ci/lib.sh "$dir/p")
lib=$(ci/lib.sh "$dir/x")
if [ -n "$plib" ]; then
   echo "== $lib src/base.so.ll"
   ci/irdiff.sh "$dir/p/$plib/src/base.so.ll" "$dir/x/$lib/src/base.so.ll" || code=1
fi
echo "== lib/map, by symbol"
ci/mapdiff.sh "$dir/p" "$dir/x"
map=$?
echo "== Non-blank lines, in each product"
ci/lines.sh "$base" "$head"
lines=$?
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
echo "generated code: $(word $code same differs); lib/map: $(word $map same differs); lines: $(word $lines same differs); tracked generated files: $(word $gen current stale)"
exit $((code || map || lines))
