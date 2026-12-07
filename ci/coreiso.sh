#!/bin/bash
set -uo pipefail

x=$1
sha=$2
lib=$(ci/lib.sh "$x")
status=0
if grep -nE '^\s*#\s*(if|ifdef|ifndef|elif)\b' "$x"/core/*; then
   echo "core/ holds conditional compilation"
   status=1
else
   echo "core/: no #if, #ifdef, #ifndef or #elif"
fi
mkdir -p iso
node ci/corefns.mjs "$sha" > iso/corefns.txt
clang -std=c11 -pedantic-errors -Wno-empty-translation-unit -O3 -c -D_OS='"Linux"' -D_CPU='"x"' -include "$x/core/pico.h" "$x/core/lib.c" -o iso/corelib.o || status=1
node ci/coreiso.mjs "$x" iso/corefns.txt iso/corelib.o \
   "pil21 executable" "$x/src/base.ll" "$x/src/lib.bc" \
   "pil21 shared library" "$x/src/base.so.ll" "$x/src/lib.so.bc" \
   "picolisp-lib" "$x/$lib/src/base.so.ll" "$x/$lib/src/lib.so.bc,$x/$lib/src/lib.fb.bc" || status=1
exit $status
