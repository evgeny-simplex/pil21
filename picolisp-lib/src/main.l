# 08jul26 Software Lab. Alexander Burger

(symbols '(llvm))

(begin "base" NIL
   "vers.l" "defs.l" "glob.l" "../../core/glob.l"
   "../../core/dec.l" "dec.l" "../../core/decl.l" )

(load "../../core/main.l")

(local) (put get popInFiles popOutFiles popErrFiles popCtlFiles
_getStdin _putStdout)

(local) (execAt runAt evExe dbg)

(local) (stop unwind)

# Unwind stack
(de void unwind ((i8* . Catch))
   (let (Ca (val $Catch)  Bnd (val $Bind))
      (while Ca
         (let Ca: (caFrame Ca)
            (while (and Bnd (<> Bnd (Ca: (env $Bind any))))
               (set (val 2 Bnd) (val Bnd))  # Restore values
               (setq Bnd (val 3 Bnd)) )
            (until
               (or
                  (== (val $OutFrames) (val $Stdout))
                  (== (val $OutFrames) (Ca: (env $OutFrames i8*))) )
               (popOutFiles) )
            (until
               (or
                  (== (val $InFrames) (val $Stdin))
                  (== (val $InFrames) (Ca: (env $InFrames i8*))) )
               (popInFiles) )
            (let (Src (val $Current)  Dst (Ca: co))
               (unless Dst
                  (setq Dst (val $Coroutines)) )
               (unless (== Src Dst)
                  (stop Src)
                  (let Crt: (coroutine (set $Current Dst))
                     (set $StkLimit (ofs (Crt: lim) (shr (val $StkSize) 6)))
                     (set $At (Crt: at))
                     (Crt: at 0) ) ) )  # Running
            (getCaEnv (Ca:))
            (eval (Ca: fin))  # Evaluate 'finally' expression
            (set $Catch (Ca: link))
            (when (== Ca Catch)
               (ret) )
            (setq Ca (Ca: link)) ) )
      (while Bnd
         (set (val 2 Bnd) (val Bnd))  # Restore values
         (setq Bnd (val 3 Bnd)) )
      (set $Bind 0)
      (until (== (val $OutFrames) (val $Stdout))
         (popOutFiles) )
      (until (== (val $InFrames) (val $Stdin))
         (popInFiles) )
      (let (Src (val $Current)  Dst (val $Coroutines))
         (unless (== Src Dst)
            (stop Src)
            (let Crt: (coroutine (set $Current Dst))
               (set $StkLimit (ofs (Crt: lim) (shr (val $StkSize) 6)))
               (getCrtEnv (Crt:))
               (set $At (Crt: at))
               (Crt: at 0) ) ) ) ) )  # Running

# Exit
(local) (giveup bye)

(de NIL giveup ((i8* . Msg))
   (stderrMsg ($ "Give up: %s\n") Msg)
   (exit 1) )

(de NIL bye ((i32 . N))
   (unless (val $InBye)
      (set $InBye YES)
      (unwind null)
      (exec (val $Bye)) )
   (exit N) )

# Memory
(local) (alloc alloc16 heapAlloc)

# Error handling
(local) (pushOutFile err stkErr argErr cntErr numErr symErr charErr
atomErr pairErr lstErr varErr itemErr protErr symNspErr)

(de void pushOutFile (i8* i8*))

(de NIL err (Exe X (i8* . Fmt) (i8* . Arg))
   (set $Up (if Exe @ $Nil))
   (when X
      (link (push X NIL)) )  # Save
   (let Msg (b8 240)
      (gPrintf Msg 240 Fmt Arg)
      (when (val Msg)
         (set $Msg (mkStr Msg))
         (let Ca (val $Catch)
            (while Ca
               (let Ca: (caFrame Ca)
                  (let Tag (Ca: tag)
                     (when Tag
                        (while (pair Tag)
                           (when (ge0 (subStr (car Tag) (val $Msg) 1))
                              (unless (val $StkLimit)
                                 (set $StkLimit
                                    (if (val $Current)
                                       (ofs ((coroutine @) lim) (shr (val $StkSize) 6))
                                       (val $SysStkLimit) ) ) )
                              (unwind (Ca:))
                              (set $Ret
                                 (if (nil? (car Tag))
                                    (val $Msg)
                                    @ ) )
                              (longjmp (Ca: (rst)) 1) )
                           (shift Tag) ) ) )
                  (setq Ca (Ca: link)) ) ) ) )
      (set $Chr (set $ExtN 0))
      (set $LinePtr null)
      (set $Alarm (set $Sigio $Nil))
      (pushOutFile (b8+ (ioFrame T)) (val 3 (val $OutFiles)))  # Stderr
      (let In: (inFile (val $InFile))
         (when (and (In:) (In: name))
            (call $Put (char "["))
            (outString (In: name))
            (call $Put (char ":"))
            (outWord (i64 (In: src)))
            (call $Put (char "]"))
            (space) ) )
      (when Exe
         (outString ($ "!? "))
         (print Exe)
         (newline) )
      (when X
         (print X)
         (outString ($ " -- ")) )
      (when (val Msg)
         (outString Msg)
         (newline)
         (unless (or (nil? (val $Err)) (val $Jam))
            (set $Jam YES)
            (execAt (val $Err))
            (set $Jam NO) )
         (bye 1) )
      (unless (val $StkLimit)
         (giveup ($ "No stack")) )
      (unwind null)
      (set
         $Link 0
         $Next $Nil
         $Make 0
         $Yoke 0
         $Trace 0
         $Put (fun (void i8) _putStdout)
         $Get (fun (i32) _getStdin) )
      (longjmp QuitRst 1) ) )

# Value access
(local) (xCnt evCnt evLst xSym evSym packExtNm xName)

# Structure checks
(local) (circ funq)

# Date and time
(local) (tmDate tmTime)

# (date 'dat) -> (y m d)
# (date 'y 'm 'd) -> dat | NIL
# (date '(y m d)) -> dat | NIL
(de _Date (Exe)
   (let X (cdr Exe)
      (cond
         ((atom (eval (car X))) $Nil)
         ((pair @)
            (let L @
               (tmDate
                  (xCnt Exe (++ L))
                  (xCnt Exe (++ L))
                  (xCnt Exe (car L)) ) ) )
         (T
            (let N @
               (cond
                  ((pair (shift X))
                     (tmDate
                        (xCnt Exe N)
                        (evCnt Exe X)
                        (evCnt Exe (cdr X)) ) )
                  ((lt0 (setq N (xCnt Exe N))) $Nil)
                  (T
                     (let Y (/ (- (* N 100) 20) 3652425)
                        (setq
                           N (+ N (- Y (/ Y 4)))
                           Y (/ (- (* N 100) 20) 36525)
                           N (* (- N (/ (* Y 36525) 100)) 10) )
                        (let
                           (M (/ (- N 5) 306)
                              D (/ (+ N (* M -306) 5) 10) )
                           (if (> 10 M)
                              (inc 'M 3)
                              (inc 'Y)
                              (dec 'M 9) )
                           (cons (cnt Y)
                              (cons (cnt M)
                                 (cons (cnt D) $Nil) ) ) ) ) ) ) ) ) ) ) )

# (time 'tim) -> (h m s)
# (time 'h 'm ['s]) -> tim | NIL
# (time '(h m [s])) -> tim | NIL
(de _Time (Exe)
   (let X (cdr Exe)
      (cond
         ((atom (eval (car X))X) $Nil)
         ((pair @)
            (let L @
               (tmTime
                  (xCnt Exe (++ L))
                  (xCnt Exe (++ L))
                  (if (pair L)
                     (xCnt Exe (car L))
                     0 ) ) ) )
         (T
            (let N @
               (cond
                  ((pair (shift X))
                     (tmTime
                        (xCnt Exe N)
                        (evCnt Exe X)
                        (if (pair (shift X)) (evCnt Exe X) 0) ) )
                  ((lt0 (setq N (xCnt Exe N))) $Nil)
                  (T
                     (cons (cnt (/ N 3600))
                        (cons (cnt (% (/ N 60) 60))
                           (cons (cnt (% N 60)) $Nil) ) ) ) ) ) ) ) ) )

(load "../../core/gc.l" "../../core/big.l" "big.l" "../../core/sym.l" "sym.l")

(load "../../core/main2.l")

# Comparisons
(local) (equalBig equal compare)

# Evaluation
(local) (undefined evExpr evList)

(de evList (Exe)
   (let Fun (car Exe)
      (cond
         ((num? Fun) Exe)  # Number: Return list
         ((sym? Fun)  # Symbol: Find function
            (loop
               (sigChk Exe)
               (let V (val Fun)  # Get VAL
                  (? (num? V) (subr V Exe Fun))
                  (? (pair V) (evExpr V Exe))
                  (? (== V (val V))
                     (undefined Fun Exe) )
                  (setq Fun V) ) ) )
         (T  # List: Evaluate
            (stkChk Exe)
            (let F (save (evList Fun))  # Save computed function
               (loop
                  (sigChk Exe)
                  (? (num? F) (subr F Exe Fun))
                  (? (pair F) (evExpr F Exe))
                  (let V (val F)
                     (? (== V (val V))
                        (undefined F Exe) )
                     (setq Fun F  F V) ) ) ) ) ) ) )

(load "../../core/io.l" "io.l" "../../core/apply.l" "apply.l"
   "../../core/flow.l" "flow.l" "../../core/subr.l" "subr.l" "fb.l" )

(load "../../core/main3.l")

# Lisp callbacks
(local) cbl

# Main entry points
(local) (init stoplisp serve picolisp evaluate reflect)

(de void init ((i32 . Ac) (i8** . Av))
   (set
      $AV0 (val Av)  # Save command
      $AV (setq Av (ofs Av 1)) )  # and argument vector
   # Check debug mode
   (let P (ofs Av (- Ac 2))
      (unless (strcmp (val P) ($ "+"))
         (set $Dbg $T  P null) ) )
   # Locate home directory
   (let P (val Av)  # First argument
      (when (and P (<> (val P) (char "-")))
         (let Q (strrchr P (char "/"))
            (unless
               (or
                  (=0 Q)
                  (and
                     (== Q (+ P 1))
                     (== (val P) (char ".")) ) )
               (let (N (+ (- Q P) 1)  H (malloc (+ N 1)))
                  (set $PilHome H  $PilLen N)
                  (memcpy H P N)
                  (set (ofs H N) 0) ) ) ) ) )
   (heapAlloc)
   (let P $Nil  # Init internal symbols
      (loop
         (let Nm (val (tail P))
            (when (num? Nm)
               (intern P 0 @ (cdr $Pico) $Nil NO)
               (? (== P $LastSym))
               (when (big? Nm)  # Max 15 chars
                  (setq P (ofs P 2)) ) ) )
         (setq P (ofs P 2)) ) )
   # Initialize globals
   (set
      $OS (mkStr TgOS)
      $CPU (mkStr TgCPU)
      (tail $Db1) DB1  # Name of external root symbol '{1}'
      $Extern (cons $Db1 $Nil) ) )  # External symbol tree root node

(de void stoplisp ()
   (let P (val $Heaps)
      (loop
         (let Q (val (ofs P HEAP))
            (free (i8* P))
            (? (=0 (setq P Q)) ) ) ) )
   (set
      $Heaps 0
      $Avail 0
      $Coroutines null
      $Current null
      $CrtLast null
      $CrtFree null
      $StkSizeT (* 4 STACK)
      $StkSize STACK
      $GcCount CELLS
      $PicoT $Nil
      2 $PicoT $Nil
      $PrivT $Nil
      2 $PrivT $Nil
      $At $Nil
      $At2 $Nil
      $At3 $Nil
      $This $Nil
      $Err $Nil
      $Uni $Nil
      $Bye $Nil
      $Dbg $Nil
      $Reflect $Nil
      $Intern $Pico1
      $Transient $Nil
      2 $Transient $Nil
      $Link 0
      $Bind 0
      $NsLink 0
      $Catch null
      $InFrames null
      $OutFrames null
      $InFile null
      $OutFile null ) )

(de NIL serve ((i32 . Ac) (i8** . Av))
   (init Ac Av)
   (pushOutFile (b8+ (ioFrame T)) (initOutFile 2))  # Standard error
   (pushOutFile
      (set $Stdout (b8+ (ioFrame T)))
      (initOutFile 1) )  # Standard output
   (pushInFile
      (set $Stdin (b8+ (ioFrame T)))
      (initInFile 0 null null) )  # Standard input
   (when (setjmp QuitRst)
      (stoplisp)
      (longjmp SoRst 2) )
   (loadAll 0)
   (set $Ret
      (case (setjmp QuitRst)
         (0 (longjmp SoRst 1))
         (1 (any (strdup ($ "-ERR-"))))
         (2  # 2: evaluate
            (let E
               (save
                  (parse
                     (name (val (tail (mkStr (i8* (val $Ret))))))
                     YES (hex "20") 1 ) )  # Blank, EOF
               (setq E (safe (eval E)))
               (begString (push 4 NIL ZERO NIL NIL NIL))  # [cnt last name link fun ptr]
               (print E)
               (let Nm (name (val (tail (endString))))
                  (any (strdup (bufString Nm (b8 (bufSize Nm))))) ) ) )
         (T  # 3: reflect
            (evExe $Reflect (val $Ret) (val $Ret2)) ) ) )
   (longjmp SoRst 1) )

(de i1 picolisp ((i8* . Stk) (i32 . Siz) (i32 . Ac) (i8** . Av))
   (case (setjmp SoRst)
      (0
         (stack (ofs Stk Siz))
         (set $StkLimit (set $SysStkLimit (ofs Stk (shr Siz 6))))
         (serve Ac Av) )
      (1 YES)
      (T NO) ) )

# Embedded Files
(pico~load (pico~opt))

(end)
