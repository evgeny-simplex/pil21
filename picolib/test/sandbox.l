(de test ("Pat" . "Prg")
   (bind (fish pat? "Pat")
      (unless (match "Pat" (run "Prg"))
         (quit "'test' failed" "Pat") ) ) )

(prinl "picolib writes to stdout")
(out 2 (prinl "picolib writes to stderr"))

(test NIL (read))
(test 0 *Pid)
(test NIL (date))
(test NIL (date T))
(test 0 (time))
(test NIL (time T))

(out "README")
(out "+README")
(fork)
(test '("Undefined" "Undefined")
   (list
      (catch '("Undefined") (adr 'x))
      (catch '("Undefined") (adr 0)) ) )

(test "Stack overflow"
   (catch '(NIL)
      (any (pack (need 1000000 "("))) ) )
(test "Stack overflow"
   (catch '(NIL)
      (let L NIL
         (do 1000000 (setq L (cons L)))
         (sym L) ) ) )
(any (pack (need 1000000 "(")))
(let L NIL
   (do 1000000 (setq L (cons L)))
   L )

(bye 3)
