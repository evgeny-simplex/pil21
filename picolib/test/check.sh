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

sed -n 's/^ *([^ ]* "\([^"]*\)" *\(_[A-Za-z0-9_]*\)).*/\1 \2/p' src/glob.l | sort > "$tmp/glob"
sort picolib/whitelist > "$tmp/whitelist"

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
if join "$tmp/glob" "$tmp/whitelist" | cut -d' ' -f2 | sort | diff - "$tmp/builtins"
then
   echo "The symbol table holds the $(wc -l < "$tmp/builtins") builtins of picolib/whitelist"
else
   echo "::error::The symbol table's builtins differ from picolib/whitelist"
   fail=1
fi

llvm-nm --defined-only --extern-only --format=just-symbols picolib/sandbox.bc > "$tmp/sandbox"
llvm-dis -o "$tmp/picolib.ll" picolib/picolib.bc
echo "Functions of picolib/sandbox.c in lib/picolib.so, each with the functions that call it:"
awk '
   FNR == NR {
      name[++n] = $1
      callers[$1] = ""
      next
   }
   /^define / {
      match($0, /@[^(]+\(/)
      fun = substr($0, RSTART + 1, RLENGTH - 2)
      kept[fun] = /^define internal / ? "" : " public"
      next
   }
   /^}/ {
      fun = ""
   }
   fun != "" {
      for (s = $0; match(s, /@[A-Za-z0-9_.$]+/); s = substr(s, RSTART + RLENGTH))
         if ((f = substr(s, RSTART + 1, RLENGTH - 1)) in callers && !index(callers[f] " ", " " fun " "))
            callers[f] = callers[f] " " fun
   }
   END {
      for (i = 1; i <= n; ++i)
         if (name[i] in kept)
            print name[i] ":" kept[name[i]] callers[name[i]]
         else {
            print "::error::Nothing in lib/picolib.so reaches " name[i] " of picolib/sandbox.c"
            bad = 1
         }
      exit bad
   }
' "$tmp/sandbox" "$tmp/picolib.ll" || fail=1

opt -passes=internalize,globaldce -internalize-public-api-list=picolisp,evaluate,reflect,stoplisp -S -o "$tmp/kept.ll" "$ir"
if grep -E '^define [^@]*@(pushErrFile|pushCtlFile)\(' "$tmp/kept.ll"
then
   echo "::error::picolib keeps the functions above, which push error and control frames, while picolib/picolib.l excludes popErrFiles and popCtlFiles"
   fail=1
else
   echo "picolib keeps neither pushErrFile nor pushCtlFile, so error and control frames stay empty, as the exclusion of popErrFiles and popCtlFiles requires"
fi

opt -passes=strip-dead-prototypes -S -o "$tmp/abi.ll" "$ir"
ABI_C="src/lib.so.c picolib/sandbox.c picolib/picolib.h" ABI_API="evaluate picolisp reflect stoplisp" .github/abi.sh "$target" "$tmp/abi.ll" || fail=1

$cc -o "$tmp/frames" test/frames.c lib/picolib.so
LD_LIBRARY_PATH=lib $run "$tmp/frames" || fail=1
LD_LIBRARY_PATH=lib $run "$tmp/frames" /nonexistent || fail=1

awk '/^`/ {nextfile} sub(/^\(de /, "") {sub(/[ )].*/, ""); print}' lib.l lib/misc.l | sort > "$tmp/runtime"
{
   echo "(setq \"Whitelist\" (quote $(tr '\n' ' ' < picolib/whitelist)))"
   echo "(setq \"LeftOut\" (quote $(cut -d' ' -f1 "$tmp/glob" | sort - "$tmp/runtime" | comm -23 - "$tmp/whitelist" | tr '\n' ' ')))"
   cat picolib/test/runtime.l
   awk '/^`/ {nextfile} {sub(/^\(de /, "(\"de\" "); print}' lib.l lib/misc.l
} > "$tmp/runtime.l"

$cc -o "$tmp/host" picolib/test/host.c lib/picolib.so
LD_LIBRARY_PATH=lib $run "$tmp/host" "$tmp/outcomes" "$tmp/runtime.l" picolib/test/sandbox.l \
   $(sed -n 's/^ *"@\(test\/src\/.*\.l\)".*/\1/p' lib/test.l) 2> "$tmp/stderr" | tee "$tmp/stdout" || fail=1
cat "$tmp/stderr" >&2
for f in stdout stderr
do
   if ! grep -qx "picolib writes to $f" "$tmp/$f"
   then
      echo "::error::Output of picolib is missing on $f"
      fail=1
   fi
done
if diff picolib/test/outcomes "$tmp/outcomes"
then
   echo "picolib defines $(comm -12 "$tmp/whitelist" "$tmp/runtime" | wc -l) of the $(wc -l < "$tmp/runtime") definitions of lib.l and lib/misc.l, those of picolib/whitelist, as these files do, and none of the others with internal names; they call no builtin or runtime function left out"
   echo "$(wc -l < "$tmp/outcomes") forms do not pass, as picolib/test/outcomes lists"
else
   echo "::error::Outcomes differ from picolib/test/outcomes; all outcomes:"
   cat "$tmp/outcomes"
   fail=1
fi
exit $fail
