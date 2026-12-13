#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <pty.h>
#include <signal.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#include <execinfo.h>

static void segv(int n) {
   void *a[40];

   backtrace_symbols_fd(a, backtrace(a, 40), 2);
   _exit(9);
}

__attribute__((constructor)) static void init(void) {
   signal(SIGSEGV, segv);
}

static char Fun[16];
static int Fd, Err, Skip, Cnt;

void failNext(char *fun, int fd, int err, int skip, int cnt) {
   strncpy(Fun, fun, sizeof(Fun) - 1);
   Fd = fd;
   Err = err;
   Skip = skip;
   Cnt = cnt;
}

static int failing(const char *fun, int fd) {
   if (Cnt <= 0 || strcmp(fun, Fun) || (Fd >= 0 && fd != Fd))
      return 0;
   if (Skip > 0) {
      --Skip;
      return 0;
   }
   --Cnt;
   errno = Err;
   return 1;
}

#define REAL(f) static __typeof__(f) *real; if (!real) real = dlsym(RTLD_NEXT, #f)

ssize_t read(int fd, void *buf, size_t n) {
   REAL(read);
   if (failing("read", fd))
      return Err? -1 : real(fd, buf, 1);
   return real(fd, buf, n);
}

ssize_t write(int fd, const void *buf, size_t n) {
   REAL(write);
   if (failing("write", fd))
      return Err? -1 : real(fd, buf, 1);
   return real(fd, buf, n);
}

ssize_t pread(int fd, void *buf, size_t n, off_t ofs) {
   REAL(pread);
   if (failing("pread", fd))
      return Err? -1 : real(fd, buf, 1, ofs);
   return real(fd, buf, n, ofs);
}

ssize_t pwrite(int fd, const void *buf, size_t n, off_t ofs) {
   REAL(pwrite);
   if (failing("pwrite", fd))
      return Err? -1 : real(fd, buf, 1, ofs);
   return real(fd, buf, n, ofs);
}

int close(int fd) {
   REAL(close);
   return failing("close", fd)? -1 : real(fd);
}

int fsync(int fd) {
   REAL(fsync);
   return failing("fsync", fd)? -1 : real(fd);
}

size_t fwrite(const void *buf, size_t siz, size_t n, FILE *fp) {
   REAL(fwrite);
   return failing("fwrite", -1)? 0 : real(buf, siz, n, fp);
}

int ftruncate(int fd, off_t len) {
   REAL(ftruncate);
   return failing("ftruncate", fd)? -1 : real(fd, len);
}

int dup(int fd) {
   REAL(dup);
   return failing("dup", fd)? -1 : real(fd);
}

int fcntl(int fd, int cmd, ...) {
   va_list ap;
   void *arg;

   REAL(fcntl);
   va_start(ap, cmd);
   arg = va_arg(ap, void*);
   va_end(ap);
   return failing("fcntl", fd)? -1 : real(fd, cmd, arg);
}

int fcntl64(int fd, int cmd, ...) {
   va_list ap;
   void *arg;

   REAL(fcntl64);
   va_start(ap, cmd);
   arg = va_arg(ap, void*);
   va_end(ap);
   return failing("fcntl", fd)? -1 : real(fd, cmd, arg);
}

int open(const char *nm, int flg, ...) {
   va_list ap;
   int mode;

   REAL(open);
   va_start(ap, flg);
   mode = va_arg(ap, int);
   va_end(ap);
   return failing("open", -1)? -1 : real(nm, flg, mode);
}

int ppoll(struct pollfd *fds, nfds_t n, const struct timespec *tmo, const sigset_t *mask) {
   REAL(ppoll);
   return failing("poll", -1)? -1 : real(fds, n, tmo, mask);
}

int poll(struct pollfd *fds, nfds_t n, int tmo) {
   REAL(poll);
   return failing("poll", -1)? -1 : real(fds, n, tmo);
}

int pipe(int fds[2]) {
   REAL(pipe);
   return failing("pipe", -1)? -1 : real(fds);
}

int socketpair(int dom, int typ, int prot, int fds[2]) {
   REAL(socketpair);
   return failing("socketpair", -1)? -1 : real(dom, typ, prot, fds);
}

pid_t fork(void) {
   REAL(fork);
   return failing("fork", -1)? -1 : real();
}

pid_t waitpid(pid_t pid, int *stat, int opt) {
   REAL(waitpid);
   return failing(opt? "waitpidNb" : "waitpid", -1)? -1 : real(pid, stat, opt);
}

int openpty(int *amaster, int *aslave, char *name, const struct termios *tio, const struct winsize *win) {
   REAL(openpty);
   return failing("openpty", -1)? -1 : real(amaster, aslave, name, tio, win);
}
