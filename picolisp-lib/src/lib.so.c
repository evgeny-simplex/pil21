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

void *alignedAlloc(int64_t n) {
   char *p = malloc(n + 16), *q;

   if (!p)
      return NULL;
   q = p + 16 - ((uintptr_t)p & 15);
   ((char**)q)[-1] = p;
   return q;
}

void alignedFree(void *q) {
   free(((char**)q)[-1]);
}
