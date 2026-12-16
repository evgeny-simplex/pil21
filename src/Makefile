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

ifneq ($(TARGET),)
	override CC += --target=$(TARGET) -fuse-ld=lld
	ASM += -mtriple=$(TARGET)
	LLC += -mtriple=$(TARGET)
	STRIP = llvm-strip
endif

ifeq ($(shell echo __SIZEOF_POINTER__ | $(CC) -E -P -x c - 2>/dev/null),4)
	PTR32 = 32
endif

BIN = ../bin
LIB = ../lib

INC = lib/llvm.l vers.l defs.l glob.l dec.l
SRC = main.l gc.l big.l sym.l io.l db.l apply.l flow.l subr.l

all: $(LIB)/sysdefs $(BIN)/picolisp $(LIB)/ext.so $(LIB)/ht.so $(BIN)/balance $(BIN)/ssl $(BIN)/httpGate
so: $(LIB)/picolisp.so
picolib: $(LIB)/picolib.so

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

base.bc: base$(PTR32).ll
	$(ASM) -o base.bc base$(PTR32).ll

base.ll: $(INC) $(SRC) lib/ex.l
	$(PIL) lib/llvm.l lib/ex.l main.l -bye > base.ll
	mv base.map $(LIB)/map

base32.ll: $(INC) $(SRC) lib/ex.l
	$(PIL) lib/llvm.l -ptr32 lib/ex.l main.l -bye > base32.ll

lib.bc: pico.h lib.c
	$(CC) -O3 -w -c -o lib.bc -D_OS='"$(OS)"' -D_CPU='"$(CPU)"' `pkg-config --cflags libffi` -emit-llvm lib.c

# Base system as shared library
$(LIB)/picolisp.so: picolisp.so.bc
	$(LLC) picolisp.so.bc -relocation-model=pic -o picolisp.so.s
	$(CC) picolisp.so.s -o $(LIB)/picolisp.so $(SHARED)
	$(STRIP) $(LIB)/picolisp.so

picolisp.so.bc: base.so.bc lib.so.bc
	$(LINK) -o picolisp.so.bc base.so.bc lib.so.bc

base.so.bc: base$(PTR32).so.ll
	$(ASM) -o base.so.bc base$(PTR32).so.ll

base.so.ll: $(INC) $(SRC) lib/so.l
	$(PIL) lib/llvm.l -quiche lib/so.l main.l -bye > base.so.ll
	rm base.map

base32.so.ll: $(INC) $(SRC) lib/so.l
	$(PIL) lib/llvm.l -ptr32 -quiche lib/so.l main.l -bye > base32.so.ll

lib.so.bc: pico.h lib.so.c
	$(CC) -O3 -w -c -fPIC -o lib.so.bc -D_OS='"$(OS)"' -D_CPU='"$(CPU)"' `pkg-config --cflags libffi` -emit-llvm lib.so.c

$(LIB)/picolib.so: picolib.bc
	$(LLC) picolib.bc -relocation-model=pic -o picolib.s
	$(CC) picolib.s -o $(LIB)/picolib.so $(SHARED)
	$(STRIP) $(LIB)/picolib.so

picolib.bc: base.picolib.bc lib.so.bc lib.picolib.bc
	$(LINK) base.picolib.bc lib.so.bc lib.picolib.bc | opt -passes=internalize,globaldce -internalize-public-api-list=picolisp,evaluate,reflect,stoplisp,__aeabi_idiv0,__aeabi_ldiv0 -o picolib.bc

base.picolib.bc: base$(PTR32).picolib.ll
	$(ASM) -o base.picolib.bc base$(PTR32).picolib.ll

base.picolib.ll: $(INC) $(SRC) lib/picolib.l lib/picolib.builtins
	$(PIL) lib/llvm.l -quiche lib/picolib.l main.l -bye > base.picolib.ll
	rm base.map

base32.picolib.ll: $(INC) $(SRC) lib/picolib.l lib/picolib.builtins
	$(PIL) lib/llvm.l -ptr32 -quiche lib/picolib.l main.l -bye > base32.picolib.ll

lib.picolib.bc: lib.picolib.c
	$(CC) -O3 -w -c -fPIC -o lib.picolib.bc -emit-llvm lib.picolib.c

# Extension libraries
$(LIB)/ext.so: ext.bc
	$(LLC) ext.bc -relocation-model=pic -o ext.s
	$(CC) ext.s -o $(LIB)/ext.so $(SHARED)
	$(STRIP) $(LIB)/ext.so

ext.bc: ext$(PTR32).ll
	$(ASM) -o ext.bc ext$(PTR32).ll

ext.ll: $(INC) ext.l
	$(PIL) lib/llvm.l ext.l -bye > ext.ll

ext32.ll: $(INC) ext.l
	$(PIL) lib/llvm.l -ptr32 ext.l -bye > ext32.ll

$(LIB)/ht.so: ht.bc
	$(LLC) ht.bc -relocation-model=pic -o ht.s
	$(CC) ht.s -o $(LIB)/ht.so $(SHARED)
	$(STRIP) $(LIB)/ht.so

ht.bc: ht$(PTR32).ll
	$(ASM) -o ht.bc ht$(PTR32).ll

ht.ll: $(INC) ht.l
	$(PIL) lib/llvm.l ht.l -bye > ht.ll

ht32.ll: $(INC) ht.l
	$(PIL) lib/llvm.l -ptr32 ht.l -bye > ht32.ll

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
