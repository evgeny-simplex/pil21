# 01may22 Software Lab. Alexander Burger

### apply ###
(test 6 (apply + (1 2 3)))
(test 360 (apply * (5 6) 3 4))
(test 27 (apply '((X Y Z) (* X (+ Y Z))) (3 4 5)))
(test (5 7 9) (apply mapcar '((1 2 3) (4 5 6)) +))


### pass ###
(test 24 ((quote (N . @) (* N (pass + 6))) 2 1 2 3))


### fun ###
(test '(NIL NIL NIL)
   (mapcar fun
      '(gt0 ((N) (bit? 1 N)) ((N) (> N 4)))
      -2 ) )
(test (2 NIL NIL)
   (mapcar fun
      '(gt0 ((N) (bit? 1 N)) ((N) (> N 4)))
      2 ) )
(test (3 1 NIL)
   (mapcar fun
      '(gt0 ((N) (bit? 1 N)) ((N) (> N 4)))
      3 ) )
(test (7 1 T)
   (mapcar fun
      '(gt0 ((N) (bit? 1 N)) ((N) (> N 4)))
      7 ) )


### maps ###
(let L '((1 . a) (2 . b) flg)
   (test L (let X (box) (putl X (reverse L)) (make (maps link X)))) )


### map ###
(test '((1 2 3) (2 3) (3)) (make (map link (1 2 3))))


### mapc ###
(test (1 2 3) (make (mapc link (1 2 3))))


### maplist ###
(test '(((1 2 3) A B C) ((2 3) B C) ((3) C)) (maplist cons (1 2 3) '(A B C)))


### mapcar ###
(test (5 7 9) (mapcar + (1 2 3) (4 5 6)))
(test (26 38 52 68) (mapcar '((X Y) (+ X (* Y Y))) (1 2 3 4) (5 6 7 8)))


### mapcon ###
(test (1 2 3 4 5 2 3 4 5 3 4 5 4 5 5) (mapcon copy (1 2 3 4 5)))


### mapcan ###
(test '(c b a f e d i h g) (mapcan reverse '((a b c) (d e f) (g h i))))


### filter ###
(test (1 2 3) (filter num? (1 A 2 (B) 3 CDE)))


### extract ###
(let (A NIL  B 1  C NIL  D 2  E NIL  F 3)
   (test (1 2 3)
      (extract val '(A B C D E F)) )
   (test (1 2 3)
      (extract val '(B D E F)) ) )


### seek ###
(test (12 19 22) (seek '((X) (> (car X) 9)) (1 5 8 12 19 22)))
(let (A -1  B 2  C 3)
   (test '(B C) (seek '((L) (gt0 (val (car L)))) '(A B C)))
   (test 2 @@) )


### find ###
(test '(B) (find pair (1 A 2 (B) 3 CDE)))
(test 4 (find > (1 2 3 4 5 6) (6 5 4 3 2 1)))
(test 4 (find '((A B) (> A B)) (1 2 3 4 5 6) (6 5 4 3 2 1)))
(let (A -1  B 2  C 3)
   (test 'B (find '((X) (gt0 (val X))) '(A B C)))
   (test 2 @@) )


### pick ###
(test "Hello"
   (pick '((X) (get X 'str))
      (list (box) (prog1 (box) (put @ 'str "Hello")) (box)) ) )


### fully ###
(test T (fully gt0 (1 2 3)))
(test NIL (fully gt0 (1 -2 3)))

### cnt ###
(test 2 (cnt cdr '((1 . T) (2) (3 4) (5))))


### sum ###
(test 6 (sum val (list (box 1) (box) (box 2) (box 'a) (box 3))))


### maxi mini ###
(let (A 1 B 2 C 3)
   (test 'C (maxi val '(A B C)))
   (test 3 @@)
   (test 'A (mini val '(A B C)))
   (test 1 @@)
   (test '(A B C) (by val sort '(C A B))) )


### fish ###
(test (1 2 3)
   (fish gt0 '(a -2 (1 b (-3 c 2)) 3 d -1)) )
(test (-2 1 -3 -1)
   (fish < '(a -2 (1 b (-3 c 2)) 3 d -1) NIL 2) )
(test '(a b c d)
   (fish sym? '(a -2 (1 b (-3 c 2)) 3 d -1)) )
(test (3 7)
   (fish
      '((X)
         (if (and (pair X) (=1 (car X)))
            "skip"
            (gt0 X) ) )
      '(a -2 (1 b (-3 c 2)) 3 d -1 7)
      "skip" ) )
(test '(b b)
   (fish == '(a 1 (b (3 b)) 3) NIL 'b) )


### by ###
(test '(A B C)
   (let (A 1 B 2 C 3)
      (by val sort '(C A B)) ) )
(test '((3 11 9 5 7 1) (6 2 4 10 12 8))
   (by '((N) (bit? 1 N))
      group
      (3 11 6 2 9 5 4 10 12 7 8 1) ) )
(test '(("x" "x" "x") ("y") ("z" "z"))
   (by name group '("x" "x" "y" "z" "x" "z")) )
(test '((123 "xyz") ((1 2) "XY") ("abcd" (1 2 3 4)))
   (by length group '(123 (1 2) "abcd" "xyz" (1 2 3 4) "XY")) )
(let F '(@ (and (not (cdr (rest))) (sort (next))))
   (test '(b c a) (by '((X Y) Y) F '(a b c) (3 1 2)))
   (test '(c b a) (by '((X Y) (or Y 0)) F '(a b c) (3 1)))
   (test '(a b c) (by '((X Y) (if (= Y 7) X 0)) F '(b a c) 7)) )


### argument errors ###
(test "Symbol expected" (catch '("Symbol expected") (maps 'a 1)))


### stack overflow ###
(test T (co T))
(test "Stack overflow" (catch '("Stack overflow") (apply + (circ 1))))
(test "Stack overflow" (catch '("Stack overflow") (fish num? (circ 'a))))


### lambda and lists of different lengths ###
(let (L (1 2 3)  M (4 5)  N (6))
   (test '(((1 2 3) (4 5) (6)) ((2 3) (5) NIL) ((3) NIL NIL))
      (make (map '((X Y Z) (link (list X Y Z))) L M N)) )
   (test '((1 4 6) (2 5 NIL) (3 NIL NIL))
      (make (mapc '((X Y Z) (link (list X Y Z))) L M N)) )
   (test '(((1 2 3) (4 5) (6)) ((2 3) (5) NIL) ((3) NIL NIL))
      (maplist '((X Y Z) (list X Y Z)) L M N) )
   (test '((1 4 6) (2 5 NIL) (3 NIL NIL))
      (mapcar '((X Y Z) (list X Y Z)) L M N) )
   (test (1 4 6 2 5 NIL 3 NIL NIL)
      (mapcon '((X Y Z) (list (car X) (car Y) (car Z))) L M N) )
   (test (1 4 6 2 5 NIL 3 NIL NIL)
      (mapcan '((X Y Z) (list X Y Z)) L M N) )
   (test (2 3) (filter '((X Y Z) (> X 1)) L M N))
   (test (5 7) (extract '((X Y Z) (and Y (+ X Y))) L M N))
   (test (3) (seek '((X Y Z) (not Y)) L M N))
   (test 3 (find '((X Y Z) (not Y)) L M N))
   (test 5 (pick '((X Y Z) (and (not Z) Y)) L M N))
   (test T (fully '((X Y Z) (or Y (= 3 X))) L M N))
   (test 2 (cnt '((X Y Z) Y) L M N))
   (test 9 (sum '((X Y Z) Y) L M N))
   (test 2 (maxi '((X Y Z) Y) L M N))
   (test 3 (mini '((X Y Z) Y) L M N))
   (test NIL (pick '((X Y Z) NIL) L M N)) )
(let A 2
   (test (1 2)
      (fish '((X N M) (and (num? X) (>= M X N))) '(1 (2 3)) NIL (+ 0 1) A) ) )
(test '((1 . a)) (make (maps link (prog1 (box) (put @ 'a 1)))))
(let X (box)
   (put X 'a 1)
   (test '(((1 . a) 7)) (make (maps '((P N) (link (list P N))) X 7))) )
(let (X (box)  L (1 2))
   (putl X (reverse '((1 . a) (2 . b) flg)))
   (test '(((1 . a) 1 7) ((2 . b) 2 NIL) (flg NIL NIL))
      (make (maps '((P N M) (link (list P N M))) X L '(7)))) )
(test 6 ((quote @ (pass '((A B C) (+ A B C)) (- 4 3))) 2 3))


### numbers as lists ###
(test NIL (map println 7))
(test NIL (mapc println 7))
(test NIL (maplist println 7))
(test NIL (mapcon println 7))
(test NIL (mapcan println 7))
(test NIL (filter println 7))
(test NIL (extract println 7))
(test NIL (seek println 7))
(test NIL (find println 7))
(test NIL (pick println 7))
(test T (fully println 7))
(test 0 (cnt println 7))
(test 0 (sum println 7))
(test NIL (maxi println 7))
(test NIL (mini println 7))
(test NIL (fish num? 7 7))
(let N 3
   (test 6 (apply + (1 2) 3))
   (test 6 (apply + (1 2) N))
   (test (1 3) (fish num? (1 2 3) (+ 1 1))) )


### tabComplete ###
(let complete NIL
   (test 0 (native "@" "tabComplete" 'P "a")) )
(let complete '((S) (and (str? S) (pack S "bc")))
   (test "abc" (native "@" "tabComplete" 'S "a"))
   (test 0 (native "@" "tabComplete" 'P ""))
   (test 0 (native "@" "tabComplete" 'P 0)) )
(put 'tstCpl 'a 1)
(let complete '((S) 'tstCpl)
   (test "tstCpl" (native "@" "tabComplete" 'S "a")) )


### functions as numbers ###
(test 3 (apply `+ (1 2)))
(test NIL (apply + 7))
(test 3 ((quote @ (pass `+ 1)) 2))
(let S (box)
   (test NIL (maps println S))
   (put S 'a 1)
   (test '(1 . a) (maps `prog S))
   (test 7 (maps '((P N) N) S 7)) )
(test '((1 2) (2)) (make (map `link (1 2))))
(test (1 2) (make (mapc `link (1 2))))
(test '((1 2) (2)) (maplist `prog (1 2)))
(test (-1 -2) (mapcar `- (1 2)))
(test (1 2 2) (mapcon `copy (1 2)))
(test (1 2) (mapcan `copy '((1) (2))))
(test (1 2) (filter `num? '(1 a 2)))
(test (1 2) (extract `num? '(1 a 2)))
(test '(a 1) (seek `cdr '(a 1)))
(test 1 (find `num? '(a 1)))
(test 1 (pick `num? '(a 1)))
(test T (fully `num? (1 2)))
(test 2 (cnt `num? '(1 a 2)))
(test 3 (sum `abs (1 -2)))
(test -2 (maxi `abs (1 -2)))
(test 1 (mini `abs (1 -2)))
(test (1) (fish `num? '(a (1))))
(test (-1 2) (by `abs sort (2 -1)))
(test (-1 2) (by abs `sort (2 -1)))
(test (-1 2) (by abs 'sort (2 -1)))
(test NIL (by abs sort 7))
(let L (2 -1)
   (test (-1 2) (by abs sort L)) )
