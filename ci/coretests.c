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

static void show(char *exp) {
   char *r = evaluate(exp);

   printf("%s\n", r);
   free(r);
}

int main(int ac, char *av[]) {
   _Alignas(16) char stack[1024 * 1024];
   static char *init[] = {"coretests", "lib.l", "lib/misc.l", NULL};
   static char pre[] = "(prog (off *CtOk) (setq *CtRes (catch '(NIL) ", post[] = " (on *CtOk))) (if *CtOk T *CtRes))";
   long len;
   char *forms = slurp(ac > 1 ? av[1] : "core.forms", &len), *p, *e, *r, buf[64];
   int n = 0, i;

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
      " (queue '*Failed (cons *CtN \"Prg\")) ) ) ) )" ));
   for (p = forms; p < forms + len; p += strlen(p) + 1) {
      e = malloc(sizeof(pre) + strlen(p) + sizeof(post));
      sprintf(e, "(setq *CtN %d)", n);
      free(evaluate(e));
      sprintf(e, "%s%s%s", pre, p, post);
      r = evaluate(e);
      if (strcmp(r, "T") != 0)
         printf("ERR %d %s\n", n, r);
      free(r);
      free(e);
      ++n;
   }
   printf("FORMS %d\n", n);
   r = evaluate("(length *Failed)");
   n = atoi(r);
   free(r);
   for (i = 1; i <= n; ++i) {
      sprintf(buf, "(caar (nth *Failed %d))", i);
      r = evaluate(buf);
      printf("FAIL %s ", r);
      free(r);
      sprintf(buf, "(cdar (nth *Failed %d))", i);
      show(buf);
   }
   stoplisp();
   return 0;
}
