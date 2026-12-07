#include <stdio.h>
#include <time.h>
#include <unistd.h>
#include <sys/wait.h>

int main(int ac, char *av[]) {
   struct timespec a, b;
   int status;
   pid_t pid;

   clock_gettime(CLOCK_MONOTONIC, &a);
   if ((pid = fork()) == 0) {
      execvp(av[1], av + 1);
      _exit(127);
   }
   waitpid(pid, &status, 0);
   clock_gettime(CLOCK_MONOTONIC, &b);
   fprintf(stderr, "wall %.3f ms\n", (b.tv_sec - a.tv_sec) * 1e3 + (b.tv_nsec - a.tv_nsec) / 1e6);
   return WIFEXITED(status)? WEXITSTATUS(status) : 1;
}
