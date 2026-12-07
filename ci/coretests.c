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

static void show(char *fmt, int i) {
   char buf[64], *r;

   sprintf(buf, fmt, i);
   r = evaluate(buf);
   printf(" %s", r);
   free(r);
}

int main(int ac, char *av[]) {
   _Alignas(16) char stack[1024 * 1024];
   static char *init[] = {"coretests", "lib.l", "lib/misc.l", NULL};
   static char pre[] = "(prog (off *CtOk) (setq *CtRes (catch '(NIL) ", post[] = " (on *CtOk))) (if *CtOk T *CtRes))";
   long len;
   char *forms = slurp(av[1], &len), *p, *e, *r;
   int n = 0, i, skip;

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
      " (queue '*Failed (list *CtN \"R\" \"Prg\")) ) ) ) )" ));
   for (p = forms; p < forms + len; p += strlen(p) + 1, ++n) {
      for (skip = 0, i = 2; i < ac; ++i)
         if (atoi(av[i]) == n)
            skip = 1;
      if (skip) {
         printf("SKIP %d\n", n);
         continue;
      }
      if (getenv("CORETESTS_TRACE"))
         fprintf(stderr, "RUN %d\n", n);
      e = malloc(sizeof(pre) + strlen(p) + sizeof(post));
      sprintf(e, "(setq *CtN %d)", n);
      free(evaluate(e));
      sprintf(e, "%s%s%s", pre, p, post);
      r = evaluate(e);
      if (strcmp(r, "T") != 0)
         printf("ERR %d %s\n", n, r);
      free(r);
      free(e);
   }
   printf("FORMS %d\n", n);
   r = evaluate("(length *Failed)");
   n = atoi(r);
   free(r);
   for (i = 1; i <= n; ++i) {
      printf("FAIL");
      show("(car (car (nth *Failed %d)))", i);
      show("(cadr (car (nth *Failed %d)))", i);
      show("(caddr (car (nth *Failed %d)))", i);
      printf("\n");
   }
   stoplisp();
   return 0;
}
