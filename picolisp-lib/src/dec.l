# 08jul26 Software Lab. Alexander Burger

(symbols '(llvm))

(local) (inFile outFile ioFrame ioxFrame)

# I/O
(struct inFile
   (name 8 i8*)         # File name
   (ptr 8 i8*)          # Source pointer
   (fd 4 i32)           # File descriptor
   (chr 4 i32)          # Next character
   (line 4 i32)         # Current line number
   (src 4 i32) )        # Source start line

(struct outFile
   (ptr 8 i8*)          # Destination pointer
   (fd 4 i32) )         # File descriptor

(struct ioFrame
   (link 8 i8*)         # Frame link
   (file 8 i8*)         # File structure
   (fun 8 i8*) )        # I/O function

# Catch/throw
(local) caFrame

# Coroutines
(local) coroutine

(struct coroutine
   (tag 8 any)          # Coroutine tag
   (nxt 8 i8*)          # Next coroutine
   (org 8 i8*)          # Originator
   (otg 8 any)          # Originator tag
   (prg 8 any)          # Code body
   (lim 8 i8*)          # Stack limit / Free link
   (at 8 any)           # Saved [@]
   (lnk 8 any)          # Link marker
   (bnd 8 any)          # Bind marker
   (ca 8 i8*)           # Catch marker
   (in 8 i8*)           # InFrames marker
   (out 8 i8*)          # OutFrames marker
   (intrn 8 any)        # Internal symbols
   (trns1 8 any)        # Transient symbols
   (trns2 8 any)
   (priv1 8 any)        # Private symbols
   (priv2 8 any)
   (env (env T) i8)     # Saved environment
   (rst 0 i8) )         # Restart jmp_buf (JmpBufSize)

# libc
(local) (malloc free memcmp strcpy strdup strcmp strchr
strrchr setjmp longjmp exit)

(de T i8* strdup (i8*))

# Glue lib.c
(local) (TgOS TgCPU)

(local) (getStdin putStdout putStderr stderrMsg gPrintf gRealloc alignedAlloc)

(de T i32 getStdin ())
(de T i32 putStdout (i32))
(de T i32 putStderr (i32))

# Catch and Throw
(local) (JmpBufSize QuitRst SoRst)

(local) (boxFloat boxFlt boxDouble boxDbl bufFloat bufDouble)

(de T void bufFloat (i64 i64 i8*))
(de T void bufDouble (i64 i64 i8*))

# Util
(local) chance

# Case mappings lib.c
(local) (isLowc isUppc isLetterOrDigit toUpperCase toLowerCase)

### Forward references ###

# main.l
(local) (dbg equal compare evList)

# gc.l
(local) (cons cons2 cons3 consStr)

# sym.l
(local) (bufSize bufString mkStr firstByte pack xSym subStr)

# io.l
(local) (newline space outWord outString print repl)

# flow.l
(local) putSrc

### Primitives ###
(local) (caar cadr cdar cddr int cnt sign sym name memq member length boxNum
box64 eval run)

# Runtime checks
(local) (stkChk sigChk)

(inline sigChk (Exe)
   (when (volatile $Signal)
      (sighandler Exe) ) )

# Argument checks
(local) (needCnt needNum needSymb needPair needLst needVar chkVar needChkVar needNsp)
