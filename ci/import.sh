#!/bin/bash
set -euo pipefail

first=$1
echo "2ecd6f10ef2a9c3d4a16f2c196409f52ee300ba9d793e47d1a372187e75dc9c6  ci/minlib.tgz" | sha256sum -c
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/tarball" "$dir/commit"
tar -xzf ci/minlib.tgz -C "$dir/tarball"
git archive "$first" minlib | tar -x -C "$dir/commit"
diff -r "$dir/tarball/minlib" "$dir/commit/minlib"
(cd "$dir/tarball" && find minlib -type f -perm -u+x | sort) > "$dir/modes.tarball"
(cd "$dir/commit" && find minlib -type f -perm -u+x | sort) > "$dir/modes.commit"
diff "$dir/modes.tarball" "$dir/modes.commit"
git show --stat --format=%s "$first" | tail -n 1
other=$(git diff --name-only "$first^" "$first" | grep -v '^minlib/' || true)
if [ -n "$other" ]; then
   echo "$first changes more than minlib/: $other"
   exit 1
fi
echo "minlib/ in $first is the pinned minlib.tgz, file by file, with the same executable files"
