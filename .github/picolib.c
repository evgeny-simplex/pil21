#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

int picolisp(char *, int, int, char **);
char *evaluate(char *);

static char *slurp(char *name) {
   FILE *f = fopen(name, "rb");
   long len;
   char *s;

   if (!f)
      exit(2);
   fseek(f, 0, SEEK_END);
   len = ftell(f);
   rewind(f);
   s = malloc(len + 1);
   s[fread(s, 1, len, f)] = '\0';
   fclose(f);
   return s;
}

static char *nextLine(char *p) {
   char *q = strchr(p, '\n');

   return q? q + 1 : p + strlen(p);
}

static int formAt(char *p) {
   return *p && !strchr(" \t\n#)]", *p);
}

static char *outcome(char *form) {
   static char buf[256];
   char *r;
   int status;

   fflush(NULL);
   if (fork() == 0) {
      alarm(60);
      evaluate(form);
      _exit(0);
   }
   wait(&status);
   if (WIFSIGNALED(status))
      sprintf(buf, "signal %d", WTERMSIG(status));
   else if (WEXITSTATUS(status))
      sprintf(buf, "exit %d", WEXITSTATUS(status));
   else if (strcmp(r = evaluate(form), "-ERR-")) {
      free(r);
      return NULL;
   }
   else {
      free(r);
      r = evaluate("(pack (and (pair ^) (sym (car ^))) (and (pair ^) \": \") *Msg)");
      snprintf(buf, sizeof(buf), "%.*s", (int)strlen(r) - 2, r + 1);
      free(r);
   }
   return buf;
}

int main(int argc, char **argv) {
   static _Alignas(16) char stack[8 * 1024 * 1024];
   static char av0[] = "picolib";
   static char *av[] = {av0, NULL};
   char *text, *form, *end, *p, *r, c;
   int i, n, len, forms = 0;
   FILE *out;

   if (argc < 3 || !(out = fopen(argv[1], "w")) || !picolisp(stack, sizeof(stack), 1, av))
      return 2;
   for (i = 2; i < argc; ++i) {
      text = slurp(argv[i]);
      free(evaluate("(====)"));
      for (form = text; *form && strncmp(form, "`*Dbg", 5); form = end) {
         for (end = nextLine(form); *end && !formAt(end); end = nextLine(end));
         if (!formAt(form))
            continue;
         len = strcspn(form, "\n");
         for (n = 1, p = text; p < form; p = nextLine(p))
            if (formAt(p) && strncmp(p, form, len + 1) == 0)
               ++n;
         c = *end, *end = '\0';
         r = outcome(form);
         *end = c;
         ++forms;
         if (r) {
            fprintf(out, "%s: %.*s", argv[i], len, form);
            if (n > 1)
               fprintf(out, " [%d]", n);
            fprintf(out, "\t%s\n", r);
         }
      }
      free(text);
   }
   printf("picolib ran %d forms of %d files\n", forms, argc - 2);
   return 0;
}
