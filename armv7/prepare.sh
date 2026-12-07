#!/bin/bash
set -euo pipefail

git worktree add --detach pil21 "$1"
shift
make -C pil21/src ../lib/sysdefs ../bin/picolisp ../lib/ext.so ../lib/ht.so
cp -a pil21 pil21-noalign
git diff c271fb901fafa0f3968dd14c9c39da585ed8e63d^ c271fb901fafa0f3968dd14c9c39da585ed8e63d | patch -R -p1 -d pil21-noalign
diff -u pil21/src/lib/llvm.l pil21-noalign/src/lib/llvm.l || true
cp -a pil21 pil21-always
patch -p1 -d pil21-always < armv7/always.patch

curl -fsSL --retry 3 -o minlib.tgz https://software-lab.de/minlib.tgz
echo "$MINLIB_SHA256  minlib.tgz" | sha256sum -c

for v in "$@"; do
  mkdir "$v"
  tar -xzf minlib.tgz -C "$v"
  for p in armv7/minlib/*.patch; do
    patch -p1 -d "$v/minlib" < "$p"
  done
  pil=pil21
  case $v in
    noalign)
      pil=pil21-noalign
      patch -p1 -d "$v/minlib" < armv7/shift.patch
      ;;
    inline) pil=pil21-always ;;
    trace) patch -p1 -d "$v/minlib" < armv7/trace.patch ;;
  esac
  ln -s "$PWD/$pil" "$v/pil21"
done
