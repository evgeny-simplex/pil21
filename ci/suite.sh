#!/bin/bash
set -uo pipefail

tree=$1
shift
log=$(mktemp)
(cd "$tree" && "$@" bin/picolisp lib.l @ext.l lib/test.l -bye + < /dev/null) 2>&1 | tee "$log"
status=${PIPESTATUS[0]}
echo "exit status $status"
if [ "$status" != 0 ] || [ "$(tail -n 1 "$log")" != OK ]; then
   echo "pil21's suite in $tree: FAILED"
   exit 1
fi
echo "pil21's suite in $tree: OK"
