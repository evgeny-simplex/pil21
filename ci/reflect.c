#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int picolisp(char *, int, int, char **);
char *evaluate(char *);
void reflect(void *, char *);
void stoplisp(void);

static int failed;

static void check(char *expr, char *want) {
   char *got = evaluate(expr);
   int ok = strcmp(got, want) == 0;

   printf("%s %s -> %s\n", ok ? "ok  " : "FAIL", expr, got);
   if (!ok) {
      printf("     expected %s\n", want);
      failed = 1;
   }
   free(got);
}

int main(void) {
   _Alignas(16) char stack[1024 * 1024];
   static char *init[] = {"reflect", "lib.l", "lib/misc.l", NULL};

   setvbuf(stdout, NULL, _IONBF, 0);
   if (!picolisp(stack, sizeof(stack), 3, init)) {
      fprintf(stderr, "picolisp failed\n");
      return 1;
   }
   check("reflect", "NIL");
   reflect((void *)42, "abc");
   check("*Got", "NIL");
   check("(de reflect (A S) (setq *Got (list A S)))", "reflect");
   reflect((void *)42, "abc");
   check("*Got", "(42 \"abc\")");
   stoplisp();
   printf(failed ? "FAILED\n" : "PASSED\n");
   return failed;
}
