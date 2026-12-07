(symbols '(llvm))

(local) (giveup err getn rdOpen wrOpen serve)

(de NIL giveup (i8*))
(de NIL err (any any i8* i8*))
(de any getn (any any any))
(de void rdOpen (any any i8*))
(de void wrOpen (any any i8*))
(de NIL serve (i32 i8**))
