// 10nov25 Software Lab. Alexander Burger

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

// Readline
#include <readline/readline.h>
#include <readline/history.h>

static char *tabEntry(const char *text, int stat) {
   extern char *tabComplete(const char*);

   rl_completion_append_character = '\0';
   return tabComplete(stat? NULL : text);
}

void initReadline(void) {
   extern int rlGetc(FILE*);
   extern int rlAvail(void);

   rl_catch_signals = 0;
   rl_getc_function = rlGetc;
   rl_input_available_hook = rlAvail;
   rl_completion_entry_function = tabEntry;
   rl_special_prefixes = "$%&*+-<=>?@";
   rl_basic_quote_characters = NULL;
}

char *gReadline(const char *prompt) {
   int e = errno;
   char *p = readline(prompt);

   errno = e;
   return p;
}

void rlHide(void) {
   if (rl_readline_state & RL_STATE_INITIALIZED  &&  !(rl_readline_state & RL_STATE_DONE)) {
      rl_clear_visible_line();
      fflush(stdout);
   }
}

void rlShow(void) {
   if (rl_readline_state & RL_STATE_INITIALIZED  &&  !(rl_readline_state & RL_STATE_DONE))
      rl_forced_update_display();
}

void rlSigBeg(void) {
   if (rl_readline_state & RL_STATE_INITIALIZED) {
      rl_save_prompt();
      rl_free_line_state();
      rl_cleanup_after_signal();
   }
}

void rlSigEnd(void) {
   if (rl_readline_state & RL_STATE_SIGHANDLER) {
      rl_reset_after_signal();
      rl_restore_prompt();
   }
}

char *currentLine(void) {
   HIST_ENTRY *h;

   return (h = history_get(history_length))? h->line : NULL;
}

// Signals
const int32_t Sig[] = {
   SIGHUP, SIGINT, SIGUSR1, SIGUSR2, SIGPIPE, SIGALRM, SIGTERM, SIGCHLD,
   SIGCONT, SIGSTOP, SIGTSTP, SIGTTIN, SIGTTOU, SIGWINCH, SIGIO
};

const sighandler_t SigDfl = SIG_DFL;
const sighandler_t SigIgn = SIG_IGN;

// Sync src/defs.l 'SIGHUP' and src/glob.l '$Signal'
int32_t gSignal(int32_t n) {
   switch (n) {
   case SIGHUP:   return 1;
   case SIGINT:   return 2;
   case SIGUSR1:  return 3;
   case SIGUSR2:  return 4;
   case SIGPIPE:  return 5;
   case SIGALRM:  return 6;
   case SIGTERM:  return 7;
   case SIGCHLD:  return 8;
   case SIGCONT:  return 9;
   case SIGSTOP:  return 10;
   case SIGTSTP:  return 11;
   case SIGTTIN:  return 12;
   case SIGTTOU:  return 13;
   case SIGWINCH: return 14;
   case SIGIO:    return 15;
   }
   return 0;
}

void iSignal(int32_t n, void (*fun)(int)) {
   struct sigaction act;

   act.sa_handler = fun;
   sigemptyset(&act.sa_mask);
   act.sa_flags = 0;
   sigaction((int)n, &act, NULL);
}

void sigUnblock(int32_t sig) {
   sigset_t mask;

   if (sig == 0)
      sigfillset(&mask);
   else {
      sigemptyset(&mask);
      sigaddset(&mask, (int)sig);
   }
   sigprocmask(SIG_UNBLOCK, &mask, NULL);
}

void sigChld(int n __attribute__((unused))) {
   int e, stat;
   pid_t pid;

   e = errno;
   while ((pid = waitpid(0, &stat, WNOHANG)) > 0)
      if (WIFSIGNALED(stat))
         fprintf(stderr, "%d SIG-%d\n", (int)pid, WTERMSIG(stat));
   errno = e;
}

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
      sigUnblock(SIGTSTP);
      signal(SIGTSTP, SIG_DFL),  raise(SIGTSTP);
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

// Lisp data access from C
any name(any x) {
   while (!num(x))
      x = cdr(x);
   return x;
}

any number(any x) {
   any n = cnt(x)? x >> 4 : val(dig(x));
   return sign(x)? -n : n;
}

any length(any x) {
   int n = 0;

   while (!atom(x))
      ++n,  x = cdr(x);
   return (int32_t)n;
}

any box64(any x) {
   return x & 0xF000000000000000? boxNum(x) : x << 4 | 2;
}

// Native library interface
#define FMAX ((float)UINT64_MAX)
#define DMAX ((double)UINT64_MAX)

char Fsign;
uint64_t Fdigit;

static union {
   float f;
   double d;
} Fval;

uint64_t boxFloat(uint32_t value, int64_t scl) {
   float f = *(float*)&value * (float)scl;

   if (isnan(f) || isinf(f) < 0)
      return (uint64_t)(SymTab + Nil);
   if (isinf(f) > 0)
      return (uint64_t)(SymTab + T);
   Fsign = 0;
   if (f < 0.0)
      Fsign = 1,  f = -f;
   f += 0.5;
   if (f < FMAX)
      return box64((uint64_t)f);
   Fdigit = (uint64_t)fmod(f, FMAX);
   Fval.f = f / FMAX;
   return 0;
}

uint64_t boxFlt(void) {
   if (Fval.f < FMAX)
      return box64((uint64_t)Fval.f);
   Fdigit = (uint64_t)fmod(Fval.f, FMAX);
   Fval.f /= FMAX;
   return 0;
}

uint64_t boxDouble(uint64_t value, int64_t scl) {
   double d = *(double*)&value * (double)scl;

   if (isnan(d) || isinf(d) < 0)
      return (uint64_t)(SymTab + Nil);
   if (isinf(d) > 0)
      return (uint64_t)(SymTab + T);
   Fsign = 0;
   if (d < 0.0)
      Fsign = 1,  d = -d;
   d += 0.5;
   if (d < DMAX)
      return box64((uint64_t)d);
   Fdigit = (uint64_t)fmod(d, DMAX);
   Fval.d = d / DMAX;
   return 0;
}

uint64_t boxDbl(void) {
   if (Fval.d < DMAX)
      return box64((uint64_t)Fval.d);
   Fdigit = (uint64_t)fmod(Fval.d, DMAX);
   Fval.d /= DMAX;
   return 0;
}

void bufFloat(uint64_t value, int64_t scl, float *p) {
   float f, m;
   uint64_t x;

   if (cnt(value))
      f = (float)(value >> 4);
   else {
      f = (float)val(dig(x = value)),  m = FMAX;
      while (!cnt(x = val(big(x))))
         f += m * (float)val(dig(x)),  m *= FMAX;
      f += m * (float)(x >> 4);
   }
   f /= (float)scl;
   *p = sign(value)? -f : f;
}

void bufDouble(uint64_t value, int64_t scl, double *p) {
   double d, m;
   uint64_t x;

   if (cnt(value))
      d = (double)(value >> 4);
   else {
      d = (double)val(dig(x = value)),  m = DMAX;
      while (!cnt(x = val(big(x))))
         d += m * (double)val(dig(x)),  m *= DMAX;
      d += m * (double)(x >> 4);
   }
   d /= (double)scl;
   *p = sign(value)? -d : d;
}

#define _GNU_SOURCE
#define __USE_GNU
#include <dlfcn.h>

#include <ffi.h>

typedef struct ffi {
   ffi_cif cif;
   void (*fun)(void);
   ffi_type *args[0];
} ffi;

void *dlOpen(char *lib) {
   return dlopen(lib, RTLD_LAZY | RTLD_GLOBAL);
}

ffi *ffiPrep(char *lib, char *fun, uint64_t lst) {
   uint64_t x = car(lst);
   uint64_t y = cdr(lst);
   int i, nargs = length(y);
   ffi *p = malloc(sizeof(ffi) + nargs * sizeof(ffi_type*));
   ffi_type *rtype;

   if (x == (uint64_t)(SymTab + Nil))
      rtype = &ffi_type_void;
   else if (x == (uint64_t)(SymTab + T))
      rtype = &ffi_type_sint64;
   else if (x == (uint64_t)(SymTab + N))
      rtype = &ffi_type_sint64;
   else if (x == (uint64_t)(SymTab + P))
      rtype = &ffi_type_uint64;
   else if (x == (uint64_t)(SymTab + I))
      rtype = &ffi_type_sint32;
   else if (x == (uint64_t)(SymTab + C))
      rtype = &ffi_type_uint32;
   else if (x == (uint64_t)(SymTab + W))
      rtype = &ffi_type_sint16;
   else if (x == (uint64_t)(SymTab + B))
      rtype = &ffi_type_uint8;
   else if (cnt(x))
      rtype = (x & 8)? &ffi_type_float : &ffi_type_double;
   else
      rtype = &ffi_type_pointer;
   for (i = 0; i < nargs; ++i, y = cdr(y)) {
      x  = car(y);
      if (num(x))
         p->args[i] = &ffi_type_sint64;
      else if (sym(x) || car(x) == (uint64_t)(SymTab + T))
         p->args[i] = &ffi_type_pointer;
      else if (cnt(cdr(x)))
         p->args[i] = (cdr(x) & 8)? &ffi_type_float : &ffi_type_double;
      else
         p->args[i] = &ffi_type_pointer;
   }
   if (ffi_prep_cif(&p->cif, FFI_DEFAULT_ABI, nargs, rtype, p->args) == FFI_OK  &&
         (p->fun = dlsym(lib ?: RTLD_DEFAULT, fun)) )
      return p;
   free(p);
   return NULL;
}

uint64_t ffiCall(ffi *p, uint64_t lst) {
   uint64_t x, y, z;
   int i, nargs = length(lst);
   uint64_t value[nargs];
   void *ptr[nargs];
   uint64_t rc;

   for (i = 0, z = lst;  i < nargs;  ++i, z = cdr(z)) {
      x  = car(z);
      ptr[i] = &value[i];
      if (num(x))  // Number
         value[i] = number(x);
      else if (sym(x)) {  // String
         if (x == (uint64_t)(SymTab + Nil))
            value[i] = (uint64_t)"";
         else {
            uint64_t nm = name(val(tail(x)));
            bufString(nm, (char*)(value[i] = (uint64_t)alloca(bufSize(nm))));
         }
      }
      else if (car(x) == (uint64_t)(SymTab + T))  // Direct Lisp value
         value[i] = cdr(x);
      else if (cnt(y = cdr(x))) {  // Fixpoint
         if (y & 8)
            bufFloat(car(x), y >> 4, (float*)&value[i]);
         else
            bufDouble(car(x), y >> 4, (double*)&value[i]);
      }
      else if (!atom(y)) {  // Structure
         int64_t d, n = car(car(y)) >> 4;
         char *q = alloca(n);

         value[i] = (uint64_t)q;
         for (;;) {
            if (cnt(y = cdr(y))) {
               char b = y >> 4;  // Byte value

               while (--n >= 0)
                  *q++ = b;
               break;
            }
            if (atom(y))
               break;
            if (n <= 0)
               err(0, 0, "Init oversize", NULL);
            d = natBuf(car(y), q);
            n -= d, q += d;
         }
      }
      else
         argErr(0, x);
   }
   ffi_call(&p->cif, p->fun, &rc, ptr);
   for (i = 0;  i < nargs;  ++i, lst = cdr(lst)) {
      x = car(lst);
      if (!atom(x)  &&  !num(y = cdr(x))  &&  (z = car(x)) != (uint64_t)(SymTab + Nil)  &&  z != (uint64_t)(SymTab + T))
         set(z, natRetBuf(cdr(car(y)), (char**)&value[i]));
   }
   return rc;
}

void *arg(void *p) {
   return p;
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
