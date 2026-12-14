(de test ("Pat" . "Prg")
   (out "+/tmp/trace.txt"
      (prinl (usec) " " (head 160 (chop (sym (car "Prg"))))) )
   (bind (fish pat? "Pat")
      (let "R" (catch '(NIL) (run "Prg"))
         (unless (match "Pat" "R")
            (out "+/tmp/trace.txt"
               (prinl "FAILED " (head 300 (chop (sym (list "Pat" '<- "R")))))) ) ) ) )
