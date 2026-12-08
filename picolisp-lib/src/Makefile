# 08jul26 Software Lab. Alexander Burger

.SILENT:

CC = clang
PIL = ../..
ASM = opt -O2 -disable-builtin=bcmp
LLC = llc
LINK = llvm-link
SHARED = -shared
STRIP = strip

OS = $(shell uname)
CPU = $(shell uname -m)

TARGET =
PTR32 =
ARM32 = $(if $(filter-out arm64%,$(filter arm% thumb%,$(TARGET))),arm32.bc)
ifneq ($(TARGET),)
	TFLAGS = --target=$(TARGET)
	ASM += -mtriple=$(TARGET)
	LLC += -mtriple=$(TARGET)
endif

LIB = ../lib

INC = vers.l defs.l glob.l dec.l $(wildcard ../../core/*.l)
SRC = main.l big.l sym.l io.l apply.l flow.l subr.l fb.l
FILES = ../lib.l ../lib/debug.l ../lib/misc.l ../lib/gui.l ../test1.l ../test2.l

all: $(LIB)/picolisp.so

# Base system as shared library
$(LIB)/picolisp.so: picolisp.so.bc
	$(LLC) picolisp.so.bc -relocation-model=pic -o picolisp.so.s
	$(CC) $(TFLAGS) picolisp.so.s -o $(LIB)/picolisp.so $(SHARED)
	$(STRIP) $(LIB)/picolisp.so

picolisp.so.bc: base.so.bc lib.so.bc lib.fb.bc $(ARM32)
	$(LINK) -o picolisp.so.bc base.so.bc lib.so.bc lib.fb.bc $(ARM32)

base.so.bc: base.so.ll
	$(ASM) -o base.so.bc base.so.ll

base.so.ll: $(INC) $(SRC) lib/so.l lib/files.l $(PIL)/src/lib/ptr32.l $(FILES)
	$(PIL)/pil $(PIL)/src/lib/llvm.l -quiche lib/so.l main.l lib/files.l -bye > base.so.ll
	$(if $(PTR32),$(PIL)/pil $(PIL)/src/lib/ptr32.l -bye < base.so.ll > base32.so.ll && mv base32.so.ll base.so.ll)

lib.so.bc: pico.h lib.so.c ../../core/pico.h ../../core/lib.c
	$(CC) $(TFLAGS) -O3 -w -fno-builtin-bcmp -c -fPIC -o lib.so.bc -D_OS='"$(OS)"' -D_CPU='"$(CPU)"' -emit-llvm lib.so.c

lib.fb.bc: lib.fb.c
	$(CC) $(TFLAGS) -O3 -w -fno-builtin-bcmp -c -fPIC -o lib.fb.bc -emit-llvm lib.fb.c

arm32.bc: ../../core/arm32.c
	$(CC) $(TFLAGS) -O3 -w -fno-builtin-bcmp -c -fPIC -o arm32.bc -emit-llvm ../../core/arm32.c

# Clean up
clean:
	rm -f *.ll *.bc *.s
