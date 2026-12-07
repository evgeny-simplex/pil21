(symbols '(pico))

# Fonts
(let Lst
   (quote
      ("FreeSans" . "../fb/FreeSans.sfn")
      ("FreeSansB" . "../fb/FreeSansB.sfn")
      ("FreeSansI" . "../fb/FreeSansI.sfn")
      ("FreeSerif" . "../fb/FreeSerif.sfn")
      ("FreeSerifB" . "../fb/FreeSerifB.sfn")
      ("FreeSerifI" . "../fb/FreeSerifI.sfn") )
   (prinl "\n; # Fonts")
   (setq Lst
      (mapcar
         '((X)
            (cons
               (car X)
               (in (cdr X)
                  (make (while (rd 1) (link @))) ) ) )
         Lst ) )
   (for L Lst
      (prinl "@$" (++ L) " = global [" (inc (length L)) " x i8] [")
      (prinl "   i8 0,")  # "Loaded flag
      (space 3)
      (loop  # Font data
         (prin "i8 " (++ L))
         (NIL L)
         (prin ", ") )
      (prinl "\n]") )
   (prinl "@$Fonts = global [" (inc (* 2 (length Lst))) " x i8*] [")
   (for L Lst
      (prinl "  i8* " (llvm~$ (car L)) ",")
      (prinl "  i8* bitcast ([" (length (cdr L)) " x i8]* @$" (car L) " to i8*),") )
   (prinl "  i8* null ]") )
