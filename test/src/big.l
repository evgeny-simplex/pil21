# 27jul25 Software Lab. Alexander Burger

### format ###
(scl 0)
(test "123456789" (format 123456789))
(test "12346" (format 12345.6789))
(test "1234567.89" (format 123456789 2))
(test "1234567,89" (format 123456789 2 ","))
(test "1.234.567,89" (format 123456789 2 "," "."))
(test 123456789 (format "123456789"))
(test 12345678900 (format "1234567.89" 4))
(test NIL (format "1.234.567,89"))
(test 12345678900 (format "1234567,89" 4 ","))
(test NIL (format "1.234.567,89" 4 ","))
(test 12345678900 (format "1.234.567,89" 4 "," "."))
(test 123456 (format (1 "23" (4 5 6))))


### + ###
(test 6 (+ 1 2 3))
(test 0 (+ 1 2 -3))
(test NIL (+ NIL 7))


### - ###
(test -7 (- 7))
(test 7 (- -7))
(test 6 (- 7 2 -1))
(test NIL (- NIL 7))


### inc ###
(test 8 (inc 7))
(test -6 (inc -7))
(test 0 (inc -1))
(test 1 (inc 0))
(test (8 -6 0 1) (let L (7 -7 -1 0) (map inc L) L))
(test NIL (inc NIL))
(let N 0
   (test 1 (inc 'N))
   (test 1 N)
   (test 8 (inc 'N 7))
   (test 8 N) )
(let L (1 2 3 4)
   (test 3 (inc (cdr L)))
   (test (1 3 3 4) L) )


### dec ###
(test 7 (dec 8))
(test -8 (dec -7))
(test -1 (dec 0))
(test (7 -8 -1) (let L (8 -7 0) (map dec L) L))
(test NIL (dec NIL))
(let N 7
   (test 6 (dec 'N))
   (test 6 N)
   (test 3 (dec 'N 3))
   (test 3 N) )
(let N NIL
   (test -3 (dec 'N 3))
   (test -3 N) )
(let N NIL
   (test 0 (dec 'N 0)) )


### * ###
(test 6 (* 1 2 3))
(test -60 (* -5 3 2 2))
(test NIL (* NIL 7))


### */ ###
(test 6 (*/ 3 4 2))
(test -247 (*/ 1234 -2 10))
(test 17 (*/ 100 6))
(test NIL (*/ 3 4 NIL))


### / ###
(test 4 (/ 12 3))
(test -5 (/ 60 -3 2 2))
(test NIL (/ 10 NIL))


### % ###
(test 2 (% 17 5))
(test -2 (% -17 5))
(test 1 (% 5 2))
(test 5 (% 15 10))
(test 1 (% 15 10 2))
(test NIL (% NIL 7))


### >> ###
(test 4 (>> 1 8))
(test 2 (>> 3 16))
(test 128 (>> -3 16))
(test -32 (>> -1 -16))
(test 0 (>> 1 -1))


### lt0 ###
(test -2 (lt0 -2))
(test NIL (lt0 7))
(test NIL (lt0 0))


### le0 ###
(test -7 (le0 -7))
(test NIL (le0 2))
(test 0 (le0 0))


### ge0 ###
(test 7 (ge0 7))
(test NIL (ge0 -2))
(test 0 (ge0 0))


### gt0 ###
(test 7 (gt0 7))
(test NIL (gt0 -2))
(test NIL (gt0 0))


### abs ###
(test 7 (abs -7))
(test 7 (abs 7))
(test NIL (abs NIL))


### bit? ###
(test 7 (bit? 7 15 255))
(test NIL (bit? 1 2))
(test 1 (bit? 1 3))
(test 1 (bit? 1 -3))
(test 1 (bit? -1 3))
(test 1 (bit? -1 -3))
(test (hex "100000000000000000000")
   (bit? (hex "100000000000000000000") (hex "300000000000000000000")) )


### & ###
(test 2 (& 6 3))
(test 1 (& 7 3 1))
(test NIL (& 7 NIL))
(test 1 (& 1 3))
(test 1 (& 1 -3))
(test 1 (& -1 3))
(test 1 (& -1 -3))
(test (hex "100000000000000000000")
   (& (hex "100000000000000000000") (hex "300000000000000000000")) )


### | ###
(test 15 (| 1 2 4 8))
(test NIL (| NIL 1))
(test 3 (| 1 2))
(test 3 (| 1 -2))
(test 3 (| -1 2))
(test 3 (| -1 -2))
(test (hex "300000000000000000000")
   (| (hex "100000000000000000000") (hex "200000000000000000000")) )


### x| ###
(test 5 (x| 2 7))
(test 4 (x| 2 7 1))
(test NIL (x| NIL 1))
(test 3 (x| 1 2))
(test 3 (x| 1 -2))
(test 3 (x| -1 2))
(test 3 (x| -1 -2))
(test (hex "300000000000000000000")
   (x| (hex "100000000000000000000") (hex "200000000000000000000")) )


### sq ###
(test 36 (sq 6))
(test 4 (sq -6 10))

### sqrt ###
(test 8 (sqrt 64))
(test 4 (sqrt 21))
(test 5 (sqrt 21 T))
(test 31 (sqrt 1000))
(test 32 (sqrt 1000 T))
(test 458 (sqrt 2100 100))
(test 479 (sqrt 230000))
(test 480 (sqrt 2300 100))
(test 800 (sqrt 6400 100))
(test 100000000000000000000
   (sqrt 10000000000000000000000000000000000000000) )
(test NIL (sqrt NIL))


### seed rand hash ###
(test -417605464 (seed "init string"))
(test -1061886707 (rand))
(test 822065436 (rand))
(test 5 (rand 3 9))
(test 3 (rand 3 9))
(test 1 (hash 0))
(test 723519 (hash 1))
(test 870326 (hash 7))
(test 528545 (hash 1234567))
(test 987436 (hash (1 "abc" X)))


### big - / % ###
(test 18446744073709551615 (- 18446744073709551616 1))
(test -18446744073709551615 (- 1 18446744073709551616))
(test 142857142857142857142857142857 (/ 1000000000000000000000000000000 7))
(test 1 (% 1000000000000000000000000000000 7))


### big errors rev ###
(test "Number expected" (catch '("Number expected") (+ 1 'a)))
(test "Div/0" (catch '("Div/0") (/ 1 0)))
(test 8 (rev 4 1))
(test 2147483648 (rev 32 1))


### argument errors ###
(for E
   '((+ 'a) (- 'a) (- 1 'a) (* 'a 2) (* 2 'a) (*/ 'a 2 3) (*/ 2 'a 3)
      (/ 'a 2) (/ 2 'a) (% 'a 2) (% 2 'a) (>> 1 'a) (abs 'a)
      (bit? 'a 1) (bit? 1 'a) (& 'a 1) (& 1 'a) (| 'a 1) (| 1 'a) (x| 'a 1) (x| 1 'a)
      (sq 'a) (sq 2 'a) (sqrt 'a)
      (let A 'x (inc 'A)) (let A 1 (inc 'A 'x)) (let A 'x (inc 'A 1))
      (let A 'x (dec 'A)) (let A 1 (dec 'A 'x)) (let A 'x (dec 'A 1)) )
   (test "Number expected" (catch '("Number expected") (eval E))) )
(for E '((inc T) (dec T))
   (test "Protected" (catch '("Protected") (eval E))) )
(for E '((*/ 2 3 0) (% 2 0) (sq 2 0))
   (test "Div/0" (catch '("Div/0") (eval E))) )
(for E '((sqrt -1) (rand -1 9) (rand 1 -9) (rand 9 3))
   (test "Bad argument" (catch '("Bad argument") (eval E))) )
(for E '((rand 'a 9) (rand 1 'a))
   (test "Small number expected" (catch '("Small number expected") (eval E))) )
(for E '((format 1 0 1) (format 1 0 "." 1))
   (test "Symbol expected" (catch '("Symbol expected") (eval E))) )


### identities over digit boundaries ###
(let L
   (list 1 7 (- (>> -64 1) 1) (>> -64 1) (- (>> -128 1) 1) (>> -191 1) (+ (>> -191 1) 1)
      (>> -254 1) (+ (>> -127 1) (>> -64 1) -1) 1000000000000000000000000000000 )
   (for U L
      (test U (abs (- U)))
      (test (+ U 1) (inc U))
      (test (- U 1) (dec U))
      (test (- -1 U) (dec (- U)))
      (test U (let X (- U 1) (inc 'X) X))
      (test U (let X (+ U 1) (dec 'X) X))
      (test (* U U) (sq U))
      (test U (sq U U))
      (test U (sqrt (* U U)))
      (test U (sqrt (* U U) T))
      (test U (>> 7 (>> -7 U)))
      (test U (>> 130 (>> -130 U)))
      (test (- U) (>> 64 (>> -64 (- U))))
      (test U (format (format U)))
      (test (- U) (format (format (- U))))
      (test U (format (format U 2 "," ".") 2 "," "."))
      (test T (< U (+ U 1)))
      (test U (format (sym U)))
      (for V L
         (test U (- (+ U V) V))
         (test (- U V) (- (- V U)))
         (test (* U V) (* V U))
         (test U (/ (* U V) V))
         (test U (*/ U V V))
         (test U (+ (* (/ U V) V) (% U V)))
         (test (- U) (+ (* (/ (- U) V) V) (% (- U) V)))
         (test U (+ (* (/ U (- V)) (- V)) (% U (- V))))
         (test T (> V (% U V)))
         (test (+ U V) (+ (& U V) (| U V)))
         (test U (x| (x| U V) V))
         (test (& U V) (& V U))
         (test U (bit? U (| U V)))
         (test (> U V) (> (- V) (- U))) ) ) )


### NIL, zero and other arguments ###
(test NIL (+ 1 NIL))
(test NIL (- 1 NIL))
(test NIL (* 1 NIL))
(test 0 (* 1 0))
(test NIL (*/ NIL 1 2))
(test 0 (*/ 1 0 3))
(test -1 (*/ 1 2 -3))
(test NIL (/ NIL 2))
(test NIL (% 5 NIL))
(test 1 (let A NIL (inc 'A)))
(test NIL (let A 1 (inc 'A NIL)))
(test 5 (let A NIL (inc 'A 5)))
(test -1 (let A NIL (dec 'A)))
(test NIL (let A 1 (dec 'A NIL)))
(test NIL (& NIL 1))
(test NIL (| 1 NIL))
(test NIL (x| 1 NIL))
(test NIL (bit? 1 NIL))
(test NIL (bit? (>> -70 1) 1))
(test NIL (bit? (+ (>> -70 1) 1) (+ (>> -70 1) 2)))
(test NIL (sq NIL))
(test NIL (sq 2 NIL))
(test -5 (sq 3 -2))
(test 4 (sqrt 16 (+ 0 1)))
(test (+ (>> -64 1) 1) (sqrt (+ (* (>> -64 1) (>> -64 1)) (>> -64 1) 1) T))
(test 0 (le0 0))
(let A -1
   (test -1 (le0 A)) )
(test -1 (le0 (- 1)))
(test 128512 (char (char 128512)))
(seed (list 1 2))
(seed (- (>> -70 1)))
(seed (>> -130 1))
(let L (make (do 64 (link (rand T))))
   (test T (and (memq T L) (memq NIL L) T)) )
(let A 9
   (test T (>= 9 (rand 5 A) 5)) )


### format ###
(test NIL (format ""))
(test NIL (format "  "))
(test NIL (format "+"))
(test NIL (format "-"))
(test 12 (format "+12"))
(test 150000 (format "1.5e3" 2))
(test 15 (format "1.5E-1" 2))
(test 100 (format "1e+2"))
(test NIL (format "1e"))
(test NIL (format "1e-"))
(test NIL (format "1ex"))
(test NIL (format "1.2.3"))
(test 13 (format "1.25" 1))
(test 0 (format "0.04" 1))
(test 123 (format "1.23456" 2))
(test -15 (format "-1.5" 1))
(test 12345 (format "1,234.5" 1 "." ","))
(test "12.345,67" (format 1234567 2 "," "."))
(test "-0.005" (format -5 3))
(test "1.234.567,89" (format 123456789 (+ 1 1) (pack ",") (pack ".")))
(test NIL (format '{A1}))
(test NIL (format '(a b)))
(test "11,805,916,207,174,113,034.24" (format (>> -70 1) 2 "." ","))
(test "1180591620717411303424" (sym (>> -70 1)))
(test "-5" (sym -5))
(for X
   '((1234567 2 "12345.67")
      (-5 3 "-0.005")
      (1180591620717411303424 2 "11805916207174113034.24") )
   (let ((N S R) X  L (list N))
      (out (tmp "fmt")
         (native "@" "fmtNum" NIL (struct (adr L) 'N) S (char ".") 0 0) )
      (test R (in (tmp "fmt") (line T))) ) )


### carries over digit boundaries ###
(test 1152921504606846976 (>> -1 576460752303423488))
(test 21267647932558653966460912964485513216 (>> -1 10633823966279326983230456482242756608))
(test 1152921504606846976 (+ 1152921504606846975 1))
(test 21267647932558653966460912964485513216 (+ 21267647932558653966460912964485513215 1))
(test 42535295865117307932921825928971026430
   (+ 21267647932558653966460912964485513215 21267647932558653966460912964485513215) )
(test 392318858461667547739736838950479151024843959352711708672
   (+ 392318858461667547739736838950479151006397215279002157055 18446744073709551617) )
(test 4611686018427387899 (- 4611686018427387904 5))
(test 2462625387274654950767440006258975862817483704404090416743629786897664270336657768501787807722256049828182232137729
   (* 1569275433846670190958947355801916604025588861116008628223 1569275433846670190958947355801916604025588861116008628223) )
(test 2293498615990071511610820895302086940796564987561343079478597136597268077787441147261846109832196468506625
   (* 1606938044258990275541962092341162602522202993782792835301375 1427247692705959881058285969449495136382746623) )
(test T (> 92233720368547758081 55340232221128654850))
(test 0 (- -5 -5))
(test -2 (- -5 -3))
(test 0 (format "-0"))
(test 0 (*/ -1 1 3))
(test 0 (sq 1 -5))
(test 0 (sqrt 1267650600228229401496703205376 0))
(test 4 (length -123))
(test 32 (length -1267650600228229401496703205376))
(test -9000000000000000000 (native "@" "atoll" 'N "-9000000000000000000"))
(test 576460752303423488 (>> 1 1152921504606846976))
(test 10633823966279326983230456482242756608 (>> 1 21267647932558653966460912964485513216))
(test -18446744073709551611 (- 5 18446744073709551616))
(test -18446744073709551611 (+ 5 -18446744073709551616))
(test -1152921504606846977 (dec -1152921504606846976))
(test -1152921504606846975 (inc -1152921504606846976))
(test 1000000000000 (format "1e12"))
(let S "123"
   (put S 'a 1)
   (test 123 (format S)) )
(test (char T) (pack (char T)))
(test (- (** 2 128)) (- (+ (** 2 128) 5) (+ (* 2 (** 2 128)) 5)))
(out (tmp "nc") (wr 96 10) (do 23 (wr 0)))
(test 'x (in (tmp "nc") (let X (rd) (list (format X) (= X 5) (format (- X 7)) (num? X) (= (+ X 0) 5)))))
(out (tmp "endb") (wr 3))
(out (tmp "endb.l")
   (println
      (list 'println
         (list 'in (tmp "endb")
            '(let X (rd) (list (num? X) (format X) (= X 0) (+ X 1) (* X 2) (sym X))) ) ) )
   (println
      '(buf P 1 (byte P 3) (println (let X (plio P) (list (num? X) (format X) (= X 0) (+ X 1) (sym X))))) )
   (println '(bye)) )
(test 'x (in (list "sh" "-c" "\"$0\" \"$@\" 2>&1; echo STATUS $?" *CMD (tmp "endb.l")) (till NIL T)))
