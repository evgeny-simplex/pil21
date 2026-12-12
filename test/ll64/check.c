#include <stdint.h>
#include <stdio.h>

extern uint64_t Tab[5];
extern uint64_t Cell[2];
extern uint64_t x;
extern uint64_t f(uint64_t);
extern uint64_t tab(uint64_t);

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
   ok &= check("Tab[4] = &f + 2", Tab[4], (uint64_t)(uintptr_t)((char*)&f + 2));
   ok &= check("tab(2) = &x", tab(2), (uint64_t)(uintptr_t)&x);
   ok &= check("Cell[0] = &Tab + 8", Cell[0], (uint64_t)(uintptr_t)((char*)Tab + 8));
   ok &= check("Cell[1] = 546948723242342018", Cell[1], 546948723242342018ULL);
   printf("pointer size %u, Tab at %p (mod 16: %lu), Cell at %p (mod 8: %lu)\n", (unsigned)sizeof(void*),
      (void*)Tab, (unsigned long)((uintptr_t)Tab % 16), (void*)Cell, (unsigned long)((uintptr_t)Cell % 8));
   puts(ok ? "OK" : "FAILED");
   return ok ? 0 : 1;
}
