#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int picolisp(char *, int, int, char **);
char *evaluate(char *);
void stoplisp(void);

static int Broken;

__attribute__((noinline, optnone)) static void guarded(int depth) {
   volatile uint32_t guard[256];
   int i;

   for (i = 0; i < 256; ++i)
      guard[i] = 0x5a5a0000 + i;
   if (depth > 0)
      guarded(depth - 1);
   else
      for (i = 0; i < 100; ++i)
         free(evaluate("(inc '*N)"));
   for (i = 0; i < 256; ++i)
      if (guard[i] != 0x5a5a0000 + i) {
         printf("guard word %d of the frame at depth %d overwritten\n", i, depth);
         Broken = 1;
         break;
      }
}

int main(int argc, char **argv) {
   _Alignas(16) char stack[1024 * 1024];
   static char *av[] = {"frames", NULL, NULL};
   char *n;
   int depth, ok;

   if (argc > 1) {
      av[1] = argv[1];
      ok = !picolisp(stack, sizeof(stack), 2, av);
      printf("picolisp returns %s when the start file %s fails\n", ok ? "NO" : "YES", argv[1]);
      return !ok;
   }
   if (!picolisp(stack, sizeof(stack), 1, av)) {
      fprintf(stderr, "picolisp failed\n");
      return 1;
   }
   free(evaluate("(setq *N 0)"));
   for (depth = 0; depth < 10; ++depth)
      guarded(depth);
   n = evaluate("*N");
   ok = !Broken && strcmp(n, "1000") == 0;
   printf("%s evaluate calls under 1 to 10 guarded host frames, guards %s\n", n, Broken ? "overwritten" : "intact");
   free(n);
   stoplisp();
   return !ok;
}
