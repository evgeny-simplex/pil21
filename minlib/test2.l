# 18jul26 Software Lab. Alexander Burger

(fonts "FreeSerif" "FreeSansB")

(form 2 3 18 21
   (1 2
      ((-1 +1 +1)
         "Text 1" NIL
         (new '(+Init +TextField) "Abc Def" 12)
         "Text 2" NIL
         (new '(+Init +Able +TextField) "Ghi Jkl"
            '(val> (: prv))
            12 )
         NIL NIL
         (new '(+Button) "Dialog"
            '(let? Res
               (form 2 3 17 10
                  (1 1
                     "Dialog"
                     ((-1 +1)
                        "Text 1" (new '(+Init +TextField) "Abc Def" 12)
                        "Text 2" (new '(+Init +TextField) "Ghi Jkl" 12)
                        (okButton
                           '(cons (val> (: prv prv)) (val> (: prv))) )
                        (cancelButton) ) ) )
               (set> (: prv prv) (car Res))
               (set> (: prv) (cdr Res)) ) )

         2 NIL NIL NIL

         "Number 1"
         (new '(+Checkbox))
         (new '(+Init +Chg +NumField) 3
            '((N)
               (set> (: nxt nxt nxt)
                  (+ N (val> (: nxt nxt))) ) )
            12 )

         "Number 2"
         (new '(+Checkbox))
         (new '(+Chg +NumField)
            '((N)
               (set> (: nxt) (+ N (val> (: prv prv)))) )
            6 )

         (new '(+Able +Button)
            '(val> (: prv nxt))
            "Inc"
            '(set> (: prv nxt)
               (inc (val> (: prv nxt))) ) )
         NIL
         (new '(+NumField) 12)

         2 NIL NIL NIL

         (okButton) ) ) )
