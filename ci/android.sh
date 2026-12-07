#!/bin/bash
set -euo pipefail

v=$2
x=$3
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
      cp -a "$x" "$v"
      lib=$(ci/lib.sh "$v")
      vars=(TARGET=$target PTR32=$ptr32 OS=Android CPU=$cpu "CC=clang --sysroot=$ndk/sysroot")
      make -C "$v/src" picolisp.so.bc "${vars[@]}" PIL="$PWD/$x/pil"
      link "$v/src/picolisp.so" "$v/lib/picolisp.so"
      make -C "$v/$lib/src" picolisp.so.bc "${vars[@]}" PIL="$PWD/$x"
      link "$v/$lib/src/picolisp.so" "$v/$lib/lib/picolisp.so"
      if [ -n "$ptr32" ]; then
         mkdir -p "$v/sj"
         rm "$v/src/picolisp.so.bc" "$v/$lib/src/picolisp.so.bc"
         make -C "$v/src" picolisp.so.bc "${vars[@]}" PIL="$PWD/$x/pil" ARM32=
         link "$v/src/picolisp.so" "$v/sj/pil21.so"
         make -C "$v/$lib/src" picolisp.so.bc "${vars[@]}" PIL="$PWD/$x" ARM32=
         link "$v/$lib/src/picolisp.so" "$v/sj/lib.so"
      fi
      ci/stage.sh "$v/run" "$dir" "$v" "$ndk/bin/clang" --target=$target
      ;;
   run)
      adb shell rm -rf "$dir"
      adb push "$v/run" "$dir"
      status=0
      for k in pil21 lib; do
         for t in sotest calls reflect; do
            if [ -f "$v/run/$k/$t" ]; then
               arg=
               if [ $t = calls ]; then
                  arg=$fork
               fi
               adb shell "chmod 755 $dir/$k/$t"
               echo "== $k: $t $arg"
               adb shell "cd $dir/$k && HOME=$dir/$k ./$t $arg" || status=1
            fi
         done
      done
      exit $status
      ;;
esac
