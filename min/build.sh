#!/bin/bash
set -euo pipefail

v=$1
shift
make -C "$v/pil21/src" so min "$@"
make -C "$v/minlib/src" PIL="$PWD/$v/pil21" "$@"
