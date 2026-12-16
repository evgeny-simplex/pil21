(for F (argv)
   (let
      (Lines (in F (make (until (eof) (link (line T)))))
         Starts (in F (make (while (read) (link (cddr (file))))))
         Keys NIL )
      (unless (= Starts (uniq Starts))
         (quit "Forms share a line" F) )
      (while Starts
         (let (N (++ Starts)  Key (pack F ": " (get Lines N)))
            (accu 'Keys Key 1)
            (prinl Key
               (let C (cdr (assoc Key Keys))
                  (and (> C 1) (pack " [" C "]")) ) )
            (mapc prinl
               (head
                  (- (or (car Starts) (inc (length Lines))) N)
                  (nth Lines N) ) )
            (wr 0) ) ) ) )

(bye)
