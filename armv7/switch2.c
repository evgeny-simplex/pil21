#include <stdint.h>
#include <stdio.h>

typedef uint32_t buf_t[32];

__attribute__((naked, noinline, returns_twice)) static int save(buf_t b) {
   __asm__ volatile (
      "stmia r0, {r4-r11, lr}\n\t"
      "str sp, [r0, #36]\n\t"
      "add r1, r0, #40\n\t"
      "vstmia r1, {d8-d15}\n\t"
      "mov r0, #0\n\t"
      "bx lr\n\t" );
}

__attribute__((naked, noinline, noreturn)) static void restore(buf_t b, int v) {
   __asm__ volatile (
      "add r2, r0, #40\n\t"
      "vldmia r2, {d8-d15}\n\t"
      "ldmia r0, {r4-r11, lr}\n\t"
      "ldr sp, [r0, #36]\n\t"
      "movs r0, r1\n\t"
      "moveq r0, #1\n\t"
      "bx lr\n\t" );
}

static _Alignas(8) buf_t back, resume;
static _Alignas(16) char stack[1024 * 1024];

__attribute__((noinline, noreturn)) static void serve(void) {
   volatile char local[64];

   local[0] = 1;
   printf("serve: local at %p\n", (void *)local);
   if (save(resume) == 0) {
      printf("serve: restore back\n");
      restore(back, 1);
   }
   printf("serve: resumed\n");
   restore(back, 2);
}

__attribute__((noinline, noreturn)) static void start(char *top) {
   __asm__ volatile ("mov sp, %0\n\tblx %1" :: "r"(top), "r"(serve) : "memory");
   __builtin_unreachable();
}

int main(void) {
   setvbuf(stdout, NULL, _IONBF, 0);
   if (save(back) == 0) {
      printf("main: switch to %p\n", (void *)(stack + sizeof(stack)));
      start(stack + sizeof(stack));
   }
   printf("main: back on the C stack\n");
   if (save(back) == 0)
      restore(resume, 1);
   printf("main: done\n");
   return 0;
}
