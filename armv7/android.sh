#!/bin/bash
set -euo pipefail

v=${2:-switch}
ndk=$ANDROID_NDK_LATEST_HOME/toolchains/llvm/prebuilt/linux-x86_64
dir=/data/local/tmp/$v
mode=
case $v in
  x64) target=x86_64-linux-android26 ptr32= cpu=x86_64 ;;
  a64) target=aarch64-linux-android26 ptr32= cpu=aarch64 ;;
  marm) target=armv7a-linux-androideabi26 ptr32=1 cpu=armv7l mode=-marm ;;
  *) target=armv7a-linux-androideabi26 ptr32=1 cpu=armv7l ;;
esac

run() {
  local status=0
  adb logcat -c
  time timeout 900 adb shell "cd $dir; time ./$1" || status=$?
  if [ "$status" -ne 0 ]; then
    echo "exit status $status"
    adb logcat -d -b crash | grep -E 'Fatal signal|fault addr' || true
    adb logcat -d -b main -b system | grep -iE 'ndk_translation|guest|native_bridge' | tail -n 30 || true
  fi
  return "$status"
}

case $1 in
  build)
    make -C "$v/minlib/src" picolisp.so.bc PIL="$PWD/$v/pil21" TARGET=$target PTR32=$ptr32 OS=Android CPU=$cpu CC="clang --sysroot=$ndk/sysroot $mode"
    llc -mtriple=$target "$v/minlib/src/picolisp.so.bc" -relocation-model=pic -o "$v/minlib/src/picolisp.so.s"
    llc -mtriple=$target "$v/minlib/src/picolisp.so.bc" -relocation-model=pic -filetype=obj -o "$v/minlib/src/picolisp.so.o"
    "$ndk/bin/clang" --target=$target "$v/minlib/src/picolisp.so.o" -o "$v/minlib/lib/picolisp.so" -shared
    "$ndk/bin/llvm-strip" "$v/minlib/lib/picolisp.so"
    armv7/report.sh "$v"
    for p in sotest probe; do
      "$ndk/bin/clang" --target=$target $mode -O2 -o "$v/$p" armv7/$p.c -L "$v/minlib/lib" -l:picolisp.so -Wl,-rpath,"$dir"
    done
    "$ndk/bin/clang" --target=$target $mode -O2 -DSTATIC -o "$v/probe-static" armv7/probe.c -L "$v/minlib/lib" -l:picolisp.so -Wl,-rpath,"$dir"
    ;;
  run)
    adb shell mkdir -p "$dir"
    adb push "$v/minlib/lib/picolisp.so" "$v/sotest" "$v/probe" "$v/probe-static" "$dir/"
    adb shell chmod 755 "$dir/sotest" "$dir/probe" "$dir/probe-static"
    run sotest
    ;;
  probe)
    run probe || true
    run probe-static || true
    ;;
  switch)
    mkdir -p switch
    "$ndk/bin/clang" --target=$target -marm -O2 -o switch/switch armv7/switch.c
    adb shell mkdir -p "$dir"
    adb push switch/switch "$dir/"
    adb shell chmod 755 "$dir/switch"
    run switch
    ;;
esac
