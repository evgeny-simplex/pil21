#include <stdint.h>
#include <stdio.h>

intptr_t sandbox_write(int32_t fd, void *p, size_t n) {
   FILE *f = fd == 1? stdout : fd == 2? stderr : NULL;

   return f && fwrite(p, 1, n, f) == n? (intptr_t)n : -1;
}

#ifdef __ARM_EABI__
__attribute__((visibility("hidden"))) int32_t __aeabi_idiv0(int32_t r) {return r;}
__attribute__((visibility("hidden"))) int64_t __aeabi_ldiv0(int64_t r) {return r;}
#endif
