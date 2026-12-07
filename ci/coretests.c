#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int picolisp(char *, int, int, char **);
char *evaluate(char *);
void stoplisp(void);

static char *slurp(char *name, long *len) {
   FILE *f = fopen(name, "rb");
   char *buf;

   if (!f)
      return NULL;
   fseek(f, 0, SEEK_END);
   *len = ftell(f);
   fseek(f, 0, SEEK_SET);
   buf = malloc(*len + 1);
   *len = fread(buf, 1, *len, f);
   buf[*len] = '\0';
   fclose(f);
   return buf;
}

int main(int ac, char *av[]) {
   _Alignas(16) char stack[1024 * 1024];
   static char *init[] = {"coretests", "lib.l", "lib/misc.l", NULL};
   long len;
   char *forms = slurp(ac > 1 ? av[1] : "core.forms", &len), *p, *r;
   int n = 0;

   setvbuf(stdout, NULL, _IONBF, 0);
   if (!forms) {
      fprintf(stderr, "no forms\n");
      return 1;
   }
   if (!picolisp(stack, sizeof(stack), 3, init)) {
      fprintf(stderr, "picolisp failed\n");
      return 1;
   }
   free(evaluate("(off *Failed)"));
   free(evaluate(
      "(de test (\"Pat\" . \"Prg\")"
      " (bind (fish pat? \"Pat\")"
      " (let \"R\" (catch '(NIL) (run \"Prg\"))"
      " (unless (match \"Pat\" \"R\")"
      " (queue '*Failed (cons \"Prg\" \"R\")) ) ) ) )" ));
   for (p = forms; p < forms + len; p += strlen(p) + 1) {
      r = evaluate(p);
      if (strcmp(r, "-ERR-") == 0)
         printf("ERR  %d %.100s\n", n, p);
      free(r);
      ++n;
   }
   printf("%d forms\n", n);
   r = evaluate("(length *Failed)");
   printf("%s tests failed\n", r);
   free(r);
   r = evaluate("(make (for X *Failed (link (sym (car X)))))");
   printf("%s\n", r);
   free(r);
   stoplisp();
   return 0;
}
