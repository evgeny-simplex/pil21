# 09sep25 Software Lab. Alexander Burger

(symbols '(llvm))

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
            (strdup (bufString Nm (b8 (bufSize Nm)))) ) ) ) )
