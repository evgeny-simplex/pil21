# 27jul26 Software Lab. Alexander Burger

(symbols '(llvm))

(local) (pos neg divErr)

### Bignum byte access ###
(local) (symByte symChar byteNum byteSym charSym)

### Destructive primitives ###
(local) (zapZero twiceBig twice half tenfold)

### Non-destructive unsigned primitives ###
(local) (shlu shru andu oru xoru addu sub1 subu mulAddHiLo mulu div1 divu remu)

### Non-destructive signed primitives ###
(local) (incs decs adds subs)

### Comparisons ###
(local) (cmpu cmpNum)

### Formatting ###
(local) (symToNum fmtScl outScl fmtNum)

# (inc 'num) -> num
# (inc 'var ['num]) -> num
(de _Inc (Exe)
   (let X (cdr Exe)
      (cond
         ((nil? (eval (car X))) @)
         ((num? @) (incs @))
         (T
            (let Y (save (chkVar Exe @))  # Symbol or cell
               (when (and (sym? Y) (sym? (val (tail Y))))  # External
                  (dbTouch Exe Y) )
               (if (atom (shift X))
                  (set Y
                     (if (nil? (val Y))
                        ONE
                        (incs (needNum Exe @)) ) )
                  (let (D (save (eval (car X)))  N (val Y))
                     (if (nil? D)
                        D
                        (needNum Exe D)
                        (set Y
                           (if (nil? N) D (adds (needNum Exe N) D)) ) ) ) ) ) ) ) ) )

# (dec 'num) -> num
# (dec 'var ['num]) -> num
(de _Dec (Exe)
   (let X (cdr Exe)
      (cond
         ((nil? (eval (car X))) @)
         ((num? @) (decs @))
         (T
            (let Y (save (chkVar Exe @))  # Symbol or cell
               (when (and (sym? Y) (sym? (val (tail Y))))  # External
                  (dbTouch Exe Y) )
               (if (atom (shift X))
                  (set Y
                     (if (nil? (val Y))
                        -ONE
                        (decs (needNum Exe @)) ) )
                  (let (D (save (eval (car X)))  N (val Y))
                     (if (nil? D)
                        D
                        (needNum Exe D)
                        (set Y
                           (if (nil? N)
                              (- D)
                              (subs (needNum Exe N) D) ) ) ) ) ) ) ) ) ) )

### Random generator ###
(local) initSeed

