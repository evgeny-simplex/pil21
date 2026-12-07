#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int picolisp(char *, int, int, char **);
char *evaluate(char *);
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

__attribute__((noinline, optnone)) static void guarded(char *expr) {
   volatile uint32_t guard[256];
   int ok = 1;

   for (int i = 0; i < 256; ++i)
      guard[i] = 0x5a5a0000 + i;
   free(evaluate(expr));
   for (int i = 0; i < 256; ++i)
      if (guard[i] != 0x5a5a0000 + i)
         ok = 0;
   printf("%s host frame intact after %s\n", ok ? "ok  " : "FAIL", expr);
   if (!ok)
      failed = 1;
}

int main(void) {
   _Alignas(16) char stack[1024 * 1024];
   static char *init[] = {"sotest", "lib.l", "lib/misc.l", NULL};

   setvbuf(stdout, NULL, _IONBF, 0);
   printf("picolisp init\n");
   if (!picolisp(stack, sizeof(stack), 3, init)) {
      fprintf(stderr, "picolisp failed\n");
      return 1;
   }
   check("(+ 1 2)", "3");
   check("(* 123456789012345678901234567890 987654321098765432109876543210)",
      "121932631137021795226185032733622923332237463801111263526900");
   check("(/ (** 10 40) 7)", "1428571428571428571428571428571428571428");
   check("(% (** 10 40) 7)", "4");
   check("(% (** 2 200) 1000000007)", "499445072");
   check("(- (** 2 64) 1)", "18446744073709551615");
   check("(length (make (do 300000 (link (list 1 2)))))", "300000");
   check("(> (heap) 4)", "T");
   check("(gc)", "NIL");
   check("(length (range 1 100000))", "100000");
   check("(sort (list 3 1 2))", "(1 2 3)");
   check("(pack \"ab\" 12 'cd)", "\"ab12cd\"");
   check("(pico~car (1 2))", "1");
   check("(catch 'x (throw 'x 42))", "42");
   check("(catch '(NIL) (quit \"boom\"))", "\"boom\"");
   check("(let L NIL (do 3 (push 'L (co 'c (yield 1) (yield 2) 3))) L)", "(3 2 1)");
   check("(de deep (N) (deep (inc N)))", "deep");
   check("(catch '(NIL) (deep 0))", "\"Stack overflow\"");
   check("(setq *N 0)", "0");
   for (int i = 0; i < 1000; ++i)
      free(evaluate("(inc '*N)"));
   check("*N", "1000");
   check("(catch 'x (let *Err '((throw 'x (symbols))) (any \"pico~foo~bar\")))", "(pico)");
   guarded("(+ 1 2)");
   stoplisp();
   printf(failed ? "FAILED\n" : "PASSED\n");
   return failed;
}
