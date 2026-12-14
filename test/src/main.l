# 13dec23 Software Lab. Alexander Burger

### Evaluation ###
(test 2
   (when 1
      ('((N) N) (and 2))
      @ ) )

### alarm ###
(let N 6
   (alarm 1 (inc 'N))
   (test 6 N)
   (wait 2000)
   (test 7 N)
   (alarm 0) )


### sigio ###
(unless (member *OS '("SunOS" "OpenBSD" "Cygwin" "AIX" "HP-UX" "IRIX64"))
   (sigio (setq "SigSock" (port T 0 "SigPort"))
      (setq "SigVal" (udp "SigSock")) )
   (udp "localhost" "SigPort" '(a b c))
   (wait 200)
   (test '(a b c) "SigVal")
   (close "SigSock") )


### kids ###
(test
   (make
      (do 7
         (link (or (fork) (wait 2000) (bye))) ) )
   (flip (kids)) )

### protect ###
(test NIL (pipe (prog (kill *Pid) (pr 7)) (rd)))
(test 7 (pipe (protect (kill *Pid) (pr 7)) (rd)))


### quit ###
(test "Quit" (catch '("Quit") (quit "Quit")))


### byte ###
(test (18 18)
   (let A (adr (81064793292668929))  # cnt 1200000000000012
      (list (byte A) (byte (+ A 7))) ) )

(test "ABC"
   (let P (native "@" "malloc" 'P 8)
      (byte P (char "A"))
      (byte (inc P) (char "B"))
      (byte (+ P 2) (char "C"))
      (byte (+ P 3) 0)
      (prog1
         (native "@" "strdup" 'S P)
         (native "@" "free" NIL P) ) ) )
(test '(7 abc)
   (pipe
      (call *CMD
         "-print (list (buf P 8 (byte P 7) (byte (- P 18446744073709551616))) (adr (- (adr 'abc) 18446744073709551616)))"
         "-bye" )
      (read) ) )
(test (- (** 2 62))
   (buf P 8 (struct P NIL (cons (- (** 2 62)) 8)) (struct P 'N)) )


### adr ###
(let (X (box 7)  L (123))
   (test 7 (val (adr (adr X))))
   (test 123 (car (adr (adr L)))) )

### env ###
(setq *E (env))
(test NIL *E)

(let (A 1 B 2)
   (setq *E (env)) )
(test '((A . 1) (B . 2)) *E)

(let (A 1 B 2)
   (setq *E (env '(A B))) )
(test '((B . 2) (A . 1)) *E)

(let (A 1 B 2)
   (setq *E (env 'X 7 '(A B (C . 3)) 'Y 8)) )
(test '((Y . 8) (C . 3) (B . 2) (A . 1) (X . 7)) *E)


### trail ###
(when trail
   (let
      (F '((A B) (G (inc A) (dec B)))
         G '((X Y) (trail T)) )
      (test '(@X (F 3 4) A 3 B 4 (G (inc A) (dec B)) X 4 Y 3)
         (F 3 4) ) ) )

### up ###
(test 1
   (let N 1
      ((quote (N) (up N)) 2) ) )
(test 7
   (let N 1
      ((quote (N) (up N 7)) 2)
      N ) )


### sys ###
(test "PicoLisp" (sys "TEST" "PicoLisp"))
(test "PicoLisp" (sys "TEST"))


### args next arg rest ####
(test '(T 1 3 (2 3 4))
   (let foo '(@ (list (args) (next) (arg 2) (rest)))
      (foo 1 2 3 4) ) )

(test (7 NIL)
   ((quote @ (list (next) (next))) 7) )


### usec ###
(let U (usec)
   (wait 400)
   (test 4 (*/ (- (usec) U) 100000)) )


### pwd ###
(test *PWD (pwd))


### cd ###
(chdir "/"
   (test "/" (pwd)) )


### info ###
(test '(T . @) (info "@test"))
(test (5 . @)
   (out (tmp "info") (prinl "info"))
   (info (tmp "info")) )
(test 2040
   (call "touch" "-t" "204001011200" (tmp "info"))
   (car (date (cadr (info (tmp "info"))))) )


### file ###
(test (cons (tmp) "file" 1)
   (out (tmp "file") (println '(file)))
   (load (tmp "file")) )


### dir ###
(call "mkdir" "-p" (tmp "dir"))
(out (tmp "dir/.abc"))
(out (tmp "dir/a"))
(out (tmp "dir/b"))
(out (tmp "dir/c"))

(test '("a" "b" "c") (sort (dir (tmp "dir"))))
(test '("." ".." ".abc" "a" "b" "c") (sort (dir (tmp "dir") T)))
(call "mkdir" "-p" (tmp "dots"))
(out (tmp "dots/.abc"))
(test NIL (dir (tmp "dots")))


### cmd ###
(cmd "test")
(test "test" (cmd))


### argv ###
(test '("abc" "123")
   (pipe
      (call *CMD "-prog (println (argv)) (bye)" "abc" 123)
      (read) ) )
(test '("abc" "123")
   (pipe
      (call *CMD "-prog (argv A B) (println (list A B)) (bye)" "abc" 123)
      (read) ) )


### opt ###
(test '("abc" "123")
   (pipe
      (call *CMD "-prog (println (list (opt) (opt))) (bye)" "abc" 123)
      (read) ) )
(test "abc"
   (pipe
      (call *CMD "-de f () (println (opt))" "-f" "abc" "-bye")
      (read) ) )


### date time ###
(use (Dat1 Tim1 Dat2 Tim2 D1 T1 D2 T2)
   (until
      (=
         (setq Dat1 (date)  Tim1 (time T))
         (prog
            (setq
               Dat2 (date T)
               Tim2 (time T)
               D1 (in '(date "+%Y %m %d") (list (read) (read) (read)))
               T1 (in '(date "+%H %M %S") (list (read) (read) (read)))
               D2 (in '(date "-u" "+%Y %m %d") (list (read) (read) (read)))
               T2 (in '(date "-u" "+%H %M %S") (list (read) (read) (read))) )
            (time) ) ) )
   (test Tim1 (time T1))
   (test Tim1 (apply time T1))
   (test Tim2 (time T2))
   (test Dat1 (date D1))
   (test Dat1 (apply date D1))
   (test Dat2 (date D2)) )

(test (2000 7 15) (date 730622))
(test 730622 (date 2000 7 15))
(test 730622 (date (2000 7 15)))
(test NIL (date NIL))

(test (11 17 23) (time 40643))
(test 40643 (time 11 17 23))
(test 40643 (time (11 17 23)))
(test NIL (time NIL))


### heap rt prompt raw errno ###
(test T (and (num? (heap)) T))
(test T (and (num? (heap T)) T))
(test 3 (rt 0 (+ 1 2)))
(test 3 (prompt "> " (+ 1 2)))
(test NIL (raw))
(test T (raw T))
(test NIL (raw NIL))
(test T (and (num? (errno)) T))


### history ctty ###
(test '("abc" "def") (history '("abc" "def")))
(test '("abc" "def") (history))
(test 0 (ctty 0))


### native struct ###
(test 2000 (%@ "sqrtf" -1000 (4000 . -1000)))
(test "ä" (buf P 2 (byte P 195) (byte (inc P) 164) (struct P 'C)))
(test "Bad result spec" (catch '("Bad result spec") (buf P 8 (struct P 'X))))
(test "Bad result spec" (catch '("Bad result spec") (%@ "labs" 'L -7)))
(test (** 2 61) (%@ "llabs" 'N (cons (- (** 2 61)) 'N)))
(test -9223372036854775807 (%@ "strtoll" 'N "-9223372036854775807" 0 10))
(test (if (= 8 long) 4294967297 2147483647)
   (%@ "strtol" (if (= 8 long) 'N 'I) "4294967297" 0 10) )
(let W (if (= 1 (%@ "strtol" 'I "4294967297" 0 10)) 8 4)
   (buf P 8
      (struct P NIL (-1 . 8))
      (struct P NIL (cons 4294967295 W))
      (test 4294967295 (struct P 'P))
      (struct P NIL (-5 . 8))
      (test -5 (struct P 'N)) ) )
(buf P 16
   (struct P NIL (0 . 8) (0 . 8))
   (struct P NIL (4294967295 . P) (1 . P))
   (test (4294967295 1) (struct P '(P P)))
   (struct P NIL (cons (** 2 62) 'N) (-7 . N))
   (test (list (** 2 62) -7) (struct P '(N N))) )
(for F
   '("-prin (native \"@\" \"fabs\" 1 (cons -1180591620717411303424 1))"
      "-prin (native \"@\" \"fabsf\" -1 (cons -1180591620717411303424 -1))" )
   (test (** 2 70) (pipe (call *CMD F "-bye") (read))) )
(test (5 5)
   (pipe
      (call *CMD
         "-let (H (native \"@\" \"dlopen\" 'P 0 1)  F \"llabs\") (native \"@\" F 'N (-5 . N)) (print (list (native \"@\" (- (val F) 18446744073709551616) 'N (-5 . N)) (native (- H 18446744073709551616) \"labs\" 'I -5)))"
         "-bye" )
      (read) ) )


### Stack overflow ###
(test "Stack overflow"
   (pipe
      (call *CMD "-de f () (f)" "-prin (catch '(\"Stack overflow\") (f))" "-bye")
      (line T) ) )
(let (L1 (list NIL)  L2 (list NIL))
   (set L1 L1  L2 L2)
   (test "Stack overflow" (catch '("Stack overflow") (= L1 L2)))
   (test "Stack overflow" (catch '("Stack overflow") (< L1 L2)))
   (test "Stack overflow" (catch '("Stack overflow") (eval L1))) )
(when (= *OS "Linux")
   (test 3
      (in (list "sh" "-c" "ulimit -s 4260880; exec \"$0\" \"$@\"" *CMD "-println (+ 1 2)" "-bye")
         (read) ) ) )


### SIGINT ###
(test NIL
   (pipe
      (call *CMD "-kill *Pid 2" "-wait 200" "-prin 'ok" "-bye")
      (line T) ) )
(test "ok"
   (in
      (list "sh" "-c"
         (pack "printf '(kill *Pid 2)\\n(wait 200)\\n(prinl (quote ok))\\n' | " *CMD) )
      (from "ok") ) )
(test "ok"
   (in
      (list "sh" "-c"
         (pack "printf '(prog (kill *Pid 2) (+ 1 2))\\n(prinl (quote ok))\\n' | " *CMD) )
      (from "ok") ) )


### No memory ###
(when (= *OS "Linux")
   (test "Give up: No memory"
      (pipe
         (call "bash" "-c" "ulimit -d 300000; exec \"$0\" \"$@\" 2>&1" *CMD
            "-let L NIL (loop (push 'L (need 100000)))" )
         (line T) ) ) )


### ctty pty ###
(alarm 30 (quit "pty timeout"))
(test 3
   (pipe
      (call "sh" "-c" "(printf '(+ 1 2)\\t\\n(bye)\\n'; sleep 2) | exec \"$0\" \"$@\" 2>&1" *CMD "-ctty")
      (from "-> ")
      (read) ) )
(alarm 0)


### stack ###
(test T (and (num? (fin (stack))) T))
(let L (co 'tstStack (yield (stack)))
   (test 'tstStack (caar L))
   (test T (and (num? (cdar L)) T))
   (test (fin (stack)) (fin L))
   (test 'tstStack (caar (stack 128)))
   (test 64 (fin (stack 128))) )
(co 'tstStack)
(test T (co T))
(test 64 (stack 64))
(test 64 (stack 64 256))
(test 64 (stack))
(out (tmp "stk.l")
   (mapc println
      '((de tstOver Prg
            (catch '("Stack overflow") (co 'tstStk (run Prg) NIL)) )
         (de tstWait (N)
            (if (=0 N) (wait 0) (tstWait (dec N))) )
         (de tstTell (N)
            (if (=0 N) (tell 'list 1) (tstTell (dec N))) )
         (de tstLim (Tag)
            (struct (+ (* 16 (caar (getl Tag))) 40) 'P) )
         (setq A (pack (need 100000 "a")))
         (println (tstOver (call A)))
         (println (tstOver (call "true" A)))
         (println (tstOver (exec A)))
         (println (tstOver (exec "true" A)))
         (pool `(tmp "stk") (10))
         (println (tstOver (journal `(tmp "stk.jnl"))))
         (pool)
         (println (for N 4000 (T (tstOver (tstWait N)) N)))
         (let P (fork)
            (unless P
               (wait 20000)
               (bye) )
            (println (for N 4000 (T (tstOver (tstTell N)) N)))
            (kill P) )
         (println
            (catch '("Stack overwritten")
               (co 'tstOw (byte (tstLim 'tstOw) 0) 2) ) )
         (co 'tstOw (byte (tstLim 'tstOw) 0) (yield 1)) ) ) )
(let L (in (list "sh" "-c" (pack *CMD " " (tmp "stk.l") " 2>&1")) (make (until (eof) (link (line T)))))
   (test (need 5 "\"Stack overflow\"") (head 5 L))
   (test 2 (cnt format L))
   (test "\"Stack overwritten\"" (get L 8))
   (test T (and (sub? "tstOw -- Stack overwritten" (last L)) T)) )
(alarm 30 (quit "pty timeout"))
(test '("tstOw -- Stack overwritten" "No stack")
   (pipe
      (call "sh" "-c"
         "(printf '(co (quote . tstOw) (byte (struct (+ (* 16 (caar (getl (quote . tstOw)))) 40) (quote . P)) 0) (yield 1))\\n\\n'; sleep 1) | exec \"$0\" \"$@\" 2>&1"
         *CMD "-ctty" )
      (list (from "tstOw -- Stack overwritten") (from "No stack")) ) )
(alarm 0)


### version ###
(test 3 (length (version T)))
(test "Inadequate PicoLisp version"
   (catch '("Inadequate PicoLisp version") (version (999 1 1))) )


### lisp ###
# The bignum branch of 'lisp' stays uncovered: cbFuns code addresses
# carry no tag, and a call through a tagged code pointer faults
(let P (native "@" "malloc" 'P 3)
   (for N 24
      (byte P 3)
      (byte (inc P) 1)
      (byte (+ P 2) 2)
      (native "@" "qsort" NIL P 3 1
         (lisp (intern (pack "tstCb" N)) '((A B) (- (byte A) (byte B)))) )
      (test (1 2 3) (list (byte P) (byte (inc P)) (byte (+ P 2)))) )
   (native "@" "free" NIL P) )
(for N 24
   (lisp (intern (pack "tstCb" N))) )
(when (= *OS "Linux")
   (let P (native "@" "mmap" 'P (hex "A0000000") 4096 3 (hex "100022") -1 0)
      (test (hex "A0000000") P)
      (byte P 3)
      (byte (inc P) 1)
      (byte (+ P 2) 2)
      (native "@" "qsort" NIL P 3 1
         (lisp 'tstCbHigh '((A B) (- (byte A) (byte B)))) )
      (test (1 2 3) (list (byte P) (byte (inc P)) (byte (+ P 2))))
      (native "@" "munmap" 'I P 4096) )
   (lisp 'tstCbHigh) )


### gc ###
(test 4 (gc 4))
(test 0 (gc 0))
(test 300000 (length (need 300000)))


### argument errors ###
(for E
   '(('((1) 1) 2) ('(((1)) 1) (2)) ('(((A . 1)) A) (2)) ('((A . 1) A) 2)
      (argv . 1) (argv 1) )
   (test "Variable expected" (catch '("Variable expected") (eval E))) )
(for E
   '(('((NIL) 1) 2) ('(((NIL)) 1) (2)) ('(((A . T)) A) (2)) ('((A . T) A) 2)
      (argv . T) (argv T) )
   (test "Protected" (catch '("Protected") (eval E))) )
(for E '((native (1) "getpid") (native "@" (1)))
   (test "Bad argument" (catch '("Bad argument") (eval E))) )
(test "Bad result spec" (catch '("Bad result spec") (native "@" "getpid" 'X)))
(test "Number expected" (catch '("Number expected") (struct 'a NIL)))
(test "Small number expected" (catch '("Small number expected") (byte 0 'a)))
(test "List expected" (catch '("List expected") (history 1)))


### struct ###
(buf P 64
   (struct P NIL 1 2 3)
   (test (1 2 3) (struct P '(B . 3)))
   (struct P NIL -7)
   (test 7 (struct P 'U))
   (struct P NIL (-5 . 4))
   (test -5 (struct P 'I))
   (struct P NIL (-5 . 2))
   (test -5 (struct P 'W))
   (struct P NIL (300 . 1) '(NIL . 1))
   (test (44 0) (struct P '(B B)))
   (struct P NIL (100000000000000000000 . 8))
   (test 7766279631452241920 (struct P 'N))
   (test
      (if (= 1 (%@ "strtol" 'I "4294967297" 0 10)) 7766279631452241920 1661992960)
      (struct P 'P) )
   (struct P NIL '("a€😀" . 9))
   (test '("a" "€" "😀") (struct P '(C . 8)))
   (struct P NIL 255)
   (test (char T) (struct P 'C))
   (struct P NIL (1000 500 1500))
   (test (500 1500) (struct P '(1000 . 2)))
   (struct P NIL (-1000 500 1500))
   (test (500 1500) (struct P '(-1000 . 2)))
   (struct P NIL (list 1 (>> -100 1)))
   (test (>> -100 1) (struct P 1))
   (struct P NIL (cons (adr 'abc) 8))
   (test 'abc (struct P 'T)) )
(test '("a" "b" "c") (native "@" "strdup" '(C . 4) "abc"))
(test "A" (native "@" "toupper" 'C 97))
(test 5 (native "@" "abs" 'W -5))
(test 44 (native "@" "abs" 'B 300))
(test 7 (native "@" "abs" 'U -7))
(test -12 (native "@" "atoi" 'I "-12"))
(test -12 (native "@" "atol" 'I "-12"))
(test 12 (native "@" "atol" 'P "12"))
(test 1500 (native "@" "atof" 1000 "1.5"))
(test 2500 (native "@" "strtof" -1000 "2.5" 0))
(test (>> -100 1) (native "@" "atof" 1 "1267650600228229401496703205376"))


### fun? ###
(test 7 (fun? 7))
(test NIL (fun? 100000000000000000000))
(test NIL (fun? (circ 1)))
(test '(X) (fun? '((X) X)))
(test T (fun? '(NIL (1 2))))
(test NIL (fun? (list (intern "~"))))
(test NIL (fun? (list (circ 'a))))
(test NIL (fun? '((X . 1))))
(test NIL (fun? '((X . T))))
(test '(X . Y) (fun? '((X . Y) X)))
(test NIL (fun? '((X 1) X)))
(test NIL (fun? '((X NIL))))
(test NIL (fun? '((T))))
(test NIL (fun? '(((A 1)) A)))
(test NIL (fun? '(((A . 1)) A)))
(test '((A B)) (fun? '(((A B)) A)))
(test NIL (fun? '(NIL (1 2) 3)))
(test NIL (fun? '(NIL (NIL 2))))
(test NIL (fun? '(NIL (T 2))))
(test NIL (fun? '(NIL 3 4)))


### compare equal ###
(test T (< 'a "abcdefghijklmnopqrstuvwxyz" 'zzzzzzzzzzzzzzzzzzzzzzzzzzzzz))
(test T (< (box) 'a))
(test NIL (< 'a (box)))
(let (A (box)  B (box))
   (test T (xor (< A B) (< B A))) )
(test NIL (= 100000000000000000000 -100000000000000000000))
(test T (= (>> -64 1) (>> -64 1)))
(test NIL (= (>> -64 1) 1))
(test T (= "abc" 'abc))
(test T (= "abcdefghijklmnopq" (pack "abcdefghijklmnopq")))
(test NIL (= (box) (box)))
(test NIL (= "a" '{1}))
(test T (= (1 2 . 3) (1 2 . 3)))
(test NIL (= (1 2) (1 2 3)))
(test NIL (= (circ 1 2) (1 2)))
(let L (make (for N 26 (link (pack (head N (chop "abcdefghijklmnopqrstuvwxyz"))))))
   (for X L
      (for Y L
         (test (> (length Y) (length X)) (< X Y)) ) ) )
(test T (> (1 2) (1)))
(test T (< (1 2) (1 . T)))
(test NIL (< (circ 1) (circ 1)))
(test T (< (circ 1) (circ 1 1)))
(test T (> (circ 1 1) (circ 1)))
(test NIL (= -100000000000000000000 100000000000000000000))
(test NIL (= (>> -64 1) (>> -128 1)))
(test NIL (= "abcdefghijklmnopq" "abcdefghijklmnopr"))
(test T (= (circ 1 2) (circ 1 2)))
(test NIL (= (circ 1) (circ 1 1)))
(test NIL (= (circ 1 1) (circ 1)))
(test T (= (cons 0 (circ 1 2)) (cons 0 (circ 1 2))))
(test NIL (= (cons 0 (circ 1 2)) (cons 0 (circ 1 3))))


### uncaught errors and dbg ###
(out (tmp "err.l")
   (prinl "(setq *Err '((prinl \"handled\")))")
   (prinl "(foo 1)") )
(test (sort (list (pack "[" (tmp "err.l") ":2] !? (foo 1)") "foo -- Undefined" "handled"))
   (sort
      (in (list "sh" "-c" (pack *CMD " " (tmp "err.l") " 2>&1"))
         (make (while (line T) (link @))) ) ) )
(out (tmp "dbg.l")
   (prinl "(prinl (= (adr 'abc) (native \"@\" \"dbg\" 'P (7 . N) (cons (adr 'abc) 'N))))")
   (prinl "(bye)") )
(test '("7 abc" "T")
   (sort
      (in (list "sh" "-c" (pack *CMD " " (tmp "dbg.l") " 2>&1"))
         (make (while (line T) (link @))) ) ) )


### signals ###
(off *TstSig)
(let
   (*Sig1 '((setq *TstSig 1))
      *Sig2 '((setq *TstSig 2))
      *Hup '((setq *TstSig 3))
      *Winch '((setq *TstSig 4)) )
   (call "kill" "-USR1" *Pid)
   (wait 100)
   (test 1 *TstSig)
   (call "kill" "-USR2" *Pid)
   (wait 100)
   (test 2 *TstSig)
   (call "kill" "-HUP" *Pid)
   (wait 100)
   (test 3 *TstSig)
   (call "kill" "-WINCH" *Pid)
   (wait 100)
   (test 4 *TstSig)
   (protect
      (call "kill" "-USR1" *Pid)
      (wait 100)
      (test 4 *TstSig) )
   (wait 100)
   (test 1 *TstSig) )
(let *Term '((setq *TstSig 5) T)
   (call "kill" "-TERM" *Pid)
   (wait 100)
   (test 5 *TstSig) )


### gc frames and allocation ###
(let A 0
   (test 0 (gc A))
   (test 0 (gc (+ 0 0) 1)) )
(test 1 (catch 'x (finally (prog) (gc) 1)))
(test 1 (co 'tstGc (gc) (yield 1)))
(co 'tstGc)
(test 1 (val (do 2000000 (box 1))))
(test "ab" (do 2000000 (pack "a" "b")))
(test 1 (co 'tstCoGc (catch 'tstX (yield 1))))
(test NIL (gc))
(test 'tstCoGc (co 'tstCoGc))
(out (tmp "gc.l")
   (mapc println
      '((setq X (** 2 70))
         (pool `(tmp "gcdb") (2 2))
         (println (do 200000 (+ X 1)))
         (println (do 400000 (* X X)))
         (println (and (ext? (for N 80000 (id 2 (inc (% (* N 40503) 65537))))) T))
         (stack 4)
         (for N 100
            (co N (yield)) )
         (println (length (do 1000 (stack))))
         (for N 100
            (co N) )
         (println (do 100000 (prove (goal '((equal (1 2) @X))))))
         (let (L1 (make (for I 100 (link (intern (pack "@V" I)))))  L2 (range 1 100))
            (println (do 4000 (prove (goal (list (list 'equal L1 L2)))) T)) )
         (id 9 50)
         (let L (mapcar '((N) (id 9 N)) (25 75 60 55 70))
            (id 10 40)
            (push 'L (id 10 30) (id 10 45))
            (let S (new 2)
               (put S 'a 1)
               (put S 'b 2) )
            (gc)
            (println (length L)) )
         (bye) ) ) )
(test
   '(1180591620717411303425 1393796574908163946345982392040522594123776 T 101 ((@X 1 2)) T 7)
   (in (list *CMD (pack *PWD "/lib.l") (pack *PWD "/lib/pilog.l") (tmp "gc.l"))
      (make (while (skip) (link (read)))) ) )


### date time ###
(for L '((2024 2 29) (2000 2 29) (2023 1 31))
   (test L (date (date L))) )
(for L '((2023 2 29) (1900 2 29) (2023 13 1) (2023 0 1) (2023 1 0) (2023 4 31) (0 1 1))
   (test NIL (date L)) )
(test NIL (date -1))
(test NIL (date NIL))
(test T (and (num? (date T)) T))
(let Y 2024
   (test (date 2024 2 29) (date Y 2 29)) )
(test (date 2024 2 29) (date (+ 2000 24) 2 29))
(test 45000 (time (12 30)))
(test 45015 (time (12 30 15)))
(test NIL (time (12 60)))
(test NIL (time 12 30 60))
(test NIL (time -1))
(test NIL (time NIL))
(test T (and (num? (time T)) T))
(test (12 30 15) (time (time 12 30 15)))
(let H 12
   (test 45000 (time H 30)) )


### env up trail ###
(test '((B . 2) (A . 1)) (env 'A 1 'B (+ 1 1)))
(let A 1
   (test '((B . 7) (A . 1)) (env '(A (B . 7))))
   (test 1 (cdr (assoc 'A (env)))) )
(let A 1
   (let A 2
      (test 1 (up A))
      (let A 3
         (test 1 (up 2 A)) )
      (up A 7) )
   (test 7 A) )
(test T (and (pair ((quote @ (up)) 1)) T))
(test T (lst? (trail)))
(test T (lst? (let A 1 (trail T))))


### more built-ins ###
(let A 7
   (test 7 (protect 7))
   (test 7 (protect A))
   (test 7 (prompt "x" A))
   (test 7 (prompt "x" 7))
   (test 7 (err "/dev/null" (tty A)))
   (test 7 (rt 0 7))
   (test 7 (rt 0 A)) )
(test T (and (num? (heap)) T))
(test T (and (num? (heap T)) T))
(test T (and (num? (usec T)) T))
(test "7" (sys "PIL_TST_VAR" 7))
(test "7" (sys "PIL_TST_VAR"))
(test NIL ((quote @ (arg 7)) 1 2))
(test 2 ((quote @ (arg 2)) 1 2))
(test (1 2) ((quote @ (rest)) 1 2))
(test (version T) (out "/dev/null" (version 0)))
(test (version T) (out "/dev/null" (version)))
(test "tstQuit" (catch '("tstQuit") (quit "tstQuit" 7)))
(test "tstQuit" (catch '("tstQuit") (quit "tstQuit" (list 1))))
(test "[DLL]" (catch '("[DLL]") (native "/nonexistent.so" "f")))
(buf P 8
   (struct P NIL '("ab" . 3))
   (test "ab" (struct P 'S))
   (let S 'B
      (test 97 (struct P S)) ) )
(test T (call *CMD "-ctty \"/dev/null\"" "-bye"))
(test 'b
   (pipe
      (call *CMD "-prin (if (ctty \"/nonexistent/tty\") 'a 'b)" "-bye")
      (read) ) )
(out (tmp "argv.l")
   (prinl "(println (argv))")
   (prinl "(argv A B . C)")
   (prinl "(println A B C)")
   (prinl "(argv A B C D E)")
   (prinl "(println (list D E))")
   (prinl "(bye)") )
(test '(("a" "b" "c") "a" "b" ("c") (NIL NIL))
   (in (list *CMD (tmp "argv.l") "-" "a" "b" "c")
      (make (while (read) (link @))) ) )
(out (tmp "argv2.l")
   (prinl "(println (list (argv) (argv . L) L))")
   (prinl "(bye)") )
(test '(NIL NIL NIL)
   (in (list *CMD (tmp "argv2.l")) (read)) )
(let (A 7  F T)
   (test 7 (prompt "x" (+ 1 2) 7))
   (test 7 (prompt "x" (+ 1 2) A))
   (test 7 (rt 0 (+ 1 2) 7))
   (test 7 (rt 0 (+ 1 2) A))
   (test T (and (num? (heap F)) T))
   (test T (and (num? (heap (= 1 1))) T))
   (test T (and (num? (usec F)) T))
   (test T (and (num? (usec (= 1 1))) T))
   (test T (and (trail F) T))
   (test T (and (trail (= 1 1)) T))
   (test '((A . 7)) (env 'A 7))
   (test '((A . T)) (env 'A F)) )
(test 1 ((if T 'car 'cdr) (1 2)))
(test "Undefined" (catch '("Undefined") ((if T 'tstUndefFn) 1)))
(test '(NIL NIL 7) ((quote ((A B . C)) (list A B C)) 7))
(test 7 ((quote @ (+ 1 2) 7)))
(test 7 ((quote @ (+ 1 2) 7) 1))
(let A 7
   (test 7 ((quote @ (+ 1 2) A)))
   (test 7 ((quote @ (+ 1 2) A) 1)) )
(test NIL (catch 'tstX (gc)))
(test T (and (out "/dev/null" (prove (goal '((equal 3 3))) '(equal))) T))
(test T (and (out "/dev/null" (prove (goal '((equal 3 3))) (list 'equal))) T))
(test 'abc (native "@" "memcpy" T (adr 'abc) (adr 'abc) 0))
(test "Bad ffi" (catch '("Bad ffi") (native "@" "tstNoSuchFunction" 'I)))
(test "A" (native "@" "toupper" 'C 97))
(test -7 (native "@" "atoi" 'W "-7"))
(test '("a" "b") (native "@" "strdup" '(C . 4) "ab"))
(test (97 98 0) (native "@" "strdup" '(B B B) "ab"))
(test '("a") (native "@" "strdup" '(C C C) "a"))
(test NIL (native "@" "strdup" '(C . 2) ""))
(test 1000000015047466219876688855040 (native "@" "strtof" -1 "1e30" 0))
(test -1000000015047466219876688855040 (native "@" "strtof" -1 "-1e30" 0))
(let L (if (= *OS "Darwin") "/usr/lib/libSystem.B.dylib" "libc.so.6")
   (test 7 (native L "abs" 'I -7)) )
(buf P 8
   (struct P NIL (-7 . 2))
   (test -7 (struct P 'W))
   (struct P NIL (-7 . 4))
   (test -7 (struct P 'I))
   (struct P NIL (cons (native "@" "strdup" 'P "ab") 8))
   (test '("ab") (struct P '(S))) )
(test '("7" "-> (\"pp\")" "-> 3")
   (in (list "sh" "-c" (pack "printf '(+ 1 2) 7 T (prinl 7) # c\\n(setq *Prompt (list \"pp\"))\\n(+ 1 2)\\n(bye)\\n' | " *CMD))
      (make (while (line T) (link @))) ) )
(test '("alive" "t")
   (sort
      (in (list *CMD "-setq *Term '((prinl \"t\") T)" "-kill *Pid 15" "-prinl \"alive\"" "-bye")
         (make (while (line T) (link @))) ) ) )
(test '("alive" "t")
   (sort
      (in (list *CMD "-setq *Term '((prinl \"t\") 7)" "-kill *Pid 15" "-prinl \"alive\"" "-bye")
         (make (while (line T) (link @))) ) ) )
(test T (call *CMD "-unless (fork) (wait 4000) (bye)" "-kill *Pid 15" "-wait 60000" "-bye 1"))
(test '("alive" "t")
   (sort
      (in (list *CMD "-setq *Term '((prinl \"t\") (= 1 1))" "-kill *Pid 15" "-prinl \"alive\"" "-bye")
         (make (while (line T) (link @))) ) ) )
(test 1 (in (list *CMD "-setq *Bye '(7 (prinl 1))" "-bye") (read)))
(test 1792 (prog (call *CMD "-bye 7") @@))
(test 1792 (prog (call *CMD "-bye (+ 3 4)") @@))


### arguments as numbers, symbols and expressions, rest ###
(let (A 7  B NIL  L (1 2))
   (test T (and (num? (heap 7)) T))
   (test T (and (num? (usec 7)) T))
   (test 7 (raw 7))
   (test NIL (raw (= 1 2)))
   (test T (and (trail 7) T))
   (test '((7)) (env 7))
   (test "tstQuit" (catch '("tstQuit") (quit "tstQuit" A)))
   (test T (and (dir "." 7) T))
   (test T (and (dir "." (= 1 1)) T))
   (test T (and (info "." 7) T))
   (test T (and (info "." (= 1 1)) T))
   (test 7 (%@ (car '("llabs")) 'N (-7 . N)))
   (buf P 8
      (let D (7 . 8)
         (test 7 (struct P 'N D)) ) )
   (test 0 (ctty (+ 0 0)))
   (test L (history L))
   (let A 1
      (test 7 (let A 2 (up A 7)))
      (test 7 A)
      (test NIL (let A 2 (up A B)))
      (test NIL A)
      (test 3 (let A 2 (up A (+ 1 2))))
      (test 3 A) ) )


### signal loops, native values, callbacks and the top level ###
(let (N 0  *Sig1 '(7 (inc 'N))  *Sig2 '((inc 'N 10)))
   (protect
      (call "kill" "-USR1" *Pid)
      (call "kill" "-USR2" *Pid) )
   (test 11 N)
   (test (1 2) ((prog (kill *Pid (if (= *OS "Linux") 10 30)) list) 1 2))
   (test 12 N) )
(test "Undefined" (catch '("Undefined") ((prog 'tstUndef1) 1)))
(test -1 ((prog 'ext:FD) -1))
(test "Undefined" (catch '("Undefined") ((intern "/nonexistent/tst:fun"))))
(test NIL ((quote @ (arg 0)) 1))
(test 7 (%@ "labs" 'I -7))
(test 7 (%@ `"labs" 'I -7))
(test 7 (%@ (+ 18446744073709551616 "labs") 'I -7))
(test 7 (native 0 "llabs" 'N (-7 . N)))
(test 7 (native 18446744073709551616 "llabs" 'N (-7 . N)))
(test 7 (native "@" `"llabs" 'N (-7 . N)))
(when (= 1 (%@ "strtol" 'I "4294967297" 0 10))
   (test 18446744073709551615 (%@ "strtoull" 'P "18446744073709551615" 0 10)) )
(test "A" (%@ "llabs" 'C (65 . N)))
(test NIL (struct 7 NIL))
(buf P 8
   (byte (+ 18446744073709551616 P) -7)
   (test 249 (byte P)) )
(test 'tstAdr (adr `(adr 'tstAdr)))
(test 'tstAdr (adr (+ 18446744073709551616 (adr 'tstAdr))))
(test "Too many callbacks"
   (catch '("Too many callbacks")
      (for N 99
         (lisp (intern (pack "tstCb" N)) 7) ) ) )
(for N 99
   (lisp (intern (pack "tstCb" N)) NIL) )
(let S (intern "tstSysProp")
   (put S 'a 1)
   (test NIL (sys S)) )
(test "x" (catch '("x") (ctl (tmp "quit.ctl") (err (tmp "quit.err") (quit "x")))))
(out (tmp "quit.l")
   (println
      (list 'err (tmp "quit.err")
         '(out 2 (prinl "y"))
         (list 'ctl (tmp "quit.ctl") '(quit)) ) ) )
(test 0 (prog (call "sh" "-c" "exec \"$0\" \"$@\" </dev/null 2>/dev/null" *CMD (tmp "quit.l")) @@))
(test "y" (in (tmp "quit.err") (line T)))
(test NIL (in (list *CMD "-println (time T)" "-bye") (read)))
(test (list "Undefined" (pack *PWD "/lib.l"))
   (in
      (list *CMD (pack *PWD "/lib.l")
         "-println (catch '(\"Undefined\") (tstLib:fun)) (path \"@lib.l\")"
         "-bye" )
      (make (while (skip) (link (read)))) ) )
(test '("usr1" "term")
   (in
      (list *CMD
         "-setq *Sig1 '((prinl \"usr1\") (flush)) *Term '((prinl \"term\") (flush) (bye))"
         "-unless (setq P (fork)) (wait 4000) (bye)"
         "-ctty P"
         "-call \"kill\" \"-USR1\" *Pid"
         "-kill *Pid 2"
         "-do 400 (T (not (kill P 0))) (wait 10)"
         "-bye" )
      (make (while (line T) (link @))) ) )
(test (1 2)
   (in
      (list "sh" "-c" "exec \"$0\" \"$@\" </dev/null" *CMD
         "-setq *TStp1 '((prinl 1)) *TStp2 '((prinl 2))"
         "-call \"kill\" \"-TSTP\" *Pid"
         "-bye" )
      (make (while (skip) (link (read)))) ) )
(test 64
   (in
      (list *CMD
         "-let A (native \"@\" \"calloc\" 'P 1 256) (putl 'tstCo (list (cons (/ A 16) 0))) (catch '(\"Coroutine not found\") (co 'tstCo (yield))) (putl 'tstCo NIL) (println (stack 64))"
         "-bye" )
      (read) ) )
(test T (bool (dir)))
(test NIL (sys "" "x"))
(when (= *OS "Linux")
   (let D (tmp "gone")
      (test '(ok NIL NIL)
         (in
            (list "sh" "-c" (pack "mkdir " D " && cd " D " && rmdir " D " && exec \"$0\" \"$@\" 2>&1")
               (pack *PWD "/" *CMD) "-println 'ok (pwd) (cd \"/\")" "-bye" )
            (list (read) (read) (read)) ) ) ) )
(test NIL (cd "/nonexistent"))
(test "Can't fork"
   (pipe
      (if (= *OS "Linux")
         (call *CMD
            "-call \"prlimit\" \"--nproc=1\" \"--pid\" (pack *Pid)"
            "-prin (catch '(\"Can't fork\") (ctty))"
            "-bye" )
         (call "bash" "-c" "ulimit -u 1; exec \"$0\" \"$@\" 2>&1" *CMD
            "-prin (catch '(\"Can't fork\") (ctty))" "-bye" ) )
      (line T) ) )
(test NIL (in (list *CMD "-close 0" "-println (read)" "-bye") (read)))
(test 0
   (prog
      (call "sh" "-c" "ulimit -t 5; exec \"$0\" \"$@\"" *CMD
         "-call \"sh\" \"-c\" (pack \"(sleep 0.3; kill -TERM \" *Pid \") &\")"
         "-native \"@\" \"sig\" NIL 13"
         "-+ 1 2"
         "-bye 7" )
      @@ ) )
(let S "abc"
   (put S 'a 1)
   (buf P 4
      (struct P NIL (cons S 4))
      (test '("a" "b" "c") (struct P '(C . 3))) ) )
(buf P 4
   (struct P NIL (-1 . 4))
   (struct P NIL '((1) . 4))
   (test -1 (struct P 'I)) )
(buf P 2
   (struct P NIL (7 . 2))
   (test 7 (struct P 'W)) )
(buf P 8
   (struct P NIL (0 . 8))
   (test NIL (struct P '(C . 4))) )
(buf P 4
   (struct P NIL (65 . 1) (0 . 1))
   (test '("A") (struct P '(C C C))) )
(buf P 8
   (struct P NIL '(1 10000000000000000000000000000000000000000))
   (test 10000000000000000303786028427003666890752 (struct P 1))
   (struct P NIL '(100 -25))
   (test 0 (struct P 1))
   (struct P NIL '(-1 1000000000000000000000000000000))
   (test 1000000015047466219876688855040 (struct P -1))
   (struct P NIL '(-100 -25))
   (test 0 (struct P -1)) )
(test NIL (%@ "abs" 'C 0))
(test NIL (env NIL))
(test NIL (up 0))
(test NIL (up 1000))
(test '(NIL NIL)
   (in (list *CMD "-println (history)" "-history NIL" "-println (history)" "-bye")
      (list (read) (read)) ) )
(test T (bool (version (1))))
(test "Inadequate PicoLisp version"
   (catch '("Inadequate PicoLisp version") (version (999))) )
(test NIL (in (list *CMD "-println (opt) (bye)" "-") (read)))
(test "-x" (in (list *CMD "-println (opt) (bye)" "-x") (read)))
(test '("b" "c") (in (list *CMD "-println (argv A . B) (bye)" "a" "b" "c") (read)))
(out (tmp "file.l") (prinl "(println (file))"))
(test '(NIL "file.l" . 1)
   (in (list "sh" "-c" (pack "cd " (tmp) " && exec \"$0\" \"$@\"") (pack *PWD "/" *CMD) "file.l" "-bye")
      (read) ) )
(test NIL (in (list *CMD "-println (file)" "-bye") (read)))
(test NIL (dir "/nonexistent"))
(when (and (= *OS "Linux") (= 1 (%@ "strtol" 'I "4294967297" 0 10)))
   (let F "/dev/shm/tstBigInfo"
      (out F)
      (%@ "truncate" 'I F (** 2 60))
      (test (** 2 60) (car (info F)))
      (%@ "unlink" 'I F) ) )


### Crashes by design: unchecked arguments ###
(de tstCrash (Exp)
   (call *CMD (pack "-" Exp) "-bye")
   (bool (gt0 (& @@ 127))) )
(test T (tstCrash "intern \"tstX\" 7"))
(test T (tstCrash "rank 2 7"))


### shared library ###
(when (and (= *OS "Linux") (= *CPU (in '("uname" "-m") (line T))))
   (call "make" "-s" "-C" (path "@src") "../lib/picolisp.so")
   (call "sh" "-c" "exec ${CC:-cc} -o \"$0\" \"$@\"" (tmp "soTest") (path "@soTest.c") (path "@lib/picolisp.so") (path "@lib/ext.so") (path "@lib/ht.so"))
   (de tstSo (Exp)
      (in (list "sh" "-c" (pack "cd '" (path "@.") "' &&LD_LIBRARY_PATH=lib exec \"$0\" \"$@\" </dev/null") (tmp "soTest") Exp)
         (line T) ) )
   (test "-> 3" (tstSo "(+ 1 2)"))
   (test "-> NIL"
      (tstSo
         (pack "(let F " (in (if (= 8 long) "@src/base.so.ll" "@src/base32.so.ll") (from "@$JumpTab = global [") (read)) " (F))") ) ) )
