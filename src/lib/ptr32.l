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

(de operands (Lst)
   (let (D 0  A NIL  R NIL)
      (for C Lst
         (if (and (= C ",") (=0 D))
            (prog (push 'R (pack (clip (reverse A)))) (off A))
            (case C
               (("(" "[") (inc 'D))
               ((")" "]") (dec 'D)) )
            (push 'A C) ) )
      (reverse (cons (pack (clip (reverse A))) R)) ) )

(de cutAt (Pat Lst)
   (let P (seek '((X) (head Pat X)) Lst)
      (and P
         (cons
            (head (- (length Lst) (length P)) Lst)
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
      (X (cutAt (chop (car E)) L)
         Dcl (= "declare " (pack (head 8 L)))
         Ext (cadddr E)
         Call
         (pack "@" (caddr E) "("
            (glue ", "
               (mapcar
                  '((A F)
                     (cond
                        ((not F) A)
                        (Dcl "i32")
                        (T
                           (prinl "  %p32." (inc '*Tmp) " = trunc " A " to i32")
                           (pack "i32 %p32." *Tmp) ) ) )
                  (operands (head -1 (cdr X)))
                  (cddddr E) ) )
            ")" ) )
      (cond
         ((not Ext) (prinl (car X) Call))
         ((match '(@S "%" @R " " "=" @Z) (car X))
            (prinl "  %p32." (inc '*Tmp) " = call i32 " Call)
            (prinl "  %" @R " = " Ext " i32 %p32." *Tmp " to i64") )
         (T (prinl (head -4 (car X)) "i32 " Call)) ) ) )

(zero *Tmp)

(in NIL
   (let (Tab NIL  Ptr NIL  Cb NIL  Heap NIL)
      (until (eof)
         (let (L (line)  S (pack L))
            (cond
               (Tab
                  (cond
                     ((pre? "]" S)
                        (off Tab)
                        (prinl S) )
                     ((pre? "  i64 " S)
                        (let
                           (C (and (= "," (last L)) ",")
                              R (nth L 7) )
                           (and C (setq R (head -1 R)))
                           (prinl
                              (if (pre? "ptrtoint (" (pack R))
                                 (pack
                                    "  i32 ptrtoint ("
                                    (head (- (length R) 18) (nth R 11))
                                    " to i32)"
                                    (unless Ptr ", i32 0") )
                                 (words (format (pack R))) )
                              C ) ) )
                     (T (prinl S)) ) )
               ((and
                     (pre? "@" S)
                     (match '(@A "[" @N " " "x" " " "i" "6" "4" "]" " " "[") L) )
                  (on Tab)
                  (setq Ptr (pre? "@cbFuns " S))
                  (prinl @A "[" (* (if Ptr 1 2) (format (pack @N))) " x i32] [") )
               ((pre? "define i64 @_Cb" S)
                  (prinl (car (split L "(")) "(i32, i32, i32, i32, i32) align 8 {")
                  (prinl (line T))
                  (for I 5
                     (prinl "  %p32.a" (dec I) " = zext i32 %" (dec I) " to i64") )
                  (on Cb) )
               ((pre? "define void @heapAlloc(" S)
                  (on Heap)
                  (prinl S) )
               ((= "}" S)
                  (off Cb Heap)
                  (prinl S) )
               ((and Heap (cutAt (chop "@alloc(i8* null, ") L))
                  (let X @
                     (prinl (car X) "@p32.alloc16(" (cdr X)) ) )
               ((and Cb (cutAt (chop "@cbl(") L))
                  (let X @
                     (prinl
                        (car X)
                        "@cbl("
                        (glue ", "
                           (mapcar
                              '((A)
                                 (if (member A '("i64 %0" "i64 %1" "i64 %2" "i64 %3" "i64 %4"))
                                    (pack "i64 %p32.a" (last (chop A)))
                                    A ) )
                              (operands (head -1 (cdr X))) ) )
                        ")" ) ) )
               ((and
                     (or (pre? "declare " S) (sub? " call " S))
                     (find '((E) (sub? (car E) S)) *Libc) )
                  (libc L @) )
               (T (prinl S)) ) ) )
      (mapc prinl
         (quote
            "@p32.NoMem = private constant [10 x i8] c\"No memory\\00\""
            "declare i32 @posix_memalign(i8**, i32, i32)"
            "define i8* @p32.alloc16(i64 %n) {"
            "  %p = alloca i8*"
            "  %s = trunc i64 %n to i32"
            "  %r = call i32 @posix_memalign(i8** %p, i32 16, i32 %s)"
            "  %z = icmp eq i32 %r, 0"
            "  br i1 %z, label %ok, label %no"
            "no:"
            "  call void @giveup(i8* bitcast ([10 x i8]* @p32.NoMem to i8*))"
            "  unreachable"
            "ok:"
            "  %h = load i8*, i8** %p"
            "  ret i8* %h"
            "}" ) ) ) )
