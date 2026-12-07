// 08jul26 Software Lab. Alexander Burger

#include "pico.h"
#include "../../core/lib.c"

// I/O
int getStdin(void) {
   return fgetc(stdin);
}

int putStdout(int c) {
   return fputc(c, stdout);
}

int putStderr(int c) {
   return fputc(c, stderr);
}

