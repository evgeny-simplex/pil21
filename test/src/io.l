# 26may22 Software Lab. Alexander Burger

### path ###
(test 'task (cadr (in (path "@lib.l") (read))))
(test (char "+") (char (path "+@")))


### read ###
(test (1 2 3) (~(1 2) 3))
(test (1 3) (~(1 . 2) 3))
(test (1 2 3 4) (1 ~(2 3) 4))
(test (1 2 4) (1 ~(2 . 3) 4))
(test (1 2 3) [1 2 3])
(test (1 2 3) (1 2 3]
(test (1 2 3) (1 2 3)]
(test (1 (2 3)) (1 (2 3]
(test (quote 1 (2 (3))) '(1 (2 (3]
(test (quote 1 (2 (3))) '[1 (2 (3])
(test (1 abc (d e f))
   (pipe (prinl "(1 abc (d e f))")
      (read) ) )
(test '(abc "=" def_ghi "(" ("x" "y" "z") "+" "-" 123 ")")
   (pipe (prinl "abc = def_ghi(\"xyz\"+-123) # Comment")
      (make
         (while (read "_" "#")
            (link @) ) ) ) )


### wait ###
(let (*Run NIL  *Cnt 0)
   (test (1 2 3 4 5 6 7)
      (make
         (task -10 0  (link (inc '*Cnt)))
         (wait NIL (>= *Cnt 7)) ) ) )


### peek char ###
(pipe (prin "ab")
   (test "a" (peek))
   (test "a" (char))
   (test "b" (peek))
   (test "b" (char))
   (test NIL (peek))
   (test NIL (char)) )
(test "A" (char 65))
(test 65 (char "A"))


### skip ###
(test "a"
   (pipe (prinl "# Comment\na")
      (skip "#") ) )
(test "#"
   (pipe (prinl "# Comment\na")
      (skip) ) )


### eof ###
(test T (pipe NIL (eof)))
(test NIL (pipe (prin "a") (eof)))
(test T (pipe (prin "a") (eof T) (eof)))


### from till ###
(test "cd"
   (pipe (prin "ab.cd:ef")
      (from ".")
      (till ":" T) ) )


### line ###
(test '("a" "b" "c")
   (pipe (prin "abc\n") (line)) )
(test "abc"
   (pipe (prin "abc") (line T)) )
(test '("abc" "def")
   (pipe (prin "abc\ndef")
      (list (line T) (line T)) ) )
(test '("abc" "def")
   (pipe (prin "abc\rdef")
      (list (line T) (line T)) ) )
(test '("abc" "def")
   (pipe (prin "abc\r\ndef")
      (list (line T) (line T)) ) )
(test '("a" "bc" "def")
   (pipe (prin "abcdef")
      (line T 1 2 3) ) )


### any ###
(test '(a b c d) (any "(a b # Comment\nc d)"))
(test "A String" (any "\"A String\""))


### sym ###
(test "(abc \"Hello\" 123)"
   (sym '(abc "Hello" 123)) )


### str ###
(test '(a (1 2) b)
   (str "a (1 2) b") )
(test '(a (1 2))
   (str "a (1 2) # b") )
(test "a \"Hello\" DEF"
   (str '(a "Hello" DEF)) )
(test '(ab a\ b) (str "\\ab a\\ b" ""))


### load ###
(test 6 (load "-* 1 2 3"))


### in out err ###
(out (tmp "file")
   (println 123)
   (println 'abc)
   (println '(d e f)) )
(in (tmp "file")
   (test 123 (read))
   (in (tmp "file")
      (test 123 (read))
      (test 'abc (in -1 (read))) )
   (test '(d e f) (read)) )

(let Err (tmp "err")
   (test 1 (err Err (msg 1)))
   (test 2 (err (pack "+" Err) (msg 2)))
   (test "1\n2\n" (in Err (till NIL T))) )


### input output ###
(test "A" (input "A" (char)))
(test '(+ 2 (* 3 4))
   (let S (chop "(+ 2 (* 3 4))") (input (++ S) (read))) )

(test "(+ 2 (* 3 4))"
   (pack (make (output (link @@) (print '(+ 2 (* 3 4)))))) )
(test '(("a" . "😀") ("😀"))
   (make (output (link (cons @@ @@@)) (prin "a😀"))) )


### pipe ###
(test 123 (pipe (println 123) (read)))
(test "ABC DEF GHI"
   (pipe
      (out '(tr "[a-z]" "[A-Z]") (prinl "abc def ghi"))
      (line T) ) )


### open close ###
(let F (open (tmp "file"))
   (test 123 (in F (read)))
   (test 'abc (in F (read)))
   (test '(d e f) (in F (read)))
   (test F (close F)) )


### echo ###
(out (tmp "echo")
   (in (tmp "file")
      (echo) ) )
(in (tmp "echo")
   (test 123 (read))
   (test 'abc (read))
   (test '(d e f) (read)) )
(let F (tmp "file")
   (test "12"
      (pipe (in F (echo 2))
         (line T) ) )
   (test "23"
      (pipe (in F (echo 1 2))
         (line T) ) ) )


### prin prinl space print printsp println ###
(out (tmp "prin")
   (prin 1)
   (prinl 2)
   (space)
   (print 3)
   (printsp 4)
   (println 5) )
(test (12 "\n" " " 34 5)
   (in (tmp "prin")
      (list (read) (char) (char) (read) (read)) ) )


### flush rewind ###
(out (tmp "prin")
   (prinl "abc")
   (flush)
   (test "abc" (in (tmp "prin") (line T)))
   (rewind) )
(out (tmp "prin") (prinl "def"))
(test "def" (in (tmp "prin") (line T)))


### ext rd pr ###
(let L (list (id 1 2) (cons (id 3 9) 'a) (cons (id 2 7) 'b))
   (let L5 (list (id 6 2) (cons (id 8 9) 'a) (cons (id 7 7) 'b))
      (out (tmp "ext")
         (ext 5 (pr L5)) )
      (test L
         (in (tmp "ext") (rd)) )
      (test L5
         (in (tmp "ext") (ext 5 (rd))) ) ) )
(out (tmp "rd24") (wr 96 10) (do 23 (wr 0)) (wr 96 11) (do 23 (wr 0)))
(in (tmp "rd24")
   (test 5 (rd))
   (test -5 (rd)) )
(out (tmp "sym0")
   (wr 33 97 98 99 0 0 0 0 0 34 97 98 99 0 0 0 0 0 13 97 0 98 37 97 0 98 0 0 0 0 0 0) )
(in (tmp "sym0")
   (test T (== 'abc (rd)))
   (test "abc" (rd))
   (test T (== (rd) (rd))) )
(out (tmp "plio") (wr 3 2 1 3 3 1 4 14 2 2 1 4 14 2 4 14 1 4 14 2 3))
(in (tmp "plio")
   (test NIL (rd))
   (test NIL (rd))
   (test '(NIL) (rd))
   (test (7) (rd))
   (test (7 . 7) (rd))
   (let L (rd)
      (test 7 (car L))
      (test T (== L (cdr L))) ) )
(test NIL (buf P 1 (byte P 3) (plio P)))
(out (tmp "beg") (do 100000 (wr 1)))
(test "Stack overflow"
   (in
      (list *CMD
         (pack "-println (co 'tstBeg (catch '(\"Stack overflow\") (in \"" (tmp "beg") "\" (rd))))")
         "-bye" )
      (read) ) )

(pipe
   (for N 4096
      (pr N) )
   (for N 4096
      (test N (rd)) ) )
(pipe
   (for C 4096
      (pr (char C)) )
   (for C 4096
      (test C (char (rd))) ) )
(pipe
   (pr (7 "abc" (1 2 3) 'a))
   (test (7 "abc" (1 2 3) 'a) (rd)) )
(test "def"
   (out (tmp "pr")
      (pr 'abc "EOF" 123 "def") ) )
(test '(abc "EOF" 123 "def")
   (in (tmp "pr")
      (make
         (use X
            (until (== "EOF" (setq X (rd "EOF")))
               (link X) ) ) ) ) )

(let N 1
   (do 200
      (test N
         (pipe (pr N) (rd)) )
      (test (- N)
         (pipe (pr (- N)) (rd)) )
      (setq N (* 2 N))
      (wait 10) ) )

### wr ###
(test 3
   (out (tmp "wr")
      (wr 1 2 3) ) )
(test (hex "010203")
   (in (tmp "wr")
      (rd 3) ) )

(for I 100
   (let (L (need I "01")  N (hex (pack L)))
      (test N
         (pipe (apply wr (mapcar format L)) (rd I)) )
      (wait 10) ) )


### plio overflow ###
(test "Size overflow" (catch '("Size overflow") (buf P 4 (plio P 4 (range 1 99)))))


### tell sync ###
(off *Tld)
(unless (fork)
   (wait 4000 *Tld)
   (sync)
   (tell 0 'setq '*Tld (inc *Tld))
   (bye) )
(tell 'setq '*Tld 1)
(test 2 (wait 4000 *Tld))
(test "Tell PIPE_BUF" (catch '("Tell PIPE_BUF") (tell 'x (need 10000 1))))


### hear ###
(out (tmp "hear"))
(let F (open (tmp "hear"))
   (test F (hear F)) )


### key ###
(test "a"
   (pipe
      (call "sh" "-c" "printf a | exec \"$0\" \"$@\"" *CMD "-prin (key 2000)" "-bye")
      (line T) ) )
(test '(NIL)
   (in (list "sh" "-c" "exec \"$0\" \"$@\" </dev/null" *CMD "-println (list (key))" "-bye")
      (read) ) )


### pipe error ###
(test "Pipe error"
   (pipe
      (if (= *OS "Linux")
         (call *CMD
            "-call \"prlimit\" \"--nofile=4\" \"--pid\" (pack *Pid)"
            "-prin (catch '(\"Pipe error\") (pipe (prin 1) (read)))"
            "-bye" )
         (call "bash" "-c" "ulimit -n 4; exec \"$0\" \"$@\"" *CMD
            "-prin (catch '(\"Pipe error\") (pipe (prin 1) (read)))" "-bye" ) )
      (line T) ) )


### write error ###
(when (info "/dev/full")
   (test "bytes write"
      (catch '("bytes write") (out "/dev/full" (prin "a") (flush))) ) )


### io errors ###
(test "Atom expected" (catch '("Atom expected") (char (1 2))))
(test "EOF Overrun" (catch '("EOF Overrun") (any "\"abc")))
(test "Bad input" (catch '("Bad input") (any "{P1}")))
(test "Bad FD" (catch '("Bad FD") (poll 999)))


### input (errors) ###
(test "Symbol expected" (catch '("Symbol expected") (input 7 (char))))
(test "Char expected"
   (catch '("Char expected")
      (input "abcdefghijklmnopqrstuvwxyz" (char)) ) )


### sym (external) fd eol ###
(test "{A1}" (sym '{A1}))
(test T (and (gt0 (in "@lib.l" (fd))) T))
(test T (in "/dev/null" (eol)))


### remark ###
(test "-> 3 # 3"
   (in
      (list "sh" "-c"
         (pack "echo '(+ 1 2)' | " *CMD " -'de remark (X) (prin \" # \" X)'") )
      (from "-> ")
      (pack "-> " (line T)) ) )


### argument errors ###
(for E '((err 1) (ctl 1) (read 1) (read "a" 1))
   (test "Symbol expected" (catch '("Symbol expected") (eval E))) )
(for E '((echo (1)) (str 1))
   (test "Bad argument" (catch '("Bad argument") (eval E))) )
(test "Variable expected" (catch '("Variable expected") (key NIL 1)))
(test "Protected" (catch '("Protected") (key NIL T)))
(for E '((any "car~x") (symbols '(pico) (any "%~x")))
   (test "Bad symbol namespace" (catch '("Bad symbol namespace") (eval E))) )
(for E '((any "(a") (any "\"a"))
   (test "EOF Overrun" (catch '("EOF Overrun") (eval E))) )
(out (tmp "eof") (prin "\""))
(test "EOF Overrun" (catch '("EOF Overrun") (in (tmp "eof") (read))))
(for E '((err "/nonexistent/x") (ctl "/nonexistent/x"))
   (test "Open error" (catch '("Open error") (eval E))) )


### stack overflow ###
(test T (co T))
(let L (list NIL)
   (set L L)
   (test "Stack overflow" (catch '("Stack overflow") (out "/dev/null" (print L))))
   (test "Stack overflow" (catch '("Stack overflow") (out "/dev/null" (prin L)))) )
(test "Stack overflow" (catch '("Stack overflow") (any (pack (need 1000000 "(")))))


### pr rd ###
(for X
   (list NIL T 0 1 -1 255 256 -256 65536 (>> -63 1) (- (>> -63 1)) (>> -64 1)
      (>> -200 1) (- (>> -200 1)) (>> -2100 1)
      'abc "abc" "abcdefghijklmnop" (pack (need 300 "x")) "äöü" (char 128512)
      '{A1} '{AB12345} (1 2 3) (1 . 2) '(a (b . c) "d") )
   (out (tmp "plio") (pr X))
   (test X (in (tmp "plio") (rd))) )
(out (tmp "plio") (pr (circ 1 2)))
(test T (= (circ 1 2) (in (tmp "plio") (rd))))
(out (tmp "plio") (pr (box)))
(test NIL (in (tmp "plio") (rd)))


### reader ###
(test 7 (any "#{a #{b}# c}# 7"))
(test 7 (any (pack "# x" "\n" "7")))
(test NIL (any "#{a"))
(test (char 1) (any (pack "\"" "\^" "A\"")))
(test (char 127) (any (pack "\"" "\^" "?\"")))
(test "Bad input" (catch '("Bad input") (any (pack "\"" "\^" "@\""))))
(test (pack (char 8) (char 27) "\n" "\r" "\t") (any "\"\\b\\e\\n\\r\\t\""))
(test "A" (any "\"\\65\\\""))
(test "Bad input" (catch '("Bad input") (any "\"\\6x\"")))
(test "ab" (any "\"a\\\n   b\""))
(test "Super parentheses mismatch" (catch '("Super parentheses mismatch") (any "[a)")))
(test "Bad dotted pair" (catch '("Bad dotted pair") (any "(a . b c)")))
(test T (and (box? (any "{}")) T))
(test "Bad input" (catch '("Bad input") (any "{Z1}")))
(test "Bad input" (catch '("Bad input") (any "{A9}")))
(test ".b" (name (cadr (any "(a .b)"))))
(test '(a 1 2 b) (any "(a ~(list 1 2) b)"))
(test '(a b) (any "(a ~NIL b)"))
(test '(a 7 b) (any "(a ~7 b)"))
(test '(1 2 b) (any "(~(list 1 2) b)"))
(test '(b) (any "(~NIL b)"))
(test '(7 b) (any "(~7 b)"))
(test 3 (any "`(+ 1 2)"))
(test "$8" (name (any "$8")))
(test "$1x" (name (any "$1x")))


### line till from echo ###
(out (tmp "line")
   (prinl "abcdefgh")
   (prinl "ab")
   (prinl "abcdefgh")
   (prinl "a")
   (prinl "abc")
   (prin "ab" "\r" "\n" "cd") )
(in (tmp "line")
   (test '((a b) (c d e) f g h) (line NIL 2 3))
   (test '((a b)) (line NIL 2 3))
   (test '("ab" "cde" "f" "g" "h") (line T 2 3))
   (test '("a") (line T 2 3))
   (test '("ab" "c") (line T 2 3))
   (test "ab" (line T))
   (test "cd" (line T))
   (test NIL (line T)) )
(out (tmp "from")
   (prin "xaacab:rest") )
(in (tmp "from")
   (test "cab" (from "aab" "cab"))
   (test '(":" "r" "e" "s" "t") (till "x"))
   (test NIL (till "x")) )
(out (tmp "echo")
   (prin "1abc2abd3") )
(test "abd"
   (out (tmp "echo2")
      (in (tmp "echo") (echo "abd" "xyz")) ) )
(test "1abc2" (in (tmp "echo2") (till NIL T)))


### print prin rd wr space ###
(test "'a" (sym ''a))
(test "a\\ b" (sym (intern "a b")))
(test "(1 2 .)" (sym (circ 1 2)))
(let L (list 1 2 3)
   (con (cddr L) (cdr L))
   (test "(1 . (2 3 .))" (sym L)) )
(test "priv~tstPrv" (sym (symbols '(priv) (any "tstPrv"))))
(out (tmp "prin") (prin '{A1} "x" 12))
(test "{A1}x12" (in (tmp "prin") (line T)))
(out (tmp "rd") (wr 1 2 3 4 5 6 7 8 9 (+ 1 9)))
(in (tmp "rd")
   (test 258 (rd 2))
   (test 1027 (rd -2))
   (test 21575960585 (rd (+ 2 3)))
   (test 10 (rd 1))
   (test NIL (rd 1)) )
(let N 2
   (test 3 (out "/dev/null" (space 3)))
   (test 2 (out "/dev/null" (space N)))
   (test 2 (out "/dev/null" (space (+ 1 1)))) )
(test 7 (any 7))
(test NIL (char 0))
(out (tmp "tok") (prin "a_b.c d"))
(test 'a_b (in (tmp "tok") (read (pack "_") (pack "."))))
(test '(a_b "+" c) (str "a_b+c" "_"))
(test NIL (str '{A1}))


### key tell ###
(for C '("ä" "€" "😀")
   (test C
      (pipe
         (call "sh" "-c" (pack "printf '" C "' | exec \"$0\" \"$@\"") *CMD "-prin (key 2000)" "-bye")
         (line T) ) ) )
(test T
   (and
      (pre? "a"
         (pipe
            (call "sh" "-c" "printf a | exec \"$0\" \"$@\"" *CMD "-prin (key (+ 1999 1) 'V) V" "-bye")
            (line T) ) )
      T ) )
(off *TstTel1 *TstTel2)
(let P (fork)
   (unless P
      (wait 4000 *TstTel1)
      (sync)
      (sync)
      (tell 0 'setq '*TstTel2 (+ *TstTel1 1))
      (bye) )
   (tell P 'setq '*TstTel1 5)
   (test 6 (wait 4000 *TstTel2))
   (test T (wait 4000 (not (kids)))) )


### echo wait poll ###
(out (tmp "echo3") (prin "abcdef"))
(in (tmp "echo3")
   (test T (out (tmp "echo4") (echo 1 3))) )
(test "bcd" (in (tmp "echo4") (line T)))
(in (tmp "echo3")
   (test NIL (out (tmp "echo4") (echo 10))) )
(in (tmp "echo3")
   (test NIL (out (tmp "echo4") (echo 10 1))) )
(let F (open (tmp "echo3"))
   (test F (wait 1000 T F))
   (test F (poll F))
   (close F) )
(test NIL (wait 10 NIL))
(test NIL (wait (+ 5 5) (= 1 2)))
(test T (and (catch '(NIL) (poll -1)) T))
(test T (and (catch '(NIL) (hear 99999)) T))
(let (A 7  F NIL)
   (test 7 (wait 10 7))
   (test 7 (wait 10 A))
   (test NIL (wait 10 F))
   (test NIL (wait 10 1 F)) )
(let F (pipe (line))
   (test NIL (poll F))
   (out F (prinl))
   (close F) )
(let F (pipe (prin "x"))
   (test F (wait 2000 T F))
   (test F (poll F))
   (close F) )
(test T (wait 4000 (not (kids))))
(out (tmp "echo5") (prin "xaaab"))
(in (tmp "echo5")
   (test "aab" (out (tmp "echo6") (echo "aab"))) )
(test "xa" (in (tmp "echo6") (line T)))
(out (tmp "echo5") (prin "abd"))
(in (tmp "echo5")
   (test "bd" (out (tmp "echo6") (echo "abc" "bd"))) )
(test "a" (in (tmp "echo6") (line T)))


### descriptors and ctl ###
(out (tmp "o1")
   (out (tmp "o2")
      (out -1 (prin "x")) ) )
(test "x" (in (tmp "o1") (line T)))
(in (tmp "o1")
   (in (tmp "o2")
      (test "x" (in -1 (line T))) ) )
(for N (-99 99999)
   (test "Bad FD" (catch '("Bad FD") (in N (char))))
   (test "Bad FD" (catch '("Bad FD") (out N (prin)))) )
(test "Bad FD" (catch '("Bad FD") (in 1 (char))))
(test "Bad FD" (catch '("Bad FD") (out 0 (prin))))
(test NIL (open "/nonexistent/x"))
(test NIL (close 99999))
(let F (open (tmp "o1") T)
   (test "x" (in F (line T)))
   (test F (close F)) )
(test 7 (out NIL 7))
(test 7 (out (tmp "ctl") (ctl T 7)))
(test 7 (in (tmp "ctl") (ctl NIL 7)))
(test 7 (ctl (pack "+" (tmp "ctl2")) 7))
(err "/dev/null"
   (test T (out '("/nonexistent/cmd") T)) )
(let (A 7  F NIL  G T)
   (test T (in (tmp "echo5") (eof G)))
   (test T (in (tmp "echo5") (eof (= 1 1))))
   (test "abd" (in (tmp "echo5") (line G)))
   (test "abd" (in (tmp "echo5") (line (= 1 1))))
   (test "ab" (in (tmp "echo5") (till "d" G)))
   (test "ab" (in (tmp "echo5") (till "d" (= 1 1))))
   (test 7 (pipe (prin 7) (+ 1 2) 7))
   (test 7 (pipe (prin 7) (+ 1 2) A))
   (let H (open (tmp "echo5") G)
      (test H (close H)) )
   (let H (open (tmp "echo5") (= 1 1))
      (test H (close H)) )
   (test 7 (wait 10 (+ 1 2) 7))
   (test NIL (wait 10 (+ 1 2) F))
   (test 7 (tell 'list 7 A))
   (test 7 (in (tmp "echo5") (+ 1 2) 7))
   (test 7 (in (tmp "echo5") (+ 1 2) A))
   (test 7 (ctl NIL (+ 1 2) 7))
   (test 7 (ctl NIL (+ 1 2) A))
   (test 7 (input NIL (+ 1 2) 7))
   (test 7 (input NIL (+ 1 2) A))
   (test 7 (output NIL (+ 1 2) 7))
   (test 7 (output NIL (+ 1 2) A))
   (test 7 (ext 7 (+ 1 2) 7))
   (test 7 (ext 7 (+ 1 2) A))
   (test T (wait 4000 (not (kids)))) )
(test '("ä" "€") (make (output (link @@) (prin "ä€"))))
(test "\"a\\\\b\\\^c\\\"d\^?e\^Af\"" (sym (pack "a\\b\^c\"d" (char 127) "e" (char 1) "f")))
(out (tmp "prin2") (prin (>> -64 1) (1 . 2)))
(test "1844674407370955161612" (in (tmp "prin2") (line T)))
(for V
   (list (1 2 . 3) (circ 1 2) '{A1}
      (pack (need 255 "a")) (pack (need 300 "a")) (pack (need 510 "a")) (pack (need 600 "a"))
      (** 2 2039) (** 2 2100) (** 2 4079) (** 2 5000) )
   (out (tmp "pr3") (pr V))
   (test T (= V (in (tmp "pr3") (rd))))
   (let L (in (tmp "pr3") (make (while (rd 1) (link @))))
      (for N (dec (length L))
         (out (tmp "pr4") (apply wr (head N L)))
         (test NIL (in (tmp "pr4") (rd))) ) ) )
(test "No current fd" (catch '("No current fd") (input NIL (output NIL (ctl NIL 1)))))
(test 1 (out (tmp "ctl3") (input NIL (ctl T 1))))
(test 1 (in (tmp "ctl3") (output NIL (ctl NIL 1))))
(test 1 (in (tmp "ctl3") (out (tmp "ctl4") (ctl T 1))))
(test 1 (out (tmp "ctl4") (in (tmp "ctl3") (ctl NIL 1))))
(test NIL (tell))
(test T (call "test" '{A1}))
(let (A 7  F (tmp "echo5"))
   (test "Bad FD" (catch '("Bad FD") (hear (+ 0 99999))))
   (test "Bad FD" (catch '("Bad FD") (poll (+ 0 99999))))
   (test T (in F (eof 7)))
   (test "abd" (in F (till "x" 7)))
   (test "abd" (in F (line 7)))
   (let H (open F 7)
      (test H (close (+ H 0))) )
   (test "Bad FD" (catch '("Bad FD") (load 99999)))
   (test T (out (tmp "fd") (and (num? (fd 200)) T)))
   (test T (out (tmp "fd") (and (num? (fd (+ 200 1))) T)))
   (test 8 (tell 999999 7 8))
   (test 7 (tell 999999 'list A))
   (test '("a" "b") (make (output 7 (prin "ab") (link "a" "b"))))
   (test NIL (make (output A (prin "ab"))))
   (buf P 64
      (test 2 (plio P 64 7))
      (test 7 (plio (+ P 0))) ) )
(buf P 64
   (let (N 64  L (1 2 3))
      (test 8 (plio P N L))
      (test L (plio P))
      (test 8 (plio P (+ 32 32) (list 1 2 3))) ) )
(off *TstRel *TstRel2 *TstRelDone)
(let B (fork)
   (unless B
      (wait 4000 (and *TstRel *TstRel2))
      (tell)
      (tell 0 'setq '*TstRelDone (+ *TstRel *TstRel2))
      (bye) )
   (unless (fork)
      (tell 'setq '*TstRel2 8)
      (tell B 'setq '*TstRel 7)
      (bye) )
   (test 15 (wait 4000 *TstRelDone))
   (test T (wait 4000 (not (kids)))) )
(let (*Run NIL  *TstT1 NIL  *TstT2 NIL  *TstT3 NIL)
   (task -20 20 7 (setq *TstT1 T) (task -20))
   (task -500 500 7 (setq *TstT2 T) (task -500))
   (test T (wait 4000 *TstT2))
   (test T *TstT1)
   (let F (pipe (prin "x"))
      (task F 7 (in @ (setq *TstT3 (char))) (task F))
      (test "x" (wait 4000 *TstT3))
      (close F) )
   (test T (wait 4000 (not (kids)))) )
(out (tmp "rd2") (wr 1 2 3 4 5 6 7 8 9))
(test 166599134359138271745 (in (tmp "rd2") (rd -9)))
(test NIL (in (tmp "rd2") (rd -10)))


### reader, printer and descriptor edges ###
(for V (list (** 2 500) (pack (need 63 "a")))
   (out (tmp "pr5") (pr V))
   (test T (= V (in (tmp "pr5") (rd)))) )
(out (tmp "pr5") (pr (conc (list 1 2) (circ 3 4))))
(test (1 2 3 4 3) (head 5 (in (tmp "pr5") (rd))))
(out (tmp "empty"))
(let (F (open (tmp "empty"))  G (open (tmp "empty")))
   (hear F)
   (test G (hear G))
   (wait 10)
   (test NIL (poll 1))
   (test T (bool (memq (wait 10 T 1) (1 NIL)))) )
(let (F (open (tmp "echo5"))  G (open (tmp "echo5"))  N 0)
   (in F (char))
   (test F (poll F))
   (task F (inc 'N) (task F))
   (wait 10)
   (test 1 N)
   (task G (inc 'N))
   (test G (wait 10 T G))
   (task G)
   (close G)
   (native "@" "dup2" 'I F G)
   (test G (wait 10 T G))
   (native "@" "dup2" 'I F 900)
   (test 900 (wait 10 T 900))
   (native "@" "close" 'I 900)
   (native "@" "close" 'I G)
   (test NIL (in F (close F) (rd))) )
(test T (and (num? (out (tmp "fd1") (in (tmp "echo5") (fd)))) T))
(test T (and (num? (in (tmp "echo5") (out (tmp "fd1") (fd)))) T))
(test NIL (in '("sleep" "0.2") (wait 10 T (fd))))
(test 7 (wait 10 7))
(test NIL (sync))
(test 7 (err NIL 7))
(test NIL (in (tmp "echo5") (rd 0)))
(test "é" (input "é" (char)))
(let S "q"
   (put S 'a 1)
   (test "q" (input S (char))) )
(test NIL (pipe (prin "  #x") (skip "#")))
(let S (box)
   (test S (any (sym S))) )
(test 'car (symbols '(pico pico) (any "%~car")))
(test "Bad input" (catch '("Bad input") (any "pico~")))
(for S '(")" "{P1}" "{A8}")
   (test "Bad input" (catch '("Bad input") (any S))) )
(test '((a . b)) (any "[(a . b]"))
(test NIL (any "(]"))
(let *Uni T
   (test '(a) (any ",(a)")) )
(test 7 (any "`7"))
(test '(NIL) (str "\"\"" ""))
(test '(NIL) (str "\"" ""))
(test '(a1b) (str "a1b" ""))
(test NIL (str " " "a"))
(test NIL (str NIL))
(let (S (intern "tstPrSym")  R "tstPrStr"  N "77")
   (put S 'a 1)
   (put R 'a 1)
   (put N 'a 1)
   (test "tstPrSym" (pipe (print S) (line T)))
   (test "\"tstPrStr\"" (pipe (print R) (line T)))
   (test "tstPrSymtstPrStr" (pipe (prin S R) (line T)))
   (test 77 (any N))
   (test (77) (str N))
   (test (77) (str N "")) )
(test "12" (pipe (prin (1 . 2)) (line T)))
(test "\\#a" (pipe (print (intern "#a")) (line T)))
(test "a\\1\\" (pipe (print (intern (pack "a" (char 1)))) (line T)))
(test "\\." (pipe (print (intern ".")) (line T)))
(test NIL (any '{A1}))
(test NIL (pipe (prin "a") (eol)))
(test T (pipe (prinl) (eol)))
(test T (pipe NIL (eol)))
(test T (pipe NIL (eof)))
(test NIL (pipe (prin "a") (eof)))
(test '(("a" "b")) (pipe (prin "ab") (line NIL 3)))
(test '(("a" "b")) (pipe (prin "ab") (line NIL 2 3)))
(pipe (prin "ab")
   (char)
   (out (tmp "echo1") (echo)) )
(test "b" (in (tmp "echo1") (line T)))
(test NIL (pipe (prin "abcq") (out (tmp "echo2") (echo "abcd" "bce" "cf"))))
(test "abcq" (in (tmp "echo2") (line T)))
(test "NIL" (pipe (print (rewind)) (line T)))
(setq *TstBuf (native "@" "malloc" 'P 64))
(test 2 (plio `*TstBuf 64 7))
(test 7 (plio *TstBuf))
(native "@" "free" NIL *TstBuf)
(test 7 (in (list "sh" "-c" "echo 7 | exec \"$0\" \"$@\"" *CMD "-println (read)" "-bye") (read)))
(test (1114112 233)
   (in
      (list "sh" "-c" "printf '\\377\\303\\251' | exec \"$0\" \"$@\"" *CMD
         "-println (char (key)) (char (key))" "-bye" )
      (list (read) (read)) ) )
(test 7 (in (list *CMD "-load T" "-println 7" "-bye") (read)))
(test NIL (in (list *CMD "-println (tell 'list 1)" "-bye") (read)))
(test 0
   (prog
      (call *CMD
         "-catch 'x (unless (fork) (unless (fork) (bye)) (wait 200) (bye))"
         "-wait 400"
         "-bye" )
      @@ ) )
(when (= *CPU (in '("uname" "-m") (line T)))
   (test T
      (in
         (list "sh" "-c" "exec \"$0\" \"$@\" 2>&1 <&- >&-" *CMD
            "-out 2 (println (and (pre? \"Pipe error\" (catch '(\"Pipe error\") (pipe (prinl) (read)))) T))"
            "-bye" )
         (read) ) ) )
(test "-> 3"
   (in
      (list "sh" "-c" "echo '(+ 1 2)' | exec \"$0\" \"$@\"" *CMD
         "-setq *Prompt '((quote . tstPrompt))" "-put 'tstPrompt 'a 1" )
      (line T) ) )
(test NIL (out (tmp "cls") (prin "abc") (close (fd)) (flush)))
(test NIL (in (tmp "cls") (line T)))
(test NIL
   (in (list "sh" "-c" "sleep 0.3 | exec \"$0\" \"$@\"" *CMD "-println (key 10)" "-bye")
      (read) ) )
(test NIL (pipe (prin "ab") (char) (eol)))
(test NIL (pipe (prin "ab") (char) (eof)))
(test NIL (pipe (prin "abce") (out (tmp "echo3") (echo "cy" "bcx" "abcd"))))
(test "abce" (in (tmp "echo3") (line T)))
(test "12" (pipe (prin (1 2)) (line T)))
(test "ok"
   (in (list "sh" "-c" "echo \"7 T (prinl 'ok) 8\" | exec \"$0\" \"$@\"" *CMD "-load NIL" "-bye")
      (from "ok") ) )
(out (tmp "num.l") (prinl 7))
(test 7 (load (tmp "num.l")))
(let P (fork)
   (unless P
      (wait 2000)
      (bye) )
   (let S 7
      (test 7 (tell P S)) )
   (kill P) )
(test '(NIL T)
   (in
      (list *CMD
         "-out \"/dev/null\" (out \"/dev/null\" (in \"/dev/null\"))"
         "-buf P 8 (%@ \"pipe\" 'I P) (let (R (struct P 'I)  W (struct (+ P 4) 'I)) (println (wait 10 T R)) (%@ \"write\" 'I W \"a\" 1) (println (= R (wait 10 T R))))"
         "-bye" )
      (list (read) (read)) ) )


### REPL on a pseudo terminal ###
(alarm 30 (quit "pty timeout"))
(test '("foo -- Undefined" "-> 7" "-> 3" "-> 42" "-> 3" "-> T" "+ " "-> T")
   (pipe
      (call "sh" "-c"
         "(printf '(foo)\\n(+ 3 4)\\n(! + 1 2)\\n(e)\\n(e (* 6 7))\\n\\n(call \"true\")\\n(call \"sh\" \"-c\" \"kill -STOP $$\")\\n\\n(bye)\\n'; sleep 1) | exec \"$0\" \"$@\" 2>&1"
         *CMD "-ctty" "+" )
      (list
         (from "foo -- Undefined")
         (from "-> 7")
         (from "-> 3")
         (from "-> 42")
         (from "-> 3")
         (from "-> T")
         (from "+ ")
         (from "-> T") ) ) )
(out (tmp "pty.in")
   (mapc prinl
      '("7" "tstUnbound" "(! . 7)" "(e)" "(e 1 8)" ""
         "(output NIL (! + 1 2))" "(e)" "" "(input NIL (! + 1 2))" "(e)" ""
         "(raw)" "(raw T)" "(raw NIL)" "(history (quote (\"a\" \"b\")))" "(tty 1 7)" "(bye)" ) ) )
(let F (pack "(cat " (tmp "pty.in") "; sleep 1) | exec \"$0\" \"$@\" 2>&1")
   (test
      '("-> 7" "-> NIL" "-> 7" "-> 8" "-> 7" "-> 3" "-> 3" "-> 3" "-> 3"
         "-> NIL" "-> T" "-> NIL" "-> ((\"a\" \"b\"))" "-> 7" )
      (pipe
         (call "sh" "-c" F *CMD "-ctty" "+")
         (mapcar from
            '("-> 7" "-> NIL" "-> 7" "-> 8" "-> 7" "-> 3" "-> 3" "-> 3" "-> 3"
               "-> NIL" "-> T" "-> NIL" "-> ((\"a\" \"b\"))" "-> 7" ) ) ) ) )
(out (tmp "pty2.in")
   (prinl "(+ 1")
   (prin (char 4)) )
(let F (pack "(cat " (tmp "pty2.in") "; sleep 1) | exec \"$0\" \"$@\" 2>&1")
   (test "   "
      (pipe (call "sh" "-c" F *CMD "-ctty") (from "   ")) ) )
(let F "(printf '(+ 1\\n'; sleep 0.5; printf '\\004'; sleep 0.5; printf '(+ 2 3)\\n(bye)\\n'; sleep 1) | exec \"$0\" \"$@\" 2>&1"
   (test "-> 5"
      (pipe (call "sh" "-c" F *CMD "-ctty" "+") (from "-> 5")) ) )
(let F "(sleep 0.5; printf '\\004'; sleep 1) | \"$0\" \"$@\" 2>&1; echo STATUS $?"
   (test 0
      (pipe (call "sh" "-c" F *CMD "-ctty" "+") (from "STATUS ") (read)) ) )
(out (tmp "pty3.in")
   (mapc prinl '("(raw T)" "(raw)" "(! . 7)" "" "(raw NIL)" "(bye)")) )
(let F (pack "(cat " (tmp "pty3.in") "; sleep 1) | exec \"$0\" \"$@\" 2>&1")
   (test '("-> T" "-> T" "-> 7" "-> NIL")
      (pipe
         (call "sh" "-c" F *CMD "-ctty" "+")
         (mapcar from '("-> T" "-> T" "-> 7" "-> NIL")) ) ) )
(out (tmp "pty4.in")
   (mapc prinl
      '(".5" "(! . 7)" "(e (setq *TstE 1) *TstE)" "(e *TstE (+ 1 2))"
         "(output NIL (e))" "(input NIL (e))" "(cons 'u (up 1))" ""
         "(let X 5 (! . X))" "(e)" "" "(call \"/nonexistent/cmd\")" "(bye)" ) ) )
(let F (pack "(cat " (tmp "pty4.in") "; sleep 1) | exec \"$0\" \"$@\" 2>&1")
   (test '("-> 1" "-> 3" "-> 7" "-> 7" "-> (u)" "-> 7" "-> 5" "-> 5" "-> NIL")
      (pipe
         (call "sh" "-c" F *CMD "-ctty" "+")
         (mapcar from '("-> 1" "-> 3" "-> 7" "-> 7" "-> (u)" "-> 7" "-> 5" "-> 5" "-> NIL")) ) ) )
(alarm 0)
(out (tmp "brk.l")
   (mapc println
      '((let A 7
            (println (! . 7) (! . A) (!! 1 . 8) (!! A . A) (!! (= 1 2) . 9)) )
         (bye) ) ) )
(test (7 7 8 7 9)
   (in (list *CMD (tmp "brk.l") "+") (make (while (skip) (link (read))))) )


### OS failures ###
(err "/dev/null"
   (test NIL (in '("/nonexistent/cmd") (read))) )
(test "Open error" (catch '("Open error") (out "/nonexistent/x" (prinl 1))))
(test "Open error" (catch '("Open error") (out "+/nonexistent/x" (prinl 1))))
(for C
   '("(in '(\"true\") (read))" "(out '(\"cat\") (prinl 1))" "(pipe (prinl 1) (read))" "(fork)")
   (test "Pipe error"
      (pipe
         (call "bash" "-c" "ulimit -n 64; exec \"$0\" \"$@\" 2>&1" *CMD
            (pack
               "-let L (make (while (open \"/dev/null\") (link @))) "
               "(prin (catch '(\"Pipe error\") " C "))" )
            "-bye" )
         (line T) ) ) )
(for C '("(in '(\"true\") (read))" "(out '(\"cat\") (prinl 1))")
   (test "Can't fork"
      (pipe
         (if (= *OS "Linux")
            (call *CMD
               "-call \"prlimit\" \"--nproc=1\" \"--pid\" (pack *Pid)"
               (pack "-prin (catch '(\"Can't fork\") " C ")")
               "-bye" )
            (call "bash" "-c" "ulimit -u 1; exec \"$0\" \"$@\" 2>&1" *CMD
               (pack "-prin (catch '(\"Can't fork\") " C ")") "-bye" ) )
         (line T) ) ) )


### injected OS failures ###
(when (= *OS "Linux")
   (call "sh" "-c" "exec ${CC:-cc} -shared -fPIC -o \"$0\" \"$1\"" (tmp "fail.so") (pack *PWD "/test/fail.c"))
   (out (tmp "osf") (prinl "abc"))
   (setq *TstFail
      '(de tstFail (Fun Fd Err Skip Cnt . Prg)
         (native "@" "failNext" NIL Fun Fd Err Skip Cnt)
         (prog1
            (catch '(NIL) (run Prg))
            (native "@" "failNext" NIL "" -1 0 0 0) ) )
      *TstFails
      '(de tstFails (Specs . Prg)
         (for S Specs
            (apply native S "@" "failNext" NIL) )
         (prog1
            (catch '(NIL) (run Prg))
            (native "@" "failNext" NIL "" -1 0 0 0) ) ) )
   (out (tmp "fail.l")
      (println *TstFail)
      (mapc println
         '((setq F `(tmp "osf")  G `(tmp "osg"))
            (println (tstFail "fcntl" -1 5 0 1 (open F)))
            (println (in F (tstFail "fcntl" -1 4 0 1 (ctl NIL 7))))
            (println (in F (tstFail "fcntl" -1 5 0 1 (ctl NIL 7))))
            (println (out G (tstFail "fcntl" -1 4 0 1 (ctl T 7))))
            (println (out G (tstFail "fcntl" -1 5 0 1 (ctl T 7))))
            (println (in F (tstFail "read" -1 4 0 1 (char))))
            (println (in F (tstFail "read" -1 5 0 1 (char))))
            (for E (4 11 5)
               (let H (open F)
                  (println (= H (tstFail "read" -1 E 0 1 (poll H))))
                  (close H) ) )
            (for E (4 0 5 9 32 104)
               (println (tstFail "write" -1 E 0 1 (out G (prin "abc"))) (in G (line T))) )
            (println (tstFail "waitpid" -1 4 0 1 (in '("true") (read))))
            (println (tstFail "waitpid" -1 10 0 1 (in '("true") (read))))
            (for E (4 5)
               (let H (open F)
                  (println (tstFail "poll" -1 E 0 1 (= H (poll H))))
                  (close H) ) )
            (println (tstFail "poll" -1 5 0 1 (wait 10)))
            (println (tstFail "pipe" -1 24 0 1 (in '("true") (read))))
            (println (tstFail "pipe" -1 24 0 1 (out '("cat") (prinl))))
            (println (tstFail "pipe" -1 24 0 1 (pipe (prinl) (read))))
            (println (tstFail "socketpair" -1 24 0 1 (pipe (prinl))))
            (println (tstFail "pipe" -1 24 0 1 (fork)))
            (println (tstFail "pipe" -1 24 1 1 (fork)))
            (println (tstFail "pipe" -1 24 1 1 (fork)))
            (println (tstFail "openpty" -1 5 0 1 (ctty)))
            (println (tstFail "open" -1 4 0 1 (in F (char))))
            (println (tstFail "open" -1 4 0 1 (out G 7)))
            (println (tstFail "open" -1 4 0 1 (err G 7)))
            (println (tstFail "open" -1 4 0 1 (ctl G 7)))
            (println (and (num? (tstFail "open" -1 4 0 1 (open F))) T))
            (let H (open F)
               (println (= H (tstFail "close" -1 4 0 1 (close H)))) )
            (let H (open F)
               (println (tstFail "close" -1 5 0 1 (close H))) )
            (bye) ) ) )
   (test
      '("SETFD Input/output error" 7 "File lock: Input/output error" 7 "File lock: Input/output error"
         "a" NIL T NIL T
         "abc" "abc" "abc" "abc" "bytes write: Input/output error" NIL "abc" NIL "abc" NIL "abc" NIL
         NIL "Close error: No child processes" T "Select error: Input/output error" "Select error: Input/output error"
         "Pipe error: Too many open files" "Pipe error: Too many open files" "Pipe error: Too many open files"
         "Pipe error: Too many open files" "Pipe error: Too many open files" "Pipe error: Too many open files"
         "Pipe error: Too many open files" "Can't open PTY: Input/output error"
         "a" 7 7 7 T T NIL )
      (in (list "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "fail.l"))
         (make (while (skip) (link (read)))) ) )
   (for X
      '(("fwrite" 0 NIL "Log write: Input/output error")
         ("fsync" 0 NIL "Transaction fsync error: Input/output error")
         ("pwrite" 0 NIL "DB write: Input/output error")
         ("fsync" 1 NIL "DB fsync error: Input/output error")
         ("ftruncate" 0 NIL "Log truncate error: Input/output error")
         ("fwrite" 0 T "Journal write: Input/output error") )
      (out (tmp "faildb.l")
         (println *TstFail)
         (println
            (if (caddr X)
               (list 'pool (tmp "osd" (car X)) (2) (tmp "osd.jnl"))
               (list 'pool (tmp "osd" (car X) (cadr X)) (2) NIL (tmp "osd" (car X) (cadr X) ".log")) ) )
         (println '(set (new T) 1))
         (println (list 'println (list 'tstFail (car X) -1 5 (cadr X) 1 '(commit))))
         (println '(bye)) )
      (test (cadddr X)
         (in (list "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "faildb.l"))
            (read) ) ) )
   (out (tmp "sig.l")
      (println *TstFail)
      (mapc println
         '((setq F `(tmp "osf")  G `(tmp "osg")  *SigCnt 0  *Sig1 '((inc '*SigCnt)))
            (println (in F (tstFail "read" -1 -10 0 1 (char))))
            (let H (open F)
               (println (= H (tstFail "read" -1 -10 0 1 (poll H))))
               (close H) )
            (println (tstFail "write" -1 -10 0 1 (out G (prin "abc"))))
            (println (tstFail "waitpid" -1 -10 0 1 (in '("true") (read))))
            (println (tstFail "open" -1 -10 0 1 (in F (char))))
            (println (tstFail "open" -1 -10 0 1 (out G 7)))
            (println (tstFail "open" -1 -10 0 1 (err G 7)))
            (println (tstFail "open" -1 -10 0 1 (ctl G 7)))
            (println (and (num? (tstFail "open" -1 -10 0 1 (open F))) T))
            (let H (open F)
               (println (= H (tstFail "close" -1 -10 0 1 (close H)))) )
            (println *SigCnt)
            (bye) ) ) )
   (test '("a" T "abc" NIL "a" 7 7 7 T T 10)
      (in (list "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "sig.l"))
         (make (while (skip) (link (read)))) ) )
   (out (tmp "fail2.l")
      (println '(native "@" "failNext" NIL "write" 2 5 0 1))
      (println '(out 2 (prin "x"))) )
   (test 512
      (prog
         (call "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "fail2.l"))
         @@ ) )
   (out (tmp "fam.l")
      (println *TstFail)
      (mapc println
         '((de tstNop @ T)
            (off *Go *Done)
            (unless (setq P (fork))
               (wait 8000 *Go)
               (out `(tmp "famc")
                  (println *A *B *C)
                  (println (tstFail "write" -1 4 0 1 (sync)))
                  (tell)
                  (println (tstFail "write" -1 0 0 1 (sync)))
                  (tell)
                  (println (tstFail "write" -1 5 0 1 (sync)))
                  (println (tstFail "write" -1 4 0 1 (tell 0 'tstNop)))
                  (tell 0 'setq '*Done T)
                  (println (tstFail "write" -1 32 0 1 (tell 0 'tstNop))) )
               (bye) )
            (println (tstFail "write" -1 4 0 1 (tell 'setq '*A 1)))
            (println (tstFail "write" -1 0 0 1 (tell 'setq '*B 2)))
            (println (tstFail "write" -1 5 0 1 (tell 'setq '*D 4)))
            (println (tstFail "write" -1 11 0 1 (tell 'setq '*C 3)))
            (tell 'setq '*Go T)
            (println (tstFail "read" -1 0 0 4 (wait 8000 *Done)))
            (println (tstFail "write" -1 104 0 1 (tell 'setq '*E 5)))
            (println (do 800 (T (not (kill P 0)) T) (wait 10)))
            (bye) ) ) )
   (test '(1 2 "child write: Input/output error" 3 T 5 T)
      (in (list "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "fam.l"))
         (make (while (skip) (link (read)))) ) )
   (test '(1 2 3 T T "sync write: Input/output error" tstNop tstNop)
      (in (tmp "famc") (make (while (skip) (link (read))))) )
   (out (tmp "sig2.l")
      (println *TstFail)
      (mapc println
         '((load NIL)
            (println (in `(tmp "osf") (tstFail "read" -1 -2 0 1 (char))))
            (bye) ) ) )
   (test '("a")
      (in
         (list "sh" "-c" "exec \"$0\" \"$@\" </dev/null"
            "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "sig2.l") )
         (make (while (skip) (link (read)))) ) )
   (out (tmp "fam2.l")
      (println *TstFail)
      (println *TstFails)
      (mapc println
         '((de tstKid ()
               (off *Go *F *A *B)
               (unless (setq P (fork))
                  (loop
                     (T (not (wait 2000 *Go)) (bye))
                     (off *Go)
                     (tell 0 'setq '*F (+ 10 (or *A 0) (or *B 0))) ) ) )
            (de tstStep (Ms . Specs)
               (off *F)
               (tstFails Specs (tell 'setq '*Go T) (wait Ms *F)) )
            (tstKid)
            (println (tstStep 4000 ("read" -1 11 0 1)))
            (println (tstStep 4000 ("read" -1 -10 0 1)))
            (println (tstStep 4000 ("read" -1 -10 1 1)))
            (println (tstStep 4000 ("read" -1 0 0 1) ("read" -1 -10 0 1)))
            (println (tstStep 4000 ("read" -1 0 1 1)))
            (off *F)
            (println
               (tstFail "write" -1 11 0 1
                  (tell 'setq '*A 1)
                  (tell 'setq '*B 2)
                  (tell 'setq '*Go T)
                  (wait 4000 *F) ) )
            (println (tstStep 200 ("read" -1 5 1 1)))
            (kill P)
            (tstKid)
            (println (tstStep 200 ("read" -1 5 0 1)))
            (kill P)
            (tstKid)
            (println (tstStep 200 ("read" -1 0 0 1) ("read" -1 5 0 1)))
            (kill P)
            (tstKid)
            (println (tstStep 200 ("write" -1 11 0 1) ("write" -1 32 0 1)))
            (kill P)
            (println (do 400 (T (not (kill P 0)) T) (wait 10)))
            (bye) ) ) )
   (test (10 10 10 10 10 13 NIL NIL NIL NIL T)
      (in (list "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "fam2.l"))
         (make (while (skip) (link (read)))) ) )
   (out (tmp "fam3.l")
      (println *TstFail)
      (mapc println
         '((off *Go *R *X)
            (unless (setq P (fork))
               (wait 4000 *Go)
               (out `(tmp "fam3c")
                  (println (tstFail "write" -1 -10 0 1 (sync)))
                  (tell)
                  (tell 0 'setq '*R T)
                  (call "sleep" "0.3")
                  (println (sync) *X)
                  (println (tstFail "write" -1 32 0 1 (tell))) )
               (bye) )
            (tell 'setq '*Go T)
            (println (wait 4000 *R))
            (tell 'setq '*X 1)
            (println (do 400 (T (not (kill P 0)) T) (wait 10)))
            (bye) ) ) )
   (test '(T T)
      (in (list "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "fam3.l"))
         (make (while (skip) (link (read)))) ) )
   (test '(T T 1 NIL)
      (in (tmp "fam3c") (make (while (skip) (link (read))))) )
   (pool (tmp "osdb") (2))
   (pool)
   (let B (in (tmp "osdb@") (make (do 512 (link (rd 1)))))
      (out (tmp "oslog0")
         (wr 0 0 64 0 0 0 0 0)
         (apply wr (tail 256 B))
         (wr 255 255) ) )
   (out (tmp "faillog.l")
      (println *TstFail)
      (println *TstFails)
      (mapc println
         '((de tstLog (Fun Skip)
               (call "cp" `(tmp "oslog0") `(tmp "oslog"))
               (tstFail Fun -1 5 Skip 1 (pool `(tmp "osdb") (2) NIL `(tmp "oslog"))) )
            (println (tstLog "fread" 0))
            (println (tstLog "fread" 3))
            (println (tstLog "fread" 4))
            (println (tstLog "fread" 5))
            (println (tstLog "freadBad" 3))
            (println (tstLog "pwrite" 0))
            (pool `(tmp "osdb2"))
            (println (tstFail "fcntl" -1 5 0 1 (lock)))
            (println (tstFails '(("fcntl" -1 11 0 1)) (lock)))
            (println (tstFails '(("fcntl" -1 11 0 1) ("fcntl" -1 4 0 1)) (lock)))
            (println (tstFails '(("fcntl" -1 11 0 1) ("fcntl" -1 5 0 1)) (lock)))
            (bye) ) ) )
   (test
      '(T "Bad Journal" "Bad Journal" "Bad Journal" "Bad Journal" "DB write: Input/output error"
         "File lock: Input/output error" NIL NIL "File lock: Input/output error" )
      (in
         (list "sh" "-c" "exec \"$0\" \"$@\" 2>/dev/null"
            "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "faillog.l") )
         (make (while (skip) (link (read)))) ) )
   (out (tmp "fail2.l")
      (println *TstFail)
      (println *TstFails)
      (mapc println
         '((println (tstFail "waitpidNb" -1 5 0 1 (call "true")))
            (out `(tmp "ctty2") (println (tstFails '(("poll" -1 -10 0 1) ("poll" -1 5 0 1)) (ctty))))
            (bye) ) ) )
   (test "wait pid"
      (in (list "env" (pack "LD_PRELOAD=" (tmp "fail.so")) *CMD (tmp "fail2.l"))
         (read) ) )
   (test T (in (tmp "ctty2") (read)))
   (test "Size overflow"
      (in
         (list *CMD
            "-unless (fork) (buf B 8 (struct B NIL (cons *Pid 4) (cons 999999 4)) (%@ \"write\" 'I (struct (%@ \"dlsym\" 'P 0 \"$Tell\") 'I) B 8)) (wait 2000) (bye)"
            "-println (catch '(\"Size overflow\") (wait 2000))"
            "-bye" )
         (read) ) )
   (out (tmp "wrcld.l")
      (mapc println
         '((let P (fork)
               (unless P
                  (kill *Pid 19)
                  (bye) )
               (let S (pack (need 3000 "a"))
                  (println (catch '("Size overflow") (loop (tell P 'setq '*X S)))) )
               (kill P 9)
               (bye) ) ) ) )
   (when (= *CPU (in '("uname" "-m") (line T)))
      (test "Size overflow"
         (in (list "sh" "-c" "ulimit -t 60; exec \"$0\" \"$@\"" *CMD (tmp "wrcld.l"))
            (read) ) ) ) )
(out (tmp "ff") (wr 97 255))
(test (list "a" (char T)) (in (tmp "ff") (list (char) (char))))
