#include <stdint.h>
#include <stdio.h>

extern uint64_t Tab[4];
extern uint64_t x;

static int check(const char *name, uint64_t got, uint64_t want) {
   printf("%s: %016llx, expected %016llx %s\n", name, (unsigned long long)got, (unsigned long long)want, got == want ? "ok" : "WRONG");
   return got == want;
}

int main(void) {
   int ok = 1;
   ok &= check("Tab[0] = &Tab + 8", Tab[0], (uint64_t)(uintptr_t)((char*)Tab + 8));
   ok &= check("Tab[1] = -42", Tab[1], (uint64_t)(int64_t)-42);
   ok &= check("Tab[2] = &x", Tab[2], (uint64_t)(uintptr_t)&x);
   ok &= check("Tab[3] = &x + 4", Tab[3], (uint64_t)(uintptr_t)((char*)&x + 4));
   printf("pointer size %u, Tab at %p, alignment %lu\n", (unsigned)sizeof(void*), (void*)Tab, (unsigned long)((uintptr_t)Tab % 16));
   puts(ok ? "OK" : "FAILED");
   return ok ? 0 : 1;
}
