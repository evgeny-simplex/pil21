#!/bin/bash
set -euo pipefail

v=$2
target=armv7a-linux-androideabi26
ndk=$ANDROID_NDK_LATEST_HOME/toolchains/llvm/prebuilt/linux-x86_64
dir=/data/local/tmp/$v

case $1 in
  build)
    make -C "$v/minlib/src" picolisp.so.bc PIL="$PWD/$v/pil21" TARGET=$target PTR32=1 OS=Android CPU=armv7l CC="clang --sysroot=$ndk/sysroot"
    make -C "$v/minlib/src" PIL="$PWD/$v/pil21" TARGET=$target PTR32=1 OS=Android CPU=armv7l CC="$ndk/bin/clang" STRIP="$ndk/bin/llvm-strip"
    armv7/report.sh "$v"
    "$ndk/bin/clang" --target=$target -O2 -o "$v/sotest" armv7/sotest.c -L "$v/minlib/lib" -l:picolisp.so
    ;;
  run)
    adb shell mkdir -p "$dir"
    adb push "$v/minlib/lib/picolisp.so" "$v/sotest" "$dir/"
    adb shell chmod 755 "$dir/sotest"
    time timeout 900 adb shell "cd $dir; export LD_LIBRARY_PATH=$dir; time ./sotest"
    ;;
esac
