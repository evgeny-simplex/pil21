#include <setjmp.h>
#include <stdio.h>

static jmp_buf back, resume;
static _Alignas(16) char stack[1024 * 1024];

__attribute__((noinline, noreturn)) static void serve(void) {
   volatile char local[64];

   local[0] = 1;
   printf("serve: local at %p\n", (void *)local);
   if (setjmp(resume) == 0) {
      printf("serve: longjmp back\n");
      longjmp(back, 1);
   }
   printf("serve: resumed\n");
   longjmp(back, 2);
}

__attribute__((noinline, noreturn)) static void start(char *top) {
   __asm__ volatile ("mov sp, %0\n\tblx %1" :: "r"(top), "r"(serve) : "memory");
   __builtin_unreachable();
}

int main(void) {
   setvbuf(stdout, NULL, _IONBF, 0);
   if (setjmp(back) == 0) {
      printf("main: switch to %p\n", (void *)(stack + sizeof(stack)));
      start(stack + sizeof(stack));
   }
   printf("main: back on the C stack\n");
   if (setjmp(back) == 0)
      longjmp(resume, 1);
   printf("main: done\n");
   return 0;
}
