#!/bin/bash
set -euo pipefail

v=$2
ndk=$ANDROID_NDK_LATEST_HOME/toolchains/llvm/prebuilt/linux-x86_64
dir=/data/local/tmp/$v
case $v in
   android) target=armv7a-linux-androideabi26 ptr32=1 cpu=armv7l fork=nofork ;;
   android64) target=aarch64-linux-android26 ptr32= cpu=aarch64 fork=nofork ;;
   androidx64) target=x86_64-linux-android26 ptr32= cpu=x86_64 fork= ;;
esac

link() {
   llc -mtriple=$target "$1.bc" -relocation-model=pic -filetype=obj -o "$1.o"
   "$ndk/bin/clang" --target=$target "$1.o" -o "$2" -shared
   "$ndk/bin/llvm-strip" "$2"
}

case $1 in
   build)
      cp -a t32 "$v"
      vars=(TARGET=$target PTR32=$ptr32 OS=Android CPU=$cpu "CC=clang --sysroot=$ndk/sysroot")
      for t in pil21 core; do
         make -C "$v/$t/src" picolisp.so.bc "${vars[@]}" PIL="$PWD/orig/pil"
         link "$v/$t/src/picolisp.so" "$v/$t/lib/picolisp.so"
      done
      for t in minlib core/picolisp-lib; do
         make -C "$v/$t/src" picolisp.so.bc "${vars[@]}" PIL="$PWD/orig"
         link "$v/$t/src/picolisp.so" "$v/$t/lib/picolisp.so"
      done
      node ci/llcanon.mjs "$v/pil21/src/base.so.ll" "$v/core/src/base.so.ll"
      node ci/llcanon.mjs "$v/minlib/src/base.so.ll" "$v/core/picolisp-lib/src/base.so.ll"
      ci/stage.sh "$v/run" "$dir" "$v/pil21" "$v/core" "$v/minlib" "$ndk/bin/clang" --target=$target
      ;;
   run)
      adb shell rm -rf "$dir"
      adb push "$v/run" "$dir"
      status=0
      for k in orig-so core-so orig-lib core-lib; do
         adb shell "chmod 755 $dir/$k/sotest $dir/$k/calls"
         echo "== $k: sotest"
         adb shell "cd $dir/$k && ./sotest" || status=1
         echo "== $k: calls $fork"
         adb shell "cd $dir/$k && HOME=$dir/$k ./calls $fork" || status=1
      done
      exit $status
      ;;
esac
