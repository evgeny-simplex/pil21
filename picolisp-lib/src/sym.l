# 09jul26 Software Lab. Alexander Burger

(symbols '(llvm))

(local) (bufSize pathSize bufString pathString)

(local) (mkChar mkStr firstByte firstChar isBlank)

# Build external symbol name
(local) extNm

(local) (objFile objId packAO packOct packExtNm pack chopExtNm)

### Interning ###
(local) (cmpLong isIntern isLstIntern findSym)

(local) (intern1 intern2 internRight internLeft)

(local) (intern requestSym extern delNode unintern)

### Namespaces ###
(local) consTree

### Matching ###
(local) (preStr subStr)

(local) (idxPut idxGet idxDel)

### Property access ###
(local) (put putn get getn prop)

(local) wipe

(local) meta
