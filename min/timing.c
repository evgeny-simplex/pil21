#include <stdio.h>
#include <time.h>

char *evaluate(char *);
void stoplisp(void);

static struct timespec Start, Ready;
static int Started;

static double ms(struct timespec *a, struct timespec *b) {
   return (b->tv_sec - a->tv_sec) * 1e3 + (b->tv_nsec - a->tv_nsec) / 1e6;
}

__attribute__((constructor)) static void start(void) {
   clock_gettime(CLOCK_MONOTONIC, &Start);
}

char *timedEvaluate(char *s) {
   if (!Started) {
      Started = 1;
      clock_gettime(CLOCK_MONOTONIC, &Ready);
   }
   return evaluate(s);
}

void timedStoplisp(void) {
   struct timespec done;

   clock_gettime(CLOCK_MONOTONIC, &done);
   stoplisp();
   fprintf(stderr, "start %.3f ms, checks %.3f ms\n", ms(&Start, &Ready), ms(&Ready, &done));
}
