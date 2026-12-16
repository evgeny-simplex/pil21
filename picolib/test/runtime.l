(let L (filter '((S) (not (val S))) *Whitelist)
   (and L (quit "Whitelisted, not defined" L)) )

(let L (filter val *LeftOut)
   (and L (quit "Defined, not whitelisted" L)) )

(de "calls" (Prg)
   (make
      (for X Prg
         (when (pair X)
            (if (== 'quote (car X))
               (and (pair (cdr X)) (pair (cadr X)) (chain ("calls" (cddr X))))
               (and (memq (car X) *LeftOut) (link (car X)))
               (chain ("calls" X)) ) ) ) ) )

(let L
   (extract
      '((S)
         (let V (val S)
            (and (pair V) (fun? V) ("calls" (cdr V)) (cons S @)) ) )
      *Whitelist )
   (and L (quit "Calls of names left out" L)) )
