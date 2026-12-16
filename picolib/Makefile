.SILENT:

CC = clang
PIL = ../pil
ASM = opt -O2
LLC = llc
LINK = llvm-link
SHARED = -shared
STRIP = strip

LLVM = $(shell llvm-config --version | cut -d. -f1)
ifeq ($(shell test $(LLVM) -ge 15 -a $(LLVM) -lt 17; echo $$?), 0)
	ASM += -opaque-pointers
endif

ifneq ($(TARGET),)
	override CC += --target=$(TARGET) -fuse-ld=lld
	ASM += -mtriple=$(TARGET)
	LLC += -mtriple=$(TARGET)
	STRIP = llvm-strip
endif

ifeq ($(shell echo __SIZEOF_POINTER__ | $(CC) -E -P -x c - 2>/dev/null),4)
	PTR32 = 32
endif

LIB = ../lib

$(LIB)/picolib.so: picolib.bc
	$(LLC) picolib.bc -relocation-model=pic -o picolib.s
	$(CC) picolib.s -o $(LIB)/picolib.so $(SHARED)
	$(STRIP) $(LIB)/picolib.so

picolib.bc: base.bc ../src/lib.so.bc sandbox.bc
	$(LINK) base.bc ../src/lib.so.bc sandbox.bc | opt -passes=internalize,globaldce -internalize-public-api-list=picolisp,evaluate,reflect,stoplisp,__aeabi_idiv0,__aeabi_ldiv0 -o picolib.bc

base.bc: base$(PTR32).ll
	$(ASM) -o base.bc base$(PTR32).ll

base.ll: picolib.l whitelist ../lib.l ../lib/misc.l ../src/*.l ../src/lib/llvm.l
	cd ../src && $(PIL) lib/llvm.l -quiche ../picolib/picolib.l main.l -bye > ../picolib/base.ll
	rm ../src/base.map

base32.ll: picolib.l whitelist ../lib.l ../lib/misc.l ../src/*.l ../src/lib/llvm.l
	cd ../src && $(PIL) lib/llvm.l -ptr32 -quiche ../picolib/picolib.l main.l -bye > ../picolib/base32.ll

../src/lib.so.bc: ../src/pico.h ../src/lib.so.c
	$(MAKE) -C ../src lib.so.bc

sandbox.bc: sandbox.c
	$(CC) -O3 -w -c -fPIC -o sandbox.bc -emit-llvm sandbox.c

clean:
	rm -f *.ll *.bc *.s
