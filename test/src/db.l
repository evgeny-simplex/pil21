# 21aug22 Software Lab. Alexander Burger

(test T (pool (tmp "db") (2 3)))

### extern ###
(test NIL (extern (box)))
(test *DB (extern "1"))


### ext? ###
(test *DB (ext? *DB))
(test NIL (ext? 'abc))
(test NIL (ext? "abc"))
(test NIL (ext? 123))


### touch ###
(test *DB (touch *DB))
(rollback)


### id ###
(test *DB (id 1))
(test 1 (id *DB))
(let I (id 3 4)
   (test (3 . 4) (id I T)) )


### wipe ###
(set *DB (1 2 3 4))
(put *DB 'a 1)
(put *DB 'b 2)
(test (1 2 3 4) (val *DB))
(test '((2 . b) (1 . a)) (getl *DB))
(wipe *DB)
(test (1 2 3 4) (val *DB))
(test '((2 . b) (1 . a)) (getl *DB))
(rollback)


### lieu ###
(test NIL (lieu *DB))
(test *DB (val *DB) (lieu *DB))
(rollback)


### commit rollback ###
(let (X (new 1)  Y (new 2))
   (set X 1  Y 2)
   (commit)
   (test 1 (val X))
   (test 2 (val Y))
   (set X 111)
   (set Y 222)
   (test 111 (val X))
   (test 222 (val Y))
   (rollback)
   (test 1 (val X))
   (test 2 (val Y)) )


### mark ###
(test NIL (mark *DB))
(test NIL (mark *DB T))
(test T (mark *DB))
(test T (mark *DB 0))
(test NIL (mark *DB))


### dbck ###
(test NIL (dbck))

(rollback)


### pool journal log ###
(test T (pool (tmp "tdb") (2) (tmp "tjnl") (tmp "tlog")))
(let X (new T)
   (put X 'a 1)
   (commit)
   (test X (seq *DB))
   (test NIL (lock))
   (test NIL (lock X))
   (test 1 (pool2 (tmp "tdb") (get X 'a)))
   (zap X)
   (commit)
   (test X (cadr (free 1))) )
(test T (journal (tmp "tjnl")))
(let F (open (tmp "tdb@"))
   (test 2 (cdr (blk F 0)))
   (test '(NIL) (blk F 1 2))
   (close F) )


### db errors ###
(test "Bad DB file" (catch '("Bad DB file") (new 9)))
(test "External symbol expected" (catch '("External symbol expected") (id 'a)))
(out (tmp "tjnl2") (wr 64))
(test "Bad Journal" (catch '("Bad Journal") (journal (tmp "tjnl2"))))
(test T (journal T (tmp "tjnl") (tmp "tjnl")))
(out (tmp "tjnl3") (wr 64 0 0))
(test "Bad Journal" (catch '("Bad Journal") (journal (tmp "tjnl3"))))
(out (tmp "tjnl4") (wr 64 9 0))
(test "Bad DB file" (catch '("Bad DB file") (journal (tmp "tjnl4"))))


### log restore ###
(out (tmp "tlog2") (wr 1 2 3))
(test T (pool (tmp "tdb") (2) NIL (tmp "tlog2")))
(let B (in (tmp "tdb@") (make (do 512 (link (rd 1)))))
   (out (tmp "tlog3")
      (wr 0 0 64 0 0 0 0 0)
      (apply wr (tail 256 B))
      (wr 255 255) ) )
(test T (pool (tmp "tdb") (2) NIL (tmp "tlog3")))
(out (tmp "tlog5")
   (wr 0 0 64 0 0 0 0 0)
   (do 256 (wr 0))
   (wr 255 255) )
(test T (err "/dev/null" (pool (tmp "tdb5") (2 2) NIL (tmp "tlog5"))))
(out (tmp "tdb2") (wr 0))
(test "DB read" (catch '("DB read") (pool (tmp "tdb2"))))
(pool)


### argument errors ###
(for E '((extern 1) (id (1)) (seq (1)) (lock 1) (mark 1))
   (test "Symbol expected" (catch '("Symbol expected") (eval E))) )
(for E '((seq 'a) (lock 'a) (mark 'a))
   (test "External symbol expected" (catch '("External symbol expected") (eval E))) )
(for E '((seq 999) (lock '{O1}) (val '{O1}) (free 999) (dbck 999))
   (test "Bad DB file" (catch '("Bad DB file") (eval E))) )
(test "List expected" (catch '("List expected") (pool NIL 1)))


### objects over several blocks ###
(test T (pool (tmp "db3") (2 4)))
(let (A (new T)  B (new 2)  C (new T))
   (set A (need 2000 'x)  B (list A))
   (put A 'p (need 500 'y))
   (put A 'f T)
   (commit)
   (rollback)
   (test 2000 (length (val A)))
   (test 500 (length (get A 'p)))
   (test T (get A 'f))
   (test A (car (val B)))
   (test A (ext? A))
   (test A (ext? A T))
   (test NIL (ext? '{777777} T))
   (test NIL (ext? 7))
   (test B (extern (name B)))
   (test NIL (extern "B777777"))
   (test NIL (extern "{Z}"))
   (test NIL (extern "{A9}"))
   (test NIL (lieu '{777777}))
   (test A (lieu A))
   (set A 0)
   (test A (lieu A))
   (test A @@)
   (zap A)
   (test NIL (lieu A))
   (rollback)
   (test (2 . 1) (id B T))
   (test B (id 2 1))
   (test 1 (id B (= 1 2)))
   (test A (touch A))
   (test 7 (touch 7))
   (test NIL (mark 0))
   (test NIL (mark B T))
   (test T (mark B))
   (test NIL (mark 0))
   (zap C)
   (commit)
   (test NIL (dbck))
   (test (1 . 1) (dbck 2 T))
   (test (1 . 1) (dbck (+ 1 1) (= 1 1)))
   (let F T
      (test (1 . 1) (dbck 2 F))
      (test A (ext? A F))
      (test NIL (ext? 'a (= 1 1))) )
   (let F NIL
      (test 1 (id B F))
      (test B (id 2 (+ 0 1))) )
   (test T (commit NIL 1 2))
   (test T (commit 7 (+ 1 2) (+ 3 4)))
   (test B (seq 2))
   (test *DB (seq 1))
   (test C (cadr (free 1)))
   (test 1 (pool2 (tmp "db3") 1))
   (gc)
   (test 2000 (length (val A)))
   (for N 100
      (id 2 (inc (% (* N 37) 100))) )
   (do 3
      (put (new 2) 'a 1) )
   (test NIL (gc))
   (rollback)
   (test 500 (length (get A 'p)))
   (test NIL (try 'tst> A))
   (test NIL (try (car '(tst>)) A))
   (test NIL (try 'tst> (id 1 777777)))
   (test 7 (pool2 (tmp "db3") (+ 1 2) 7))
   (let N 7
      (test 7 (pool2 (tmp "db3") (+ 1 2) N)) ) )
(pool)
(test "Open error" (catch '("Open error") (pool "/nonexistent/db")))
(test "Open error" (catch '("Open error") (pool (tmp "db4") NIL "/nonexistent/jnl")))
(test "Open error" (catch '("Open error") (pool (tmp "db4") NIL NIL "/nonexistent/log")))
(test "Open error" (catch '("Open error") (pool2 "/nonexistent/db" 1)))
(test "Open error" (catch '("Open error") (journal "/nonexistent/jnl")))
(pool)


### remote objects ###
(let *Ext (list (cons 1 '((S) (list 7 (cons 1 'a) 'f))))
   (test '{2} (ext? '{2} T))
   (test 7 (val '{2}))
   (test 1 (get '{2} 'a))
   (test T (get '{2} 'f)) )
(let *Ext (list (cons 1 '((S) (list 8))))
   (test 8 (val '{3})) )
(let *Ext (list (cons 2 '((S) (list 9))))
   (test "Bad DB file" (catch '("Bad DB file") (val '{4}))) )
(let *Ext (list (cons 1 '((S) (list 7))) (cons 2 '((S) (list 8))))
   (test 8 (val '{A777})) )


### commit with a log and a journal ###
(test T (pool (tmp "db7") (1 2) (tmp "jnl7") (tmp "log7")))
(let (A (new T)  B (new 2))
   (set A (need 300 'x)  B (need 300 'y))
   (commit)
   (set A 1  B 2)
   (commit)
   (test NIL (dbck))
   (test 1 (val A)) )
(pool)


### properties, locks, zap file and commit in a family ###
(test T (pool (tmp "db6") (2)))
(off *TstLck *TstLckEnd *TstUpd)
(setq *TstCnt 0)
(de tstUpd Lst (setq *TstUpd (length Lst)))
(de tstUpd2 Lst (inc '*TstCnt (length Lst)))
(let (A (new T)  B (new T)  C (new T))
   (test C (def C 7))
   (put C 'a 1)
   (put C 'f T)
   (test 17 (size C))
   (test C (def C 'b 2))
   (test C (def C NIL 3))
   (commit)
   (let F (open (tmp "db6@"))
      (test '(7 (2 . b) f (1 . a)) (blk F (cdr (id C T)) 2 F))
      (close F) )
   (test NIL (lock A))
   (rollback)
   (let *Zap (cons (list C) (tmp "zap"))
      (rollback)
      (test NIL (car *Zap))
      (set *Zap (list C))
      (commit)
      (test NIL (car *Zap))
      (test C (in (tmp "zap") (rd))) )
   (let P (fork)
      (unless P
         (lock B)
         (tell 0 'setq '*TstLck T)
         (wait 4000 *TstLckEnd)
         (bye) )
      (test T (wait 4000 *TstLck))
      (test P (lock B))
      (tell P 'setq '*TstLckEnd T)
      (test T (wait 4000 (not (kids)))) )
   (let P (fork)
      (unless P
         (wait 4000 *TstUpd)
         (tell 0 'setq '*TstUpd *TstUpd)
         (bye) )
      (put A 'a 1)
      (zap B)
      (test T (commit 'tstUpd))
      (test 2 (wait 4000 *TstUpd))
      (test T (wait 4000 (not (kids)))) )
   (let P (fork)
      (unless P
         (wait 8000 (>= *TstCnt 1200))
         (tell 0 'setq '*TstCnt *TstCnt)
         (bye) )
      (let L (make (do 600 (link (new T))))
         (test T (commit 'tstUpd2))
         (mapc zap L)
         (test T (commit 'tstUpd2)) )
      (test 1200 (wait 4000 (and (>= *TstCnt 1200) *TstCnt)))
      (test T (wait 4000 (not (kids)))) )
   (test C (ext? C 7))
   (test C (ext? C (= 1 1)))
   (test (1 . 4) (id C 7))
   (test NIL (lieu 7))
   (test C (touch (car (list C))))
   (test NIL (mark C (= 1 2)))
   (test (3 . 3) (dbck 1 7)) )
(pool)
