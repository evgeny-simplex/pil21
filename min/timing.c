#include <stdio.h>
#include <time.h>

int picolisp(char *, int, int, char **);
void stoplisp(void);

static struct timespec Start, Ready;

static double ms(struct timespec *a, struct timespec *b) {
   return (b->tv_sec - a->tv_sec) * 1e3 + (b->tv_nsec - a->tv_nsec) / 1e6;
}

int timedPicolisp(char *stk, int siz, int ac, char **av) {
   int ok;

   clock_gettime(CLOCK_MONOTONIC, &Start);
   ok = picolisp(stk, siz, ac, av);
   clock_gettime(CLOCK_MONOTONIC, &Ready);
   return ok;
}

void timedStoplisp(void) {
   struct timespec done;

   clock_gettime(CLOCK_MONOTONIC, &done);
   stoplisp();
   fprintf(stderr, "picolisp %.3f ms, checks %.3f ms\n", ms(&Start, &Ready), ms(&Ready, &done));
}
