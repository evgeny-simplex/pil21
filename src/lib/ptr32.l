(de word32 (N)
   (if (> N 2147483647)
      (- N 4294967296)
      N ) )

(de words (N)
   (when (lt0 N)
      (inc 'N 18446744073709551616) )
   (pack
      "  i32 " (word32 (& N 4294967295))
      ", i32 " (word32 (>> 32 N)) ) )

(in NIL
   (let Tab NIL
      (until (eof)
         (let L (line T)
            (cond
               ((not Tab)
                  (if
                     (and
                        (pre? "@" L)
                        (match '(@A "[" @N " " "x" " " "i" "6" "4" "]" " " "[") (chop L)) )
                     (prog
                        (on Tab)
                        (prinl (pack @A) "[" (* 2 (format (pack @N))) " x i32] [") )
                     (prinl L) ) )
               ((pre? "]" L)
                  (off Tab)
                  (prinl L) )
               ((pre? "  i64 " L)
                  (let
                     (S (chop L)
                        C (and (= "," (last S)) ",")
                        R (nth S 7) )
                     (and C (setq R (head -1 R)))
                     (prinl
                        (if (pre? "ptrtoint (" (pack R))
                           (pack
                              "  i32 ptrtoint ("
                              (head (- (length R) 18) (nth R 11))
                              " to i32), i32 0" )
                           (words (format (pack R))) )
                        C ) ) )
               (T (prinl L)) ) ) ) ) )
