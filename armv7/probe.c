#define _GNU_SOURCE
#include <dlfcn.h>
#include <setjmp.h>
#include <stdint.h>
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

static void words(char *name) {
   uint32_t *p = dlsym(RTLD_DEFAULT, name);

   if (p)
      printf("%s at %p: %08x %08x %08x %08x\n", name, (void *)p, p[0], p[1], p[2], p[3]);
   else
      printf("%s not found\n", name);
}

int main(void) {
#ifndef STATIC
   _Alignas(16) char stack[1024 * 1024];
#endif
   static char *init[] = {"probe", NULL};
   Dl_info info;

   setvbuf(stdout, NULL, _IONBF, 0);
   if (dladdr((void *)picolisp, &info))
      printf("picolisp.so base %p\n", info.dli_fbase);
   printf("jmp_buf %zu bytes\n", sizeof(jmp_buf));
   printf("stack at %p\n", (void *)stack);
   words("SymTab");
   words("$Cell");
   words("gcData");
   words("env");
   words("$JumpTab");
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
