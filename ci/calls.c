#include <stdint.h>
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

#ifndef LIB
static void show(char *expr) {
   char *got = evaluate(expr);

   printf("     %s -> %s\n", expr, got);
   free(got);
}
#endif

#ifdef FB
void ssfn(uint32_t *, int, int);

static uint32_t Pixmap[64 * 32];

static void pixel(int x, int y, uint32_t want) {
   uint32_t got = Pixmap[x + y * 64];
   int ok = got == want;

   printf("%s pixel %d %d -> %08x\n", ok ? "ok  " : "FAIL", x, y, got);
   if (!ok)
      failed = 1;
}

static void inked(void) {
   int n = 0;

   for (int i = 0; i < 64 * 32; ++i)
      n += Pixmap[i] != 0;
   printf("%s %d pixels inked\n", n ? "ok  " : "FAIL", n);
   if (!n)
      failed = 1;
}
#endif

int main(int ac, char *av[]) {
   _Alignas(16) char stack[1024 * 1024];
   static char *init[] = {"calls", "lib.l", "lib/misc.l", NULL};

   setvbuf(stdout, NULL, _IONBF, 0);
   if (!picolisp(stack, sizeof(stack), 3, init)) {
      fprintf(stderr, "picolisp failed\n");
      return 1;
   }
#ifndef LIB
   check("(and (pre? \"/\" (pwd)) T)", "T");
   check("(let D (pwd) (cd \"/\") (prog1 (pwd) (cd D)))", "\"/\"");
   check("(car (info \"~\"))", "T");
   check("(catch '(NIL) (foo:bar))", "\"Undefined\"");
   check("(pool \"db\" NIL \"jnl\" \"log\")", "T");
   check("(let X (new T) (put X 'a 42) (commit) (rollback) (get X 'a))", "42");
   check("(lock)", "NIL");
   check("(rollback)", "T");
   check("(journal \"jnl\")", "T");
   check("(let F (open \"db\") (prog1 (and (pair (blk F 0)) T) (close F)))", "T");
   check("(prog (pool \"db2\") (pool) (out \"log2\" (wr 0 0 64 0 0 0 0 0 1 0 0 0 0 0) (do 250 (wr 0)) (wr 255 255)) (pool \"db2\" NIL NIL \"log2\") (car (info \"log2\")))", "0");
   check("(in \"lib.l\" (from \"(de timeout (\") (till \")\" T))", "\"N\"");
#endif
#ifdef FB
   ssfn(Pixmap, 64, 32);
   check("(fonts \"FreeSans\")", "NIL");
   check("(font 16 \"S\")", "NIL");
   check("(prog (measure \"Hi\" 'W 'H) (and (gt0 W) (gt0 H) T))", "T");
   check("(rect 0 0 4 4 0 (hex \"FF00FF00\"))", "T");
   pixel(3, 3, 0xFF00FF00);
   check("(dot 10 10 (hex \"FFFF0000\"))", "T");
   pixel(10, 10, 0xFFFF0000);
   check("(color (hex \"FFFFFFFF\") 0)", "T");
   check("(clear 0 0 64 32)", "T");
   pixel(3, 3, 0);
   check("(render 2 2 \"Hi\")", "NIL");
   inked();
#endif
#ifndef LIB
   if (ac < 2 || strcmp(av[1], "nofork")) {
      check("(pool \"db\")", "T");
      check("(prog (off *Locked) (unless (fork) (out \"child.log\" (prinl \"forked\")) (out \"+child.log\" (println 'lock (lock))) (tell 0 'on '*Locked) (out \"+child.log\" (prinl \"told\")) (wait 5000) (bye)) (wait 5000 *Locked) (prog1 (list *Locked (and (num? (lock)) T)) (for P (kids) (kill P 9)) (do 100 (NIL (kids)) (wait 50))))", "(T T)");
      show("(and (info \"child.log\") (in \"child.log\" (till NIL T)))");
      check("(prog (unless (fork) (sync) (bye)) (do 100 (NIL (kids)) (wait 50)) (prog1 (not (kids)) (for P (kids) (kill P 9))))", "T");
      check("(pool)", "T");
   }
#endif
   check("*Reflect", "NIL");
   reflect(NULL, "x");
   check("(+ 1 2)", "3");
   stoplisp();
   printf(failed ? "FAILED\n" : "PASSED\n");
   return failed;
}
