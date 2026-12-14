#define _GNU_SOURCE
#include <dlfcn.h>
#include <fcntl.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>
#include <unistd.h>

static bool *Flags, *FlagsEnd;
static const uintptr_t *Pcs;
static uintptr_t Base;
static char *Dir, Buf[65536];
static int Len, Fd;

void __sanitizer_cov_bool_flag_init(bool *beg, bool *end) {
   Flags = beg;
   FlagsEnd = end;
}

void __sanitizer_cov_pcs_init(const uintptr_t *beg, const uintptr_t *end) {
   Dl_info info;

   Pcs = beg;
   if (dladdr((void*)Pcs[0], &info))
      Base = (uintptr_t)info.dli_fbase;
}

static void put(char c) {
   if (Len == sizeof(Buf)) {
      write(Fd, Buf, Len);
      Len = 0;
   }
   Buf[Len++] = c;
}

static void putNum(unsigned long n, unsigned base) {
   char digits[24];
   int i = 0;

   do
      digits[i++] = "0123456789abcdef"[n % base];
   while (n /= base);
   while (i)
      put(digits[--i]);
}

static void dumpCoverage(void) {
   if (!Dir || !Base)
      return;
   Fd = -1;
   Len = 0;
   for (char *p = Dir; *p; ++p)
      put(*p);
   put('/');
   putNum((unsigned long)getpid(), 10);
   put('\0');
   if ((Fd = open(Buf, O_WRONLY | O_CREAT | O_TRUNC, 0644)) >= 0) {
      Len = 0;
      for (long i = 0; i < FlagsEnd - Flags; ++i) {
         putNum(Pcs[2*i] - Base, 16);
         put(' ');
         putNum(Pcs[2*i+1], 10);
         put(' ');
         put('0' + Flags[i]);
         put('\n');
      }
      write(Fd, Buf, Len);
      close(Fd);
   }
}

static void crash(int sig) {
   dumpCoverage();
   signal(sig, SIG_DFL);
   raise(sig);
}

__attribute__((constructor)) static void initCoverage(void) {
   Dir = getenv("COVERAGE_DIR");
   signal(SIGSEGV, crash);
   signal(SIGBUS, crash);
}

__attribute__((destructor)) static void exitCoverage(void) {
   dumpCoverage();
}
