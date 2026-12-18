(symbols '(llvm))

(pico~push '*Patch (pico~cons 'wasmInit (pico~cdr (pico~assoc 'serve *Patch))))

(de i1 wasmInit ((i8* . Lim) (i32 . Ac) (i8** . Av))
   (set $StkLimit (set $SysStkLimit Lim))
   (init Ac Av)
   (pushOutFile (alloc16 (ioFrame T)) (initOutFile 2) 0)
   (pushOutFile
      (set $Stdout (alloc16 (ioFrame T)))
      (initOutFile 1)
      0 )
   (pushInFile
      (set $Stdin (alloc16 (ioFrame T)))
      (initInFile 0 null)
      0 )
   (ifn (setjmp QuitRst)
      (prog (loadAll 0) YES)
      NO ) )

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
