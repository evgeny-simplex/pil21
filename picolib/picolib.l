(symbols '(llvm))

(pico~for S
   '(read write close isatty tcgetattr putc_unlocked fflush fileno
      getenv getpid fork pipe dup2 setpgid signal waitpid execvp dlsym
      openRd openWr openRdWrAppend fcntlCloExec strErrno gErrno
      getUsec getDate getGmDate getTime getGmTime setRaw setCooked
      rdLock wrLock unLock dlOpen )
   (pico~put S 'lfs (pico~pack "sandbox_" S)) )

(pico~for S '(pread pwrite)
   (pico~put S 'lfs (pico~pack S 64)) )

(pico~let
   (Whitelist
      (pico~in "../picolib/whitelist"
         (pico~make (pico~until (pico~eof) (pico~link (pico~line T)))) )
      Builtins
      (pico~filter '((E) (pico~pre? "_" (pico~caddr E)))
         (pico~cdr
            (pico~asoq 'symTab
               (pico~in "glob.l"
                  (pico~make (pico~while (pico~read) (pico~link pico~@))) ) ) ) )
      Runtime NIL
      Texts
      (pico~mapcar
         '((File)
            (pico~in File
               (pico~let Keep NIL
                  (pico~pack "-prog"
                     (pico~make
                        (pico~until (pico~or (pico~eof) (pico~= "`" (pico~peek)))
                           (pico~let Line (pico~line)
                              (pico~when (pico~= "(" (pico~car Line))
                                 (pico~unless (pico~head '("(" "d" "e" " ") Line)
                                    (pico~quit "Not a 'de' form" (pico~pack Line)) )
                                 (pico~push 'Runtime
                                    (pico~pack (pico~car (pico~split (pico~nth Line 5) " " ")"))) )
                                 (pico~setq Keep (pico~member (pico~car Runtime) Whitelist)) )
                              (pico~and Keep (pico~link "\n" Line)) ) ) )
                     "\n(====)" ) ) ) )
         '("../lib.l" "../lib/misc.l") ) )
   (pico~for Name Whitelist
      (pico~unless
         (pico~or
            (pico~member Name Runtime)
            (pico~find '((E) (pico~= Name (pico~cadr E))) Builtins) )
         (pico~quit "Neither a builtin of glob.l nor a definition of lib.l or lib/misc.l" Name) ) )
   (pico~eval
      (pico~cons 'exclude
         (pico~append
            (pico~extract
               '((E) (pico~unless (pico~member (pico~cadr E) Whitelist) (pico~caddr E)))
               Builtins )
            '($Signal iSignal sigChk sig sigTerm sighandler signals
               initReadline rlHide rlShow tabComplete
               fetchChar natBuf natErr natRetFloat natRetDouble natRetBuf ffi
               main ) ) ) )
   (pico~eval
      (pico~list 'patch
         '(_getStdin (T . @X) (T -1))
         (pico~list 'serve '(loadAll 0)
            (pico~append
               '(prog)
               (pico~mapcar
                  '((Text) (pico~list 'repl 0 'null (pico~list 'mkStr (pico~list '$ Text))))
                  Texts )
               '((loadAll 0)) ) ) ) ) )
