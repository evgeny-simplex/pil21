(symbols '(llvm))

(pico~out 2 (pico~println 'Patch (pico~mapcar pico~car *Patch)))

(pico~let
   (Whitelist
      (pico~in "../picolib/whitelist"
         (pico~make (pico~until (pico~eof) (pico~link (pico~line T)))) )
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
                                 (pico~setq Keep
                                    (pico~member
                                       (pico~pack (pico~car (pico~split (pico~nth Line 5) " " ")")))
                                       Whitelist ) ) )
                              (pico~and Keep (pico~link "\n" Line)) ) ) )
                     "\n(====)" ) ) ) )
         '("../lib.l" "../lib/misc.l") ) )
   (pico~eval
      (pico~list 'de 'i1 'wasmInit '((i8* . Lim) (i32 . Ac) (i8** . Av))
         '(set $StkLimit (set $SysStkLimit Lim))
         '(init Ac Av)
         '(pushOutFile (alloc16 (ioFrame T)) (initOutFile 2) 0)
         '(pushOutFile (set $Stdout (alloc16 (ioFrame T))) (initOutFile 1) 0)
         '(pushInFile (set $Stdin (alloc16 (ioFrame T))) (initInFile 0 null) 0)
         (pico~list 'ifn '(setjmp QuitRst)
            (pico~append '(prog)
               (pico~mapcar
                  '((Text) (pico~list 'repl 0 'null (pico~list 'mkStr (pico~list '$ Text))))
                  Texts )
               '((loadAll 0) YES) )
            'NO ) ) ) )

(de i8* wasmEval ((i8* . Str))
   (ifn (setjmp QuitRst)
      (let E
         (save
            (parse
               (name (val (tail (mkStr Str))))
               YES (hex "20") 1 ) )
         (setq E (safe (eval E)))
         (begString (push 4 NIL ZERO NIL NIL NIL))
         (print E)
         (let Nm (name (val (tail (endString))))
            (strdup (bufString Nm (b8 (bufChk 0 (bufSize Nm))))) ) )
      null ) )
