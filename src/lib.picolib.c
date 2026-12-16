#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static int32_t Errno;
static char *Error;

static int32_t fail(int32_t e, char *msg) {
   Errno = e;
   Error = msg;
   return -1;
}

static int32_t noFile(void) {return fail(1, "No such file or directory");}
static int32_t noFd(void) {return fail(3, "Bad file descriptor");}
static int32_t noSys(void) {return fail(0, "Function not implemented");}

int32_t sandbox_gErrno(void) {return Errno;}
char *sandbox_strErrno(void) {return Error;}

int32_t sandbox_openRd(char *nm) {return noFile();}
int32_t sandbox_openWr(char *nm) {return noFile();}
int32_t sandbox_openRdWrAppend(char *nm) {return noFile();}

intptr_t sandbox_write(int32_t fd, void *p, size_t n) {
   FILE *f = fd == 1? stdout : fd == 2? stderr : NULL;

   return f && fwrite(p, 1, n, f) == n? (intptr_t)n : noFd();
}

intptr_t sandbox_read(int32_t fd, void *p, size_t n) {return noFd();}
intptr_t sandbox_pread(int32_t fd, void *p, size_t n, int64_t ofs) {return noFd();}
intptr_t sandbox_pwrite(int32_t fd, void *p, size_t n, int64_t ofs) {return noFd();}
intptr_t pread64(int32_t fd, void *p, size_t n, int64_t ofs) {return noFd();}
intptr_t pwrite64(int32_t fd, const void *p, size_t n, int64_t ofs) {return noFd();}
int32_t sandbox_close(int32_t fd) {return noFd();}
int32_t sandbox_dup2(int32_t fd, int32_t fd2) {return noFd();}
int32_t sandbox_fcntlCloExec(int32_t fd) {return noFd();}
int32_t sandbox_isatty(int32_t fd) {return fd == 0 || fd == 1;}
int32_t sandbox_tcgetattr(int32_t fd, void *p) {return noFd();}
int32_t sandbox_rdLock(int32_t fd, int64_t n, int64_t len, int wait) {return noFd();}
int32_t sandbox_wrLock(int32_t fd, int64_t n, int64_t len, int wait) {return noFd();}
int32_t sandbox_unLock(int32_t fd, int64_t n, int64_t len) {return noFd();}
int32_t sandbox_putc_unlocked(int32_t c, void *fp) {return noFd();}
int32_t sandbox_fflush(void *fp) {return noFd();}
int32_t sandbox_fileno(void *fp) {return noFd();}

int32_t sandbox_fork(void) {return noSys();}
int32_t sandbox_pipe(int32_t *fds) {return noSys();}
int32_t sandbox_setpgid(int32_t pid, int32_t pgid) {return noSys();}
int32_t sandbox_waitpid(int32_t pid, int32_t *res, int32_t flg) {return noSys();}
int32_t sandbox_execvp(char *cmd, char **av) {return noSys();}
void *sandbox_signal(int32_t n, void *fun) {noSys(); return (void*)-1;}
void *sandbox_dlOpen(char *lib) {noSys(); return NULL;}
void *sandbox_dlsym(void *h, char *nm) {noSys(); return NULL;}

char *sandbox_getenv(char *nm) {return getenv(nm);}
int32_t sandbox_getpid(void) {return 0;}
void sandbox_setRaw(void) {}
void sandbox_setCooked(void) {}

int64_t sandbox_getUsec(int flg) {return 0;}
int64_t sandbox_getDate(void) {return 0;}
int64_t sandbox_getGmDate(void) {return 0;}
int64_t sandbox_getTime(void) {return 0;}
int64_t sandbox_getGmTime(void) {return -1;}

__attribute__((visibility("hidden"))) int32_t __aeabi_idiv0(int32_t r) {return r;}
__attribute__((visibility("hidden"))) int64_t __aeabi_ldiv0(int64_t r) {return r;}
