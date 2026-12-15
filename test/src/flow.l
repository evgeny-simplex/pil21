# 09feb25 Software Lab. Alexander Burger

### quote ###
(test (1 2 3) (quote 1 2 3))


### as ###
(test NIL (as (= 3 4) A B C))
(test '(A B C) (as (= 3 3) A B C))


### lit ###
(test 123 (lit 123))
(test NIL (lit NIL))
(test T (lit T))
(test (1) (lit '(1)))
(test ''"abc" (lit "abc"))
(test ''a (lit 'a))
(test (1 2 3) (lit '(1 2 3)))
(test ''(a b c) (lit '(a b c)))


### eval ###
(test 6 (eval (list '+ 1 2 3)))
(let (X 'Y  Y 7)
   (test 7 (eval X)) )
(when 3
   ((quote (N)
         (when 2
            (test 1 N)
            (test 2 (eval '@ 1))
            (test 3 (eval '@ 2)) ) )
      1 ) )


### run ###
(test 6 (run (list (list '+ 1 2 3))))
(test 5
   (when 2
      ((quote (N)
            (and 1 (run '((+ N @)) 1)) )
         3 ) ) )


### def ###
(test '"a"
   (def '"a" '((X Y) (* X (+ X Y)))) )
(test '((X Y) (* X (+ X Y)))
   "a" )


### de ###
(test '"b"
   (de "b" (X Y) (* X (+ X Y))) )
(test '((X Y) (* X (+ X Y)))
   "b" )


### dm ###
(off "+Cls" "+A")
(class "+Cls" "+A")

(test '"foo>"
   (dm "foo>" (X Y)
      (* X (+ X Y)) ) )
(test '"foo>"
   (dm ("foo>" . "+Cls") (X Y)
      (* X (+ X Y)) ) )
(test '(("foo>" (X Y) (* X (+ X Y))) "+A")
   "+Cls" )


### box ###
(let X (box '(A B C))
   (test X (box? X))
   (test '(A B C) (val X)) )


### new type isa method meth send try ###
(let X (new '("+Cls"))
   (test X (box? X))
   (test 21 ("foo>" X 3 4))
   (test '("+Cls") (type X))
   (test X (isa '"+Cls" X))
   (test NIL (isa '(A B C) X))
   (test '((X Y) (* X (+ X Y)))
      (method '"foo>" X) )
   (test meth "foo>")
   (test 21 (send '"foo>" X 3 4))
   (test NIL (try '"bar>" X))
   (test 21 (try '"foo>" X 3 4)) )


### super ###
(off "+Sub")
(class "+Sub" "+Cls")

(dm ("foo>" . "+Sub") (X Y)
   (super X Y) )
(let X (new '("+Sub"))
   (test 21 ("foo>" X 3 4)) )


### super ###
(off "+Pref")
(class "+Pref")

(dm ("foo>" . "+Pref") (X Y)
   (extra X Y) )
(let X (new '("+Pref" "+Sub"))
   (test 21 ("foo>" X 3 4)) )


### with ###
(let X (box)
   (put X 'a 1)
   (put X 'b 2)
   (test (1 2)
      (with X (list (: a) (: b))) ) )


### bind ###
(let X 123
   (test "Hello"
      (bind 'X
         (setq X "Hello")
         X ) )
   (test (3 4 12)
      (bind '((X . 3) (Y . 4))
         (list X Y (* X Y)) ) ) )


### job ###
(off "tst")

(de "tst" ()
   (job '((A . 0) (B . 0))
      (cons (inc 'A) (inc 'B 2)) ) )

(test (1 . 2) ("tst"))
(test (2 . 4) ("tst"))
(test (3 . 6) ("tst"))


### let let? use ###
(let N 1
   (test NIL (let? N NIL N))
   (test 7 (let? N 7 N))
   (use N
      (setq N 2)
      (let N 3
         (test 3 N) )
      (test 2 N) )
   (test 1 N) )
(let N 1
   (use (N)
      (setq N 2)
      (let (N 3)
         (test 3 N) )
      (test 2 N) )
   (test 1 N) )

(test (1 2 (3) 4)
   (let (A 1  (B . C) (2 3)  D 4)
      (list A B C D) ) )
(test (1 (2 3) 4 (7 8 9))
   (let (((A . B) (C) . D) '((1 2 3) (4 5 6) 7 8 9))
      (list A B C D) ) )
(test (1 8)
   (let (((A . NIL) NIL NIL D) '((1 2 3) (4 5 6) 7 8 9))
      (list A D) ) )
(for E
   '((let ((A (B . T)) (1 2)) A)
      (let ((A T) (1 2)) A)
      (let ((A 7) (1 2)) A) )
   (let S (sym E)
      (test T (bool (catch '("Protected" "Variable expected") (eval E))))
      (test S (sym E)) ) )

### and ###
(test 7 (and T 123 7))
(test NIL (and NIL 123))


### or ###
(test NIL (or NIL))
(test 7 (or NIL 7 123))


### nand ###
(test NIL (nand T 123 7))
(test T (nand NIL 123))


### nor ###
(test T (nor NIL))
(test NIL (nor NIL 7 123))


### xor ###
(test T (xor T NIL))
(test T (xor NIL T))
(test NIL (xor NIL NIL))
(test NIL (xor T T))


### bool ###
(test T (bool 'a))
(test T (bool 123))
(test NIL (bool NIL))


### not ###
(test T (not NIL))
(test NIL (not T))
(test NIL (not 'a))


### nil ###
(test NIL (nil (+ 1 2 3)))


### t ###
(test T (t (+ 1 2 3)))


### prog ###
(let N 7
   (test 3
      (prog (dec 'N) (dec 'N) (dec 'N) (dec 'N) N) ) )


### prog1 prog2 ###
(test 1 (prog1 1 2 3))
(test 2 (prog2 1 2 3))


### if ###
(test 1 (if (= 3 3) 1 2))
(test 2 (if (= 3 4) 1 2))


### ifn ###
(test 2 (ifn (= 3 3) 1 2))
(test 1 (ifn (= 3 4) 1 2))


### if2 ###
(test 'both
   (if2 T T 'both 'first 'second 'none) )
(test 'first
   (if2 T NIL 'both 'first 'second 'none) )
(test 'second
   (if2 NIL T 'both 'first 'second 'none) )
(test 'none
   (if2 NIL NIL 'both 'first 'second 'none) )
(test 4 (if2 3 4 @))
(test 7 (and 7 (if2 @ @ @)))
(test 7 (and 7 (if2 @ NIL 1 @)))
(test 7 (and 7 (if2 NIL @ 1 2 @)))


### if@@ ###
(test (1 3 . 4)
   (if@@ (inc (setq @@ 3))
      (cons 1 @@ @)
      (cons 2 @@ @) ) )
(test (2 NIL)
   (if@@ (off @@)
      (cons 1 @@ @)
      (cons 2 @@ @) ) )

### when ###
(test 7 (when (= 3 3) 7))
(test NIL (when (= 3 4) 7))


### unless ###
(test NIL (unless (= 3 3) 7))
(test 7 (unless (= 3 4) 7))


### cond ###
(test 1 (cond ((= 3 3) 1) (T 2)))
(test 2 (cond ((= 3 4) 1) (T 2)))


### nond ###
(test 2 (nond ((= 3 3) 1) (NIL 2)))
(test 1 (nond ((= 3 4) 1) (NIL 2)))
(test (1 . a)
   (nond ((num? 'a) (cons 1 'a)) (NIL (cons 2 @))) )
(test (2 . 7)
   (nond ((num? 7) (cons 1 7)) (NIL (cons 2 @))) )


### case ###
(test 1 (case 'a (a 1) ((b c) 2) (T 3)))
(test 2 (case 'b (a 1) ((b c) 2) (T 3)))
(test 2 (case '"b" (a 1) ((b c) 2) (T 3)))
(test 2 (case 'c (a 1) ((b c) 2) (T 3)))
(test 2 (case "c" (a 1) ((b c) 2) (T 3)))
(test 3 (case 'd (a 1) ((b c) 2) (T 3)))

(test 3 (casq 'a ("a" 1) (("b" "c") 2) (T 3)))
(test 3 (casq 'b ("a" 1) (("b" "c") 2) (T 3)))
(test 2 (casq '"b" ("a" 1) (("b" "c") 2) (T 3)))
(test 2 (casq '"c" ("a" 1) (("b" "c") 2) (T 3)))
(test 3 (casq 'b (a 1) ("b" 2) ((a b c) 3) (c 4)))


### state ###
(off "tst")

(de "tst" ()
   (job '((Cnt . 4))
      (state '(start)
         (start 'run
            (link 'start) )
         (run (and (gt0 (dec 'Cnt)) 'run)
            (link 'run) )
         (run 'stop
            (link 'run) )
         (stop 'start
            (setq Cnt 4)
            (link 'stop) ) ) ) )

(test '(start run run run run stop  start run run run run stop)
   (make (do 12 ("tst"))) )
(test '(start run run)
   (make (do 3 ("tst"))) )


### while ###
(test (1 2 3 4 5 6 7)
   (make
      (let N 0
         (while (>= 7 (inc 'N))
            (link N) ) ) ) )


### until ###
(test (1 2 3 4 5 6 7)
   (make
      (let N 0
         (until (> (inc 'N) 7)
            (link N) ) ) ) )


### loop ###
(test (1 2 3 4 5 6 7)
   (make
      (let N 1
         (loop
            (link N)
            (T (> (inc 'N) 7)) ) ) ) )
(test (1 2 3 4 5 6 7)
   (make
      (let N 1
         (loop
            (link N)
            (NIL (>= 7 (inc 'N))) ) ) ) )

(test
   '(a . 3)
   (loop (T NIL (cons @ 1)) (NIL 'a (cons @ 2)) (NIL NIL (cons @ 3))) )


### do ###
(test (1 2 3 4 5 6 7)
   (make
      (let N 0
         (do 7
            (link (inc 'N)) ) ) ) )
(test (1 2 3 4 5 6 7)
   (make
      (let N 1
         (do T
            (link N)
            (T (> (inc 'N) 7)) ) ) ) )


### at ###
(test (1 2 3 - 4 5 6 - 7 8 9 -)
   (make
      (let N 0
         (do 9
            (link (inc 'N))
            (at (0 . 3) (link '-)) ) ) ) )


### for ###
(test (1 2 3 4 5 6 7)
   (make
      (for N (1 2 3 4 5 6 7)
         (link N) ) ) )
(test (1 2 3 4 5 6 7)
   (make
      (for (N . X) '(a b c d e f g)
         (link N) ) ) )
(test (1 2 3 4 5 6 7)
   (make
      (for N 7
         (link N) ) ) )
(test (1 2 3 4 5 6 7)
   (make
      (for (N 1 (>= 7 N) (inc N))
         (link N) ) ) )
(test (1 2 3 4 5 6 7)
   (make
      (for ((N . X) 7 (gt0 X) (dec X))
         (link N) ) ) )
(test (1 2 3 4 5 6 7)
   (make
      (for (N 1 T)
         (link N)
         (T (> (inc 'N) 7)) ) ) )


### tco tc ###
(test (8 7 6 5 4 3 2 1 OK)
   (make
      (let N 8
         (tco (N)
            (if (=0 N)
               (link 'OK)
               (link N)
               (tc (dec N)) ) ) ) ) )

(use Idx
   (balance 'Idx (range 1 7))
   (test (4 2 1 3 6 5 7)
      (make
         (recur (Idx)
            (tco (Idx)
               (when Idx
                  (link (car Idx))
                  (recurse (cadr Idx))
                  (tc (cddr Idx)) ) ) ) ) ) )


### catch throw ###
(test NIL (catch NIL (throw)))
(test 'b (catch 'a 'b))
(test NIL @@)
(test 'b (catch 'a (throw 'a 'b)))
(test T @@)
(test 123 (catch T (throw 'a 123)))
(test "Undefined"
   (catch '("Undefined") (mist)) )
(test T @@)
(test "No such file"
   (catch '("No such file")
      (in "doesntExist" (foo)) ) )
(test 6
   (casq
      (catch '("No such file" "Undefined" "expected")
         (+ 1 2 3) )
      ("No such file" (shouldNotComeHere))
      ("Undefined" (shouldNotComeHere))
      ("expected" (shouldNotComeHere))
      (T @) ) )


### finally ###
(test 'B
   (let X 'A
      (catch NIL
         (finally (setq X 'B)
            (setq X 'C)
            (throw)
            (setq X 'D) ) )
      X ) )


### co yield ###
(test (1 2 3 (1 2 3))
   (make
      (do 4
         (link
            (co "co123"
               (make
                  (yield (link 1))
                  (yield (link 2))
                  (yield (link 3)) ) ) ) ) ) )
(out (tmp "coErr.l")
   (prinl "(co 'tstCoErr (err \"/dev/null\" (yield 1)))")
   (prinl "(co 'tstCoErr)")
   (prinl "(out 2 (prinl \"restored\"))")
   (prinl "(bye)") )
(test "restored"
   (in (list "sh" "-c" (pack *CMD " " (tmp "coErr.l") " 2>&1"))
      (line T) ) )
(out (tmp "coOrg.l")
   (println '(println (co 'tstF (co 'tstE (yield 1) 3) 5)))
   (println '(println (catch '("Coroutine not found") (yield 2 'tstE))))
   (println '(bye)) )
(test (5 "Coroutine not found")
   (in (list *CMD (tmp "coOrg.l"))
      (list (read) (read)) ) )
(out (tmp "coStop.l")
   (println '(co 'tstC (out "/dev/null" (err "/dev/null" (co 'tstA (yield 1 T))))))
   (println '(co 'tstC))
   (println '(out 2 (prinl "restored")))
   (println '(println 'next))
   (println '(bye)) )
(test '("restored" next)
   (in (list "sh" "-c" (pack *CMD " " (tmp "coStop.l") " 2>&1"))
      (list (line T) (read)) ) )
(out (tmp "coErr2.l")
   (println '(co 'tstC (err "/dev/null" (err "/dev/null" (co 'tstA (yield 1 T))))))
   (println '(co 'tstC))
   (println '(co 'tstD (err "/dev/null" (err "/dev/null" (yield 2)))))
   (println '(co 'tstD))
   (println '(out 2 (prinl "restored")))
   (println '(bye)) )
(test "restored"
   (in (list "sh" "-c" (pack *CMD " " (tmp "coErr2.l") " 2>&1"))
      (line T) ) )
(out (tmp "coTwice.l")
   (println
      '(println
         (catch '("Coroutine not found")
            (co 'tstF (co 'tstE (co 'tstG (yield 1 T) 2) 3) 4)
            (yield 5 'tstF)
            (yield 6 'tstG) ) ) )
   (println '(co 'tstA (yield) 'a))
   (println '(co 'tstB (yield) 'b))
   (println '(println (co 'tstA T) (co 'tstB T)))
   (println '(bye)) )
(test '("Coroutine not found" a b)
   (in (list *CMD (tmp "coTwice.l"))
      (list (read) (read) (read)) ) )
(out (tmp "coCatch.l")
   (println
      '(co 'tstY
         (in "/dev/null"
            (co 'tstC
               (println (catch 'x (yield 1) (throw 'x 7)))
               (yield 8)
               9 ) )
         2 ) )
   (println '(println (co 'tstC T)))
   (println '(println (co 'tstC T)))
   (println '(println 'next))
   (println '(bye)) )
(test (7 8 9 next)
   (in (list *CMD (tmp "coCatch.l"))
      (list (read) (read) (read) (read)) ) )
(let N (let F (open "/dev/null") (close F) F)
   (co 'tstL (ctl (tmp "ctl") (in (tmp "ctl") (ctl NIL (yield 1)))))
   (co 'tstL)
   (test N (let F (open "/dev/null") (close F) F)) )
(out (tmp "lk"))
(test 0
   (in (tmp "lk")
      (co 'tstLk (ctl NIL (yield 1)))
      (co 'tstLk)
      (in
         (list *CMD
            (pack "-in \"" (tmp "lk") "\" (println (%@ \"getLock\" 'I (fd) (0 . N) (0 . N)))")
            "-bye" )
         (read) ) ) )
(out (tmp "nsA.l")
   (println '(co 'tstN (yield) (symbols T 'tstNs 'pico)))
   (println '(co 'tstM (catch 'x (yield) (throw 'x)) (symbols T 'tstMs 'pico))) )
(for X '((tstN tstNs pico) (tstM tstMs pico))
   (out (tmp "nsB.l") (println (list 'co (lit (car X)) T)))
   (test (cdr X)
      (in (list *CMD (pack "-load \"" (tmp "nsA.l") "\"") (tmp "nsB.l") "-println (symbols)" "-bye")
         (read) ) ) )


### exec ###
(test
   (123 abc)
   (pipe (exec 'echo 123 "abc")
      (list (read) (read)) ) )

### call ###
(test T (call "test" "-d" (path "@test")))
(test NIL (call "test" "-f" (path "@test")))


### stack buffers ###
(test "Stack overflow"
   (in
      (list "sh" "-c" "ulimit -s 8192; exec \"$0\" \"$@\"" *CMD
         "-println (catch '(\"Stack overflow\") (buf B 10000000 1))"
         "-bye" )
      (read) ) )
(test "Stack overflow"
   (in
      (list "sh" "-c" "ulimit -s 8192; exec \"$0\" \"$@\"" *CMD
         "-println (catch '(\"Stack overflow\") (buf B 4000000000 1))"
         "-bye" )
      (read) ) )
(out (tmp "bufs.l")
   (println
      '(de tstBufs (F)
         (co 'tstBufs
            (mapcar
               '((L) (catch '("Stack overflow") (eval (cons F L))))
               (list
                  (need 10000 "x")
                  (list (pack (need 100000 "x")))
                  (cons "/nonexistent" (need 300 (pack (need 32768 "x")))) ) ) ) ) ) )
(for F '(call exec '(L (in L)) '(L (out L)))
   (test '("Stack overflow" "Stack overflow" "Stack overflow")
      (in (list *CMD (tmp "bufs.l") (pack "-println (tstBufs '" (sym F) ")") "-bye")
         (read) ) ) )
(out (tmp "bufs2.l")
   (println
      '(println
         (co 'tstBufs2
            (mapcar
               '((E) (catch '("Stack overflow") (eval E)))
               (list
                  (list 'path (pack (need 100000 "x")))
                  (list 'format (>> -1000000 1))
                  (list 'native "@" "strlen" ''N (pack (need 100000 "x")))
                  (list 'native "@" "memset" NIL ''(NIL (100000)) 0 0)
                  (list 'pool `(tmp "blk") (10)) ) ) ) ) ) )
(test (need 5 "Stack overflow")
   (in (list *CMD (tmp "bufs2.l") "-bye")
      (read) ) )
(let N (let F (open "/dev/null") (close F) F)
   (co 'tstPipeBuf
      (catch '("Stack overflow") (in (list (pack (need 100000 "x")))))
      (catch '("Stack overflow") (out (list (pack (need 100000 "x"))))) )
   (test N (let F (open "/dev/null") (close F) F)) )


### kill ###
(test T (kill *Pid 0))


### ! !! e ###
(test 3 (! + 1 2))
(test 3 (!! T + 1 2))
(test "No Break" (catch '("No Break") (e)))


### exec error ###
(test '("/nonexistent/cmd: Can't exec")
   (pipe
      (call "sh" "-c" "exec \"$0\" \"$@\" 2>&1" *CMD "-exec \"/nonexistent/cmd\"")
      (make (while (line T) (link @))) ) )


### ipid opid ###
(test T (and (num? (in '("echo" "a") (ipid))) T))
(test T (and (num? (out '("cat") (opid))) T))


### detach ###
(test NIL (detach))
(unless (fork) (detach) (bye))


### fork error ###
(test "Can't fork"
   (pipe
      (if (= *OS "Linux")
         (call *CMD
            "-call \"prlimit\" \"--nproc=1\" \"--pid\" (pack *Pid)"
            "-prin (catch '(\"Can't fork\") (fork))"
            "-bye" )
         (call "bash" "-c" "ulimit -u 1; exec \"$0\" \"$@\"" *CMD "-prin (catch '(\"Can't fork\") (fork))" "-bye") )
      (line T) ) )


### co errors ###
(test "Tag expected" (catch '("Tag expected") (co NIL 1)))
(test "Reentrant coroutine" (catch '("Reentrant coroutine") (co T 1)))
(test "Coroutine not found"
   (co 'tstCoErr
      (catch '("Coroutine not found") (yield 1 'tstNoCo)) ) )
(for N (64 16)
   (test 'done
      (in
         (list *CMD (pack "-stack " N)
            "-println (co 'tstS (catch '(\"Stack overflow\") (let F '(() (F)) (F))) 'done)"
            "-bye" )
         (read) ) ) )
(let L
   (in
      (list "sh" "-c" "exec \"$0\" \"$@\" 2>&1" *CMD "-stack 4"
         "-println (co 'tstS (catch '(\"Stack overflow\") (let F '(() (F)) (F))) 'done)"
         "-bye" )
      (make (until (eof) (link (line T)))) )
   (test T (bool (find '((S) (sub? "Stack overflow" S)) L)))
   (test NIL (find '((S) (sub? "Stack overwritten" S)) L)) )


### this ###
(test 7 (let This NIL (this 7)))


### de (redefined) ###
(de tstRedef () 1)
(de tstRedef () 2)
(test 2 (tstRedef))


### $ (trace) ###
(test 3 (let (A 1 B 2) ($ tstTrace (A B) (+ A B))))


### argument errors ###
(for E
   '((de 1) (state 1) (with 1) (job '((1 . 2))) (bind '((1 . 2)))
      (for 1 3) (for (A . 1) (1)) (for (1 . A) (1))
      (for (1 0 NIL)) (for ((1 . A) 0 NIL)) (for ((A . 1) 0 NIL))
      (let 1 2) (let (1 2)) (let ((1) 2)) (let ((A . 1) 2)) (let? 1 2) (buf 1 8)
      (send 'tst> (box '((tst> (1) 1))) 2)
      (send 'tst> (box '((tst> ((1)) 1))) (2))
      (send 'tst> (box '((tst> ((A . 1)) A))) (2))
      (send 'tst> (box '((tst> (A . 1) A))) 2) )
   (test "Variable expected" (catch '("Variable expected") (eval E))) )
(for E
   '((de NIL) (def NIL 1) (dm (tst> . T)) (state NIL)
      (bind T) (bind '(T)) (bind '((T . 2))) (job '((T . 2)))
      (for NIL 3) (for (A . T) (1)) (for (NIL . A) (1))
      (for (NIL 0 NIL)) (for ((NIL . A) 0 NIL)) (for ((A . T) 0 NIL))
      (let NIL 2) (let (T 2)) (let ((T) 2)) (let ((A . T) 2)) (let? NIL 2) (buf NIL 8)
      (send 'tst> (box '((tst> (NIL) 1))) 2)
      (send 'tst> (box '((tst> ((NIL)) 1))) (2))
      (send 'tst> (box '((tst> ((A . T)) A))) (2))
      (send 'tst> (box '((tst> (A . T) A))) 2) )
   (test "Protected" (catch '("Protected") (eval E))) )
(for E
   '((def 1 2) (dm (tst> 1)) (method 'a 1) (send 'a 1) (let tst> meth (tst> 1)) )
   (test "Symbol expected" (catch '("Symbol expected") (eval E))) )
(for E '((eval 1 'a) (run '(1) 'a) (buf B 'a))
   (test "Small number expected" (catch '("Small number expected") (eval E))) )
(for E '((new NIL NIL 0 1) (bind 1) (bind '(1)))
   (test "Bad argument" (catch '("Bad argument") (eval E))) )
(test "Cons pair expected" (catch '("Cons pair expected") (at 1)))


### stack overflow ###
(test T (co T))
(let S (box)
   (set S (list S))
   (test "Stack overflow" (catch '("Stack overflow") (method 'x S)))
   (test "Stack overflow" (catch '("Stack overflow") (isa 'x S))) )
(for E '((catch NIL) (finally NIL) (buf B 4096))
   (let E (copy E)
      (conc E (cons E))
      (test "Stack overflow" (catch '("Stack overflow") (eval E))) ) )


### numbers, variables and expressions as conditions and results ###
(let (A 7  F NIL)
   (for E
      '((as 1 . 7) (as A . 7)
         (if 1 7) (if 1 A) (if F 1 7) (if F 1 A) (if (= 1 1) (+ 3 4))
         (ifn F 7) (ifn F A) (ifn 1 1 7) (ifn 1 1 A) (ifn (= 1 2) (+ 3 4))
         (if2 1 1 7) (if2 1 1 A) (if2 1 F 0 7) (if2 1 F 0 A)
         (if2 F 1 0 0 7) (if2 F 1 0 0 A) (if2 F F 0 0 0 7) (if2 F F 0 0 0 A)
         (if2 (= 1 1) (= 1 1) (+ 3 4)) (if2 A A A)
         (when 1 7) (when A A) (unless F 7) (unless F A) (unless (= 1 2) (+ 3 4))
         (cond (1 7)) (cond (F 1) (A A)) (cond ((= 1 1) (+ 3 4)))
         (nond (F 7)) (nond (1 1) (NIL A)) (nond ((= 1 1) 1) (F (+ 3 4)))
         (case 1 (1 7)) (case A (7 A)) (case 1 (2 1) (T 7)) (case (+ 1 0) ((2 1) (+ 3 4)))
         (casq 1 (1 7)) (casq A (7 A)) (casq 'a (b 1) (T 7))
         (and 1 7) (and 1 A) (and (= 1 1) A) (or F 7) (or F A) (or (= 1 2) A)
         (prog 7) (prog A) (prog1 7 1) (prog1 A 1) (prog1 (+ 3 4) 1)
         (prog2 1 7 1) (prog2 1 A 1) (prog2 1 (+ 3 4) 1) (prog2 (+ 1 1) 7) (prog2 A A)
         (let B 1 7) (let B 1 A) (let (B 1) A) (let? B 1 7) (let? B 1 A)
         (use B 7) (use B A) (use (B) 7) (use (B) A)
         (with (box) 7) (with (box) A)
         (bind 'B 7) (bind 'B A) (bind '(B) 7) (bind '(B) A) (bind '((B . 1)) A)
         (job '((B . 1)) 7) (job '((B . 1)) A)
         (do 1 7) (do 1 A) (do (+ 0 1) 7) (do T (T 1 7)) (do T (T 1 A))
         (loop (T 1 7)) (loop (T 1 A)) (loop (NIL F 7)) (loop (NIL F A))
         (for B 1 7) (for B 1 A) (for B (1) 7) (for B (1) A)
         (for (B . C) (1) 7) (for (B . C) (1) A)
         (for (B 1 (> 2 B) (inc B)) 7) (for (B 1 (> 2 B) (inc B)) A)
         (for ((B . C) 1 (> 2 C) (inc C)) 7) (for ((B . C) 1 (> 2 C) (inc C)) A)
         (catch 'x 7) (catch 'x A) (catch 'x (+ 3 4))
         (finally 1 7) (finally 1 A) (finally 1 (+ 3 4))
         (buf B 1 7) (buf B 1 A)
         (run 7) (run 'A) (run '((+ 3 4)))
         (eval 7) (eval 'A) (eval '(+ 3 4))
         (at (0 . 1) 7) (at (0 . 1) A)
         (let N 0 (while (> 2 (inc 'N)) 7)) (let N 0 (while (> 2 (inc 'N)) A))
         (let N 0 (until (> (inc 'N) 1) 7)) (let N 0 (until (> (inc 'N) 1) A)) )
      (test 7 (eval E)) ) )
(let (A 7  F NIL)
   (test NIL (not 1))
   (test NIL (nil 1))
   (test T (t 1))
   (test T (xor 1 F))
   (test T (xor F (= 1 1)))
   (test NIL (xor (= 1 1) A))
   (test T (nand 1 (= 1 2)))
   (test NIL (while F 1))
   (test NIL (until 1 2))
   (test NIL (until A 2))
   (test 7 (state 'A (7 1 7) (1 2 7)))
   (test 1 A)
   (test NIL (state 'A (T NIL 7))) )


### classes ###
(off "+TstA" "+TstB")
(class "+TstA")
(dm "t1>" () 1)
(dm T () (=: init T))
(class "+TstB" "+TstA")
(dm "t1>" . "+TstA")
(put '"+TstA" 'cls '"+TstB")
(dm ("t2>" cls . "+TstA") () 2)
(let (X (new '("+TstB"))  M '"t1>"  K 'b)
   (test T (get X 'init))
   (test 1 (send M X))
   (test 2 ("t2>" X))
   (test '(() 1) (method M X))
   (test NIL (method 7 X))
   (test NIL (try 7 X))
   (test NIL (try M 7))
   (test 1 (try M X))
   (test NIL (type 7))
   (test NIL (isa '"+TstA" 7))
   (test X (isa '("+TstA" "+TstB") X))
   (test NIL (isa '("+TstA" "+Cls") X))
   (test "Bad message" (catch '("Bad message") (send '"t9>" X)))
   (test "Bad message" (catch '("Bad message") (dm "t9>" . "+TstA")))
   (test "Bad message" (catch '("Bad message") (dm "t9>" . "+TstX")))
   (let Y (new NIL NIL 'a 1 K (+ 1 1))
      (test 1 (get Y 'a))
      (test 2 (get Y 'b)) ) )
(test '("+TstA") (type (box '(("t1>" . 1) "+TstA"))))
(test NIL (type (box '("+TstA" 1))))
(test NIL (type (box (circ '"+TstA"))))
(test NIL (isa '"+TstX" (box '("+TstA" 1))))
(test NIL (isa '"+TstX" (box (circ '"+TstA"))))
(test "Bad super" (catch '("Bad super") (let This (box) (super))))
(test "Bad extra" (catch '("Bad extra") (let This (box) (extra))))
(let tst> meth
   (test "Bad message" (catch '("Bad message") (tst> (box)))) )
(let S (box)
   (def S 'k 1)
   (def S 'k 1)
   (test 1 (get S 'k))
   (test S (def S 0 2))
   (test 2 (val S)) )
(err "/dev/null"
   (let S (box)
      (def S 'k 1)
      (test S (def S 'k 2))
      (test 2 (get S 'k))
      (def S 1)
      (test S (def S 1))
      (test S (def S 2))
      (test 2 (val S)) ) )
(class "+TstC")
(dm "t3>" ((A B . C) D) (list A B C D))
(dm "t4>" @ (rest))
(dm "t5>" L L)
(let X (new '("+TstC"))
   (test '(1 2 (3) 4) ("t3>" X (1 2 3) 4))
   (test NIL ("t4>" X))
   (test '(a (+ 1 2)) ("t5>" X a (+ 1 2))) )
(dm "t6>" @ (+ 1 2) 7)
(dm "t7>" @ (+ 1 2) This)
(dm "t8>" (A) (+ 1 2) A)
(dm "t9>" (A) (+ 1 2) 7)
(dm "t10>" L (+ 1 2) L)
(dm "t11>" L (+ 1 2) 7)
(let (X (new '("+TstC"))  N 7)
   (test '(NIL NIL 7 4) ("t3>" X 7 4))
   (test (1 7 3) ("t4>" X 1 N (+ 1 2)))
   (test 7 ("t6>" X))
   (test 7 ("t6>" X 1))
   (test X ("t7>" X))
   (test X ("t7>" X 1))
   (test 7 ("t8>" X 7))
   (test 7 ("t9>" X 1))
   (test '(a) ("t10>" X a))
   (test 7 ("t11>" X a)) )
(test 1 (catch 'tstX (ctl NIL (throw 'tstX 1))))
(test 1 (catch 'tstX (err "/dev/null" (throw 'tstX 1))))
(test "Div/0" (catch '("Div/0") (ctl NIL (/ 1 0))))
(test "Div/0" (catch '("Div/0") (err "/dev/null" (/ 1 0))))


### coroutines ###
(test T (co T))
(test NIL (co))
(test "No coroutines" (catch '("No coroutines") (yield 1)))
(test 'tstCoA (co 'tstCoA (yield (co))))
(test T (co))
(test "Tag expected" (catch '("Tag expected") (yield 1)))
(test 'tstCoA (co 'tstCoA))
(test 1 (co 7 (yield 1) 2))
(test 2 (co 7 (yield 1) 2))
(test "Reentrant coroutine" (catch '("Reentrant coroutine") (co 'tstCoB (co 'tstCoB 1))))
(test 1 (co 'tstCoC (yield 1)))
(test "Running coroutine" (catch '("Running coroutine") (co T)))
(test 'tstCoC (co 'tstCoC))
(test 1 (co 8 (yield 1)))
(test 8 (co 8))
(test 9 (co 9))
(test 1 (co 'tstCoD (yield 1 T)))
(test 'tstCoD (co 'tstCoD))
(test "Coroutine not found"
   (co 'tstCoE (catch '("Coroutine not found") (yield 1 99))) )
(test 1 (co 'tstCoF (yield (co 'tstCoG (yield 1 'tstCoF) 2))))
(test 'tstCoG (co 'tstCoG))
(test 'tstCoF (co 'tstCoF))
(test 1 (co 'tstCoH (yield 1 NIL (setq *TstCo 5))))
(test 5 *TstCo)
(test 'tstCoH (co 'tstCoH))
(out (tmp "co") (prinl "abc"))
(test 1
   (co 'tstCoI
      (ctl (tmp "coctl")
         (out (tmp "coout")
            (in (tmp "co")
               (catch 'x
                  (let A 1
                     (yield A)
                     (yield (+ A 1))
                     (line T) ) ) ) ) ) ) )
(test 2 (co 'tstCoI T))
(test "abc" (co 'tstCoI T))
(test 1 (co 'tstCoJ (out (tmp "coout2") (yield 1))))
(test 'tstCoJ (co 'tstCoJ))
(test 1 (co 'tstCoK (in (tmp "co") (yield 1))))
(test 'tstCoK (co 'tstCoK))
(test 1 (co 'tstCoL (out '("cat") (yield 1))))
(test 'tstCoL (co 'tstCoL))
(test T (co T))


### loop clauses and trace ###
(let (A 7  F NIL)
   (for E
      '((do 1 1 A) (do 1 1 7) (do 1 1 (+ 3 4))
         (do 2 (NIL F 7)) (do 2 (NIL F A)) (do 2 (NIL F (+ 3 4)))
         (do 2 (T 1 7)) (do 2 (T A A)) (do 2 (T (= 1 1) (+ 3 4)))
         (do 1 (NIL 1 1) 7) (do 1 (NIL A 1) A) (do 1 (NIL (= 1 1) 1) (+ 3 4))
         (do 1 (T F 1) 7) (do 1 (T NIL 1) A) (do 1 (T (= 1 2) 1) (+ 3 4))
         (do T (NIL 1) (NIL A) (NIL (= 1 1)) (T 1 7))
         (do T (T F) (T NIL) (T (= 1 2)) (NIL F A))
         (loop 1 A (NIL F (+ 3 4)))
         (for B 1 1 A)
         (for B (1) (NIL F 7)) )
      (test 7 (eval E)) ) )
(err "/dev/null"
   (let (A 7  B 1)
      (test 7 ($ tstT1 A 7))
      (test 7 ($ tstT2 (A B) A))
      (test 7 ($ tstT3 NIL (+ 3 4)))
      (test 7 ((quote @ ($ tstT4 @ 7)) 1 2))
      (test 7 (let This (box) ($ ("t1>" . "+TstA") (A) 7)))
      (test 7
         (let N 70
            (recur (N)
               (if (=0 N) 7 ($ tstT5 (N) (recurse (dec N)))) ) ) ) ) )
(err "/dev/null"
   (let A 7
      (test 7 ($ tstT6 NIL 1 A)) ) )
(let (*Dbg NIL  A 7)
   (test 7 ($ tstT7 NIL 7))
   (test 7 ($ tstT7 NIL A))
   (test 7 ($ tstT7 NIL 1 (+ 3 4))) )
(let (N 3  M 1  A 7)
   (test 7 (setq @@ T) (if@@ 7 7 8))
   (test 3 (setq @@ T) (if@@ N N 8))
   (test 8 (setq @@ NIL) (if@@ 7 7 8))
   (test 3 (setq @@ NIL) (if@@ 7 7 N))
   (test 8 (setq @@ NIL) (if@@ 7 7 (+ 1 1) 8))
   (test 1 (for (I M (> 3 I) N) I))
   (test 1 (for (I M (> 3 I) (+ 1 1) 3) I))
   (test 'done (for (I 1 7) (T I 'done)))
   (test (1 . 1) (for ((K . I) M (> 3 I) N) (cons K I)))
   (test (1 . 1) (for ((K . I) M (> 3 I) (+ 1 1) 3) (cons K I)))
   (test 'done (for ((K . I) 1 7) (T I 'done)))
   (test 7 (bind NIL (+ 1 2) 7))
   (test 7 (bind NIL 1 A))
   (test 3 (bind NIL (+ 1 2)))
   (test 7 (bind 'B (+ 1 2) 7))
   (test 7 (bind 'B 1 A))
   (test 7 (bind '(B) (+ 1 2) 7))
   (test 7 (bind '(B) 1 A)) )
(let (A 7  F NIL  L (1 2)  Z 0)
   (test 7 (let ((B C) L) (+ 1 2) 7))
   (test 7 (let ((B C) L) (+ 1 2) A))
   (test 3 (let ((B C) (list 1 2)) (+ B C)))
   (test 7 (if2 F F 1 2 3 (+ 1 2) 7))
   (test 7 (if2 F F 1 2 3 (+ 1 2) A))
   (test 7 (if2 F (= 1 1) 1 2 A))
   (test NIL (unless 7 1))
   (test 7 (nond (NIL (+ 1 2) 7)))
   (test 7 (nond (NIL (+ 1 2) A)))
   (test 7 (case 1 (1 (+ 1 2) 7)))
   (test 7 (case 1 (1 (+ 1 2) A)))
   (test 7 (at (0 . 1) (+ 1 2) 7))
   (test 7 (at (0 . 1) (+ 1 2) A))
   (test NIL (nil 7 (+ 1 2) A))
   (test T (t 7 (+ 1 2) A))
   (test 7 (prog2 1 A (+ 3 4) 5))
   (test T (xor F 7))
   (test T (xor F A))
   (test NIL (isa 7 (box)))
   (test NIL (isa A (box)))
   (test 7 (tco (N) (+ 1 2) 7))
   (test 7 (tco (N) (+ 1 2) A))
   (test 7 (let N 1 (tco (N) (if (=0 N) 7 (tc 0)))))
   (test 7 (let N 1 (tco (N) (if (=0 N) 7 (tc Z)))))
   (test 7 (job '((B . 1)) (+ 1 2) 7))
   (test 7 (job '((B . 1)) (+ 1 2) A))
   (test 7 (do 2 (NIL F (+ 3 4) 7)))
   (test 7 (do 2 (NIL F (+ 3 4) A)))
   (test 7 (do 2 (T 1 (+ 3 4) 7)))
   (test 7 (do 2 (T 1 (+ 3 4) A)))
   (test 7 (loop (NIL F (+ 3 4) 7)))
   (test 7 (loop (NIL F (+ 3 4) A)))
   (test 7 (loop (T 1 (+ 3 4) 7)))
   (test 7 (loop (T 1 (+ 3 4) A))) )
(let S 'b
   (test 7 (state 'S ((a b) 'c (+ 1 2) 7)))
   (test 'c S)
   (test 7 (state 'S ((a b) 'x) (T 'd 7)))
   (test 'd S) )


### OS failures ###
(test "Can't fork"
   (pipe
      (if (= *OS "Linux")
         (call *CMD
            "-call \"prlimit\" \"--nproc=1\" \"--pid\" (pack *Pid)"
            "-prin (catch '(\"Can't fork\") (call \"true\"))"
            "-bye" )
         (call "bash" "-c" "ulimit -u 1; exec \"$0\" \"$@\"" *CMD
            "-prin (catch '(\"Can't fork\") (call \"true\"))" "-bye" ) )
      (line T) ) )
(test 32512 (err "/dev/null" (call "/nonexistent/cmd") @@))


### arguments as numbers, symbols and expressions, rest ###
(let (A 7  N 1  S 'b  X (new '("+TstC")))
   (test 3 (eval '(+ 1 2) N))
   (test 3 (run '((+ 1 2)) N))
   (test (7) ("t4>" X 7))
   (test (7) ("t4>" X A))
   (test "Bad message" (catch '("Bad message") (send 7 X)))
   (test NIL (xor 7 7))
   (test 7 (state 'S ((a b) 'c A)))
   (test 1 (catch 'tstX (while 7 (throw 'tstX 1))))
   (test 3 (for I 7 (T (= I 3) I)))
   (let This NIL
      (test 7 (this 7))
      (test 7 (this A))
      (test 7 (this (+ 3 4))) )
   (test 1 (job 7 1))
   (test 1 (job (list (cons 'B 1)) B))
   (test 1 (catch 7 (throw 7 1)))
   (test 1 (finally A 1))
   (test '(NIL NIL) (let ((C D) 7) (list C D))) )


### classes, coroutines and control edges ###
(class +TstR)
(dm tstr> () 1)
(err "/dev/null"
   (dm tstr> () 2) )
(test 2 (tstr> (new '(+TstR))))
(class +TstA)
(dm tsta> @ (rest))
(test (7 8) (tsta> (new '(+TstA)) 7 8))
(test 'tstNewObj (new 'tstNewObj))
(let (K 'a  V 1)
   (test 1 (get (new NIL NIL K V) 'a)) )
(let X (box)
   (set X (circ (1 . 2)))
   (test NIL (type X))
   (test NIL (isa '+TstA X))
   (set X (circ '+TstA))
   (test NIL (type X)) )
(class +TstS1)
(dm tsts> () 1)
(class +TstS2 +TstS1)
(dm tsts> () (+ 10 (super)))
(test 11 (tsts> (new '(+TstS2))))
(class +TstP)
(dm tstx> () (list 'p (extra)))
(class +TstX +TstP)
(class +TstY)
(dm tstx> () 'y)
(class +TstQ +TstX +TstY)
(class +TstA0)
(test '(p y) (tstx> (new '(+TstX +TstY))))
(test '(p y) (tstx> (new '(+TstQ))))
(test '(p y) (tstx> (new '(+TstA0 +TstX +TstY))))
(class +TstE1)
(dm tste> () (with *TstDeep (extra)))
(let L (make (do 100000 (link (box))))
   (for (P L (cdr P) (cdr P))
      (set (car P) (list (cadr P))) )
   (setq *TstDeep (box))
   (set *TstDeep (list (car L))) )
(test "Stack overflow"
   (catch '("Stack overflow")
      (co 'tstE (tste> (new '(+TstE1)))) ) )
(test NIL (nond (T 1)))
(test NIL (case 3 (1 'a)))
(test NIL (casq 'c (a 1)))
(test NIL (do NIL (foo)))
(test NIL (do 0 (foo)))
(test NIL (do -1 (foo)))
(test NIL (for (I . X) 7 (foo)))
(test NIL (with NIL 7))
(test 3 (bind NIL (+ 1 2)))
(let L (list (cons 'B 1))
   (test 1 (job L B)) )
(test "Tag not found" (catch '("Tag not found") (throw 'tstNoTag)))
(let A 5
   (test 1 (co 'tstY (yield 1 NIL 7 A (setq *TstYR (+ A 2)))))
   (test 7 *TstYR)
   (co 'tstY) )
(test 1 (co 'tstE2 (err "/dev/null" (yield 1)) 2))
(test 2 (co 'tstE2 T))
(test 7 (co 'tstP1 (in '("echo" "1") (yield 7))))
(co 'tstP1)
(test 7 (co 'tstP2 (out '("cat") (yield 7))))
(co 'tstP2)
(test 1 (co 7 (yield 1)))
(test 1 (co 8 (yield 1)))
(test 2 (yield 2 8))
(test 2 (yield 2 7))
(test 1 (co 'tstC1 (yield 1)))
(putl 'tstC2 (filter '((P) (=0 (cdr P))) (getl 'tstC1)))
(test "Coroutine not found" (catch '("Coroutine not found") (co 'tstC2 T)))
(test "Coroutine not found" (catch '("Coroutine not found") (co 'tstC2)))
(test "Coroutine not found" (catch '("Coroutine not found") (yield 1 'tstC2)))
(putl 'tstC2 NIL)
(co 'tstC1)
(test T (co T))
(test NIL (co 'tstNone))
(test 3 (err "/dev/null" ($ tstTr NIL (+ 1 2))))
(let *Dbg NIL
   (test 3 ($ tstTr NIL (+ 1 2))) )
(test 32512 (err "/dev/null" (call *CMD "-exec \"/nonexistent/cmd\" \"a\" \"b\"") @@))
(test T (bool (in '("true") (ipid))))
(test T (bool (out '("cat") (opid))))
(out (tmp "coorg.l")
   (mapc println
      '((println
            (co 'tstC
               (co 'tstA
                  (co 'tstD (yield 1 'tstC) 2)
                  (println (catch '("Coroutine not found") (yield 3)))
                  4 )
               5 ) )
         (yield 9 'tstD) ) ) )
(test '("5" "\"Coroutine not found\"" "tstC -- Coroutine not found")
   (let L (in (list "sh" "-c" "exec \"$0\" \"$@\" 2>&1" *CMD (tmp "coorg.l")) (make (while (line T) (link @))))
      (list (car L) (cadr L) (last L)) ) )
(let X (box)
   (set X '(+TstA . 7))
   (test NIL (type X)) )
(class +TstSa)
(dm tstsa> () 1)
(class +TstSb)
(class +TstSc +TstSb +TstSa)
(dm tstsa> () (+ 10 (super)))
(test 11 (tstsa> (new '(+TstSc))))
(class +TstEa)
(dm tstea> () (list 'a (extra)))
(class +TstEb)
(class +TstEc)
(dm tstea> () 'c)
(test '(a c) (tstea> (new '(+TstEa +TstEb +TstEc))))
(class +TstG1)
(dm tstg> () (list 1 (extra)))
(class +TstG2 +TstG1)
(class +TstG3)
(class +TstG4)
(dm tstg> () 4)
(test (1 4) (tstg> (new '(+TstG2 +TstG3 +TstG4))))
(test "Bad extra" (catch '("Bad extra") (tstg> (new '(+TstG2)))))
(test 3 (bind 'A (+ 1 2)))
(test 7
   (in
      (list *CMD
         "-let W (list 'wait 200 NIL) (setq *Sig1 (list (list 'set (lit (cddr W)) 7))) (call \"sh\" \"-c\" (pack \"(sleep 0.05; kill -USR1 \" *Pid \") &\")) (println (eval W))"
         "-bye" )
      (read) ) )
(test NIL (in (tmp "coorg.l") (ipid)))
(test NIL (out (tmp "opid") (opid)))
(setq *TstYN 0)
(test 1 (co 'tstY2 (yield 1 NIL (inc '*TstYN) 7)))
(test 1 *TstYN)
(test 1 (co 'tstY3 (yield 1 NIL *TstYN)))
(co 'tstY2)
(co 'tstY3)
(test 7 (err "/dev/null" ($ tstTr NIL (inc '*TstYN) 7)))
(let *Dbg NIL
   (test 7 ($ tstTr NIL (inc '*TstYN) 7)) )
(test T
   (in
      (list *CMD
         "-co 'tstB (yield) (yield (out \"/dev/null\" (fd)))"
         "-println (bool (co 'tstA (in \"/dev/null\" (co 'tstB T))))"
         "-bye" )
      (read) ) )
