// 05sep25 Software Lab. Alexander Burger

#include "pico.h"
#include "../core/lib.c"

// I/O
const int32_t PipeBufSize = PIPE_BUF;

char *strErrno(void) {
   return strerror(errno);
}

int32_t openRd(char *nm) {
   return (int32_t)open(nm, O_RDONLY);
}

int32_t openWr(char *nm) {
   return (int32_t)open(nm, O_CREAT|O_TRUNC|O_WRONLY, 0666);
}

int32_t openRdWr(char *nm) {
   return (int32_t)open(nm, O_RDWR);
}

int32_t openRdWrExcl(char *nm) {
   return (int32_t)open(nm, O_CREAT|O_EXCL|O_RDWR, 0666);
}

int32_t openRdWrCreate(char *nm) {
   return (int32_t)open(nm, O_CREAT|O_RDWR, 0666);
}

int32_t openRdWrAppend(char *nm) {
   return (int32_t)open(nm, O_APPEND|O_CREAT|O_RDWR, 0666);
}

int32_t openWrAppend(char *nm) {
   return (int32_t)open(nm, O_APPEND|O_CREAT|O_WRONLY, 0666);
}

int fseekOfs(FILE *fp, int32_t ofs) {
   return fseek(fp, (long)ofs, SEEK_CUR) == 0;
}

int fseek0(FILE *fp) {
   return fseek(fp, 0L, SEEK_SET) == 0;
}

int seek0(int32_t fd) {
   return lseek(fd, 0L, SEEK_SET) == 0;
}

int truncate0(int32_t fd) {
   return ftruncate(fd, 0) == 0;
}

int32_t socketPair(int32_t *sv) {
   return (int32_t)socketpair(AF_UNIX, SOCK_STREAM, 0, sv);
}

int32_t fcntlCloExec(int32_t fd) {
   return (int32_t)fcntl(fd, F_SETFD, FD_CLOEXEC);
}

void fcntlSetFl(int32_t fd, int32_t flg) {
   fcntl(fd, F_SETFL, flg);
}

int32_t nonBlocking(int32_t fd) {
   int flg = fcntl(fd, F_GETFL, 0);

   fcntlSetFl(fd, flg | O_NONBLOCK);
   return (int32_t)flg;
}

void fcntlSetOwn(int32_t fd, int32_t pid) {
   fcntl(fd, F_SETOWN, pid);
   fcntlSetFl(fd, fcntl(fd, F_GETFL, 0) | O_NONBLOCK|O_ASYNC);
}

char *getDir(char *nm) {
   static DIR *dp;
   struct dirent *p;

   if (nm  &&  (dp = opendir(nm)) == NULL)
      return NULL;
   if ((p = readdir(dp)) != NULL)
      return p->d_name;
   closedir(dp);
   return NULL;
}

// Signals
const int32_t Sig[] = {
   SIGHUP, SIGINT, SIGUSR1, SIGUSR2, SIGPIPE, SIGALRM, SIGTERM, SIGCHLD,
   SIGCONT, SIGSTOP, SIGTSTP, SIGTTIN, SIGTTOU, SIGWINCH, SIGIO
};

const sighandler_t SigDfl = SIG_DFL;
const sighandler_t SigIgn = SIG_IGN;

int32_t waitWuntraced(int32_t pid, int32_t *res) {
   return waitpid((pid_t)pid, (int*)res, WUNTRACED);
}

int32_t wifStopped(int32_t *res) {
   return WIFSTOPPED(*(int*)res);
}

int32_t nErrno(void) {
   return errno;
}

// Sync src/defs.l 'ENOENT'
int32_t gErrno(void) {
   switch (errno) {
   case ENOENT:     return 1;
   case EINTR:      return 2;
   case EBADF:      return 3;
   case EAGAIN:     return 4;
   case EACCES:     return 5;
   case EPIPE:      return 6;
   case ECONNRESET: return 7;
   }
   return 0;
}

// Terminal
char Tio;
struct termios OrgTermio;
struct termios *Termio;

static void tcSet(struct termios *p) {
   while (tcsetattr(STDIN_FILENO, TCSADRAIN, p)  &&  errno == EINTR);
}

void stopTerm(void) {
   sigset_t mask;

   if (Tio) {
      if (Termio)
         tcSet(Termio);
      else
         tcSet(&OrgTermio);
   }
}

void setRaw(void) {
   if (Tio && !Termio) {
      *(Termio = malloc(sizeof(struct termios))) = OrgTermio;
      tcgetattr(STDIN_FILENO, Termio);
      Termio->c_iflag = 0;
      Termio->c_lflag = ISIG;
      Termio->c_cc[VMIN] = 1;
      Termio->c_cc[VTIME] = 0;
      tcSet(Termio);
   }
}

void setCooked(void) {
   if (Termio) {
      tcSet(&OrgTermio);
      free(Termio),  Termio = NULL;
   }
}

int reopenTty(char* tty) {
   return
      freopen(tty, "r", stdin) != NULL  &&
      freopen(tty, "w", stdout) != NULL  &&
      freopen(tty, "w", stderr) != NULL;
}

// System
static struct timeval Tv;
static struct tm *Time;

int64_t getUsec(int flg) {
   if (flg) {
      struct timeval tim;

      if (gettimeofday(&tim, NULL))
         return 0;
      return (int64_t)tim.tv_sec * 1000000 + (int64_t)tim.tv_usec;
   }
   return (int64_t)Tv.tv_usec;
}

int64_t getMsec(void) {
   struct timeval tim;

   if (gettimeofday(&tim, NULL))
      return 0;
   return (int64_t)tim.tv_sec * 1000 + ((int64_t)tim.tv_usec + 500) / 1000;
}

int64_t getDate(void) {
   if (gettimeofday(&Tv, NULL))
      return 0;
   Time = localtime(&Tv.tv_sec);
   return Time->tm_year+1900 | (Time->tm_mon+1) << 16 | Time->tm_mday << 24;
}

int64_t getGmDate(void) {
   if (gettimeofday(&Tv, NULL))
      return 0;
   Time = gmtime(&Tv.tv_sec);
   return Time->tm_year+1900 | (Time->tm_mon+1) << 16 | Time->tm_mday << 24;
}

int64_t getTime(void) {
   struct tm *p;

   if (gettimeofday(&Tv, NULL))
      return 0;
   p = localtime(&Tv.tv_sec);
   return p->tm_hour * 3600 + p->tm_min * 60 + p->tm_sec;
}

int64_t getGmTime(void) {
   return Time? (Time->tm_hour * 3600 + Time->tm_min * 60 + Time->tm_sec) : -1;
}

char *ulimStk(void) {
   struct rlimit stk;
   extern char *$SysStkLimit;

   if (getrlimit(RLIMIT_STACK, &stk) < 0)
      return NULL;
   if (stk.rlim_cur == RLIM_INFINITY)
      return (char*)1;
   return $SysStkLimit = (char*)&stk - stk.rlim_cur + (stk.rlim_cur >> 6);
}

int64_t fileInfo(int lnk, int loc, char *nm, int64_t *siz) {
   int64_t n;
   struct tm *p;
   struct stat st;

   if ((lnk? stat(nm, &st) : lstat(nm, &st)) < 0)
      return -1;
   p = loc? localtime(&st.st_mtime) : gmtime(&st.st_mtime);
   n = (p->tm_year+1900 | (p->tm_mon+1) << 16 | p->tm_mday << 24 |
         (int64_t)(p->tm_hour * 3600 + p->tm_min * 60 + p->tm_sec) << 32 ) << 2;
   if ((st.st_mode & S_IFMT) == S_IFDIR)
      return n + 1;
   if ((st.st_mode & S_IFMT) != S_IFREG)
      return n + 2;
   *siz = st.st_size;
   return n;
}

// Polling
void pollIn(int32_t fd, struct pollfd *p) {
   p->fd = fd;
   p->events = POLLIN;
}

void pollOut(int32_t fd, struct pollfd *p) {
   p->fd = fd;
   p->events = POLLOUT;
}

void pollIgn(struct pollfd *p) {
   p->fd = -1;
}

int32_t gPoll(struct pollfd *fds, int32_t nfds, int64_t timeout) {
#ifdef __linux__
   struct timespec ts, *tp;
   extern int ppoll(struct pollfd *fds, nfds_t nfds, const struct timespec *tmo_p, const sigset_t *sigmask);

   if (timeout == 9223372036854775807) {  // 292MY
      int i = nfds;
      do
         if (--i < 0)
            return 0;
      while (fds[i].fd < 0);
      tp = NULL;
   }
   else {
      ts.tv_sec = timeout / 1000;
      ts.tv_nsec = timeout % 1000 * 1000000;
      tp = &ts;
   }
   return (int32_t)ppoll(fds, (nfds_t)nfds, tp, NULL);
#else
   int to;

   if (timeout > 2147483647) {  // Fit into 32 bits (max 24 days)
      int i = nfds;
      do
         if (--i < 0)
            return 0;
      while (fds[i].fd < 0);
      to = -1;
   }
   else
      to = (int)timeout;
   return (int32_t)poll(fds, (nfds_t)nfds, to);
#endif
}

int readyIn(struct pollfd *p) {
   if (p->fd < 0)
      return 0;
   p->fd = -1;
   return (p->revents & (POLLIN | POLLHUP | POLLERR | POLLNVAL)) != 0;
}

int readyOut(struct pollfd *p) {
   if (p->fd < 0)
      return 0;
   p->fd = -1;
   return (p->revents & POLLOUT | POLLERR | POLLNVAL) != 0;
}

// Locking
int32_t rdLock(int32_t fd, int64_t n, int64_t len, int wait) {
   struct flock fl;

   fl.l_type = F_RDLCK;
   fl.l_whence = SEEK_SET;
   fl.l_start = n;
   fl.l_len = len;
   return (int32_t)fcntl(fd, wait? F_SETLKW : F_SETLK, &fl);
}

int32_t wrLock(int32_t fd, int64_t n, int64_t len, int wait) {
   struct flock fl;

   fl.l_type = F_WRLCK;
   fl.l_whence = SEEK_SET;
   fl.l_start = n;
   fl.l_len = len;
   return (int32_t)fcntl(fd, wait? F_SETLKW : F_SETLK, &fl);
}

int32_t unLock(int32_t fd, int64_t n, int64_t len) {
   struct flock fl;

   fl.l_type = F_UNLCK;
   fl.l_whence = SEEK_SET;
   fl.l_start = n;
   fl.l_len = len;
   return (int32_t)fcntl(fd, F_SETLK, &fl);
}

int32_t getLock(int32_t fd, int64_t n, int64_t len) {
   struct flock fl;

   fl.l_type = F_WRLCK;
   fl.l_whence = SEEK_SET;
   fl.l_start = n;
   fl.l_len = len;
   if (fcntl(fd, F_GETLK, &fl) < 0)
      return -1;
   return fl.l_type == F_UNLCK? 0 : fl.l_pid;
}

#define _GNU_SOURCE
#define __USE_GNU
#include <dlfcn.h>

void *dlOpen(char *lib) {
   return dlopen(lib, RTLD_LAZY | RTLD_GLOBAL);
}

char *gGetcwd(char *buf, int64_t n) {
   return getcwd(buf, n);
}

int64_t gPread(int32_t fd, void *buf, int64_t n, int64_t ofs) {
   return pread(fd, buf, n, ofs);
}

int64_t gPwrite(int32_t fd, void *buf, int64_t n, int64_t ofs) {
   return pwrite(fd, buf, n, ofs);
}

int32_t gFread(void *p, int64_t siz, int64_t cnt, FILE *fp) {
   return (int32_t)fread(p, siz, cnt, fp);
}

int32_t gFwrite(void *p, int64_t siz, int64_t cnt, FILE *fp) {
   return (int32_t)fwrite(p, siz, cnt, fp);
}

int64_t gStrlen(char *s) {
   return strlen(s);
}

void *alignedAlloc(int64_t n) {
   void *p;

   return posix_memalign(&p, 16, n)? NULL : p;
}

void alignedFree(void *p) {
   free(p);
}
