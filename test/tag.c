#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <ucontext.h>
#include <unistd.h>

#define TAG (0xB4UL << 56)

void *__libc_malloc(size_t);
void *__libc_calloc(size_t, size_t);
void *__libc_realloc(void*, size_t);
void *__libc_memalign(size_t, size_t);
void __libc_free(void*);

static int Tag;

static void *tag(void *p) {
   return p && Tag? (void*)((uintptr_t)p | TAG) : p;
}

static void *untag(void *p) {
   return (void*)((uintptr_t)p & ~(0xFFUL << 56));
}

void *malloc(size_t n) {
   return tag(__libc_malloc(n));
}

void *calloc(size_t n, size_t s) {
   return tag(__libc_calloc(n, s));
}

void *realloc(void *p, size_t n) {
   return tag(__libc_realloc(untag(p), n));
}

void free(void *p) {
   __libc_free(untag(p));
}

void *memalign(size_t a, size_t n) {
   return tag(__libc_memalign(a, n));
}

void *aligned_alloc(size_t a, size_t n) {
   return tag(__libc_memalign(a, n));
}

void *valloc(size_t n) {
   return tag(__libc_memalign(getpagesize(), n));
}

void *pvalloc(size_t n) {
   size_t p = getpagesize();

   return tag(__libc_memalign(p, (n + p - 1) & ~(p - 1)));
}

int posix_memalign(void **p, size_t a, size_t n) {
   void *q = __libc_memalign(a, n);

   if (!q)
      return ENOMEM;
   *p = tag(q);
   return 0;
}

size_t malloc_usable_size(void *p) {
   static size_t (*real)(void*);

   if (!real)
      real = dlsym(RTLD_NEXT, "malloc_usable_size");
   return real(untag(p));
}

void *dlopen(const char *lib, int flags) {
   static void *(*real)(const char*, int);

   if (!real)
      real = dlsym(RTLD_NEXT, "dlopen");
   return tag(real(lib, flags));
}

void *dlsym(void *lib, const char *sym) {
   static void *(*real)(void*, const char*);

   if (!real)
      real = dlvsym(RTLD_NEXT, "dlsym", "GLIBC_2.34");
   return real(lib == RTLD_DEFAULT || lib == RTLD_NEXT? lib : untag(lib), sym);
}

int dlclose(void *lib) {
   static int (*real)(void*);

   if (!real)
      real = dlsym(RTLD_NEXT, "dlclose");
   return real(untag(lib));
}

static int (*Main)(int, char**, char**);
static int Ac, Rc;
static char **Av, **Env;
static ucontext_t Ctx, Ret;

static void runMain(void) {
   Rc = Main(Ac, Av, Env);
}

static int stackMain(int ac, char **av, char **env) {
   size_t n = 64UL << 20;
   char *p = mmap(NULL, n, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);

   if (p == MAP_FAILED)
      return Main(ac, av, env);
   Ac = ac,  Av = av,  Env = env;
   getcontext(&Ctx);
   Ctx.uc_stack.ss_sp = (void*)((uintptr_t)p | TAG);
   Ctx.uc_stack.ss_size = n;
   Ctx.uc_link = &Ret;
   makecontext(&Ctx, runMain, 0);
   swapcontext(&Ret, &Ctx);
   return Rc;
}

int __libc_start_main(int (*main)(int, char**, char**), int ac, char **av,
      void (*init)(void), void (*fini)(void), void (*rtld)(void), void *end) {
   int (*real)(int (*)(int, char**, char**), int, char**,
      void (*)(void), void (*)(void), void (*)(void), void*) = dlsym(RTLD_NEXT, "__libc_start_main");

   Main = main;
   return real(Tag && getenv("TAG_STACK")? stackMain : main, ac, av, init, fini, rtld, end);
}

__attribute__((constructor)) static void initTag(void) {
   static const char Exe[] = "/bin/picolisp";
   char buf[4096];
   ssize_t n = readlink("/proc/self/exe", buf, sizeof(buf) - 1);

   if (n >= (ssize_t)sizeof(Exe) - 1
         && !memcmp(buf + n - (sizeof(Exe) - 1), Exe, sizeof(Exe) - 1)
         && !prctl(PR_SET_TAGGED_ADDR_CTRL, PR_TAGGED_ADDR_ENABLE, 0, 0, 0) )
      Tag = 1;
}
