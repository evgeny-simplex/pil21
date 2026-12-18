#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int wasmInit(char *, int, char **);
char *wasmEval(char *);
extern char __stack_low;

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

static char *skipped(char *skips, int index) {
   char key[32], *p;
   int len = snprintf(key, sizeof(key), "%d\t", index);

   for (p = skips; *p; p = nextLine(p))
      if (strncmp(p, key, len) == 0)
         return p + len;
   return NULL;
}

static char *outcome(char *form) {
   static char buf[256];
   char *r;

   if ((r = wasmEval(form))) {
      free(r);
      return NULL;
   }
   r = wasmEval("(pack (and (pair ^) (sym (car ^))) (and (pair ^) \": \") *Msg)");
   snprintf(buf, sizeof(buf), "%.*s", r? (int)strlen(r) - 2 : 0, r? r + 1 : "");
   free(r);
   return buf;
}

int main(int argc, char **argv) {
   static char av0[] = "picolib";
   static char *av[] = {av0, NULL};
   char *text, *skips, *form, *end, *p, *r, c;
   int i, n, len, forms = 0;
   FILE *out;

   if (argc < 4 || !(out = fopen(argv[1], "w")))
      return 2;
   skips = slurp(argv[2]);
   if (!wasmInit(&__stack_low + (8 << 20 >> 6) + 65536, 1, av))
      return 2;
   for (i = 3; i < argc; ++i) {
      text = slurp(argv[i]);
      free(wasmEval("(====)"));
      for (form = text; *form; form = end) {
         for (end = nextLine(form); *end && !formAt(end); end = nextLine(end));
         if (!formAt(form))
            continue;
         len = strcspn(form, "\n");
         for (n = 1, p = text; p < form; p = nextLine(p))
            if (formAt(p) && strncmp(p, form, len + 1) == 0)
               ++n;
         ++forms;
         fprintf(stderr, "\001FORM %d\n", forms);
         if ((r = skipped(skips, forms)))
            r = strndup(r, strcspn(r, "\n"));
         else {
            c = *end, *end = '\0';
            fflush(out);
            r = outcome(form);
            r = r? strdup(r) : NULL;
            *end = c;
         }
         if (r) {
            fprintf(out, "%s: %.*s", argv[i], len, form);
            if (n > 1)
               fprintf(out, " [%d]", n);
            fprintf(out, "\t%s\n", r);
            fflush(out);
            free(r);
         }
      }
      free(text);
   }
   printf("picolib ran %d forms of %d files\n", forms, argc - 3);
   return 0;
}
