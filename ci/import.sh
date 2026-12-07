#!/bin/bash
set -euo pipefail

first=$1
echo "$MINLIB_SHA256  ci/minlib.tgz" | sha256sum -c
mkdir -p import/tarball import/commit
tar -xzf ci/minlib.tgz -C import/tarball
git archive "$first" minlib | tar -x -C import/commit
diff -r import/tarball/minlib import/commit/minlib
(cd import/tarball && find minlib -type f -perm -u+x | sort) > import/modes.tarball
(cd import/commit && find minlib -type f -perm -u+x | sort) > import/modes.commit
diff import/modes.tarball import/modes.commit
git show --stat --format=%s "$first" | tail -n 1
other=$(git diff --name-only "$first^" "$first" | grep -v '^minlib/' || true)
if [ -n "$other" ]; then
   echo "$first changes more than minlib/: $other"
   exit 1
fi
echo "minlib/ in $first is the pinned minlib.tgz, file by file, with the same executable files"
