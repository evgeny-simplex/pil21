#include <setjmp.h>
#include <stdio.h>

static jmp_buf back;

__attribute__((noinline)) static void deep(int n) {
   if (n == 0)
      longjmp(back, 7);
   deep(n - 1);
   printf("unreachable\n");
}

int main(void) {
   int r;

   setvbuf(stdout, NULL, _IONBF, 0);
   if ((r = setjmp(back)) == 0) {
      printf("plain: longjmp from depth 10\n");
      deep(10);
   }
   printf("plain: setjmp returned %d\n", r);
   return 0;
}
