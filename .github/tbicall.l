(let A (native "@" "dlsym" 'P 0 "abs")
   (println 'tagcall (native "@" (| A (>> -56 (hex "B4"))) 'I -5)) )
(bye)
