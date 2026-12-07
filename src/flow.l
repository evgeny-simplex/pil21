# 09dec25 Software Lab. Alexander Burger

(symbols '(llvm))

(local) (redefMsg putSrc redefine)

# (def 'sym 'any) -> sym
# (def 'sym 'sym|cnt 'any) -> sym
(de _Def (Exe)
   (let
      (X (cdr Exe)
         Sym (save (needSymb Exe (eval (++ X))))
         Y (save (eval (++ X))) )
      (if (pair X)
         (let Val (save (eval (car X)))
            (when (== Y ZERO)
               (setq Y Val)
               (goto 1) )
            (when (sym? (val (tail Sym)))
               (if (nil? Y)
                  (dbFetch Exe Sym)  # Volatile property
                  (dbTouch Exe Sym) ) )
            (let V (get Sym Y)
               (unless (or (nil? V) (equal V Val))
                  (redefMsg Sym Y) ) )
            (put Sym Y Val)
            (putSrc Sym Y) )
         (: 1
            (chkVar Exe Sym)
            (when (sym? (val (tail Sym)))
               (dbTouch Exe Sym) )
            (let V (val Sym)
               (unless (or (nil? V) (== V Sym) (equal V Y))
                  (redefMsg Sym 0) ) )
            (set Sym Y)
            (putSrc Sym 0) ) )
      Sym ) )

# Apply METH to CDR of list
(local) (evMethod method)

# (meth 'obj ['any ..]) -> any
(de __Meth (Exe Key)
   (let (X (cdr Exe)  Obj (save (eval (car X))))
      (when (sym? (val (tail (needSymb Exe Obj))))
         (dbFetch Exe Obj) )
      (set $Ret 0)  # Preset to "No classes"
      (if (method Obj Key)
         (evMethod Obj (val $Ret) Key @ (cdr X))
         (err Exe Key ($ "Bad message") null) ) ) )

# (new ['flg|num|sym] ['typ ['any ..]]) -> obj
(de _New (Exe)
   (let
      (X (cdr Exe)
         Y (eval (++ X))
         Obj
         (save
            (cond
               ((pair Y) (consSym ZERO Y))  # Anonymous with type
               ((nil? Y) (consSym ZERO ZERO))  # Anonymous with placeholder
               ((or (t? Y) (num? Y))
                  (let Nm
                     (newId Exe  # External
                        (if (num? Y) (i32 (int @)) 1) )
                     (prog1
                        (extern Nm)
                        (set (tail @)
                           (sign (shr 1 (add Nm Nm) 1)) ) ) ) )  # Set "dirty"
               (T Y) ) ) )  # Explicit symbol
      (unless (pair Y)
         (set Obj (eval (++ X))) )
      (set $Ret 0)  # Preset to "No classes"
      (cond
         ((method Obj $T)
            (evMethod Obj (val $Ret) $T @ X) )
         ((pair X)
            (let K (link (push NIL NIL))
               (loop
                  (when (== ZERO (set K (eval (++ X))))
                     (argErr Exe ZERO) )
                  (put Obj (val K) (eval (++ X)))
                  (? (atom X)) ) ) ) )
      Obj ) )

# (type 'any) -> lst
(de _Type (Exe)
   (let (X (cdr Exe)  Y (eval (car X)))
      (ifn (symb? Y)
         $Nil
         (when (sym? (val (tail Y)))
            (dbFetch Exe Y) )
         (let (V (val Y)  Z V)
            (loop
               (? (atom V) $Nil)
               (? (atom (car V))  # Class
                  (let R V
                     (loop
                        (? (not (symb? (car V))) $Nil)
                        (? (atom (shift V))
                           (if (nil? V) R $Nil) )
                        (? (== Z V) $Nil) ) ) )
               (? (== Z (shift V)) $Nil) ) ) ) ) )

(local) isa

# (isa 'cls|typ 'any) -> obj | NIL
(de _Isa (Exe)
   (let
      (X (cdr Exe)
         Y (save (eval (++ X)))
         Z (eval (car X)) )
      (ifn (symb? Z)
         $Nil
         (when (sym? (val (tail Z)))
            (dbFetch Exe Z) )
         (cond
            ((pair Y)
               (loop
                  (? (not (isa (car Y) Z)) $Nil)
                  (? (atom (shift Y)) Z) ) )
            ((isa Y Z) Z)
            (T $Nil) ) ) ) )

# (method 'msg 'obj) -> fun
(de _Method (Exe)
   (let
      (X (cdr Exe)
         Msg (save (eval (++ X)))
         Obj (needSymb Exe (eval (car X))) )
      (when (sym? (val (tail Obj)))
         (dbFetch Exe Obj) )
      (if (method Obj Msg) @ $Nil) ) )

# (send 'msg 'obj ['any ..]) -> any
(de _Send (Exe)
   (let
      (X (cdr Exe)
         Msg (save (eval (++ X)))
         Obj (save (needSymb Exe (eval (car X)))) )
      (when (sym? (val (tail Obj)))
         (dbFetch Exe Obj) )
      (set $Ret 0)  # Preset to "No classes"
      (if (method Obj Msg)
         (evMethod Obj (val $Ret) Msg @ (cdr X))
         (err Exe Msg ($ "Bad message") null) ) ) )

# (try 'msg 'obj ['any ..]) -> any
(de _Try (Exe)
   (let
      (X (cdr Exe)
         Msg (save (eval (++ X)))
         Obj (save (eval (car X))) )
      (ifn (symb? Obj)
         $Nil
         (when (sym? (val (tail Obj)))
            (unless (isLife Obj)
               (goto 1) )
            (dbFetch Exe Obj) )
         (set $Ret 0)  # Preset to "No classes"
         (if (method Obj Msg)
            (evMethod Obj (val $Ret) Msg @ (cdr X))
            (: 1 $Nil) ) ) ) )

(local) extra

(local) (loop1 loop2)

(local) setDestruct

# Coroutines
(local) (coErr reentErr tagErr stkOverErr saveCoEnv loadCoEnv runCo)

(de NIL runCo (Exe Tag (i8* . Src) (i8* . Dst) X)
   (let (Src: (coroutine Src)  Dst: (coroutine Dst))
      (Dst: tag Tag)
      (Dst: org (Src:))
      (Dst: otg (Src: tag))
      (Dst: prg X)
      (let (Siz (val $StkSize)  Stk (stack))
         (memset
            (Dst: lim (stack (ofs Dst (- Siz))))
            7 (- Siz 256) T )
         (stack Stk) )
      (Dst: at 0)
      (Dst: lnk (val $Link))
      (set $Bind
         (push (val $This) $This  # [[This] This LINK]
            (Dst: bnd (push ZERO $At (val $Bind) Exe)) ) )  # [0 @ LINK Expr]
      (Dst: ca (val $Catch))
      (Dst: in (val $InFrames))
      (Dst: out (val $OutFrames))
      (Dst: err (val $ErrFrames))
      (Dst: ctl (val $CtlFrames))
      (putCrtEnv (Dst:))
      (set  # Init local env
         $Next $Nil
         $Make 0
         $Yoke 0
         $Current (Dst:)
         $StkLimit (ofs (Dst: lim) (shr (val $StkSize) 6)) )
      (when (symb? Tag)
         (put Tag ZERO (| (i64 (Dst:)) 2)) )
      (set $Ret (run X)  $Ret2 0)
      (unless (== (hex "0707070707070707") (val (i64* (Dst: lim))))
         (stkOverErr (Dst: tag)) )
      (set $This (val -3 (Dst: bnd)))
      (stop (Dst:))  # Stop coroutine
      (let Org: (coroutine (Dst: org))
         (unless (and (Org:) (== (Org: tag) (Dst: otg)))
            (coErr Exe (Dst: otg)) )
         (longjmp (Org: (rst)) 1) ) ) )

# (co ['any [. prg]]) -> any
(de _Co (Exe)
   (let X (cdr Exe)
      (if (atom X)
         (if (val $Current)
            ((coroutine @) tag)
            $Nil )
         (let Tag (eval (++ X))
            (cond
               ((nil? Tag) (tagErr Exe))
               ((t? Tag)
                  (when (pair X)  # 'prg'
                     (reentErr Exe Tag) )
                  (let Crt (val $Coroutines)
                     (when Crt
                        (while (setq Crt ((coroutine Crt) nxt))
                           (when ((coroutine Crt) tag)
                              (err Exe @ ($ "Running coroutine") null) ) )
                        (free (val $Coroutines))
                        (set $Coroutines (set $Current (set $CrtLast (set $CrtFree null))))
                        (set $StkLimit (val $SysStkLimit)) ) )
                  $T )
               (T
                  (let Crt (val $Current)
                     (loop
                        (? (=0 Crt))
                        (when (== Tag ((coroutine Crt) tag))  # Found coroutine
                           (reentErr Exe Tag) )
                        (setq Crt ((coroutine Crt) org)) ) )
                  (cond
                     ((pair X)  # 'prg'
                        (unless (val $Coroutines)  # First call
                           (let Main: (coroutine (alloc null (+ (val JmpBufSize) (coroutine T))))
                              (Main: tag $T)  # Tag 'T'
                              (Main: nxt null)
                              (Main: org null)
                              (Main: otg $Nil)
                              (Main: prg $Nil)
                              (let (Siz (val $StkSizeT)  Stk (stack))
                                 (memset
                                    (Main: lim (stack (ofs Stk (- Siz))))
                                    7 (- Siz 256) T )
                                 (stack Stk) )
                              (Main: at 0)
                              (set $Coroutines (set $Current (set $CrtLast (Main:)))) ) )
                        (let (Src: (coroutine (val $Current))  Crt (val $Coroutines))
                           (saveCoEnv (Src:))
                           (cond
                              ((not (symb? Tag))
                                 (loop
                                    (let Crt: (coroutine Crt)
                                       (when (== Tag (Crt: tag))  # Found running coroutine
                                          (when (setjmp (Src: (rst)))
                                             (ret (loadCoEnv (Src:) (val $Ret2))) )
                                          (set $Ret $Nil  $Ret2 0)
                                          (Crt: org (Src:))
                                          (Crt: otg (Src: tag))
                                          (longjmp (Crt: (rst)) 1) )
                                       (? (=0 (Crt: nxt)))
                                       (setq Crt @) ) ) )
                              ((cnt? (get Tag ZERO))  # Already running
                                 (let Crt: (coroutine (i8* (& @ -3)))
                                    (unless (== Tag (Crt: tag))
                                       (coErr Exe Tag) )
                                    (when (setjmp (Src: (rst)))
                                       (ret (loadCoEnv (Src:) (val $Ret2))) )
                                    (set $Ret $Nil  $Ret2 0)
                                    (Crt: org (Src:))
                                    (Crt: otg (Src: tag))
                                    (longjmp (Crt: (rst)) 1) ) ) )
                           # Start new coroutine
                           (when (setjmp (Src: (rst)))
                              (ret (loadCoEnv (Src:) (val $Ret2))) )
                           (let P (val $CrtFree)
                              (if P
                                 (set $CrtFree ((coroutine (stack P)) lim))  # Use free slot
                                 (stack ((coroutine (setq Crt (val $CrtLast))) lim))  # Allocate new slot
                                 (set $CrtLast
                                    (setq P (b8+ (+ (val JmpBufSize) (coroutine T)))) )
                                 ((coroutine Crt) nxt P)
                                 ((coroutine P) nxt null) )
                              (runCo Exe Tag (Src:) P X) ) ) )
                     ((val $Coroutines)  # Stop coroutine
                        (let Crt @
                           (if (symb? Tag)
                              (when (cnt? (get Tag ZERO))
                                 (setq Crt (i8* (& @ -3)))
                                 (unless (== Tag ((coroutine Crt) tag))
                                    (coErr Exe Tag) )
                                 (: 1
                                    (let P ((coroutine Crt) (env $ErrFrames i8*))  # Close ErrFrames
                                       (while P
                                          (let Err: (ctFrame P)
                                             (when (ge0 (Err: fd))
                                                (close @) )
                                             (setq P (Err: link)) ) ) )
                                    (let P ((coroutine Crt) (env $OutFrames i8*))  # Close OutFrames
                                       (until (== P (val $Stdout))
                                          (let Io: (ioFrame P)
                                             (when (Io: file)
                                                (let Out: (outFile @)
                                                   (flush (Out:))
                                                   (when (and (ge0 (Out: fd)) (Io: pid))
                                                      (close (Out: fd))
                                                      (closeOutFile (Out: fd))
                                                      (when (> (Io: pid) 1)
                                                         (waitFile @) ) ) ) )
                                             (setq P (Io: link)) ) ) )
                                    (let P ((coroutine Crt) (env $InFrames i8*))  # Close InFrames
                                       (until (== P (val $Stdin))
                                          (let Io: (ioFrame P)
                                             (when (Io: file)
                                                (let In: (inFile @)
                                                   (when (and (ge0 (In: fd)) (Io: pid))
                                                      (close (In: fd))
                                                      (closeInFile (In: fd))
                                                      (when (> (Io: pid) 1)
                                                         (waitFile @) ) ) ) )
                                             (setq P (Io: link)) ) ) )
                                    (stop Crt) ) )  # Stop it
                              (loop  # Numeric tag
                                 (when (== Tag ((coroutine Crt) tag))  # Found coroutine
                                    (goto 1) )
                                 (? (=0 (setq Crt ((coroutine Crt) nxt)))) ) ) )
                        Tag )
                     (T $Nil) ) ) ) ) ) ) )

# (yield 'any ['any2] [. prg]) -> any
(de _Yield (Exe)
   (let
      (X (cdr Exe)
         Val (save (eval (++ X)))
         Tag (eval (++ X))
         Crt (val $Coroutines) )
      (unless Crt
         (err Exe 0 ($ "No coroutines") null) )
      (let
         (Src: (coroutine (val $Current))
            Org: (coroutine (Src: org))
            Dst:
            (coroutine
               (cond
                  ((not (nil? Tag))
                     (cond
                        ((t? Tag) (val $Coroutines))
                        ((not (symb? Tag))
                           (loop
                              (let Crt: (coroutine Crt)
                                 (? (== Tag (Crt: tag)) Crt)
                                 (unless (setq Crt (Crt: nxt))
                                    (coErr Exe Tag) ) ) ) )
                        ((cnt? (get Tag ZERO))
                           (prog1
                              (i8* (& @ -3))
                              (unless (== Tag ((coroutine @) tag))
                                 (coErr Exe Tag) ) ) )
                        (T (coErr Exe Tag)) ) )
                  ((Org:)
                     (prog1
                        @
                        (unless (== (Org: tag) (Src: otg))
                           (coErr Exe (Src: otg)) ) ) )
                  (T (tagErr Exe)) ) )
            Lnk (any 0)
            Bnd (any 0)
            Ca (i8* null)
            In (val $Stdin)
            Out (val $Stdout)
            Err (i8* null)
            Ctl (i8* null) )
         (unless (t? (Src: tag))
            (let P (val $Link)  # Reverse Stack(s)
               (until (== P (Src: lnk))
                  (let Q P
                     (setq P (val 2 Q))
                     (set 2 Q Lnk)
                     (setq Lnk Q) ) )
               (set $Link Lnk) )
            (let P (val $Bind)  # Reverse bindings
               (until (== P (Src: bnd))
                  (let Q P
                     (xchg (val 2 Q) Q)
                     (setq P (val 3 Q))
                     (set 3 Q Bnd)
                     (setq Bnd Q) ) )
               (set 3 P Bnd  $Bind P) )
            (let P (val $Catch)  # Reverse CaFrames
               (until (== P (Src: ca))
                  (let Ca: (caFrame P)
                     (setq P (Ca: link))
                     (Ca: link Ca)
                     (setq Ca (Ca:)) ) )
               (set $Catch Ca) )
            (let P (val $InFrames)  # Reverse InFrames
               (until (== P (Src: in))
                  (let In: (ioFrame P)
                     (setq P (In: link))
                     (In: link In)
                     (setq In (In:)) ) )
               (set $InFrames In) )
            (let P (val $OutFrames)  # Reverse OutFrames
               (until (== P (Src: out))
                  (let Out: (ioFrame P)
                     (setq P (Out: link))
                     (Out: link Out)
                     (setq Out (Out:)) ) )
               (set $OutFrames Out) )
            (let P (val $ErrFrames)  # Reverse ErrFrames
               (until (== P (Src: err))
                  (let Err: (ctFrame P)
                     (setq P (Err: link))
                     (Err: link Err)
                     (setq Err (Err:)) ) )
               (set $ErrFrames Err) )
            (let P (val $CtlFrames)  # Reverse CtlFrames
               (until (== P (Src: ctl))
                  (let Ctl: (ctFrame P)
                     (setq P (Ctl: link))
                     (Ctl: link Ctl)
                     (setq Ctl (Ctl:)) ) )
               (set $CtlFrames Ctl) ) )
         (saveCoEnv (Src:))
         (unless (setjmp (Src: (rst)))
            (set
               $Ret Val
               $Ret2 (if (pair X) @ 0) )
            (longjmp (Dst: (rst)) 1) )
         (unless (t? (Src: tag))
            (unless
               (and
                  ((setq Org: (coroutine (Src: org))))
                  (== (Org: tag) (Src: otg)) )
               (loadCoEnv (Src:) 0)  # Originator terminated
               (coErr Exe (Src: otg)) )
            (let P (Org: (env $CtlFrames i8*))  # Restore CtlFrames
               (Src: ctl P)
               (while Ctl
                  (let Ctl: (ctFrame Ctl)
                     (setq Ctl (Ctl: link))
                     (Ctl: link P)
                     (setq P (Ctl:)) ) )
               (Src: (env $CtlFrames i8*) P) )
            (let P (Org: (env $ErrFrames i8*))  # Restore ErrFrames
               (Src: err P)
               (while Err
                  (let Err: (ctFrame Err)
                     (setq Err (Err: link))
                     (Err: link P)
                     (setq P (Err:)) ) )
               (Src: (env $ErrFrames i8*) P) )
            (let P (Org: (env $OutFrames i8*))  # Restore OutFrames
               (Src: out P)
               (until (== Out (val $Stdout))
                  (let Out: (ioFrame Out)
                     (setq Out (Out: link))
                     (Out: link P)
                     (setq P (Out:)) ) )
               (Src: (env $OutFrames i8*) P) )
            (let P (Org: (env $InFrames i8*))  # Restore InFrames
               (Src: in P)
               (until (== In (val $Stdin))
                  (let In: (ioFrame In)
                     (setq In (In: link))
                     (In: link P)
                     (setq P (In:)) ) )
               (Src: (env $InFrames i8*) P) )
            (let P (Org: (env $Catch i8*))  # Restore CaFrames
               (Src: ca P)
               (while Ca
                  (let Ca: (caFrame Ca)
                     (setq Ca (Ca: link))
                     (Ca: link P)
                     (setq P (Ca:)) ) )
               (Src: (env $Catch i8*) P) )
            (let P (Src: bnd)  # Restore bindings
               (set 3 P (Org: (env $Bind any)))
               (while Bnd
                  (let Q Bnd
                     (xchg (val 2 Q) Q)
                     (setq Bnd (val 3 Q))
                     (set 3 Q P)
                     (setq P Q) ) )
               (Src: (env $Bind any) P) )
            (let P (Org: (env $Link any))  # Restore Stack(s)
               (Src: lnk P)
               (while Lnk
                  (let Q Lnk
                     (setq Lnk (val 2 Q))
                     (set 2 Q P)
                     (setq P Q) ) )
               (Src: (env $Link any) P) ) )
         (loadCoEnv (Src:) (val $Ret2)) ) ) )

(de brkLoad (Exe)
   (when
      (and
         ((inFile (val (val $InFiles))) tty)
         ((outFile (val 2 (val $OutFiles))) tty)
         (=0 (val $Break)) )
      (let P (val $Bind)
         (setq P (push (val $At) $At P 0))  # [[@] @ LINK Expr]
         (setq P (push (val $Up) $Up P))
         (set $Up Exe)
         (set $Break (set $Bind (push (val $Run) $Run P)))
         (set $Run $Nil) )
      (pushOutFile (b8+ (ioFrame T)) (val 2 (val $OutFiles)) 0)  # Stdout
      (print Exe)
      (newline)
      (repl 0 ($ "! ") $Nil)
      (popOutFiles)
      (setq Exe (val $Up))
      (let P (val $Bind)
         (set $Run (val P))
         (setq P (val 3 P))
         (set $Up (val P))
         (setq P (val 3 P))
         (set $At (val P))
         (set $Bind (val 3 P)) )
      (set $Break 0) )
   Exe )

# (! . exe) -> any
(de _Break (Exe)
   (let X (cdr Exe)
      (unless (nil? (val $Dbg))
         (setq X (brkLoad X)) )
      (eval X) ) )

# (!! 'any . exe) -> any
(de _BreakIf (Exe)
   (let (X (cdr Exe)  Y (cdr X))
      (unless
         (or
            (nil? (val $Dbg))
            (nil? (eval (car X))) )
         (setq Y (brkLoad Y)) )
      (eval Y) ) )

# (e . prg) -> any
(de _E (Exe)
   (let P (val $Break)
      (unless P
         (err Exe 0 ($ "No Break")  null) )
      (let
         (Dbg (save (val $Dbg))
            At (save (val $At))
            Run (save (val $Run)) )
         (set
            $Dbg $Nil
            $Run (val P)
            $At (val (val 3 (val 3 P))) )
         (let (In: (ioFrame (val $InFrames))  Out: (ioFrame (val $OutFrames)))
            (popInFiles)
            (popOutFiles)
            (prog1
               (if (pair (cdr Exe))
                  (run @)
                  (eval (val $Up)) )
               (if (Out: file)
                  (pushOutFile (Out:) (Out: file) (Out: pid))
                  (pushOutput (Out:) ((ioxFrame (Out:)) exe)) )
               (if (In: file)
                  (pushInFile (In:) (In: file) (In: pid))
                  (pushInput (In:) ((ioxFrame (In:)) exe)) )
               (set $Run Run  $At At  $Dbg Dbg) ) ) ) ) )

(local) trace

# (exec 'any ..)
(de _Exec (Exe)
   (let
      (X (cdr Exe)
         Av (b8* (inc (length X)))
         Cmd (xName (evSym X)) )
      (set Av (pathString Cmd (b8 (pathSize Cmd))))
      (stkChk Exe)
      (let A Av
         (while (pair (shift X))
            (let Nm (xName (evSym X))
               (set (inc 'A)
                  (bufString Nm (b8 (bufSize Nm))) ) )
            (stkChk Exe) )
         (set (inc 'A) null) )
      (flushAll)
      (execvp (val Av) Av)  # Execute program
      (execErr (val Av)) ) )  # Error if failed

# (call 'any ..) -> flg
(de _Call (Exe)
   (let
      (X (cdr Exe)
         Av (b8* (inc (length X)))
         Cmd (xName (evSym X)) )
      (set Av (pathString Cmd (b8 (pathSize Cmd))))
      (stkChk Exe)
      (let A Av
         (while (pair (shift X))
            (let Nm (xName (evSym X))
               (set (inc 'A)
                  (bufString Nm (b8 (bufSize Nm))) ) )
            (stkChk Exe) )
         (set (inc 'A) null) )
      (flushAll)
      (let
         (Tc (tcgetpgrp 0)
            Fg (and (val Tio) (== Tc (getpgrp))) )
         (cond
            ((lt0 (fork)) (forkErr Exe))
            ((=0 @)  # In child
               (setpgid 0 0)  # Set process group
               (when Fg
                  (tcsetpgrp 0 (getpid)) )
               (execvp (val Av) Av)  # Execute program
               (execErr (val Av)) ) )  # Error if failed
         # In parent
         (let (Pid @  Res (b32 1))
            (setpgid Pid 0)  # Set process group
            (when Fg
               (tcsetpgrp 0 Pid) )
            (loop
               (while (lt0 (waitWuntraced Pid Res))
                  (unless (== (gErrno) EINTR)
                     (err Exe 0 ($ "wait pid") null) )
                  (sigChk Exe) )
               (when Fg
                  (tcsetpgrp 0 Tc) )
               (? (=0 (wifStopped Res))
                  (set $At2 (cnt (i64 (val Res))))
                  (if (val Res) $Nil $T) )
               (repl 0 ($ "+ ") $Nil)
               (when Fg
                  (tcsetpgrp 0 Pid) )
               (kill Pid (val SIGCONT Sig)) ) ) ) ) )

# (ipid) -> pid | NIL
(de _Ipid (Exe)
   (let Io: (ioFrame (val $InFrames))
      (if (and (Io: file) (> (Io: pid) 1))
         (cnt (i64 (Io: pid)))
         $Nil ) ) )

# (opid) -> pid | NIL
(de _Opid (Exe)
   (let Io: (ioFrame (val $OutFrames))
      (if (and (Io: file) (> (Io: pid) 1))
         (cnt (i64 (Io: pid)))
         $Nil ) ) )

# (kill 'pid ['cnt]) -> flg
(de _Kill (Exe)
   (let (X (cdr Exe)  Pid (i32 (evCnt Exe X)))
      (if
         (kill
            Pid
            (if (atom (shift X))
               (val SIGTERM Sig)
               (i32 (evCnt Exe X)) ) )
         $Nil
         $T ) ) )

# (fork) -> pid | NIL
(de _Fork (Exe)
   (if (forkLisp Exe)
      (cnt (i64 @))
      $Nil ) )

# (detach) -> pid | NIL
(de _Detach (Exe)
   (prog1
      (val $PPid)
      (unless (nil? @)
         (set $PPid $Nil)
         (close (val $Tell))
         (set $Tell 0)
         (let H (val $Hear)
            (close H)
            (closeInFile H)
            (closeOutFile H) )
         (set $Hear 0)
         (close (val $Mic))
         (set $Mic 0)
         (set $Slot 0)
         (setsid) ) ) )

