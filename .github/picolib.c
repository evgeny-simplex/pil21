#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

int picolisp(char *, int, int, char **);
char *evaluate(char *);

int main(int argc, char **argv) {
   static _Alignas(16) char stack[8 * 1024 * 1024];
   static char *av[] = {"picolib", NULL};
   char *forms, *key, *text, *file = "", *r;
   long len;
   int status;
   FILE *in, *out;

   if (argc != 3 || !(in = fopen(argv[1], "rb")) || !(out = fopen(argv[2], "w")))
      return 2;
   fseek(in, 0, SEEK_END);
   len = ftell(in);
   rewind(in);
   forms = malloc(len);
   fread(forms, 1, len, in);
   fclose(in);
   if (!picolisp(stack, sizeof(stack), 1, av))
      return 1;
   for (key = forms; key < forms + len; key = text + strlen(text) + 1) {
      text = strchr(key, '\n') + 1;
      if (strncmp(key, file, strcspn(key, ":") + 1))
         free(evaluate("(====)"));
      file = key;
      fflush(NULL);
      if (fork() == 0) {
         alarm(60);
         evaluate(text);
         _exit(0);
      }
      wait(&status);
      if (WIFSIGNALED(status))
         fprintf(out, "%.*s\tsignal %d\n", (int)(text - key - 1), key, WTERMSIG(status));
      else if (WEXITSTATUS(status))
         fprintf(out, "%.*s\texit %d\n", (int)(text - key - 1), key, WEXITSTATUS(status));
      else if (strcmp(r = evaluate(text), "-ERR-"))
         free(r);
      else {
         free(r);
         r = evaluate("(pack (and (pair ^) (sym (car ^))) (and (pair ^) \": \") *Msg)");
         fprintf(out, "%.*s\t%.*s\n", (int)(text - key - 1), key, (int)strlen(r) - 2, r + 1);
         free(r);
      }
   }
   return 0;
}
