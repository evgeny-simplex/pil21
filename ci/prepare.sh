#!/bin/bash
set -euo pipefail

git worktree add --detach orig "$BASE"
echo "$MINLIB_SHA256  ci/minlib.tgz" | sha256sum -c
mkdir minlib-orig
tar -xzf ci/minlib.tgz -C minlib-orig
