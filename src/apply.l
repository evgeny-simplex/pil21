# 09sep25 Software Lab. Alexander Burger

(symbols '(llvm))

# (maps 'fun 'sym ['lst ..]) -> any
(de _Maps (Exe)
   (let
      (X (cdr Exe)
         R $Nil
         E (push NIL $Nil ZERO (eval (++ X)) NIL)
         A (push NIL NIL) )
      (set E (link (ofs E 3) T))
      (let
         (P E
            Q A
            Sym (save (needSymb Exe (eval (car X))))
            V Sym )
         (set Q V)
         (loop
            (setq P
               (set 2 P (push NIL $Nil ZERO V NIL)) )
            (set P (link (ofs P 3)))
            (? (atom (shift X)))
            (setq
               Q (set 2 Q (push NIL NIL))
               V (save (eval (car X))) )
            (set Q V)
            (when (pair V)
               (setq V (car V)) ) )
         (when (sym? (setq V (val (tail Sym))))
            (dbFetch Exe Sym)
            (setq V (& (val (tail Sym)) -9)) )
         (set 4 (val 2 E)
            (if (pair V) (car V) V) )
         (set A V) )
      (when (pair (car A))
         (loop
            (setq R (evList E))
            (? (atom (set A (cdar A))))
            (let (P (val 2 E)  Q A)
               (set 4 P (car @))
               (while (pair (shift P))
                  (set 4 P
                     (cond
                        ((atom (car (shift Q))) @)
                        ((atom (set Q (cdr @))) @)
                        (T (car @)) ) ) ) ) ) )
      R ) )

(local) fish

# Readline
(local) tabComplete

(de i8* tabComplete ((i8* . Text))
   (cond
      ((nil? (val $Complete)) null)
      ((nil?
            (evExe $Complete
               (nond
                  (Text $Nil)
                  ((val Text) $T)
                  (NIL (mkStr Text)) )
               $Nil ) )
         null )
      (T
         (let Nm (name (val (tail (xSym @))))
            (gStrdup (bufString Nm (b8 (bufSize Nm)))) ) ) ) )
