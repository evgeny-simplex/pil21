(symbols '(llvm))

(de void dbFetch (Exe Sym) (ret))
(de void dbTouch (Exe Sym) (ret))
(de void dbZap (Sym) (ret))
(de i1 isLife (Sym) YES)
(de newId (Exe (i32 . N)) (err Exe 0 ($ "Bad DB file") null))
(de i1 sharedLib (Sym) NO)
(de void setCooked () (ret))
