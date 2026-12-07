// 27sep25 Software Lab. Alexander Burger

#include "../core/pico.h"

#include <unistd.h>
#include <limits.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <math.h>
#include <time.h>
#include <signal.h>
#include <dirent.h>
#include <termios.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <sys/time.h>
#include <sys/stat.h>
#include <sys/socket.h>
#include <sys/resource.h>

typedef void (*sighandler_t)(int);

// Sync src/glob.l 'T'
#define T (17*2+1)
#define S (18*2+1)
#define P (19*2+1)
#define N (20*2+1)
#define U (21*2+1)
#define I (22*2+1)
#define W (23*2+1)
#define C (24*2+1)
#define B (25*2+1)

uint64_t natBuf(uint64_t, char*);
uint64_t natRetBuf(uint64_t, char**);

