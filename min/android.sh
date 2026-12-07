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

calls() {
   for k in so min; do
      adb logcat -c
      if ! adb shell "cd $dir/$k && HOME=$dir/$k ./calls $1"; then
         status=1
         adb logcat -d -b crash | tail -n 40
         adb logcat -d -b main -b system | grep -iE 'ndk_translation|native_bridge|fork|fcntl' | tail -n 30 || true
      fi
   done
}

forktest() {
   adb logcat -c
   if ! adb shell "cd $dir && ./forktest"; then
      status=1
      adb logcat -d -b crash | tail -n 40
   fi
}

status=0
case $1 in
   build)
      vars=(TARGET=$target PTR32=$ptr32 OS=Android CPU=$cpu "CC=clang --sysroot=$ndk/sysroot")
      make -C "$v/pil21/src" picolisp.so.bc minlib.so.bc "${vars[@]}"
      make -C "$v/minlib/src" picolisp.so.bc PIL="$PWD/$v/pil21" "${vars[@]}"
      link "$v/pil21/src/picolisp.so" "$v/pil21/lib/picolisp.so"
      link "$v/pil21/src/minlib.so" "$v/pil21/lib/minlib.so"
      link "$v/minlib/src/picolisp.so" "$v/minlib/lib/picolisp.so"
      min/stage.sh "$v" "$dir" "$ndk/bin/clang" --target=$target
      "$ndk/bin/clang" --target=x86_64-linux-android26 -O2 -o "$v/run/wall" min/wall.c
      "$ndk/bin/clang" --target=$target -O2 -o "$v/run/forktest" min/forktest.c
      ;;
   run)
      adb shell rm -rf "$dir"
      adb push "$v/run" "$dir"
      adb shell "chmod 755 $dir/wall $dir/forktest $dir/*/sotest $dir/*/empty $dir/so/calls $dir/min/calls"
      for k in minlib so min; do
         adb shell "cd $dir/$k && ./sotest"
      done
      if [ -n "${3:-}" ]; then
         adb shell "cd $dir && sh rounds.sh $3" | tee "$v/rounds.log"
         node min/summary.mjs < "$v/rounds.log"
      fi
      calls "$fork"
      if [ -z "$fork" ]; then
         forktest
      fi
      ;;
   fork)
      forktest
      calls ""
      ;;
esac
exit $status
