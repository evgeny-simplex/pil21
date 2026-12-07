# 15jul26 Software Lab. Alexander Burger

(symbols '(pico))

# Files
(let Lst
   (quote
      ("lib.l" . "../lib.l")
      ("lib/debug.l" . "../lib/debug.l")
      ("lib/misc.l" . "../lib/misc.l")
      ("lib/gui.l" . "../lib/gui.l")
      ("test1.l" . "../test1.l")
      ("test2.l" . "../test2.l") )
   (prinl "\n; # Files")
   (prinl "@$Files = global [" (inc (* 2 (length Lst))) " x i8*] [")
   (for X Lst
      (prinl "  i8* " (llvm~$ (car X)) ",")
      (prinl "  i8* " (llvm~$ (in (cdr X) (till NIL T))) ",") )
   (prinl "  i8* null ]") )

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
      (prinl "@$" (++ L) " = global [" (+ 8 (length L)) " x i8] [")
      (prinl "   i8 0, i8 0, i8 0, i8 0, i8 0, i8 0, i8 0, i8 0,")  # "Loaded flag
      (space 3)
      (loop  # Font data
         (prin "i8 " (++ L))
         (NIL L)
         (prin ", ") )
      (prinl "\n], align 8") )
   (prinl "@$Fonts = global [" (inc (* 2 (length Lst))) " x i8*] [")
   (for L Lst
      (prinl "  i8* " (llvm~$ (car L)) ",")
      (prinl "  i8* bitcast ([" (+ 8 (length (cdr L))) " x i8]* @$" (car L) " to i8*),") )
   (prinl "  i8* null ]") )
