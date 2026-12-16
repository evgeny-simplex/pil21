(symbols '(llvm))

(pico~for S
   '(read write close pread pwrite isatty tcgetattr putc_unlocked fflush fileno
      getenv getpid fork pipe dup2 setpgid signal waitpid execvp dlsym
      openRd openWr openRdWrAppend fcntlCloExec strErrno gErrno
      getUsec getDate getGmDate getTime getGmTime setRaw setCooked
      rdLock wrLock unLock dlOpen )
   (pico~put S 'lfs (pico~pack "sandbox_" S)) )

(pico~eval
   (pico~cons 'exclude
      (pico~append
         (pico~diff
            (pico~filter '((S) (pico~pre? "_" S))
               (pico~mapcar pico~caddr
                  (pico~cdr
                     (pico~asoq 'symTab
                        (pico~in "glob.l"
                           (pico~make (pico~while (pico~read) (pico~link pico~@))) ) ) ) ) )
            (pico~in "lib/picolib.builtins"
               (pico~make (pico~while (pico~read) (pico~link pico~@))) ) )
         '($Signal iSignal sigChk sig sigTerm sighandler signals
            initReadline rlHide rlShow tabComplete
            fetchChar natBuf natErr natRetFloat natRetDouble natRetBuf ffi
            main ) ) ) )

(patch
   (_getStdin (T . @X) (T -1)) )
