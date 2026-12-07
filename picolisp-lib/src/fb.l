# 15jul26 Software Lab. Alexander Burger

(symbols '(llvm))

(de T void org (i32 i32))
(de T i8* ssfnLoad (i8*))
(de T i8* ssfnFont (i32 i8*))
(de T void ssfnColor (i32 i32))
(de T i8* ssfnRender (i32 i32 i8*))
(de T i8* ssfnMeasure (i8* i32* i32* i32* i32*))
(de T void dot (i32 i32 i32))
(de T void rect (i32 i32 i32 i32 i32 i32))
(de T void clear (i32 i32 i32 i32))

# (org 'x 'y) -> T
(de _Org (Exe)
   (let X (cdr Exe)
      (org
         (i32 (evCnt Exe X))
         (i32 (evCnt Exe (cdr X))) )
      $T ) )

### Scalable Screen Font ###
# (fonts 'name ..) -> str
(de _Fonts (Exe)
   (let X Exe
      (loop
         (? (atom (shift X)) $Nil)
         (let
            (Nm (xName (evSym X))
               S (bufString Nm (b8 (bufSize Nm)))
               P (pico~def "bitcast ([2 x i8*]* @$Fonts to i8**)" 'i8**) )
            (?
               (not
                  (nil?
                     (loop
                        (? (=0 (strcmp (val P) S))
                           (let Q (val 2 P)
                              (if (val Q)
                                 $Nil
                                 (set Q 1)
                                 (mkStr (ssfnLoad (ofs Q 8))) ) ) )
                        (? (=0 (val (setq P (ofs P 2))))
                           (mkStr ($ "Font not found")) ) ) ) )
               @ ) ) ) ) )

# (font 'size 'fmt) -> str
(de _Font (Exe)
   (let
      (X (cdr Exe)
         Siz (i32 (evCnt Exe X))
         Nm (xName (evSym (cdr X))) )
      (mkStr (ssfnFont Siz (bufString Nm (b8 (bufSize Nm))))) ) )

# (color 'fg 'bg) -> T
(de _Color (Exe)
   (ssfnColor
      (i32 (evCnt Exe (cdr Exe)))
      (i32 (evCnt Exe (cddr Exe))) )
   $T )

# (render 'x 'y 'str) -> str
(de _Render (Exe)
   (let X (cdr Exe)
      (mkStr
         (ssfnRender
            (i32 (evCnt Exe X))
            (i32 (evCnt Exe (shift X)))
            (let Nm (xName (evSym (shift X)))
               (bufString Nm (b8 (bufSize Nm))) ) ) ) ) )

# (measure 'str 'varW 'varH 'varLeft 'varTop) -> str
(de _Measure (Exe)
   (let
      (X (cdr Exe)
         Nm (xName (evSym X))
         A (b32 4) )
      (if
         (ssfnMeasure
            (bufString Nm (b8 (bufSize Nm)))
            A
            (ofs A 1)
            (ofs A 2)
            (ofs A 3) )
         (mkStr @)
         (unless (nil? (eval (car (shift X))))
            (set (needChkVar Exe @) (cnt (i64 (val A)))) )
         (unless (nil? (eval (car (shift X))))
            (set (needChkVar Exe @) (cnt (i64 (val 2 A)))) )
         (unless (nil? (eval (car (shift X))))
            (set (needChkVar Exe @) (cnt (i64 (val 3 A)))) )
         (unless (nil? (eval (cadr X)))
            (set (needChkVar Exe @) (cnt (i64 (val 3 A)))) )
         $Nil ) ) )

### Drawing ###
# (dot 'x 'y 'col) -> T
(de _Dot (Exe)
   (let X (cdr Exe)
      (dot
         (i32 (evCnt Exe X))            # X
         (i32 (evCnt Exe (shift X)))    # Y
         (i32 (evCnt Exe (shift X))) )  # Col
      $T ) )

# (rect 'x 'y 'dx 'dy 'r 'col) -> T
(de _Rect (Exe)
   (let X (cdr Exe)
      (rect
         (i32 (evCnt Exe X))            # X
         (i32 (evCnt Exe (shift X)))    # Y
         (i32 (evCnt Exe (shift X)))    # DX
         (i32 (evCnt Exe (shift X)))    # DY
         (i32 (evCnt Exe (shift X)))    # R
         (i32 (evCnt Exe (shift X))) )  # Col
      $T ) )

# (clear 'x 'y 'dx 'dy) -> T
(de _Clear (Exe)
   (let X (cdr Exe)
      (clear
         (i32 (evCnt Exe X))            # X
         (i32 (evCnt Exe (shift X)))    # Y
         (i32 (evCnt Exe (shift X)))    # DX
         (i32 (evCnt Exe (shift X))) )  # DY
      $T ) )
