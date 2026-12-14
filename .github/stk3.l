(de tstLim (Tag)
   (struct (+ (* 16 (caar (getl Tag))) 40) 'N) )
(msg 'lim (co 'tstOw (yield (tstLim 'tstOw))))
(co 'tstOw)
(println
   (catch '("Stack overwritten")
      (co 'tstOw (byte (tstLim 'tstOw) 0) 2) ) )
(co 'tstOw (byte (tstLim 'tstOw) 0) (yield 1))
(msg 'end)
