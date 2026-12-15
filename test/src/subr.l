# 21may25 Software Lab. Alexander Burger

### c[ad]*r ###
(let L '(1 2 3 4 5)
   (test 1 (car L))
   (test (2 3 4 5) (cdr L))
   (test 2 (cadr L))
   (test (3 4 5) (cddr L))
   (test 3 (caddr L))
   (test (4 5) (cdddr L))
   (test 4 (cadddr L))
   (test (5) (cddddr L)) )
(let L '((1 2 3) (4 5))
   (test 1 (caar L))
   (test (2 3) (cdar L))
   (test 2 (cadar L))
   (test (3) (cddar L))
   (test 4 (caadr L))
   (test (5) (cdadr L)) )
(let L '(((1 2)))
   (test 1 (caaar L))
   (test (2) (cdaar L)) )


### nth ###
(test '(b c d) (nth '(a b c d) 2))
(test '(c) (nth '(a (b c) d) 2 2))


### con ###
(let C (1 . a)
   (test '(b c d) (con C '(b c d)))
   (test (1 b c d) C) )


### cons ###
(test (1 . 2) (cons 1 2))
(test '(a b c d) (cons 'a '(b c d)))
(test '((a b) c d) (cons '(a b) '(c d)))
(test '(a b c . d) (cons 'a 'b 'c 'd))


### conc ###
(let (A (1 2 3)  B '(a b c))
   (test (1 2 3 a b c) (conc A B))
   (test (1 2 3 a b c) A) )

(test (1 2 3 4 5 6)
   (conc (1 2 3) NIL (4 5 6)) )


### circ ###
(let C (circ 'a 'b 'c)
   (test '(a b c . @) C)
   (test T (== C (cdddr C))) )


### rot ###
(test (4 1 2 3) (rot (1 2 3 4)))
(test (3 1 2 4 5 6) (rot (1 2 3 4 5 6) 3))
(test (3 1 2 . @Z) (rot (1 2 3 .)))


### list ###
(test (1 2 3 4) (list 1 2 3 4))
(test '(a (2 3) "OK") (list 'a (2 3) "OK"))


### need ###
(test '(NIL NIL NIL NIL NIL) (need 5))
(test '(NIL NIL a b c) (need 5 '(a b c)))
(test '(a b c NIL NIL) (need -5 '(a b c)))
(test '(" " " " a b c) (need 5 '(a b c) " "))
(test (0 0 0) (need 3 0))


### range ###
(test (1 2 3 4 5 6) (range 1 6))
(test (6 5 4 3 2 1) (range 6 1))
(test (-3 -2 -1 0 1 2 3) (range -3 3))
(test (3 1 -1 -3) (range 3 -3 2))
(test (-3 -2 -1) (range -3 -1))


### full ###
(test T (full (1 2 3)))
(test NIL (full (1 NIL 3)))
(test T (full 123))


### make made chain link yoke ###
(let (A 'a I 'i)
   (test '(x y z z a)
      (make
         (link (for A '(x y z) (link A)))
         (link A) ) )
   (test (-1 0 1 x 2 y 3 z i a)
      (make
         (made (cons 0 (box)))
         (for (I . A) '(x y z) (link I A))
         (test (0 1 x 2 y 3 z) (made))
         (made (cons -1 (made)))
         (link I A) ) )
   (test (1 2 3 4 5 6 7 8 9)
      (make (chain (1 2 3)) (chain (4 5 6) (7 8 9))) )
   (test '(a b c)
      (make (yoke 'b) (link 'c) (yoke 'a)) )
   (test '((x y z) (y z) (z) (z) a)
      (make (link (for (A '(x y z) A (cdr A)) (link A))) (link A)) )
   (test (1 (x y z) 2 (y z) 3 (z) (z) i a)
      (make (link (for ((I . A) '(x y z) A (cdr A)) (link I A))) (link I A)) ) )


### copy ###
(test T (=T (copy T)))
(let L (1 2 3)
   (test T (== L L))
   (test NIL (== L (copy L)))
   (test T (= L (copy L)))
   (test T (= (1 2 3) (copy L))) )


### mix ###
(test '(c d a b) (mix '(a b c d) 3 4 1 2))
(test '(a A d D) (mix '(a b c d) 1 'A 4 'D))


### append ###
(test '(a b c 1 2 3) (append '(a b c) (1 2 3)))
(test (1 2 3 . 4) (append (1) (2) (3) 4))


### delete ###
(test (1 3)
   (delete 2 (1 2 3)) )
(test '((1 2) (5 6) (3 4))
   (delete (3 4) '((1 2) (3 4) (5 6) (3 4))) )
(test (1 2 3 1 2 3)
   (delete 1 (1 1 2 3 1 2 3)) )
(test (2 3 2 3)
   (delete 1 (1 1 2 3 1 2 3) T) )


### delq ###
(test '(a c)
   (delq 'b '(a b c)) )
(test (1 (2) 3)
   (delq (2) (1 (2) 3)) )
(test '(a b c a b c)
   (delq 'a '(a a b c a b c)) )
(test '(b c b c)
   (delq 'a '(a a b c a b c) T) )


### replace ###
(test '(A b b A) (replace '(a b b a) 'a 'A))
(test '(a B B a) (replace '(a b b a) 'b 'B))
(test '(B A A B) (replace '(a b b a) 'a 'B 'b 'A))


### insert ###
(test '(a b 777 c d e) (insert 3 '(a b c d e) 777))
(test (777 a b c d e) (insert 1 '(a b c d e) 777))
(test '(a b c d e 777) (insert 9 '(a b c d e) 777))


### remove ###
(test '(a b d e) (remove 3 '(a b c d e)))
(test '(b c d e) (remove 1 '(a b c d e)))
(test '(a b c d e) (remove 9 '(a b c d e)))


### place ###
(test (7) (place 1 NIL 7))
(test (7 2 3) (place -1 (1 2 3) 7))
(test '(a b 777 d e) (place 3 '(a b c d e) 777))
(test (777 b c d e) (place 1 '(a b c d e) 777))
(test '(a b c d e 777) (place 9 '(a b c d e) 777))


### strip ###
(test 123 (strip 123))
(test '(a) (strip '''(a)))
(test '(a b c) (strip (quote quote a b c)))


### split ###
(test '((1) (2 b) (c 4 d 5) (6))
   (split (1 a 2 b 3 c 4 d 5 e 6) 'e 3 'a) )
(test '("The" "quick" "brown" "fox")
   (mapcar pack (split (chop "The quick brown fox") " ")) )


### reverse ###
(test (4 3 2 1) (reverse (1 2 3 4)))
(test NIL (reverse NIL))


### flip ###
(test (4 3 2 1) (flip (1 2 3 4)))
(test (3 2 1 4 5 6) (flip (1 2 3 4 5 6) 3))
(test NIL (flip NIL))


### trim ###
(test (1 NIL 2) (trim (1 NIL 2 NIL NIL)))
(test '(a b) (trim '(a b " " " ")))


### clip ###
(test (1 NIL 2) (clip '(NIL 1 NIL 2 NIL)))
(test '(a " " b) (clip '(" " a " " b " ")))


### head ###
(test '(a b c) (head 3 '(a b c d e f)))
(test NIL (head NIL '(a b c d e f)))
(test NIL (head 0 '(a b c d e f)))
(test '(a b c d e f) (head 10 '(a b c d e f)))
(test '(a b c d) (head -2 '(a b c d e f)))
(test '(a b c) (head '(a b c) '(a b c d e f)))


### tail ###
(test '(d e f) (tail 3 '(a b c d e f)))
(test '(c d e f) (tail -2 '(a b c d e f)))
(test NIL (tail NIL '(a b c d e f)))
(test NIL (tail 0 '(a b c d e f)))
(test '(a b c d e f) (tail 10 '(a b c d e f)))
(test '(d e f) (tail '(d e f) '(a b c d e f)))


### stem ###
(test '("g" "h" "i") (stem (chop "abc/def\\ghi") "/" "\\"))
(test '("g" "h" "i") (stem (chop "abc/def\\ghi") "\\" "/"))


### fin ###
(test 'a (fin 'a))
(test 'b (fin '(a . b)))
(test 'c (fin '(a b . c)))
(test NIL (fin '(a b c)))


### last ###
(test 4 (last (1 2 3 4)))
(test '(d e f) (last '((a b) c (d e f))))


### == ###
(test T (== 'a 'a))
(test T (== 'NIL NIL (val NIL) (car NIL) (cdr NIL)))
(test NIL (== (1 2 3) (1 2 3)))


### n== ###
(test NIL (n== 'a 'a))
(test T (n== (1) (1)))


### = ###
(test T (= 6 (* 1 2 3)))
(test T (= "a" "a"))
(test T (== "a" "a"))
(test T (= (1 (2) 3) (1 (2) 3)))
(test T (= (1 . (2 3 .)) (1 . (2 3 .))))
(test T (= (1 .) (1 .)))


### <> ###
(test T (<> 'a 'b))
(test T (<> 'a 'b 'b))
(test NIL (<> 'a 'a 'a))


### =0 ###
(test 0 (=0 (- 6 3 2 1)))
(test NIL (=0 'a))


### =1 ###
(test 1 (=1 (- 6 3 2)))
(test NIL (=0 'a))


### =T ###
(test NIL (=T 0))
(test NIL (=T "T"))
(test T (=T T))


### n0 ###
(test NIL (n0 (- 6 3 2 1)))
(test T (n0 'a))


### nT ###
(test T (nT 0))
(test T (nT "T"))
(test NIL (nT T))


### < ###
(test T (< 3 4))
(test T (< 'a 'b 'c))
(test T (< 999 'a))
(test T (< NIL 7 'x (1) T))


### <= ###
(test T (<= 3 3))
(test T (<= 1 2 3))
(test T (<= "abc" "abc" "def"))


### > ###
(test T (> 4 3))
(test T (> 'A 999))
(test T (> T (1) 'x 7 NIL))
(test T (> (1 1 .) (1 .)))


### >= ###
(test T (>= 'A 999))
(test T (>= 3 2 2 1))


### max ###
(test 'z (max 2 'a 'z 9))
(test (5) (max (5) (2 3) 'X))
(test 4 (max (2 4 1 3)))


### min ###
(test 2 (min 2 'a 'z 9))
(test 'X (min (5) (2 3) 'X))
(test 1 (min (2 4 1 3)))


### atom ###
(test T (atom 123))
(test T (atom 'a))
(test T (atom NIL))
(test NIL (atom (123)))


### pair ###
(test NIL (pair NIL))
(test (1 . 2) (pair (1 . 2)))
(test (1 2 3) (pair (1 2 3)))


### circ? ###
(test NIL (circ? 'a))
(test NIL (circ? (1 2 3)))
(test (2 3 . @) (circ? (1 . (2 3 .))))


### lst? ###
(test T (lst? NIL))
(test NIL (lst? T))
(test T (lst? (1 . 2)))
(test T (lst? (1 2 3)))


### num? ###
(test 123 (num? 123))
(test NIL (num? 'abc))
(test NIL (num? (1 2 3)))


### sym? ###
(test T (sym? 'a))
(test T (sym? NIL))
(test NIL (sym? 123))
(test NIL (sym? '(a b)))


### flg? ###
(test T (flg? T))
(test T (flg? NIL))
(test NIL (flg? 0))
(test T (flg? (= 3 3)))
(test T (flg? (= 3 4)))
(test NIL (flg? (+ 3 4)))


### member ###
(test (3 4 5 6) (member 3 (1 2 3 4 5 6)))
(test (3 . @) (member 3 (1 2 3 4 5 6 .)))
(test NIL (member 9 (1 2 3 4 5 6)))
(test NIL (member 9 (1 2 3 4 5 6 .)))
(test '((d e f) (g h i))
   (member '(d e f) '((a b c) (d e f) (g h i))) )


### memq ###
(test '(c d e f) (memq 'c '(a b c d e f)))
(test '(c . @) (memq 'c '(a b c d e f .)))
(test NIL (memq (2) '((1) (2) (3))))
(test NIL (memq (2) '((1) (2) (3) .)))
(test 'c (memq 'c '(a b . c)))
(test '(b c a . @Z) (memq 'b '(a b c .)))
(test NIL (memq 'd '(a b c .)))


### mmeq ###
(test NIL (mmeq '(a b c) '(d e f)))
(test '(b x) (mmeq '(a b c) '(d b x)))
(test 'c (mmeq '(c) '(a b . c)))


### sect ###
(test (3 4) (sect (1 2 3 4) (3 4 5 6)))
(test (1 2 3) (sect (1 2 3) (1 2 3)))
(test NIL (sect (1 2 3) (4 5 6)))


### diff ###
(test (1 3 5) (diff (1 2 3 4 5) (2 4)))
(test (1 2 3) (diff (1 2 3) NIL))
(test NIL (diff (1 2 3) (1 2 3)))


### index ###
(test 3 (index 'c '(a b c d e f)))
(test NIL (index 'z '(a b c d e f)))
(test 3 (index '(5 6) '((1 2) (3 4) (5 6) (7 8))))


### offset ###
(test 3 (offset '(c d e f) '(a b c d e f)))
(test NIL (offset '(c d e) '(a b c d e f)))


### prior ###
(let (L (1 2 3 4 5 6)  X (cdddr L))
   (test NIL (prior L L))
   (test NIL (prior NIL L))
   (test (3 4 5 6) (prior X L)) )


### length ###
(test 3 (length "abc"))
(test 3 (length "äbc"))
(test 3 (length 123))
(test 3 (length (1 (2) 3)))
(test T (length (1 2 3 .)))
(test T (length (1 . (2 3 .))))


### size ###
(test 3 (size "abc"))
(test 4 (size "äbc"))
(test 1 (size 127))
(test 2 (size 128))
(test 4 (size (1 (2) 3)))
(test 3 (size (1 2 3 .)))
(test 8 (size '((1 2 3) (4 5 6))))
(test 6 (size '((1 2 .) (4 5 .))))
(test 3 (size (1 . (2 3 .))))


### bytes ###
(test 4 (bytes "abc"))
(test 5 (bytes "äbc"))
(test 9 (bytes "abcdefgh"))
(test 2 (bytes 127))
(test 3 (bytes 128))
(test 10 (bytes (101 (102) 103)))
(test 9 (bytes (101 102 103 .)))
(let (L (7 "abc" (1 2 3) 'a)  F (tmp "bytes"))
   (out F (pr L))
   (test (bytes L) (car (info F))) )


### assoc ###
(test '("b" . 7)
   (assoc "b" '((999 1 2 3) ("b" . 7) ("ok" "Hello"))) )
(test '("b" . 7)
   (assoc "b" '((999 1 2 3) ("b" . 7) ("ok" "Hello") .)) )
(test (999 1 2 3)
   (assoc 999 '((999 1 2 3) ("b" . 7) ("ok" "Hello"))) )
(test NIL
   (assoc 'u '((999 1 2 3) ("b" . 7) ("ok" "Hello"))) )
(test NIL
   (assoc 'u '((999 1 2 3) ("b" . 7) ("ok" "Hello") .)) )


### rassoc ###
(test '("b" . 7)
   (rassoc 7 '((999 1 2 3) ("b" . 7) ("ok" "Hello"))) )
(test '("b" . 7)
   (rassoc 7 '((999 1 2 3) ("b" . 7) ("ok" "Hello") .)) )
(test (999 1 2 3)
   (rassoc (1 2 3) '((999 1 2 3) ("b" . 7) ("ok" "Hello"))) )
(test NIL
   (rassoc 'u '((999 1 2 3) ("b" . 7) ("ok" "Hello"))) )
(test NIL
   (rassoc 'u '((999 1 2 3) ("b" . 7) ("ok" "Hello") .)) )


### asoq ###
(test NIL
   (asoq (9) '(((9) 1 2 3) (b . 7) ("ok" "Hello"))) )
(test NIL
   (asoq (9) '(((9) 1 2 3) (b . 7) ("ok" "Hello") .)) )
(test '(b . 7)
   (asoq 'b '(((9) 1 2 3) (b . 7) ("ok" "Hello"))) )
(test '(b . 7)
   (asoq 'b '(((9) 1 2 3) (b . 7) ("ok" "Hello") .)) )


### rasoq ###
(test '(2 . b)
   (rasoq 'b '((1 . a) (2 . b) (3 . c))) )
(test '(2 . b)
   (rasoq 'b '((1 . a) (2 . b) (3 . c) .)) )
(test NIL
   (rasoq "b" '((1 . a) (2 . b) (3 . c))) )
(test NIL
   (rasoq "b" '((1 . a) (2 . b) (3 . c) .)) )


### rank ###
(test NIL
   (rank 0 '((1 . a) (100 . b) (1000 . c))) )
(test (1 . a)
   (rank 50 '((1 . a) (100 . b) (1000 . c))) )
(test (100 . b)
   (rank 100 '((1 . a) (100 . b) (1000 . c))) )
(test (100 . b)
   (rank 300 '((1 . a) (100 . b) (1000 . c))) )
(test (1000 . c)
   (rank 9999 '((1 . a) (100 . b) (1000 . c))) )
(test (100 . b)
   (rank 50 '((1000 . a) (100 . b) (1 . c)) T) )


### match ###
(use (@A @B @X @Y @Z)
   (test T
      (match '(@A is @B) '(This is a test)) )
   (test '(This) @A)
   (test '(a test) @B)
   (test T
      (match '(@X (d @Y) @Z) '((a b c) (d (e f) g) h i)) )
   (test '((a b c)) @X)
   (test '((e f) g) @Y)
   (test '(h i) @Z) )


### fill ###
(let (@X 1234  @Y (1 2 3 4))
   (test 1234 (fill '@X))
   (test '(a b (c 1234) (((1 2 3 4) . d) e))
      (fill '(a b (c @X) ((@Y . d) e))) ) )
(test (1 a b c 9)
   (fill (1 ^(list 'a 'b 'c) 9)) )
(test (1 5 7)
   (fill (1 ^(+ 2 3) 7)) )
(let X 2 (test (1 2 3) (fill (1 X 3) 'X)))
(let X 2 (test (1 2 3) (fill (1 X 3) '(X))))
(test (1 (a (7 . 2) c) 3)
   (fill (1 (a (b . 2) c) 3) 'b 7) )
(test (1 (a (b . 123) c) 3)
   (fill (1 (a (b . 2) c) 3) 2 123) )


### prove ###
(test T
   (prove (goal '((equal 3 3)))) )
(test '((@X . 3))
   (prove (goal '((equal 3 @X)))) )
(test NIL
   (prove (goal '((equal 3 4)))) )


### -> ###
(test '((@A . 3) (@B . 7))
   (prove (goal '(@A 3 (^ @B (+ 4 (-> @A)))))) )
(test '((@A . 3) (@B . 7))
   (prove (goal '(@A 3 (^ @B (+ 4 @A))))) )
(test '((@A . 3) (@B . 4) (@N . 12))
   (prove (goal '(@A 3 @B 4 (^ @N (* @A @B))))) )


### unify ###
(test '((@A ((NIL . @C) 0 . @C) ((NIL . @B) 0 . @B) T))
   (prove (goal '((^ @A (unify '(@B @C)))))) )
(be tstUnify (@X) (^ @ (unify 2)))
(test '((@A . 3))
   (prove (goal '(@A 3 (tstUnify @A)))) )
(let (L NIL  Q NIL  R NIL)
   (for N (2 1 0)
      (setq Q (goal '((^ @A (unify '(@B))))))
      (gc 2)
      (do (* 65536 (- (heap T) 2))
         (push 'L NIL) )
      (while (> (heap T) 1)
         (do 256 (push 'L NIL)) )
      (do 65280 (push 'L NIL))
      (while (gt0 (heap T))
         (push 'L NIL) )
      (do (- 65535 N) (push 'L NIL))
      (setq R (prove Q))
      (off L)
      (test '((@A ((NIL . @B) 0 . @B) T)) R) ) )


### not/1 call/1 or/2 nil/1 uniq/2 ###
(test NIL
   (prove (goal '(@A 3 @B 3 (not (equal @A @B))))) )
(test '((@A . 3) (@B . 4))
   (prove (goal '(@A 3 @B 4 (not (equal @A @B))))) )
(test '((@A 1 2 3) (@X 4 5 6))
   (prove (goal '(@A (1 2 3) (call append @A @X (1 2 3 4 5 6))))) )
(test '((@X . 7))
   (prove (goal '((or ((equal 3 @X) (equal @X 4)) ((equal 7 @X) (equal @X 7)))))) )
(test '((@X)) (prove (goal '(@X NIL (nil @X)))))
(test '(a b c d)
   (solve '((^ @B (box)) (lst @X (a b c b c d)) (uniq @B @X)) @X) )


### asserta/1 assertz/1 retract/1 ###
(test T
   (prove
      (goal
         (quote
            (asserta (a (2)))
            (assertz (a (3)))
            (asserta (a (1))) ) ) ) )
(test '(((1)) ((2)) ((3)))
   (get 'a T) )
(test T
   (prove (goal '((retract (a 2))))) )
(test '(((1)) ((3)))
   (get 'a T) )


### clause/2 ###
(test T
   (prove (goal '((clause append ((NIL @X @X)))))) )
(test '((@C (NIL @X @X)))
   (prove (goal '((clause append @C)))) )


### for/2 for/3 for/4 ###
(test '(((@I . 1)) ((@I . 2)) ((@I . 3)))
   (solve '((for @I 3))) )
(test '(((@I . 3)) ((@I . 4)) ((@I . 5)) ((@I . 6)) ((@I . 7)))
   (solve '((for @I 3 7))) )
(test '(((@I . 7)) ((@I . 5)) ((@I . 3)))
   (solve '((for @I 7 3 2))) )


### group ###
(test '((1 a b c) (2 d e f))
   (group '((1 . a) (1 . b) (1 . c) (2 . d) (2 . e) (2 . f))) )


### sort ###
(test '(NIL 1 2 3 4 a b c d (1 2 3) (a b c) (x y z) T)
   (sort '(a 3 1 (1 2 3) d b 4 T NIL (a b c) (x y z) c 2)) )
(test '(T (x y z) (a b c) (1 2 3) d c b a 4 3 2 1 NIL)
   (sort '(a 3 1 (1 2 3) d b 4 T NIL (a b c) (x y z) c 2) >) )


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


### subr errors ###
(test "Small number expected" (catch '("Small number expected") (nth (1 2 3) 'a)))
(test "Cons pair expected" (catch '("Cons pair expected") (con 7 1)))
(test "List expected" (catch '("List expected") (cdr 7)))
(test "Variable expected" (catch '("Variable expected") (car 7)))
(test "Not making" (catch '("Not making") (link 1)))


### prove (traced) ###
(test '((@X . 3))
   (out "/dev/null" (prove (goal '((equal 3 @X))) '(equal))) )


### argument errors ###
(for F
   '(caar cadr cdar cddr caaar caadr cadar caddr cdaar cdadr cddar cdddr
      caaaar caaadr caadar caaddr cadaar cadadr caddar cadddr
      cdaaar cdaadr cdadar cdaddr cddaar cddadr cdddar cddddr )
   (let Ops (reverse (cdr (head -1 (chop F))))
      (for K (length Ops)
         (test
            (if (= "a" (get Ops K)) "Variable expected" "List expected")
            (catch '("Variable expected" "List expected")
               (let X 1
                  (for O (reverse (head (dec K) Ops))
                     (setq X (if (= "a" O) (list X) (cons NIL X))) )
                  (eval (list F (lit X))) ) ) ) ) ) )
(for E '((range 'a 3) (range 1 'a) (range 1 3 'a))
   (test "Number expected" (catch '("Number expected") (eval E))) )
(test "Bad argument" (catch '("Bad argument") (range 1 3 0)))
(for E '((made) (chain 1) (yoke 1))
   (test "Not making" (catch '("Not making") (eval E))) )


### stack overflow ###
(test T (co T))
(test "Stack overflow" (catch '("Stack overflow") (trim (circ 1))))
(let (L1 (list NIL)  L2 (list NIL))
   (set L1 L1  L2 L2)
   (test "Stack overflow" (catch '("Stack overflow") (match L1 L2)))
   (test "Stack overflow" (catch '("Stack overflow") (fill L1)))
   (test "Stack overflow" (catch '("Stack overflow") (fill L1 'a 1)))
   (test "Stack overflow" (catch '("Stack overflow") (size L1))) )


### numbers, variables and expressions as arguments ###
(let S '(1 (2 3))
   (test 3 (cadadr S)) )
(test 7 (nth 7 1))
(test 'a (nth '(a b) 1 1))
(test NIL (nth '(a b) 0))
(let (L (list 1)  V 2)
   (test 2 (con (list 1) V))
   (test 3 (con L 3)) )
(test (1 2 . 3) (cons 1 2 3))
(test (1 2) (conc 7 (list 1 2)))
(test (1 . 2) (conc (list 1) 2))
(let (A 1  B 2)
   (test (1 3 2 . @) (circ A 3 B)) )
(test 7 (rot 7))
(let L (list 1 2 3)
   (test (3 1 2) (rot L)) )
(test (0 0 0) (need 3 NIL 0))
(test (3 3) (need 2 NIL (+ 1 2)))
(test '(a a a) (need -3 NIL 'a))
(let (A 1  B 3)
   (test (1 2 3) (range A B)) )
(test NIL (make))
(test 7 (make (made 7)))
(let L (list 1 2)
   (test (1 2 3) (make (made L) (link 3))) )
(let L (list 1 2)
   (test (1 2 3) (make (made L (cdr L)) (link 3))) )
(test (1 2 3) (make (made (list 1 2) 7) (link 3)))
(test (1 . 2) (make (link 1) (chain 2)))
(let L (list 2 3)
   (test (1 2 3) (make (link 1) (chain L))) )
(test (0 1) (make (link 1) (yoke 0)))
(let A 0
   (test (0) (make (yoke A))) )
(test 7 (copy 7))
(test (1 2) (copy (list 1 2)))
(test (1 2 . @) (copy (circ 1 2)))
(test 7 (mix 7))
(test NIL (mix (1 2)))
(let (L '(a b)  V 'v)
   (test '(v 100000000000000000000 b v 100000000000000000000)
      (mix L V 100000000000000000000 2 V 100000000000000000000) ) )
(test (100000000000000000000) (mix (1 2) 100000000000000000000))
(test 8 (append 7 8))
(let (A (1)  B 2)
   (test (1 . 2) (append A B)) )
(let (A (1)  B (2)  C 3)
   (test (1 2 . 3) (append A B C)) )
(test (1 2) (append (list 1) 7 (list 2)))
(test 7 (delete 1 7))
(test (2) (delete 1 (1 2 1) 7))
(test (2) (delete 1 (1 2 1) (= 1 1)))
(test 7 (delq 1 7))
(let (A 'a  L '(b a c))
   (test '(b c) (delq A L)) )
(test '(b) (delq 'a '(a b a) 7))
(test '(b) (delq 'a '(a b a) (= 1 1)))
(test NIL (delq 'a '(a a) T))
(test 7 (replace 7 1 2))
(let (L '(a b)  A 'a  B 1)
   (test '(1 b) (replace L A B)) )
(test (9 2) (replace (1 2) 1 9))
(test '(a . 7) (insert 1 7 'a))
(let (L '(b c)  X 'a)
   (test '(b a c) (insert 2 L X)) )
(test '(b 3 c) (insert 2 '(b c) (+ 1 2)))
(test 7 (remove 1 7))
(let L '(a b)
   (test '(b) (remove 1 L)) )
(test '(a b) (remove 5 '(a b)))
(test '(a b) (remove 0 '(a b)))
(test '(a) (place 1 7 'a))
(let (L '(b c)  X 'a)
   (test '(b a) (place 2 L X)) )
(test '(b 3) (place 2 '(b c) (+ 1 2)))
(let Q ''a
   (test 'a (strip Q)) )
(test 7 (split 7 'a))
(test NIL (reverse 7))
(test 7 (flip 7))
(test (1) (flip (1)))
(test (1 2 3) (flip (1 2 3) 1))
(test 7 (trim 7))
(let L (1 " ")
   (test (1) (trim L)) )
(test 7 (clip 7))
(let L '(" " 1 " ")
   (test (1) (clip L)) )
(test NIL (head '(a) 7))
(test 7 (head 2 7))
(test NIL (head -5 '(a b)))
(test NIL (tail '(a) 7))
(let L '(a b)
   (test '(b) (tail '(b) L)) )
(test NIL (tail '(x) '(a b)))
(test 7 (tail 2 7))
(test 7 (stem 7))
(let L '(a / b)
   (test '(b) (stem L '/)) )
(test (3) (stem (1 2 3) 2))
(test '(c) (stem '(a b c) (car '(b))))
(test 7 (fin 7))
(test 7 (last 7))
(let L (1 2)
   (test 2 (last L)) )
(test T (== 1 1))
(test NIL (n== 1 1))
(let A 'b
   (test T (n== 'a A)) )
(test T (<> 1 2))
(test 0 (=0 0))
(test 1 (=1 1))
(test NIL (n0 0))
(test NIL (nT (= 1 1)))
(test T (<= (+ 1 1) (+ 1 2)))
(test NIL (<= 2 1))
(let (A 1  B 2)
   (test 2 (max A B))
   (test 1 (min A B)) )
(test 3 (max (1 3 2)))
(test 1 (min (3 1 2)))
(test 7 (max 7))
(test 7 (min 7))
(test NIL (pair 7))
(test NIL (circ? 7))
(let L (1 2)
   (test NIL (circ? L)) )
(test NIL (lst? 7))
(test 7 (member 7 7))
(test 3 (member 3 (1 2 . 3)))
(test 7 (memq 7 7))
(test NIL (mmeq 7 7))
(let (A '(a b)  B '(c b))
   (test '(b) (mmeq A B)) )
(test NIL (mmeq '(x) (circ 'a 'b)))
(test NIL (sect 7 7))
(test NIL (diff 7 7))
(let (A (1 2)  B (2 3))
   (test (2) (sect A B))
   (test (1) (diff A B)) )
(test NIL (index 7 7))
(let (A 2  L (1 2))
   (test 2 (index A L)) )
(test NIL (index 'x (circ 'a)))
(test NIL (offset 7 7))
(let (A (2)  L (1 2))
   (test 2 (offset A L)) )
(test NIL (prior 7 7))
(let L (1 2 3)
   (test (2 3) (prior (cddr L) (cdr L))) )
(test 0 (length NIL))
(test 3 (length 'abc))
(test 0 (length '{1}))
(test NIL (assoc 1 7))
(test NIL (rassoc 1 7))
(test NIL (asoq 1 7))
(test NIL (rasoq 1 7))
(let (K 'b  V 2  L '((a . 1) (b . 2)))
   (test '(b . 2) (assoc K L))
   (test '(b . 2) (rassoc V L))
   (test '(b . 2) (asoq K L)) )
(let L '((a . b))
   (test '(a . b) (rasoq 'b L)) )
(let K 2
   (test '(2 . b) (rank K '((1 . a) (2 . b) (3 . c)))) )
(test '(2 . b) (rank 2 '((1 . a) (2 . b) (3 . c))))
(test '(2 . b) (rank 2 '((3 . c) (2 . b) (1 . a)) 7))
(test '(2 . b) (rank 2 '((3 . c) (2 . b) (1 . a)) (= 1 1)))
(test T (match 7 7))
(test T (match '(@A) NIL))
(test 7 (fill 7))
(test '(a 7 b) (fill '(a ^ 7 b)))
(test '(a b) (fill '(a ^ NIL b)))
(let L (list 1 2)
   (test '(a 1 2 b) (fill '(a ^ L b))) )
(test '(1 b) (fill '(a b) 'a 1))
(let V 1
   (test '(1 b) (fill '(a b) 'a V)) )
(test '(3 b) (fill '(a b) 'a (+ 1 2)))


### size bytes ###
(test 2 (size 1000))
(test 9 (size 100000000000000000000))
(test 9 (size -100000000000000000000))
(test 26 (size (>> -200 1)))
(test 3 (size 'abc))
(test 10 (size "abcdefghij"))
(test 0 (size (box)))
(test 0 (size NIL))
(for X
   (list NIL 1000 -1000 100000000000000000000 (>> -600 1) (box) 'abc "abcdefghijk"
      "abcdefghijklmnopqrstu" (1 . 2) (circ 1 2) )
   (out (tmp "bytes") (pr X))
   (test (car (info (tmp "bytes"))) (bytes X)) )


### sort group ###
(test 7 (sort 7))
(test (3 2 1) (sort (3 1 2) '((A B) (> A B))))
(test (9 8 7 6 5 4 3 2 1) (sort (3 1 2 5 4 7 6 9 8) >))
(test (5 4 3 2 1) (sort (1 2 3 4 5) >))
(test (5 4 3 2 1) (sort (5 4 3 2 1) >))
(test (1 2 3 4 5 6 7 8 9) (sort (3 1 2 5 4 7 6 9 8)))
(test (1 2 3 4 5 6 7 8 9) (sort (3 1 2 5 4 7 6 9 8) <))
(test (1 2 3 4 5) (sort (5 4 3 2 1) <))
(test
   (sort '(a 3 1 (1 2 3) d b 4 T NIL (a b c) (x y z) c 2))
   (sort '(a 3 1 (1 2 3) d b 4 T NIL (a b c) (x y z) c 2) <) )
(test NIL (group 7))
(test '((1 a b) (2 c)) (group '((1 . a) (1 . b) (2 . c)) 7))
(test '((1 a) (2 b) (1 c)) (group '((1 . a) (2 . b) (1 . c)) (= 1 1)))


### mix append rank length fill prove ###
(test '(NIL) (mix '(a b) 5))
(test '(a NIL) (mix '(a b) 1 5))
(test '(a 2) (mix '(a b) 1 (+ 1 1)))
(let A 1
   (test 1 (append 7 A)) )
(test (1) (append 7 (list 1)))
(let A 7
   (test (1) (append A (list 1))) )
(let L '((1 . a) (2 . b))
   (test '(1 . a) (rank 1 L)) )
(test 21 (length "abcdefghijklmnopqrstu"))
(let (@A 1  @B 2)
   (test (1 2) (fill '(@A @B)))
   (test '(1 @B) (fill '(@A @B) '@A)) )
(test '((1) b 1) (fill '((a) b a) 'a 1))
(test NIL (prove 7))
(test '((@A . 3) (@B . 3)) (prove (goal '(@A 3 (^ @B (-> @A 1))))))
(test NIL (prove (goal '(@A 3 (^ @B (-> @A 2))))))


### list, Pilog and comparison edges ###
(test (1 2) (make (yoke 1) (link 2)))
(test '(c b) (mix '(a b c) 3 2))
(test '((7) a) (mix '(a b) (list 7) 1))
(let L (1 2)
   (test NIL (prior L L))
   (test NIL (prior NIL L)) )
(let (S "abc"  R (intern (pack (need 30 "a"))))
   (put S 'a 1)
   (put R 'a 1)
   (test 3 (length S))
   (test 3 (size S))
   (test 30 (size R)) )
(test '(1 . a) (rank 2 '((1 . a) (3 . b))))
(test '(a b) (fill '(a ^ NIL b)))
(test '(a 1 2 b) (fill '(a ^ (list 1 2) b)))
(let @X 3
   (test '(a 3) (fill '(a ^ NIL @X)))
   (test '(a 1 3) (fill '(a ^ (list 1) @X))) )
(test (3 2 1) (sort (1 3 2) `>))
(test (9 7 5 4 3 2 1 0) (sort (5 1 4 2 3 9 0 7) >))
(test (0 1 2 3 4 5 7 9) (sort (5 1 4 2 3 9 0 7) <))
(test (0 1 2 3 4 5 6 7 8 9) (sort (9 8 7 6 5 4 3 2 1 0) <))
(test T (bool (prove (goal '((^ @ (let L '@A (unify L))))))))
(test 7 (cdr (assoc '@Z (prove (goal '((^ @Z 7)))))))
(test 1 (cdr (assoc '@Z (prove (goal '((^ @Z (car '(1 . @Y)))))))))
(test 7 (cdr (assoc '@Z (prove (goal '((^ @Z (setq *TstU 1) 7)))))))
(test NIL (prove (goal '((fail))) 7))
(test T (out "/dev/null" (prove (goal '((member 2 (1 2)))) '(member))))
(let (N 0  *Sig1 '((inc 'N)))
   (test T (prove (goal '((^ @ (kill *Pid (if (= *OS "Linux") 10 30))) (true)))))
   (test 1 N) )
(let (D1 NIL  D2 NIL)
   (do 3000
      (setq D1 (list D1)  D2 (list D2)) )
   (put 'tstDeepP T (list (list (list D1))))
   (test "Stack overflow"
      (catch '("Stack overflow")
         (co 'tstU (prove (goal (list (list 'tstDeepP D2))))) ) )
   (test "Stack overflow"
      (catch '("Stack overflow")
         (co 'tstL (prove (goal (list (list 'equal '@X D1))))) ) )
   (test "Stack overflow"
      (catch '("Stack overflow")
         (co 'tstF
            (out "/dev/null"
               (prove (goal (list (list 'equal '@X D1))) '(equal)) ) ) ) ) )
(let (S (intern "tstCmpA")  R (intern "tstCmpB"))
   (put S 'a 1)
   (put R 'a 1)
   (test T (< S R)) )
(for A (7 8 9 15 16 17)
   (for B (7 8 9 15 16 17)
      (test (> A B) (> (pack (need A "a")) (pack (need B "a")))) ) )
(test NIL (= (box) "a"))
(test NIL (= "a" (box)))
(test NIL (= '{A1} "a"))
(test NIL (= "a" '{A1}))
(test NIL (= (** 2 128) (** 2 64)))
(test NIL (= (pack (need 30 "a")) (pack (need 9 "a"))))
(let (S (list 'b)  R (list 'b))
   (con S (circ 'a S))
   (con R (circ 'a R 'a R))
   (test T (= (cdr S) (circ 'a R))) )
(test NIL (= (circ 1 2) (circ 1 2 1)))
(test NIL (= (cons 1 (circ 2)) (circ 1 2)))
(test NIL (= (circ 1 2) (cons 1 (circ 2))))
(test (2 1 3) (make (link 3) (yoke 1 2)))
(test '((b c)) (mix '(a b c) -1))
(test '(a (b c)) (mix '(a b c) 1 -1))
(test NIL (prior (list 9) (1 2)))
(test (range 1 100) (sort (make (for I 100 (link (% (* I 41) 101)))) <))
(test (range 100 1) (sort (make (for I 100 (link (% (* I 41) 101)))) >))
(seed 7)
(do 40
   (let L (make (do 30 (link (rand 1 50))))
      (test (sort (copy L)) (sort L <)) ) )
(test T (< "aaaaaaa" "aaaaaaa\0\b"))
(test T (> "aaaaaaa\0\b" "aaaaaaa"))
(test T (out "/dev/null" (prove (goal '((true) (member 2 (1 2)))) '(member))))
(be tstUnif (@A) (^ @ (unify '(@A))))
(test NIL (prove (goal '((equal @A 2) (tstUnif 1)))))
(let D1 NIL
   (do 3000
      (setq D1 (list D1)) )
   (test "Stack overflow"
      (catch '("Stack overflow")
         (co 'tstV
            (out "/dev/null"
               (prove (goal (list (list 'equal D1 '@X))) '(equal)) ) ) ) ) )
(let (N 0  *Sig1 '((inc 'N))  A NIL  B NIL)
   (do 24
      (setq A (list A A)  B (list B B)) )
   (call "sh" "-c" (pack "(sleep 0.05; kill -USR1 " *Pid ") &"))
   (do 50
      (T (=1 N))
      (< A B) )
   (test 1 N) )
