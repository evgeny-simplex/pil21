#!/bin/bash
set -uo pipefail

target=$1
ir=$2
cc=${CC:-clang}
run=${RUN:-}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export LC_ALL=C
fail=0

symbols() {
   llvm-nm -D "$1" --format=just-symbols lib/picolib.so | sed 's/@.*//' | sort -u
}

echo "Imports of lib/picolib.so:"
symbols --undefined-only | tee "$tmp/imports"
if comm -23 "$tmp/imports" <(sort -u picolib/imports) | grep .
then
   echo "::error::lib/picolib.so imports the names above, which picolib/imports does not list"
   fail=1
fi

echo "Exports of lib/picolib.so:"
symbols --defined-only | tee "$tmp/exports"
if ! printf '%s\n' evaluate picolisp reflect stoplisp | diff - "$tmp/exports"
then
   echo "::error::lib/picolib.so exports other names than picolisp, evaluate, reflect and stoplisp"
   fail=1
fi

awk '
   /^@\$JumpTab = / {
      n = substr($4, 2) - 64
      next
   }
   n-- > 0 {
      match($0, /@_[A-Za-z0-9_]+/)
      print substr($0, RSTART + 1, RLENGTH - 1)
   }
' "$ir" | sort > "$tmp/builtins"
if sort picolib/builtins | diff - "$tmp/builtins"
then
   echo "The symbol table holds the $(wc -l < "$tmp/builtins") builtins of picolib/builtins"
else
   echo "::error::The symbol table's builtins differ from picolib/builtins"
   fail=1
fi

opt -passes=strip-dead-prototypes -S -o "$tmp/abi.ll" "$ir"
ABI_C="src/lib.so.c picolib/sandbox.c picolib/picolib.h" ABI_API="evaluate picolisp reflect stoplisp" .github/abi.sh "$target" "$tmp/abi.ll" || fail=1

$cc -o "$tmp/frames" .github/frames.c lib/picolib.so
LD_LIBRARY_PATH=lib $run "$tmp/frames" || fail=1
LD_LIBRARY_PATH=lib $run "$tmp/frames" /nonexistent || fail=1

$cc -o "$tmp/picolib" picolib/test/host.c lib/picolib.so
LD_LIBRARY_PATH=lib $run "$tmp/picolib" "$tmp/outcomes" lib.l picolib/test/sandbox.l \
   $(sed -n 's/^ *"@\(test\/src\/.*\.l\)".*/\1/p' lib/test.l) | tee "$tmp/stdout" || fail=1
if ! grep -qx 'picolib writes to stdout' "$tmp/stdout"
then
   echo "::error::Output of picolib is missing on stdout"
   fail=1
fi
if diff picolib/test/outcomes "$tmp/outcomes"
then
   echo "$(wc -l < "$tmp/outcomes") forms do not pass, as picolib/test/outcomes lists"
else
   echo "::error::Outcomes differ from picolib/test/outcomes; all outcomes:"
   cat "$tmp/outcomes"
   fail=1
fi
exit $fail
