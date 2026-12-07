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

static int listed(char *list, int n) {
   char *e;
   long v;

   while (*list) {
      v = strtol(list, &e, 10);
      if (e == list)
         ++e;
      else if (v == n)
         return 1;
      list = e;
   }
   return 0;
}

static void show(char *fmt, int i) {
   char buf[64], *r;

   sprintf(buf, fmt, i);
   r = evaluate(buf);
   printf(" %s", r);
   free(r);
}

int main(int ac, char *av[]) {
   static _Alignas(16) char stack[4 * 1024 * 1024];
   static char pre[] = "(prog (off *CtOk) (setq *CtRes (catch '(NIL) ", post[] = " (on *CtOk))) (if *CtOk T (list *CtRes ^)))";
   static char av0[] = "libtests";
   char *init[16] = {av0}, *skips = ac > 3 ? av[3] : "", *forms, *p, *e, *r, *s;
   long len;
   int n = 1, i;

   setvbuf(stdout, NULL, _IONBF, 0);
   if (ac < 3 || !(forms = slurp(av[1], &len))) {
      fprintf(stderr, "usage: libtests forms \"files to load\" [\"forms to skip\"]\n");
      return 1;
   }
   for (s = strtok(av[2], " "); s && n < 15; s = strtok(NULL, " "))
      init[n++] = s;
   if (!picolisp(stack, sizeof(stack), n, init)) {
      fprintf(stderr, "picolisp failed\n");
      return 1;
   }
   free(evaluate("(off *Failed)"));
   free(evaluate(
      "(de test (\"Pat\" . \"Prg\")"
      " (bind (fish pat? \"Pat\")"
      " (let \"R\" (run \"Prg\")"
      " (unless (match \"Pat\" \"R\")"
      " (queue '*Failed (list *CtN \"R\" \"Prg\")) ) ) ) )" ));
   for (n = 0, p = forms; p < forms + len; p += strlen(p) + 1, ++n) {
      if (listed(skips, n)) {
         printf("SKIP %d\n", n);
         continue;
      }
      if (getenv("LIBTESTS_TRACE"))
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
