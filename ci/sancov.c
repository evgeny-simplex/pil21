#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static bool *Flags, *FlagsEnd;
static const uintptr_t *Pcs;

__attribute__((visibility("hidden"))) void __sanitizer_cov_bool_flag_init(bool *beg, bool *end) {
   Flags = beg;
   FlagsEnd = end;
}

__attribute__((visibility("hidden"))) void __sanitizer_cov_pcs_init(const uintptr_t *beg, const uintptr_t *end) {
   Pcs = beg;
}

__attribute__((destructor)) static void sancovDump(void) {
   char *dir = getenv("SANCOV_DIR"), name[4096];
   Dl_info info;
   FILE *f;
   long i;

   if (!dir || !Flags || !Pcs || !dladdr((void *)Pcs[0], &info))
      return;
   snprintf(name, sizeof(name), "%s/%d", dir, (int)getpid());
   if (!(f = fopen(name, "w")))
      return;
   for (i = 0; i < FlagsEnd - Flags; ++i)
      fprintf(f, "%lx %lu %d\n", (unsigned long)(Pcs[2 * i] - (uintptr_t)info.dli_fbase), (unsigned long)Pcs[2 * i + 1], Flags[i]);
   fclose(f);
}
