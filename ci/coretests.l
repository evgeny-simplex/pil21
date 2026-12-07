(off *Failed)
(setq *CMD (cmd))

(de test ("Pat" . "Prg")
   (out 2 (println '> "Prg") (flush))
   (bind (fish pat? "Pat")
      (let "R" (catch '(NIL) (run "Prg"))
         (unless (match "Pat" "R")
            (on *Failed)
            (prin "FAIL ")
            (println "Prg" "Pat" "R") ) ) ) )

(load "@test/src/core.l")

(prinl (if *Failed "FAILED" "PASSED"))
