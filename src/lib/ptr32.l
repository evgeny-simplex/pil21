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

(de unexpected (Msg Line)
   (out 2
      (prinl "base.ll: " Msg)
      (when Line
         (prinl *Line ": " Line) ) )
   (bye 1) )

(de entry (R Ptr Line)
   (cond
      ((and (pre? "ptrtoint (" (pack R)) (tail (chop " to i64)") R))
         (pack
            "  i32 ptrtoint ("
            (head -8 (nth R 11))
            " to i32)"
            (unless Ptr ", i32 0") ) )
      ((format (pack R)) (words @))
      (T (unexpected "table entry" Line)) ) )

(zero *Line)

(in NIL
   (let (Tab NIL  Cnt 0)
      (until (eof)
         (let (L (line)  S (pack L))
            (inc '*Line)
            (cond
               (Tab
                  (cond
                     ((pre? "]" S)
                        (unless (= Cnt Tab)
                           (unexpected "table size" S) )
                        (off Tab)
                        (prinl S) )
                     ((pre? "  i64 " S)
                        (inc 'Cnt)
                        (let C (and (= "," (last L)) ",")
                           (prinl
                              (entry (if C (head -1 (nth L 7)) (nth L 7)) NIL S)
                              C ) ) )
                     ((pre? "  ;" S) (prinl S))
                     (T (unexpected "table entry" S)) ) )
               ((and
                     (pre? "@" S)
                     (match '(@A "[" @N " " "x" " " "i" "6" "4" "]" " " "[") L) )
                  (setq Tab (format (pack @N))  Cnt 0)
                  (prinl @A "[" (* 2 Tab) " x i32] [") )
               (T (prinl S)) ) ) ) ) )
