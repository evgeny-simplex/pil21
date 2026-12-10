#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static bool *Flags, *FlagsEnd;
static const uintptr_t *Pcs;

void __sanitizer_cov_bool_flag_init(bool *beg, bool *end) {
   Flags = beg;
   FlagsEnd = end;
}

void __sanitizer_cov_pcs_init(const uintptr_t *beg, const uintptr_t *end) {
   Pcs = beg;
}

__attribute__((destructor)) static void dumpCoverage(void) {
   char *dir = getenv("COVERAGE_DIR"), name[4096];
   Dl_info info;
   FILE *fp;

   if (dir && dladdr((void*)Pcs[0], &info)) {
      snprintf(name, sizeof(name), "%s/%d", dir, (int)getpid());
      if ((fp = fopen(name, "w"))) {
         for (long i = 0; i < FlagsEnd - Flags; ++i)
            fprintf(fp, "%lx %lu %d\n", (unsigned long)(Pcs[2*i] - (uintptr_t)info.dli_fbase), (unsigned long)Pcs[2*i+1], Flags[i]);
         fclose(fp);
      }
   }
}
