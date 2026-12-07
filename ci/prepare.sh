#!/bin/bash
set -euo pipefail

git worktree add --detach orig "$BASE"
curl -fsSL --retry 3 -o minlib.tgz https://software-lab.de/minlib.tgz
echo "$MINLIB_SHA256  minlib.tgz" | sha256sum -c
mkdir minlib-orig
tar -xzf minlib.tgz -C minlib-orig
