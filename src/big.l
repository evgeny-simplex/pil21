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

### Random generator ###
(local) initSeed
