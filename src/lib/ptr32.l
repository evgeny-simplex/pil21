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

(de args (Lst)
   (let (D 0  A NIL  R NIL)
      (for C Lst
         (if (and (= C ",") (=0 D))
            (prog (push 'R (pack (clip (reverse A)))) (off A))
            (case C
               (("(" "[") (inc 'D))
               ((")" "]") (dec 'D)) )
            (push 'A C) ) )
      (reverse (cons (pack (clip (reverse A))) R)) ) )

(de cut3 (Pat S)
   (let P (seek '((X) (head Pat X)) S)
      (and P
         (cons
            (head (- (length S) (length P)) S)
            (nth P (inc (length Pat))) ) ) ) )

(setq *Libc
   (mapcar
      '((L) (cons (pack "@" (car L) "(") L))
      (quote
         ("malloc" "malloc" NIL T)
         ("realloc" "realloc" NIL NIL T)
         ("getcwd" "getcwd" NIL NIL T)
         ("read" "read" "sext" NIL NIL T)
         ("write" "write" "sext" NIL NIL T)
         ("pread" "pread64" "sext" NIL NIL T)
         ("pwrite" "pwrite64" "sext" NIL NIL T)
         ("fread" "fread" NIL NIL T T)
         ("fwrite" "fwrite" NIL NIL T T)
         ("memcmp" "memcmp" NIL NIL NIL T)
         ("strlen" "strlen" "zext")
         ("poll" "poll" NIL NIL NIL T) ) ) )

(de libc (L E)
   (let
      (X (cut3 (chop (car E)) (chop L))
         Dcl (pre? "declare " L)
         Ext (cadddr E)
         Lst
         (mapcar
            '((A F)
               (cond
                  ((not F) A)
                  (Dcl "i32")
                  (T
                     (prinl "  %p32." (inc '*Tmp) " = trunc " A " to i32")
                     (pack "i32 %p32." *Tmp) ) ) )
            (args (head -1 (cdr X)))
            (cddddr E) )
         Call (pack "@" (caddr E) "(" (glue ", " Lst) ")") )
      (cond
         ((not Ext) (prinl (pack (car X)) Call))
         ((match '(@S "%" @R " " "=" @Z) (car X))
            (prinl "  %p32." (inc '*Tmp) " = call i32 " Call)
            (prinl "  %" (pack @R) " = " Ext " i32 %p32." *Tmp " to i64") )
         (T (prinl (pack (head -4 (car X))) "i32 " Call)) ) ) )

(zero *Tmp)

(in NIL
   (let (Tab NIL  Ptr NIL  Cb NIL  Heap NIL)
      (until (eof)
         (let L (line T)
            (cond
               (Tab
                  (cond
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
                              (cond
                                 ((not (pre? "ptrtoint (" (pack R)))
                                    (words (format (pack R))) )
                                 (Ptr
                                    (pack
                                       "  i32 ptrtoint ("
                                       (head (- (length R) 18) (nth R 11))
                                       " to i32)" ) )
                                 (T
                                    (pack
                                       "  i32 ptrtoint ("
                                       (head (- (length R) 18) (nth R 11))
                                       " to i32), i32 0" ) ) )
                              C ) ) )
                     (T (prinl L)) ) )
               ((and
                     (pre? "@" L)
                     (match '(@A "[" @N " " "x" " " "i" "6" "4" "]" " " "[") (chop L)) )
                  (on Tab)
                  (setq Ptr (pre? "@cbFuns " L))
                  (prinl (pack @A) "[" (* (if Ptr 1 2) (format (pack @N))) " x i32] [") )
               ((pre? "define i64 @_Cb" L)
                  (prinl (pack (car (split (chop L) "("))) "(i32, i32, i32, i32, i32) align 8 {")
                  (prinl (line T))
                  (for I 5
                     (prinl "  %p32.a" (dec I) " = zext i32 %" (dec I) " to i64") )
                  (on Cb) )
               ((pre? "define void @heapAlloc(" L)
                  (on Heap)
                  (prinl L) )
               ((= "}" L)
                  (off Cb Heap)
                  (prinl L) )
               ((and Heap (cut3 (chop "@alloc(i8* null, ") (chop L)))
                  (let X @
                     (prinl (pack (car X)) "@p32.alloc16(" (pack (cdr X))) ) )
               ((and Cb (cut3 (chop "@cbl(") (chop L)))
                  (let X @
                     (prinl
                        (pack (car X))
                        "@cbl("
                        (glue ", "
                           (mapcar
                              '((A)
                                 (if (member A '("i64 %0" "i64 %1" "i64 %2" "i64 %3" "i64 %4"))
                                    (pack "i64 %p32.a" (last (chop A)))
                                    A ) )
                              (args (head -1 (cdr X))) ) )
                        ")" ) ) )
               ((and
                     (or (pre? "declare " L) (sub? " call " L))
                     (find '((E) (sub? (car E) L)) *Libc) )
                  (libc L @) )
               (T (prinl L)) ) ) )
      (prinl "@p32.NoMem = private constant [10 x i8] c\"No memory\\00\"")
      (prinl "declare i32 @posix_memalign(i8**, i32, i32)")
      (prinl "define i8* @p32.alloc16(i64 %n) {")
      (prinl "  %p = alloca i8*")
      (prinl "  %s = trunc i64 %n to i32")
      (prinl "  %r = call i32 @posix_memalign(i8** %p, i32 16, i32 %s)")
      (prinl "  %z = icmp eq i32 %r, 0")
      (prinl "  br i1 %z, label %ok, label %no")
      (prinl "no:")
      (prinl "  call void @giveup(i8* bitcast ([10 x i8]* @p32.NoMem to i8*))")
      (prinl "  unreachable")
      (prinl "ok:")
      (prinl "  %h = load i8*, i8** %p")
      (prinl "  ret i8* %h")
      (prinl "}") ) )
