(symbols '(llvm))

(pico~put 'write 'lfs "sandbox_write")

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
               main
               setRaw setCooked popErrFiles popCtlFiles ) ) ) )
   (pico~eval
      (pico~cons 'patch
         (pico~list 'serve '(loadAll 0)
            (pico~append
               '(prog)
               (pico~mapcar
                  '((Text) (pico~list 'repl 0 'null (pico~list 'mkStr (pico~list '$ Text))))
                  Texts )
               '((loadAll 0)) ) )
         '((serve (set Tio (=0 (tcgetattr 0 OrgTermio))) 0)
            (init (when (getenv ($ "HOME")) . @X) 0)
            (init (cnt (i64 (getpid))) ZERO)
            (init (set $USec (getUsec YES)) 0)
            (initInFile (In: tty (n0 (isatty (In: fd Fd)))) (In: tty (=0 (In: fd Fd))))
            (initOutFile (Out: tty (n0 (isatty (Out: fd Fd)))) (Out: tty (== 1 (Out: fd Fd))))
            (_getStdin (cond . @X) -1)
            (wrBytes (let E (gErrno) . @X) (? YES NO))
            (rdOpen ((sym? X) . @X) ((sym? X) (err Exe X ($ "Open error") null)))
            (rdOpen (T (bufChk . @X) . @Y) (T (err Exe 0 ($ "Pipe error") null)))
            (wrOpen ((sym? X) . @X) ((sym? X) (err Exe X ($ "Open error") null)))
            (wrOpen (T (bufChk . @X) . @Y) (T (err Exe 0 ($ "Pipe error") null)))
            (popInFiles (ifn (Io: pid) (In: chr (val $Chr)) . @X) (In: chr (val $Chr)))
            (popOutFiles (when (Io: pid) . @X) 0)
            (_Co (while (and P (<> P ((coroutine Crt) @F))) . @X) 0)
            (_Co (when (and (ge0 (@F fd)) (Io: pid)) . @X) 0)
            (sharedLib (let (Nm (xName Sym) . @X) . @Y) NO)
            (_Date (let N (@F) . @X) $Nil)
            (_Time (cnt (getTime)) ZERO)
            (_Time (if (lt0 (getGmTime)) $Nil . @X) $Nil)
            (db (>= F (val $DBs)) YES)
            (isLife (> (val $DBs) F) NO)
            (newId (>= (dec 'N) (val $DBs)) YES) ) ) ) )
