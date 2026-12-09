(for N 50
   (set '"ListenPort" '"ListenPort")
   (let S NIL
      (println N
         (let P (port 0 "ListenPort")
            (unless (fork)
               (close P)
               (until (connect "localhost" "ListenPort")
                  (wait 80) )
               (out @ (pr '(a b c)))
               (bye) )
            (prog1
               (in (setq S (listen P)) (rd))
               (close P) ) )
         S
         *Adr ) ) )
(bye)
