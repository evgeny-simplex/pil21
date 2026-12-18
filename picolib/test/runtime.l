(de "calls" (Prg)
   (make
      (for X Prg
         (when (pair X)
            (if (== 'quote (car X))
               (and (pair (cdr X)) (pair (cadr X)) (chain ("calls" (cddr X))))
               (and (memq (car X) "LeftOut") (link (car X)))
               (chain ("calls" X)) ) ) ) ) )

(de "de" Lst
   (let (S (car Lst)  V (cdr Lst))
      (cond
         ((str? S))
         ((not (memq S "Whitelist"))
            (and (val S) (quit "Defined, not whitelisted")) )
         ((<> V (val S)) (quit "Whitelisted, defined otherwise"))
         ((and (fun? V) ("calls" (cdr V)))
            (quit "Calls of names left out" @) ) ) ) )
