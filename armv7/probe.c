#include <stdio.h>
#include <stdlib.h>

int picolisp(char *, int, int, char **);
char *evaluate(char *);

#ifdef STATIC
static _Alignas(16) char stack[1024 * 1024];
#endif

static void step(char *expr) {
   printf("eval %s\n", expr);
   char *res = evaluate(expr);
   printf("  -> %s\n", res);
   free(res);
}

int main(void) {
#ifndef STATIC
   _Alignas(16) char stack[1024 * 1024];
#endif
   static char *init[] = {"probe", NULL};

   setvbuf(stdout, NULL, _IONBF, 0);
   printf("stack at %p\n", (void *)stack);
   printf("picolisp without files\n");
   if (!picolisp(stack, sizeof(stack), 1, init)) {
      printf("picolisp failed\n");
      return 1;
   }
   step("(+ 1 2)");
   step("(* 123456789012345678901234567890 987654321098765432109876543210)");
   step("(load \"lib.l\")");
   step("(load \"lib/misc.l\")");
   step("(length (make (do 300000 (link (list 1 2)))))");
   printf("done\n");
   return 0;
}
