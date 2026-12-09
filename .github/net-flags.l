(for N 50
   (set '"ListenPort" '"ListenPort")
   (let (S NIL  F NIL)
      (println N
         (let P (port 0 "ListenPort")
            (unless (fork)
               (close P)
               (until (connect "localhost" "ListenPort")
                  (wait 80) )
               (out @ (pr '(a b c)))
               (bye) )
            (prog1
               (in (setq S (listen P))
                  (setq F (%@ "fcntl" 'I S 3 0))
                  (rd) )
               (close P) ) )
         S
         F
         (if (=0 (& F 4)) 'blocking 'non-blocking) ) ) )
(bye)
