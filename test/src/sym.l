# 04jun25 Software Lab. Alexander Burger

### name ###
(test "abc" (name 'abc))
(test "A123" (name '{A123}))
(let X (box)
   (test NIL (name X)) )


### sp? ###
(test T (sp? " \t\n"))
(test NIL (sp? " abc"))
(test NIL (sp? 123))


### pat? ###
(test `(char '@) (char (pat? '@)))
(test NIL (pat? "ABC"))
(test NIL (pat? 123))


### fun? ###
(test 1000000000 (fun? 1000000000))
(test NIL (fun? 12345678901234567890))
(test '(A B) (fun? '((A B) (* A B))))
(test NIL (fun? '((A B) (* A B) . C)))
(test NIL (fun? (1 2 3 4)))
(test NIL (fun? '((A 2 B) (* A B))))
(test T (fun? '(NIL (* 3 4))))


### getd ###
(test car (getd 'car))
(test '((File . @) (load File))
   (getd 'script) )
(test NIL (getd 1))


### all ###
(test '(test)
   (filter '((S) (= S "test")) (all)) )
(test T (== (cadr (val (car (symbols)))) (all '(NIL))))
(test T (== (cddr (val (car (symbols)))) (all '(NIL . T))))


### symbols nsp ###
(when symbols
   (test T (bool (pair pico)))
   (test '(pico) (symbols 'myLib 'pico)) )

(when symbols
   (one Foo)
   (test 'pico (nsp 'symbols))
   (test 'myLib (nsp 'Foo))
   (test '(myLib pico) (symbols 'pico)) )

(when symbols
   (test 1 myLib~Foo)
   (test NIL (nsp 'myLib~Foo)) )

(test '(tstNsT pico)
   (pipe
      (call *CMD "-symbols T 'tstNsT 'pico" "-println (symbols)" "-bye")
      (read) ) )

### intern ###
(test car (val (intern (pack "c" "a" "r"))))
(test car (val (intern '("c" "a" "r"))))


### ==== ###
(setq *Sym "abc")
(test T (== *Sym "abc"))
(====)
(test NIL (== *Sym "abc"))


### box? ###
(let X (box)
   (test X (box? X)) )
(test NIL (box? 123))
(test NIL (box? 'a))
(test NIL (box? NIL))


### str? ###
(test NIL (str? 123))
(test NIL (str? '{A123}))
(test NIL (str? 'abc))
(test "abc" (str? "abc"))


### zap ###
(test "abc" (str? (zap 'abc)))


### chop ###
(test '("c" "a" "r") (chop 'car))
(test '("H" "e" "l" "l" "o") (chop "Hello"))
(test '("1" "2" "3") (chop 123))
(test (1 2 3) (chop (1 2 3)))
(test NIL (chop NIL))


### pack ###
(test "car is 1 symbol name"
   (pack 'car " is " 1 '(" symbol " name)) )


### glue ###
(test 1 (glue NIL 1))
(test "a" (glue NIL '(a)))
(test "ab" (glue NIL '(a b)))
(test "a,b" (glue "," '(a b)))
(test "a8b" (glue 8 '(a b)))
(test "a123b123c" (glue (1 2 3) '(a b c)))


### text ###
(test "abc XYZ def 123" (text "abc @1 def @2" 'XYZ 123))
(test "aXYZz" (text "a@3z" 1 2 '(X Y Z)))
(test "a@bc.de" (text "a@@bc.@1" "de"))
(test "10.11.12" (text "@A.@B.@C" 1 2 3 4 5 6 7 8 9 10 11 12))
(test "1 2 3 4 5 6 7 8 9 10 11 12"
   (text "@1 @2 @3 @4 @5 @6 @7 @8 @9 @A @B @C" 1 2 3 4 5 6 7 8 9 10 11 12) )


### pre? ###
(test "abcdefg" (pre? "" "abcdefg"))
(test NIL (pre? "abc" ""))
(test "abcdefg" (pre? "abc" "abcdefg"))
(test NIL (pre? "def" "abcdefg"))
(test "abcdefg" (pre? "" "abcdefg"))
(test "7fach" (pre? (+ 3 4) "7fach"))


### sub? ###
(test "abcdefg" (sub? "" "abcdefg"))
(test NIL (sub? "abc" ""))
(test "abcdefg" (sub? "cde" "abcdefg"))
(test "abcdefg" (sub? "def" "abcdefg"))
(test NIL (sub? "abb" "abcdefg"))
(test "abcdefg" (sub? "" "abcdefg"))
(test 0 (sub? "" "abc") @@)
(test 1 (sub? "a" "abc") @@)
(test 2 (sub? "b" "abc") @@)
(test 2 (sub? "bc" "abcXabc") @@)
(test 2 (sub? "bc" "abcXabc" 2) @@)
(test 6 (sub? "bc" "abcXabc" 3) @@)


### val ###
(let L '(a b c)
   (test '(a b c) (val 'L))
   (test 'b (val (cdr L))) )


### set ###
(use L
   (test '(a b c) (set 'L '(a b c)))
   (test 999 (set (cdr L) 999))
   (test '(a 999 c) L) )


### setq ###
(use (A B)
   (test (123 123)
      (setq  A 123  B (list A A)) )
   (test 123 A)
   (test (123 123) B) )


### swap ###
(let (A 1  L (1 2 3))
   (test 1 (swap 'A 7))
   (test 7 (swap 'A 'xyz))
   (test 3 (swap (cddr L) A))
   (test (1 2 xyz) L) )


### xchg ###
(let (A 1  B 2  C '(a b c))
   (test 2 (xchg 'A C  'B (cdr C)))
   (test 'a A)
   (test 'b B)
   (test (1 2 c) C) )


### on off onOff zero one ###
(use (A B)
   (test T (on A B))
   (test T A)
   (test T B)
   (test NIL (off A))
   (test NIL A)
   (test NIL (onOff B))
   (test NIL B)
   (test T (onOff A B))
   (test T A)
   (test T B)
   (test 0 (zero A B))
   (test 0 A)
   (test 0 B)
   (test 1 (one A B))
   (test 1 A)
   (test 1 B) )


### default ###
(let (A NIL  B NIL)
   (test 2 (default A 1  B 2))
   (test A 1)
   (test B 2)
   (test 2 (default A 7  B 8))
   (test A 1)
   (test B 2) )


### push push1 pop ++ shift cut ###
(let L NIL
   (test 0 (push 'L 4 3 2 1 0))
   (test L (0 1 2 3 4))
   (test (1 2 3 4) (shift 'L))
   (test 0 (push1 'L 0))
   (test 1 (push1 'L 1))
   (test L (0 1 2 3 4))
   (test 0 (pop 'L))
   (test 1 (++ L))
   (test (2 3) (cut 2 'L))
   (test (4) L) )

### push1q ###
(let L NIL
   (test (2) (push1q 'L 'a (1) 'b (2)))
   (test (1) (push1q 'L 'b (1)))
   (test '((1) (2) b (1) a) L) )

### del ###
(let (L '((a b c) (d e f))  S (new))
   (put S 'lst L)
   (test '((a b c)) (del '(d e f) 'L))
   (test '(a b c) (del 'x L))
   (test '(a c) (del 'b L))
   (with S
      (test '((a b c)) (del '(d e f) (:: lst)))
      (test NIL (del '(a b c) (:: lst)))
      (test NIL (: lst)) ) )
(let L (1 1 2 3 1 2 3)
   (test (2 3 2 3) (del 1 'L T)) )


### queue ###
(let A NIL
   (test 1 (queue 'A 1))
   (test 2 (queue 'A 2))
   (test 3 (queue 'A 3))
   (test (1 2 3) A) )


### fifo ###
(let X NIL
   (test 1 (fifo 'X 1))
   (test 3 (fifo 'X 2 3))
   (test 1 (fifo 'X))
   (test 2 (fifo 'X))
   (test 3 (fifo 'X)) )


### rid ###
(let E (1 . 2)
   (test 2 (rid 'E 1)) )
(let E (1 2 3 2 4 . 2)
   (test (1 3 4) (rid 'E 2))
   (test (3 4) (rid 'E 1))
   (test (3) (rid 'E 4))
   (test (3) (rid 'E 7))
   (test NIL (rid 'E 3)) )
(let E NIL
   (fifo 'E 1 2 3 2 4 2)
   (test (2 1 2 3 2 4 . @Z) E)
   (test (4 1 3 . @Z) (rid 'E 2)) )


### idx lup ###
(let X NIL
   (test NIL (idx 'X 'd T))
   (test NIL (idx 'X (2 . f) T))
   (test NIL (idx 'X (3 . g) T))
   (test NIL (idx 'X '(a b c) T))
   (test NIL (idx 'X 17 T))
   (test NIL (idx 'X 'A T))
   (test '(d . @) (idx 'X 'd T))
   (test NIL (idx 'X T T))
   (test '(A) (idx 'X 'A))
   (test '(17 A d (2 . f) (3 . g) (a b c) T)
      (idx 'X) )
   (test (2 . f) (lup X 2))
   (test '((2 . f) (3 . g)) (lup X 1 4))
   (test '(17 . @) (idx 'X 17 NIL))
   (test '(A d (2 . f) (3 . g) (a b c) T)
      (idx 'X) )
   (off X)
   (for N '((4 . D) 3 (2 . B) Y (3 . C) Z (6 . F) 7 (7 . G) X (1 . A) T (5 . E) 5)
      (idx 'X N T) )
   (test '(3 5 7 X Y Z (1 . A) (2 . B) (3 . C) (4 . D) (5 . E) (6 . F) (7 . G) T)
      (idx 'X) )
   (test '((3 . C) (4 . D) (5 . E))
      (lup X 3 5) )
   (test '((1 . A) (2 . B) (3 . C) (4 . D) (5 . E) (6 . F) (7 . G))
         (lup X 0 9) ) )


### enum enum? ###
(let E NIL
   (for (I . S) '(a b c d e f g h i j k l m n o)
      (set (enum 'E I) S) )
   (test '(a (b (d (h) l) f (j) n) c (e (i) m) g (k) o)
      E )
   (test '(a b c d e f g h i j k l m n o)
      (make (for I 15 (link (val (enum 'E I))))) )
   (test NIL
      (enum 'E 0) )
   (test '((8 . h) (4 . d) (12 . l) (2 . b) (10 . j) (6 . f) (14 . n) (1 . a) (9 . i) (5 . e) (13 . m) (3 . c) (11 . k) (7 . g) (15 . o))
      (enum 'E) )
   (test '((h . 8) (d . 4) (l . 12) (b . 2) (j . 10) (f . 6) (n . 14) (a . 1) (i . 9) (e . 5) (m . 13) (c . 3) (k . 11) (g . 7) (o . 15))
      (enum 'E T) )
   (test '(g . @) (enum? E 7))
   (test NIL (enum? E 16)) )

(let G NIL
   (for I 4
      (for J 4
         (set (enum 'G I J) (* I J)) ) )
   (test (1 . @) (enum? G 1 1))
   (test (6 . @) (enum? G 2 3))
   (test (12 . @) (enum? G 3 4))
   (test NIL (enum? G 5))
   (test NIL (enum? G 1 5)) )

### put get prop ; =: : :: putl getl ###
(let (A (box)  B (box A)  C (box (cons A B)))
   (put B 'a A)
   (put C 'b B)
   (put A 'x 1)
   (put B 'a 'y 2)
   (put C 0 -1 'a 'z 3)
   (test '(NIL . p) (prop 'A 'p))
   (test 1 (get A 'x))
   (test 1 (; A x))
   (test 2 (with A (: y)))
   (test 2 (get A 'y))
   (test 2 (; A y))
   (test 2 (with B (: 0 y)))
   (test 2 (get B 0 'y))
   (test 2 (; B 0 y))
   (test 3 (with C (: b a z)))
   (test 3 (with C (: 0 1 z)))
   (test 3 (with C (: 0 -1 a z)))
   (test 3 (get C 0 1 'z))
   (test 3 (get C 0 -1 'a 'z))
   (test 3 (; C 0 -1 a z))
   (test 1 (push (prop 'A 'p) 1))
   (test 1 (with 'A (pop (:: p))))
   (test NIL (get 'A 'p))
   (test (3 . z) (prop C 0 -1 'a 'z))
   (test 9 (with C (=: 0 -1 a z (* 3 3))))
   (test (9 . z) (with C (:: 0 -1 a z)))
   (test (putl C 0 -1 'a '((1 . x) (2 . y))) (flip (getl C 'b 0))) )

(test NIL (get (1 2 3) 0))
(test 1 (get (1 2 3) 1))
(test 3 (get (1 2 3) 3))
(test NIL (get (1 2 3) 4))
(test (3) (get (1 2 3) -2))
(test 1 (get '((a (b . 1) (c . 2)) (d (e . 3) (f . 4))) 'a 'b))
(test 4 (get '((a (b . 1) (c . 2)) (d (e . 3) (f . 4))) 'd 'f))


### wipe ###
(let X (box (1 2 3 4))
   (put X 'a 1)
   (put X 'b 2)
   (test (1 2 3 4) (val X))
   (test '((2 . b) (1 . a)) (getl X))
   (wipe X)
   (test NIL (val X))
   (test NIL (getl X)) )

(setq "W" (1 2 3 4))
(put '"W" 'a 1)
(put '"W" 'b 2)
(test (1 2 3 4) "W")
(test '((2 . b) (1 . a)) (getl '"W"))
(wipe '"W")
(test NIL "W")
(test NIL (getl '"W"))


### meta ###
(let A '("B")
   (put '"B" 'a 123)
   (test 123 (meta 'A 'a)) )


### low? ###
(test "a" (low? "a"))
(test NIL (low? "A"))
(test NIL (low? 123))
(test NIL (low? "."))


### upp? ###
(test "A" (upp? "A"))
(test NIL (upp? "a"))
(test NIL (upp? 123))
(test NIL (upp? "."))


### lowc ###
(test "abc" (lowc "ABC"))
(test "äöü" (lowc "ÄÖÜ"))
(test "äöü" (lowc "äöü"))
(test 123 (lowc 123))


### uppc ###
(test "ABC" (uppc "abc"))
(test "ÄÖÜ" (uppc "äöü"))
(test "ÄÖÜ" (uppc "ÄÖÜ"))
(test 123 (lowc 123))


### fold ###
(test "1a2b3" (fold " 1A 2-b/3"))
(test "1a2" (fold " 1A 2-B/3" 3))


### symbols error ###
(test "Bad symbol namespace" (catch '("Bad symbol namespace") (symbols '(car))))


### sym errors ###
(test "Bad argument" (catch '("Bad argument") (put 7 'a 1)))
(test "Symbol expected" (catch '("Symbol expected") (name 7)))
(test "Protected" (catch '("Protected") (setq NIL 1)))


### put (list) ###
(let L (list 1 2 3)
   (test 'x (put L 2 'x))
   (test (1 x 3) L) )
(let L (list (list 'a 1))
   (put L 'a 7)
   (test '((a . 7)) L)
   (test "Item not found" (catch '("Item not found") (put L 'b 2))) )


### chop (external) ###
(test '("1") (chop '{1}))


### sym (namespace) ###
(symbols (symbols 'tstNsp 'pico))
(intern "car" 'tstNsp)
(test "pico~car" (symbols '(tstNsp pico) (sym 'pico~car)))


### argument errors ###
(for E
   '((val 1) (set 1 2) (setq 1 2) (swap 1 2) (xchg 1 'a) (xchg 'a 1)
      (on 1) (off 1) (onOff 1) (zero 1) (one 1) (default 1 2)
      (push 1 2) (push1 1 2) (push1q 1 2) (pop 1) (++ 1) (shift 1)
      (cut 1 1) (del 1 1) (queue 1 2) (fifo 1) (rid 1 2) (enum 1) (idx 1) )
   (test "Variable expected" (catch '("Variable expected") (eval E))) )
(for E
   '((set NIL 2) (swap NIL 2) (xchg NIL 'a) (xchg 'a NIL)
      (on NIL) (off NIL) (onOff NIL) (zero NIL) (one NIL) (default NIL 2)
      (push NIL 2) (push1 NIL 2) (push1q NIL 2) (pop NIL) (++ NIL) (shift NIL)
      (cut 1 NIL) (del 1 NIL) (queue NIL 2) (fifo NIL) (rid NIL 2) (enum NIL) (idx NIL)
      (put NIL 0 1) (symbols NIL) )
   (test "Protected" (catch '("Protected") (eval E))) )
(for E
   '((nsp 1) (zap 1) (symbols '(1)) (symbols 1) (symbols 'pico 1)
      (prop 1 'a) (putl 1 NIL) (getl 1) (wipe 1) )
   (test "Symbol expected" (catch '("Symbol expected") (eval E))) )
(for E '((symbols 'car) (symbols 'pico 'car))
   (test "Bad symbol namespace" (catch '("Bad symbol namespace") (eval E))) )
(for E '((put (list 1 2) 0 'x) (get 1 'a) (meta 1 'a))
   (test "Bad argument" (catch '("Bad argument") (eval E))) )
(test "List expected" (catch '("List expected") (let L 7 (shift 'L))))
(test "Item not found" (catch '("Item not found") (put (list 1 2) 3 'x)))
(let This 7
   (test "Bad argument" (catch '("Bad argument") (=: a 1)))
   (test "Symbol expected" (catch '("Symbol expected") (:: a))) )
(let This NIL
   (test "Protected" (catch '("Protected") (=: 0 1))) )


### stack overflow ###
(test T (co T))
(let (L (list NIL)  S (box))
   (set L L  S (list S))
   (test "Stack overflow" (catch '("Stack overflow") (pack L)))
   (test "Stack overflow" (catch '("Stack overflow") (meta S 'x))) )


### properties ###
(let S (box)
   (put S 'f T)
   (put S 'f T)
   (test '(f) (getl S))
   (put S 'f 1)
   (test '((1 . f)) (getl S))
   (put S 'f T)
   (test '(f) (getl S))
   (put S 'f NIL)
   (test NIL (getl S))
   (put S 'g 1)
   (put S 'g 2)
   (test '((2 . g)) (getl S))
   (put S 'g NIL)
   (test NIL (getl S)) )
(let S (box)
   (put S 'a 1)
   (put S 'b T)
   (put S 'c 3)
   (put S 'b 2)
   (test '((2 . b) (3 . c) (1 . a)) (getl S))
   (put S 'a T)
   (test '(a (2 . b) (3 . c)) (getl S))
   (put S 'c NIL)
   (test '(a (2 . b)) (getl S))
   (put S 'x T)
   (put S 'a NIL)
   (test '(x (2 . b)) (getl S))
   (put S 'f 7)
   (put S 'b 9)
   (test '((9 . b) (7 . f) x) (getl S))
   (put S 'x T)
   (test '(x (9 . b) (7 . f)) (getl S)) )
(let S (box)
   (put S 'a 1)
   (put S 'b T)
   (put S 'c 3)
   (test T (get S 'b))
   (test T (get S 'b))
   (test 1 (get S 'a))
   (test 1 (get S 'a))
   (test NIL (get S 'z))
   (test '((1 . a) b (3 . c)) (getl S)) )
(let S (box)
   (put S 'a 1)
   (put S 'b T)
   (put S 'c 3)
   (test 'b (prop S 'b))
   (test 'b (prop S 'b))
   (test '(1 . a) (prop S 'a))
   (test '(1 . a) (prop S 'a))
   (test '(NIL . z) (prop S 'z))
   (test '((NIL . z) (1 . a) b (3 . c)) (getl S)) )
(let S (box)
   (put S 0 7)
   (test 7 (val S)) )
(let L (list 1 2)
   (put L -1 9)
   (test (1 . 9) L) )
(let This (list 1 2)
   (=: 1 9)
   (test (9 2) This) )
(let This (box)
   (=: 0 7)
   (test 7 (val This)) )
(test 7 (; 7))
(test 2 (; (list 1 2) 2))
(let S (box)
   (putl S '((T . f) (NIL . g) (1 . a) x))
   (test '(x (1 . a) f) (getl S)) )
(test '((1 . a)) (putl (box) '((1 . a))))
(let (S (box)  K 'p)
   (put S 'p (box))
   (test NIL (getl S K)) )
(let (C (box)  O (box)  N 2)
   (put C 'k (list 1 2))
   (set O (list C))
   (test 2 (meta O 'k 2))
   (test 2 (meta O 'k N))
   (test 2 (meta O 'k (+ 1 1))) )
(let (A (box)  B (box))
   (set A 1  B 2)
   (test (list A B) (wipe (list A B)))
   (test NIL (val A)) )


### variables ###
(let V 1
   (test 1 (let A NIL (default A V) A)) )
(test (2 1) (let L NIL (push1 'L 1 2 1) L))
(test (1) (let L NIL (push1q 'L 1) L))
(test 7 (let L 7 (pop 'L)))
(test NIL (let L (1) (cut 0 'L)))
(test 7 (let L 7 (cut 1 'L)))
(let A 1
   (test (2 1) (let L (list 1 2 1) (del A 'L))) )
(test (2) (let L (list 1 2 1) (del 1 'L 7)))
(test (2) (let L (list 1 2 1) (del 1 'L (= 1 1))))
(test 7 (let L 7 (del 1 'L)))
(let (Q NIL  A 2)
   (test 1 (fifo 'Q 1))
   (test 2 (fifo 'Q A))
   (test 3 (fifo 'Q (+ 1 2)))
   (test 6 (fifo 'Q 4 A (+ 1 5)))
   (test (1 2 3 4 2 6) (make (do 6 (link (fifo 'Q)))))
   (test NIL (fifo 'Q)) )
(let Q 7
   (test NIL (rid 'Q 7))
   (test NIL Q) )
(let Q 7
   (test 7 (rid 'Q 8)) )
(let L (list 1 2 1)
   (test (2) (rid 'L 1)) )
(let (Q NIL  A 1)
   (fifo 'Q 1 2 1 3)
   (rid 'Q A)
   (test (2 3) (make (while (fifo 'Q) (link @)))) )
(let Q NIL
   (fifo 'Q 1)
   (rid 'Q (+ 0 1))
   (test NIL Q) )
(let Q NIL
   (fifo 'Q 1 2)
   (rid 'Q 2)
   (test 1 (fifo 'Q))
   (test NIL (fifo 'Q)) )
(test NIL (meta (list (box)) 7))
(test NIL (get '((a . 1)) 'b))
(test "Item not found"
   (catch '("Item not found")
      (put (list (list 'a 1) (list 'b 2)) 'c 3) ) )


### external symbols ###
(pool (tmp "sym") (2))
(let (A (new T)  B (new T))
   (set A (list 1 2)  B 9)
   (test 9 (swap B 1))
   (xchg A B)
   (test 1 (val A))
   (test (1 2) (val B))
   (set A (list 1 2))
   (push A 0)
   (push1 A 0 3)
   (push1q A 4)
   (test (4 3 0 1 2) (val A))
   (test 4 (pop A))
   (test (0 1 2) (shift A))
   (test (0) (cut 1 A))
   (test (2) (del 1 A))
   (queue A 5)
   (test (2 5) (val A))
   (set B NIL)
   (fifo B 1)
   (rid B 1)
   (test NIL (val B))
   (put A 'a 1)
   (put A 'b T)
   (put A 'c 3)
   (put A 'a 2)
   (put A 'b NIL)
   (test 3 (get A 'c))
   (test '(3 . c) (prop A 'c))
   (test '((3 . c) (2 . a)) (getl A))
   (putl A '((1 . x) y))
   (test '(y (1 . x)) (getl A))
   (test '(NIL . n) (prop A 'n))
   (put A 'n NIL)
   (put A 'f T)
   (put A 'y T)
   (test 1 (get A 'x))
   (test T (get A 'f))
   (test '(f (1 . x) y) (getl A))
   (with A
      (=: z 5)
      (test 5 (: z))
      (test '(5 . z) (:: z)) )
   (commit)
   (wipe A) )
(let E NIL
   (test NIL (idx 'E 1 NIL)) )
(pool)


### idx lup enum ###
(seed 7)
(let I NIL
   (for N (1 9 2 8 3 7 4 6 5 10 0 -1 11 15 12 14 13)
      (idx 'I N 0) )
   (test (-1 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15) (idx 'I))
   (test 1 (car (idx 'I 1)))
   (test NIL (idx 'I 99))
   (test -1 (car (idx 'I NIL)))
   (test 15 (car (idx 'I T)))
   (for N (5 1 11 -1 6 9 14 15 0 3)
      (idx 'I N NIL) )
   (test (2 4 7 8 10 12 13) (idx 'I)) )
(let I NIL
   (for X '((3 . c) (1 . a) (5 . e) (2 . b) (4 . d) T x)
      (idx 'I X T) )
   (test '(2 . b) (lup I 2))
   (test NIL (lup I 9))
   (test '((2 . b) (3 . c) (4 . d)) (lup I 2 4))
   (test 7 (lup 7 1))
   (let (K 2  K2 4)
      (test '(2 . b) (lup (val 'I) K))
      (test '(2 . b) (lup I (+ 1 1)))
      (test '((2 . b) (3 . c) (4 . d)) (lup I K K2))
      (test '((2 . b) (3 . c) (4 . d)) (lup I K (+ 2 2))) ) )
(let I NIL
   (test NIL (idx 'I))
   (for N (50 30 70 20 40 60 80 65 75 85 62 67 90 55 57)
      (idx 'I N T) )
   (test NIL (idx 'I 95 (= 1 1)))
   (for N (20 30 60 80 70 50 999)
      (idx 'I N NIL) )
   (test (40 55 57 62 65 67 75 85 90 95) (idx 'I)) )
(let I NIL
   (do 10000
      (idx 'I (rand 1 100000) 0) )
   (test T (apply < (idx 'I))) )
(let E NIL
   (for N (3 2 1 6 7 4 5 8)
      (set (enum 'E N) N) )
   (test '((1 . 1) (2 . 2) (3 . 3) (4 . 4) (5 . 5) (6 . 6) (7 . 7) (8 . 8))
      (sort (enum 'E)) )
   (test '((1 . 1) (2 . 2) (3 . 3) (4 . 4) (5 . 5) (6 . 6) (7 . 7) (8 . 8))
      (sort (enum 'E T)) )
   (set (enum 'E 2 3) 'x)
   (set (enum 'E (+ 1 1) (+ 2 2)) 'y)
   (test 'x (car (enum? E 2 3)))
   (test 6 (car (enum? (val 'E) 6)))
   (test NIL (enum? E 9))
   (test NIL (enum? E 0))
   (test 7 (enum? 7 1)) )


### namespaces ###
(symbols (symbols 'tstNsT 'pico))
(for S
   '("m" "c" "x" "a" "e" "v" "z" "b" "d" "w" "y"
      "mmmmmmmmmmmmmmmmm" "cccccccccccccccc" "xxxxxxxxxxxxxxxxxx" "aaaaaaaaaaaaaaaaa"
      "eeeeeeeeeeeeeeeeee" "vvvvvvvvvvvvvvvvv" "bbbbbbbbbbbbbbbbbbb"
      "zzzzzzzzzzzzzzzzzz" "dddddddddddddddddd" "wwwwwwwwwwwwwwwwww" "yyyyyyyyyyyyyyyyyy" )
   (intern S 'tstNsT) )
(test NIL (intern '{1}))
(test NIL (intern (box)))
(test "tstIntT" (name (intern "tstIntT" T)))
(test T
   (n==
      (symbols '(priv) (any "tstPrivTwice"))
      (symbols '(priv) (any "tstPrivTwice")) ) )
(symbols '(tstNsT)
   (for S
      '("m" "a" "x" "c" "e"
         "mmmmmmmmmmmmmmmmm" "aaaaaaaaaaaaaaaaa" "xxxxxxxxxxxxxxxxxx" "cccccccccccccccc" "eeeeeeeeeeeeeeeeee" )
      (zap (intern S)) ) )
(test
   '("b" "d" "v" "w" "y" "z"
      "bbbbbbbbbbbbbbbbbbb" "dddddddddddddddddd" "vvvvvvvvvvvvvvvvv" "wwwwwwwwwwwwwwwwww"
      "yyyyyyyyyyyyyyyyyy" "zzzzzzzzzzzzzzzzzz" )
   (mapcar name (all 'tstNsT)) )
(test NIL (all 'tstNoNsp))
(test T (lst? (all T)))
(test T (lst? (all 0)))
(test T (lst? (all '(T))))
(test T (lst? (all '(T . T))))
(test T (lst? (all '(0))))
(test 7 (symbols '(pico) 7))
(let A 1
   (test 1 (symbols '(pico) A)) )
(test 3 (symbols '(pico) (+ 1 2)))
(test 7 (symbols '(pico) (+ 1 2) 7))
(let A 7
   (test 7 (symbols '(pico) (+ 1 2) A)) )
(let N 'pico
   (test '(tstNsT pico) (symbols (symbols 'tstNsT N))) )
(out (tmp "nsT.l")
   (prinl "(symbols T 'tstNsU 'pico)") )
(let L (symbols)
   (load (tmp "nsT.l"))
   (test 'tstNsU (car (symbols)))
   (symbols L) )
(let S 'car
   (test 'pico (nsp S)) )
(test NIL (nsp '{1}))
(test 'priv (nsp (symbols '(priv) (any "tstPrivSym"))))
(test T (sp? (pack " ")))
(let F car
   (test F (fun? F)) )


### names ###
(test "{A1}" (pack '{A1}))
(test "{AB1}" (pack '{AB1}))
(test '("A" "12") (chop '{A12}))
(test '("A" "1" "234") (chop '{A1234}))
(test '("AB" "1") (chop '{AB1}))
(test "A1" (name '{A1}))
(test NIL (box? 'abc))
(test NIL (box? '{1}))
(test T (and (zap (box)) T))
(test NIL (sp? " a"))
(test T (sp? "  "))
(test NIL (sys "PIL_NO_SUCH_VARIABLE"))
(test "a" (low? (pack "a")))
(test "A" (upp? (pack "A")))
(test "a" (lowc (pack "A")))
(test 7 (uppc 7))
(test "A" (uppc (pack "a")))
(test NIL (uppc NIL))
(test "SS" (uppc "ß"))
(test 7 (fold 7))
(test "a" (fold (pack "A")))
(test NIL (fold NIL))
(test NIL (text NIL))
(test "x" (text "x@3" 1))
(test "@10" (text "@@@A" 1 2 3 4 5 6 7 8 9 10))
(test NIL (pre? "ab" "a"))
(test "abc" (pre? (box) "abc"))
(test "abc" (sub? (box) "abc"))
(test NIL (sub? "b" "abc" 9))
(test "ab" (text "a@0b" 1))


### symbols with properties and tree shapes ###
(let (S (intern "tstPropsSym")  B (box))
   (put S 'a 1)
   (put B 'a 1)
   (test "tstPropsSym" (name S))
   (test "tstPropsSym" (pack S))
   (test '("t" "s" "t") (head 3 (chop S)))
   (test NIL (sp? S))
   (test NIL (box? S))
   (test B (box? B))
   (test S (intern S))
   (test NIL (chop B)) )
(test T (and (num? (getd 'ext:Zval)) T))
(let Y (box)
   (set Y (7))
   (test (7) (meta (list Y) 0)) )
(symbols (symbols 'tstNsL 'pico))
(let L
   (symbols '(tstNsL)
      (make
         (for N 200
            (link (intern (pack "tstLongName" (% (* N 7919) 1009)))) )
         (for N 200
            (link (intern (pack "s" (% (* N 7919) 1009)))) ) ) )
   (for S L
      (put S 'a 1) )
   (symbols '(tstNsL)
      (for N 400
         (zap (get L (inc (% (* N 7) 400)))) ) )
   (test NIL (all 'tstNsL)) )
(symbols (symbols 'tstNsA 'pico))
(symbols (symbols 'tstNsB 'pico))
(symbols (symbols 'tstNsC 'pico))
(symbols '(tstNsA)
   (for N 30
      (intern (pack "tstLongN" (* 2 (% (* N 37) 101)))) ) )
(let L
   (symbols '(tstNsB)
      (make
         (for N 30
            (link (intern (pack "tstLongN" (inc (* 2 (% (* N 53) 103)))))) ) ) )
   (test T
      (fully '((S) (== S (symbols '(tstNsA tstNsB pico) (any (name S))))) L) )
   (test T (== (car L) (symbols '(tstNsC tstNsB pico) (any (name (car L)))))) )
(symbols (symbols 'tstNsD 'pico))
(symbols '(tstNsD) (intern "tstLongM"))
(let S (symbols '(tstNsB) (intern "tstLongA"))
   (test T (== S (symbols '(tstNsD tstNsB pico) (any "tstLongA")))) )
(test T (bool (memq 'car (symbols '(tstNsA pico) (all)))))
(test '((pico) "Symbol expected")
   (in
      (list *CMD
         "-let V 'tstNsT (println (symbols T V 'pico))"
         "-println (catch '(\"Symbol expected\") (symbols T 7))"
         "-bye" )
      (list (read) (read)) ) )
(test (char T) (lowc (char T)))
