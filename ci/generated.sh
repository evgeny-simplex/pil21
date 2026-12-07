#!/bin/bash
set -uo pipefail

x=$1
mode=$2
files=(src/base.ll src/ext.ll src/ht.ll lib/map)
if git -C "$x" diff --quiet -- "${files[@]}"; then
   echo "${files[*]}: the regenerated files equal the committed ones"
   exit 0
fi
git -C "$x" diff --stat -- "${files[@]}"
if [ "$mode" = equal ]; then
   echo "the regenerated files differ from the committed ones"
   exit 1
fi
echo "the committed files predate this commit's sources"
