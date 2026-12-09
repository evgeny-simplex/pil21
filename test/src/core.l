### c[ad]r 4 levels ###
(let S '((((a . b) . (c . d)) . ((e . f) . (g . h))) . (((i . j) . (k . l)) . ((m . n) . (o . p))))
   (test 'a (caaaar S))
   (test 'i (caaadr S))
   (test 'e (caadar S))
   (test 'm (caaddr S))
   (test 'c (cadaar S))
   (test 'g (caddar S))
   (test 'b (cdaaar S))
   (test 'j (cdaadr S))
   (test 'f (cdadar S))
   (test 'n (cdaddr S))
   (test 'd (cddaar S))
   (test 'l (cddadr S))
   (test 'h (cdddar S)) )


### Errors ###
(test "Bad argument" (catch '("Bad argument") (put 7 'a 1)))
(test "Small number expected" (catch '("Small number expected") (nth (1 2 3) 'a)))
(test "Number expected" (catch '("Number expected") (+ 1 'a)))
(test "Symbol expected" (catch '("Symbol expected") (name 7)))
(test "Atom expected" (catch '("Atom expected") (char (1 2))))
(test "Cons pair expected" (catch '("Cons pair expected") (con 7 1)))
(test "List expected" (catch '("List expected") (cdr 7)))
(test "Variable expected" (catch '("Variable expected") (car 7)))
(test "Protected" (catch '("Protected") (setq NIL 1)))
(test "Div/0" (catch '("Div/0") (/ 1 0)))
(test "Not making" (catch '("Not making") (link 1)))
(test "EOF Overrun" (catch '("EOF Overrun") (any "\"abc")))
(test "Bad input" (catch '("Bad input") (any "{P1}")))
(test "Bad FD" (catch '("Bad FD") (poll 999)))
(test "Bad DB file" (catch '("Bad DB file") (new 9)))
(unless *DB (test "Bad DB file" (catch '("Bad DB file") (new T))))


### input ###
(test "Symbol expected" (catch '("Symbol expected") (input 7 (char))))
(test "Char expected"
   (catch '("Char expected")
      (input "abcdefghijklmnopqrstuvwxyz" (char)) ) )


### put (list) ###
(let L (list 1 2 3)
   (test 'x (put L 2 'x))
   (test (1 x 3) L) )
(let L (list (list 'a 1))
   (put L 'a 7)
   (test '((a . 7)) L)
   (test "Item not found" (catch '("Item not found") (put L 'b 2))) )


### co yield ###
(test "Tag expected" (catch '("Tag expected") (co NIL 1)))
(test "Reentrant coroutine" (catch '("Reentrant coroutine") (co T 1)))
(test "Coroutine not found"
   (co 'tstCoErr
      (catch '("Coroutine not found") (yield 1 'tstNoCo)) ) )


### stack ###
(test T (and (num? (fin (stack))) T))
(let L (co 'tstStack (yield (stack)))
   (test 'tstStack (caar L))
   (test T (and (num? (cdar L)) T))
   (test (fin (stack)) (fin L)) )
(co 'tstStack)


### rev ###
(test 8 (rev 4 1))
(test 2147483648 (rev 32 1))


### chop sym (external) ###
(test '("1") (chop '{1}))
(test "{A1}" (sym '{A1}))


### fd eol ###
(test T (and (gt0 (in "@lib.l" (fd))) T))
(test T (in "/dev/null" (eol)))


### this ###
(test 7 (let This NIL (this 7)))


### version ###
(test 3 (length (version T)))
(test "Inadequate PicoLisp version"
   (catch '("Inadequate PicoLisp version") (version (999 1 1))) )


### de (redefined) ###
(de tstRedef () 1)
(de tstRedef () 2)
(test 2 (tstRedef))


### remark ###
(test "-> 3 # 3"
   (in
      (list "sh" "-c"
         (pack "echo '(+ 1 2)' | " *CMD " -'de remark (X) (prin \" # \" X)'") )
      (from "-> ")
      (pack "-> " (line T)) ) )


### $ (trace) ###
(test 3 (let (A 1 B 2) ($ tstTrace (A B) (+ A B))))


### sym (namespace) ###
(symbols (symbols 'tstNsp 'pico))
(intern "car" 'tstNsp)
(test "pico~car" (symbols '(tstNsp pico) (sym 'pico~car)))


### prove (traced) ###
(test '((@X . 3))
   (out "/dev/null" (prove (goal '((equal 3 @X))) '(equal))) )


### lisp ###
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


### gc (empty heaps freed) ###
(test 4 (gc 4))
(test 0 (gc 0))
(test 300000 (length (need 300000)))
