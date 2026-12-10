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

(de decl (S)
   (let
      (R (cutAt (chop " @") (nth (chop S) 9))
         N (cutAt (chop "(") (cdr R)) )
      (list
         (pack (car R))
         (pack (car N))
         (mapcar '((P) (pack (clip P))) (split (head -1 (cdr N)) ",")) ) ) )

(de idChar (C)
   (or
      (>= "z" C "a")
      (>= "Z" C "A")
      (>= "9" C "0")
      (member C '("_" "." "$")) ) )

(de refers (Nm L)
   (let N (chop Nm)
      (seek
         '((X)
            (and
               (head N X)
               (not (idChar (car (nth X (inc (length N)))))) ) )
         L ) ) )

(de params? (L)
   (seek
      '((X)
         (and
            (= "%" (car X))
            (member (cadr X) '("0" "1" "2" "3" "4"))
            (not (>= "9" (caddr X) "0")) ) )
      L ) )

(setq *CbArgs (chop ", i64 %0, i64 %1, i64 %2, i64 %3, i64 %4)"))

(setq *Libc
   (mapcar
      '((E) (cons (pack "@" (cadr (decl (car E)))) E))
      (quote
         ("declare i8* @malloc(i64)" "declare i8* @malloc(i32)")
         ("declare i8* @realloc(i8*, i64)" "declare i8* @realloc(i8*, i32)")
         ("declare i8* @getcwd(i8*, i64)" "declare i8* @getcwd(i8*, i32)")
         ("declare i64 @read(i32, i8*, i64)" "declare i32 @read(i32, i8*, i32)" "sext")
         ("declare i64 @write(i32, i8*, i64)" "declare i32 @write(i32, i8*, i32)" "sext")
         ("declare i64 @pread(i32, i8*, i64, i64)" "declare i32 @pread64(i32, i8*, i32, i64)" "sext")
         ("declare i64 @pwrite(i32, i8*, i64, i64)" "declare i32 @pwrite64(i32, i8*, i32, i64)" "sext")
         ("declare i32 @fread(i8*, i64, i64, i8*)" "declare i32 @fread(i8*, i32, i32, i8*)")
         ("declare i32 @fwrite(i8*, i64, i64, i8*)" "declare i32 @fwrite(i8*, i32, i32, i8*)")
         ("declare i32 @memcmp(i8*, i8*, i64)" "declare i32 @memcmp(i8*, i8*, i32)")
         ("declare i64 @strlen(i8*)" "declare i32 @strlen(i8*)" "zext")
         ("declare i32 @poll(i64*, i32, i64)" "declare i32 @poll(i64*, i32, i32)") ) ) )

(de libc (E L S)
   (if (pre? "declare " S)
      (prog
         (unless (= S (cadr E))
            (unexpected "declaration" S) )
         (when (member (car E) *Declared)
            (unexpected "second declaration" S) )
         (push '*Declared (car E))
         (prinl (caddr E)) )
      (let
         (O (decl (cadr E))
            N (decl (caddr E))
            X (cutAt (chop (pack (car E) "(")) L)
            V
            (cond
               ((not (and X (= ")" (last L))))
                  (unexpected "call" S) )
               ((= (pack (car X)) (pack "  call " (car O) " ")) NIL)
               ((and
                     (match (append (chop "  %") '(@V) (chop (pack " = call " (car O) " "))) (car X))
                     @V
                     (not (member " " @V)) )
                  (pack @V) )
               (T (unexpected "call" S)) )
            A (operands (head -1 (cdr X))) )
         (unless
            (and
               (= (length A) (length (caddr O)))
               (fully '((Arg Typ) (pre? (pack Typ " ") Arg)) A (caddr O)) )
            (unexpected "call arguments" S) )
         (let C
            (pack "@" (cadr N) "("
               (glue ", "
                  (mapcar
                     '((Arg Old New)
                        (if (= Old New)
                           Arg
                           (prinl "  %p32." (inc '*Tmp) " = trunc " Arg " to " New)
                           (pack New " %p32." *Tmp) ) )
                     A
                     (caddr O)
                     (caddr N) ) )
               ")" )
            (cond
               ((= (car O) (car N)) (prinl (car X) C))
               (V
                  (prinl "  %p32." (inc '*Tmp) " = call " (car N) " " C)
                  (prinl "  %" V " = " (cadddr E) " " (car N) " %p32." *Tmp " to " (car O)) )
               (T (prinl "  call " (car N) " " C)) ) ) ) ) )

(zero *Line *Tmp)
(off *Declared)

(in NIL
   (let (Tab NIL  Cnt 0  Ptr NIL  CbN NIL  Cb NIL  Cbs 0  Heap NIL  Alloc 0  Giveup NIL)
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
                              (entry (if C (head -1 (nth L 7)) (nth L 7)) Ptr S)
                              C ) ) )
                     ((pre? "  ;" S) (prinl S))
                     (T (unexpected "table entry" S)) ) )
               ((and
                     (pre? "@" S)
                     (match '(@A "[" @N " " "x" " " "i" "6" "4" "]" " " "[") L) )
                  (setq Tab (format (pack @N))  Cnt 0  Ptr (pre? "@cbFuns " S))
                  (and Ptr (setq CbN Tab))
                  (prinl @A "[" (* (if Ptr 1 2) Tab) " x i32] [") )
               ((== 'label Cb)
                  (unless (= ":" (last L))
                     (unexpected "callback label" S) )
                  (prinl S)
                  (for I 5
                     (prinl "  %p32.a" (dec I) " = zext i32 %" (dec I) " to i64") )
                  (zero Cb) )
               ((pre? "define i64 @_Cb" S)
                  (let X (cutAt '("(") L)
                     (unless (= "i64, i64, i64, i64, i64) align 8 {" (pack (cdr X)))
                        (unexpected "callback definition" S) )
                     (inc 'Cbs)
                     (setq Cb 'label)
                     (prinl (car X) "(i32, i32, i32, i32, i32) align 8 {") ) )
               ((and (num? Cb) (params? L))
                  (let X (cutAt (chop "call i64 @cbl(") L)
                     (unless (and X (tail *CbArgs (cdr X)))
                        (unexpected "callback argument use" S) )
                     (inc 'Cb)
                     (prinl
                        (car X)
                        "call i64 @cbl("
                        (head (- (length (cdr X)) (length *CbArgs)) (cdr X))
                        ", i64 %p32.a0, i64 %p32.a1, i64 %p32.a2, i64 %p32.a3, i64 %p32.a4)" ) ) )
               ((= S "define void @heapAlloc() align 8 {")
                  (on Heap)
                  (prinl S) )
               ((= S "define void @giveup(i8*) align 8 {")
                  (on Giveup)
                  (prinl S) )
               ((= "}" S)
                  (and (num? Cb) (<> 1 Cb)
                     (unexpected "callback without one cbl call" S) )
                  (off Heap Cb)
                  (prinl S) )
               ((and Heap (sub? "@alloc(" S))
                  (let X (cutAt (chop "call i8* @alloc(i8* null, i64 ") L)
                     (unless
                        (and
                           X
                           (pre? "  %" (pack (car X)))
                           (num? (format (pack (head -1 (cdr X)))))
                           (= ")" (last L)) )
                        (unexpected "heap allocation" S) )
                     (inc 'Alloc)
                     (prinl (car X) "call i8* @p32.alloc16(i64 " (cdr X)) ) )
               ((and
                     (<> ";" (car (clip L)))
                     (find '((E) (and (sub? (car E) S) (refers (car E) L))) *Libc) )
                  (libc @ L S) )
               (T (prinl S)) ) ) )
      (for E *Libc
         (unless (member (car E) *Declared)
            (unexpected (pack "missing " (cadr E))) ) )
      (unless (= 1 Alloc)
         (unexpected "heapAlloc without one alloc call") )
      (unless Giveup
         (unexpected "missing define void @giveup(i8*)") )
      (unless (= Cbs CbN)
         (unexpected "callback definitions differ from cbFuns") ) )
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
         "}" ) ) )
