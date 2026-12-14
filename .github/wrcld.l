(let P (fork)
   (unless P
      (kill *Pid 19)
      (bye) )
   (let (S (pack (need 3000 "a"))  N 0)
      (println
         (catch '("Size overflow")
            (loop
               (tell P 'setq '*X S)
               (when (=0 (% (inc 'N) 20000))
                  (msg N (usec)) ) ) ) )
      (msg 'tells N) )
   (kill P 9)
   (bye) )
