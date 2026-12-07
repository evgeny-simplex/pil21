#!/bin/bash
set -euo pipefail

git worktree add --detach pil21 HEAD
make -C pil21/src ../lib/sysdefs ../bin/picolisp

curl -fsSL --retry 3 -o minlib.tgz https://software-lab.de/minlib.tgz
echo "$MINLIB_SHA256  minlib.tgz" | sha256sum -c
tar -xzf minlib.tgz minlib/fb
mv minlib/fb pil21/fb
echo "pkg-config --cflags libffi: '$(pkg-config --cflags libffi)'"

for v in "$@"; do
   mkdir "$v"
   cp -a pil21 "$v/pil21"
   patch -p1 -d "$v/pil21" < min/armv7.patch
   tar -xzf minlib.tgz -C "$v"
   for p in v8/armv7/minlib/*.patch; do
      patch -p1 -d "$v/minlib" < "$p"
   done
done
