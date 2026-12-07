# 13mar26 Software Lab. Alexander Burger

.SILENT:

CC = clang
PIL = ../pil
ASM = opt -O2
LLC = llc
LINK = llvm-link
SHARED = -shared
STRIP = strip

$(shell $(PIL) -bye 2>/dev/null || touch *.ll)

LLVM = $(shell llvm-config --version | cut -d. -f1)
ifeq ($(shell test $(LLVM) -ge 15 -a $(LLVM) -lt 17; echo $$?), 0)
	ASM += -opaque-pointers
endif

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

BIN = ../bin
LIB = ../lib

INC = lib/llvm.l vers.l defs.l glob.l dec.l $(wildcard ../core/*.l)
SRC = main.l gc.l big.l sym.l io.l db.l apply.l flow.l subr.l

all: $(LIB)/sysdefs $(BIN)/picolisp $(LIB)/ext.so $(LIB)/ht.so $(BIN)/balance $(BIN)/ssl $(BIN)/httpGate
so: $(LIB)/picolisp.so

# System definitions
$(LIB)/sysdefs: sysdefs.c
	$(CC) -w -D_OS='"$(OS)"' -D_CPU='"$(CPU)"' sysdefs.c  &&  ./a.out > $(LIB)/sysdefs  &&  rm ./a.out

# Base system
$(BIN)/picolisp: picolisp.bc
	mkdir -p $(BIN)
	$(LLC) picolisp.bc -relocation-model=pic -o picolisp.s
	$(CC) picolisp.s -o $(BIN)/picolisp -rdynamic -lc -lutil -lm -ldl `pkg-config --libs readline libffi`
	$(STRIP) $(BIN)/picolisp

picolisp.bc: base.bc lib.bc
	$(LINK) -o picolisp.bc base.bc lib.bc

base.bc: base.ll
	$(ASM) -o base.bc base.ll

base.ll: $(INC) $(SRC) lib/ex.l
	$(PIL) lib/llvm.l lib/ex.l main.l -bye > base.ll
	mv base.map $(LIB)/map

lib.bc: pico.h lib.c ../core/pico.h ../core/lib.c
	$(CC) -O3 -w -c -o lib.bc -D_OS='"$(OS)"' -D_CPU='"$(CPU)"' `pkg-config --cflags libffi` -emit-llvm lib.c

# Base system as shared library
$(LIB)/picolisp.so: picolisp.so.bc
	$(LLC) picolisp.so.bc -relocation-model=pic -o picolisp.so.s
	$(CC) $(TFLAGS) picolisp.so.s -o $(LIB)/picolisp.so $(SHARED)
	$(STRIP) $(LIB)/picolisp.so

picolisp.so.bc: base.so.bc lib.so.bc $(ARM32)
	$(LINK) -o picolisp.so.bc base.so.bc lib.so.bc $(ARM32)

base.so.bc: base.so.ll
	$(ASM) -o base.so.bc base.so.ll

base.so.ll: $(INC) $(SRC) lib/so.l lib/ptr32.l
	$(PIL) lib/llvm.l -quiche lib/so.l main.l -bye > base.so.ll
	rm base.map
	$(if $(PTR32),$(PIL) lib/ptr32.l -bye < base.so.ll > base32.so.ll && mv base32.so.ll base.so.ll)

lib.so.bc: pico.h lib.so.c ../core/pico.h ../core/lib.c
	$(CC) $(TFLAGS) -O3 -w -c -fPIC -o lib.so.bc -D_OS='"$(OS)"' -D_CPU='"$(CPU)"' `pkg-config --cflags libffi` -emit-llvm lib.so.c

arm32.bc: ../core/arm32.c
	$(CC) $(TFLAGS) -O3 -w -c -fPIC -o arm32.bc -emit-llvm ../core/arm32.c

# Extension libraries
$(LIB)/ext.so: ext.bc
	$(LLC) ext.bc -relocation-model=pic -o ext.s
	$(CC) ext.s -o $(LIB)/ext.so $(SHARED)
	$(STRIP) $(LIB)/ext.so

ext.bc: ext.ll
	$(ASM) -o ext.bc ext.ll

ext.ll: $(INC) ext.l
	$(PIL) lib/llvm.l ext.l -bye > ext.ll

$(LIB)/ht.so: ht.bc
	$(LLC) ht.bc -relocation-model=pic -o ht.s
	$(CC) ht.s -o $(LIB)/ht.so $(SHARED)
	$(STRIP) $(LIB)/ht.so

ht.bc: ht.ll
	$(ASM) -o ht.bc ht.ll

ht.ll: $(INC) ht.l
	$(PIL) lib/llvm.l ht.l -bye > ht.ll

# Tools
$(BIN)/balance: balance.c
	$(CC) -O3 -w -o $(BIN)/balance balance.c
	$(STRIP) $(BIN)/balance

# Gate
$(BIN)/ssl: ssl.c
	$(CC) -O3 -w -o $(BIN)/ssl ssl.c -lssl -lcrypto
	$(STRIP) $(BIN)/ssl

$(BIN)/httpGate: httpGate.c
	$(CC) -O3 -w -o $(BIN)/httpGate httpGate.c -lssl -lcrypto
	$(STRIP) $(BIN)/httpGate

# Clean up
clean:
	rm -f *.ll *.bc *.s

clean2: clean
	rm -f $(LIB)/sysdefs $(BIN)/balance $(BIN)/ssl $(BIN)/httpGate
