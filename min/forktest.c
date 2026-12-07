#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>

static char *name[] = {"_exit", "write", "stdio"};

static void child(int k) {
   int fd;
   FILE *fp;

   switch (k) {
   case 1:
      fd = open("forked.write", O_WRONLY | O_CREAT | O_TRUNC, 0644);
      write(fd, "child\n", 6);
      close(fd);
      break;
   case 2:
      fp = fopen("forked.stdio", "w");
      fprintf(fp, "child %d\n", getpid());
      fclose(fp);
      printf("     child %d writes to stdout\n", getpid());
      exit(7);
   }
   _exit(7);
}

int main(void) {
   int failed = 0;

   setvbuf(stdout, NULL, _IONBF, 0);
   for (int k = 0; k < 3; ++k) {
      int status, i = 0;
      pid_t pid = fork();

      if (pid < 0) {
         printf("FAIL %s: fork -> %s\n", name[k], strerror(errno));
         failed = 1;
         continue;
      }
      if (pid == 0)
         child(k);
      while (waitpid(pid, &status, WNOHANG) == 0 && ++i < 100)
         usleep(50000);
      if (i == 100) {
         kill(pid, SIGKILL);
         waitpid(pid, &status, 0);
         printf("FAIL %s: child %d still running after 5 s, killed\n", name[k], pid);
         failed = 1;
      } else if (WIFSIGNALED(status)) {
         printf("FAIL %s: child %d killed by signal %d (%s)\n", name[k], pid, WTERMSIG(status), strsignal(WTERMSIG(status)));
         failed = 1;
      } else if (WEXITSTATUS(status) != 7) {
         printf("FAIL %s: child %d exit status %d\n", name[k], pid, WEXITSTATUS(status));
         failed = 1;
      } else
         printf("ok   %s: child %d exit status 7\n", name[k], pid);
   }
   for (int k = 1; k < 3; ++k) {
      char file[16];

      snprintf(file, sizeof(file), "forked.%s", name[k]);
      if (access(file, F_OK) == 0)
         printf("ok   %s written by the child\n", file);
      else {
         printf("FAIL %s not written by the child\n", file);
         failed = 1;
      }
   }
   printf(failed ? "FAILED\n" : "PASSED\n");
   return failed;
}
