#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#ifdef __wasm__
int wasmInit(char *, int, char **);
char *wasmEval(char *);
extern char __stack_low;
#else
#include "../picolib.h"
#endif

static double now(void) {
   struct timespec ts;

   clock_gettime(CLOCK_MONOTONIC, &ts);
   return ts.tv_sec * 1e3 + ts.tv_nsec / 1e6;
}

int main(int argc, char **argv) {
   static char av0[] = "picolib";
   static char *av[] = {av0, NULL};
   double t;
   char *r;
   int i;

   t = now();
#ifdef __wasm__
   if (!wasmInit(&__stack_low + (8 << 20 >> 6) + 65536, 1, av))
      return 2;
#else
   static _Alignas(16) char stack[8 * 1024 * 1024];

   if (!picolisp(stack, sizeof(stack), 1, av))
      return 2;
#endif
   fprintf(stderr, "init %.1f ms\n", now() - t);
   for (i = 1; i < argc; ++i) {
      t = now();
#ifdef __wasm__
      r = wasmEval(argv[i]);
#else
      r = evaluate(argv[i]);
#endif
      fprintf(stderr, "eval %.1f ms\n", now() - t);
      printf("%s\n", r? r : "-ERR-");
      free(r);
   }
   return 0;
}
