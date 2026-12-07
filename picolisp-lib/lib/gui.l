# 19jul26 Software Lab. Alexander Burger

(symbols 'gui 'pico)

(local) (BLACK BLUE BROWN DKGREEN DKGREY GREY LTBLUE RED YELLOW WHITE alpha)

(def 'BLACK     (hex "FF000000"))
(def 'BLUE      (hex "FFFF0000"))
(def 'BROWN     (hex "FF2A2AA5"))
(def 'DKGREEN   (hex "FF006400"))
(def 'DKGREY    (hex "FFA9A9A9"))
(def 'GREY      (hex "FFBEBEBE"))
(def 'LTBLUE    (hex "FFE6D8AD"))
(def 'RED       (hex "FF0000FF"))
(def 'YELLOW    (hex "FF00FFFF"))
(def 'WHITE     (hex "FFFFFFFF"))

(de alpha (Percent Color)
   (|
      (>> -24 (*/ (>> 24 Color) Percent 100))
      (& Color (hex "00FFFFFF")) ) )

(local) (*StdSize *StdFont *StdColor *Background std)

(default
   *StdSize 24
   *StdFont "SB"
   *StdColor WHITE
   *Background 0 )

(de std (N)
   (*/ *StdSize N 100) )

(local) (*Top *PosX *PosY *Table *TabP *Vert *Pos1 *Col *CP *RP *Font
*Color *Chg able setStr textX dimRank font color form done)

(local) (
+gui
   +ctl
      +Font
      +Color
   +pos
      +label
         +Text
         +Button
      +field
         +TextField
            +numField
               +NumField
               +FixField
         +Checkbox
+Align +Able +Init +Chg
+Form )

### GUI classes
(class +gui)
# home able

(dm T ()
   (=: home *Top)
   (=: able T)
   (link This) )

(dm init> ())


(class +ctl +gui)

(dm hit> (X Y))


(class +Font +ctl)
# size font w h

(dm T (Size Font)
   (pico~font (=: size Size) (=: font Font))
   (measure "X" (:: w) (:: h))
   (super) )

(dm draw> ()
   (setq *Font This)
   (pico~font (: size) (: font)) )

(de font (Size Font)
   (setq *Font
      (new '(+Font)
         (or Size *StdSize)
         (or Font *StdFont) ) ) )


(class +Color +ctl)
# col

(dm T (Color)
   (pico~color (=: col Color) *Background)
   (super) )

(dm draw> ()
   (setq *Color This)
   (pico~color (: col) *Background) )

(de color (Color)
   (setq *Color (new '(+Color) (or Color *StdColor))) )


#  ················sx················
#  ·                                ·
#  ···········dx············        ·
#  ·                       ·        ·
#  v                       v        v
#  +-----------------------+--------+<··········
#  |                       |        |     ·    ·
#  |                       |        |     ·    ·
#  |                       |        |     ·    ·
#  |        +-----+        |        |     ·    ·
#  |<··mx··>| str |<··mx··>|        |     dy   ·
#  |        +-----+        |        |     ·    sy
#  |        ^     ^        |        |     ·    ·
#  |        ···w···        |        |     ·    ·
#  |                       |        |     ·    ·
#  +-----------------------+<·······|······    ·
#  |                                |          ·
#  +--------------------------------+<··········

(class +pos +gui)
# x y w h mx my dx dy sx sy cp rp tab vert down

(dm T (W H Mx My)
   (=: x *PosX)
   (=: y *PosY)
   (=: dx
      (+ (=: w W) (* 2 (=: mx Mx))) )
   (=: dy
      (+ (=: h H) (* 2 (=: my My))) )
   (=: sx
      (if (++ *TabP)
         (max (: dx) (abs (=: tab (* @ *StdSize))))
         (: dx) ) )
   (=: sy
      (max (: dy) (abs (=: vert (* *Vert *StdSize)))) )
   (off *Vert)
   (when *CP
      (set
         (=: cp *CP)
         (max (car *CP) (: sx)) ) )
   (when *RP
      (set
         (=: rp *RP)
         (max (car *RP) (: sy)) ) )
   (if *Table
      (cond
         (*TabP
            (shift '*CP)
            (inc '*PosX (: sx)) )
         (T
            (setq *TabP *Table  *PosX *Pos1  *CP *Col)
            (shift '*RP) ) )
      (inc '*PosY (: sy)) )
   (super) )

(dm dn> (X Y)
   (=: down T) )

(dm click> (X Y)
   (=: down) )

(dm move> (X1 Y1 X Y)
   (=: down (hit> This X Y)) )

(dm up> (X Y)
   (=: down) )

(dm hit> (X Y)
   (and
      (>= (: dx) (- X (: x)) 0)
      (>= (: dy) (- Y (: y)) 0)
      This ) )


(class +label +pos)
# str

(dm T (Mx My Str)
   (if Str
      (use (W H)
         (unless (measure (=: str Str) 'W 'H)
            (super W H Mx My) ) )
      (super 0 0 Mx My) ) )


(class +Text +label)

(dm T (Str)
   (super `(std 50) `(std 20) Str) )

(dm draw> ()
   (when (: str)
      (render
         (+ (: x)
            (if (lt0 (: tab))
               (: mx)
               (- (: dx) (: mx) (: w)) ) )
         (+ (: y)
            (if (lt0 (: vert))
               (- (: sy) (: my) (/ (: h) 4))
               (+ (: my) (*/ (: h) 3 4)) ) )
         (: str) ) ) )


(class +Button +label)
# act prv

(dm T (Lbl Act)
   (super `(std 100) `(std 40) Lbl)
   (=: act Act)
   (and
      (=: prv (: home last))
      (not (: prv btn))
      (=: prv btn This) ) )

(dm draw> ()
   (let F (able)
      (rect
         (+ (: x) `(std 10))
         (+ (: y) `(std 20))
         (- (: dx) `(std 20))
         (- (: dy) `(std 40))
         (/ (: dy) 4)
         (if (and F (: down)) LTBLUE BLUE) )
      (unless F
         (pico~color DKGREY *Background) )
      (render
         (+ (: x) (: mx))
         (+ (: y) (: my) (: h) `(std -20))
         (: str) )
      (unless F
         (pico~color *StdColor *Background) ) ) )

(dm click> (X Y)
   (super X Y)
   (and (able) (eval (: act))) )

(dm up> (X Y)
   (let F (: down)
      (super X Y)
      (and F (able) (eval (: act))) ) )


(class +field +pos)
# prv nxt btn

(dm T (W H Mx My)
   (super W H Mx My)
   (when (=: prv (: home last))
      (put @ 'nxt This) )
   (unless (: home first)
      (put (: home) 'first This) )
   (put (: home) 'last This) )

(dm chg> ())

(dm end> ()
   (set> This (val> This)) )


(class +TextField +field)
# cols lines font str dim align beg end

(dm T (DX #{DY}#)
   (super
      (* (=: cols DX) (; *Font w))
      (; (=: font *Font) h)
      `(std 10) `(std 10) ) )

(de setStr (Str)
   (let Old (: str)
      (=: dim
         (cons (0 . 0)
            (flip
               (maplist
                  '((L)
                     (prog1
                        (cons NIL (length L))
                        (measure (pack (reverse L)) @) ) )
                  (flip (chop (=: str Str))) ) ) ) )
      (or
         (= Old Str)
         (memq This *Chg)
         (let *Chg (cons This *Chg)
            (chg> This) ) ) ) )

(de textX ()
   (if (: align)
      (-
         (+ (: x) (: dx))
         (+
            (: mx) `(std 15)
            (or (car (last (: dim))) 0) ) )
      (+ (: x) (: mx) `(std 15)) ) )

(de dimRank (X)
   (if (: dim)
      (rank
         (max 0
            (- X (textX) (/ (: font w) -2)) )
         @ )
      (0 . 0) ) )

(dm set> (Str)
   (setStr Str) )

(dm val> ()
   (: str) )

(dm draw> ()
   (let F (able)
      (rect
         (: x)
         (: y)
         (: dx)
         (: dy)
         0 (if F WHITE DKGREY) )
      (rect
         (+ (: x) 3)
         (+ (: y) 3)
         (- (: dx) 6)
         (- (: dy) 6)
         0 BLACK )
      (unless F
         (pico~color DKGREY *Background) )
      (render
         (textX)
         (+ (: y) (: my) (: h) `(std -30))
         (: str) )
      (unless F
         (pico~color *StdColor *Background) )
      (when (== This (: home focus))
         (let (A (: beg 1) B (: end 1))
            (rect
               (+ (textX) A -3)
               (+ (: y) `(std 15))
               (- B A -3)
               (- (: dy) `(std 30))
               0
               (if (== A B)
                  YELLOW
                  `(alpha 50 YELLOW) ) ) ) ) ) )

(dm beg> (X1 X2)
   (=: home focus This)
   (=: beg (dimRank X1))
   (=: end (dimRank X2)) )

(dm click> (X Y)
   (super X Y)
   (when (able)
      (beg> This X X) ) )

(dm move> (X1 Y1 X Y)
   (when (able)
      (cond
         ((> X X1) (beg> This X1 X))
         ((> X1 X) (beg> This X X1)) ) ) )

(dm ok> (K) T)

(dm key> (K)
   (let L (chop (: str))
      (case K
         (("\b" "^?")
            (cond
               ((<> (: beg) (: end))
                  (setStr
                     (pack
                        (conc
                           (head (: beg -1) L)
                           (nth L (inc (: end -1))) ) ) )
                  (=: end (: beg)) )
               ((left> This)
                  (setStr
                     (pack
                        (conc
                           (cut (: beg -1) 'L)
                           (cdr L) ) ) ) ) ) )
         (("\n" "\r")
            (loop
               (T (: btn)
                  (with @
                     (and (able) (eval (: act))) ) )
               (NIL (this (: nxt))) ) )
         ("\e[D"  # LEFT
            (left> This) )
         ("\e[C"  # RIGHT
            (right> This) )
         (T
            (when (ok> This K)
               (cond
                  ((<> (: beg) (: end))
                     (setStr
                        (pack
                           (conc
                              (head (: beg -1) L)
                              (list K)
                              (nth L (inc (: end -1))) ) ) )
                     (=: end (: beg))
                     (right> This) )
                  ((> (: w)
                        (+
                           (: font w)
                           (car (last (: dim))) ) )
                     (setStr
                        (pack
                           (conc (cut (: beg -1) 'L) (list K) L) ) )
                     (right> This) ) ) ) ) ) ) )

(dm left> ()
   (cond
      ((<> (: beg) (: end))
         (=: end (: beg)) )
      ((prior (member (: beg) (: dim)) (: dim))
         (=: beg (=: end (car @))) ) ) )

(dm right> ()
   (cond
      ((<> (: beg) (: end))
         (=: beg (: end)) )
      ((cdr (member (: beg) (: dim)))
         (=: beg (=: end (car @))) ) ) )


(class +numField +Align +TextField)
# scl

(dm ok> (K)
   (sub? K "0123456789") )


(class +NumField +numField)

(dm ok> (K)
   (sub? K "+-0123456789") )

(dm set> (Num)
   (super (format Num)) )

(dm val> ()
   (format (super) NIL *Sep0 *Sep3) )


(class +FixField +numField)

(dm T (N . @)
   (=: scl N)
   (pass super) )

(dm ok> (K)
   (sub? K "+,-.0123456789") )


(class +Checkbox +field)
# flg

(dm T ()
   (super `(std 90) `(std 90) `(std 30) `(std 30)) )

(dm set> (Flg)
   (=: flg Flg) )

(dm val> ()
   (: flg) )

(dm draw> ()
   (let F (able)
      (and F
         (== This (: home focus))
         (rect
            (+ (: x) (: mx) -3)
            (+ (: y) (: my) -3)
            (- (: dx) (* 2 (: mx)) -6)
            (- (: dy) (* 2 (: my)) -6)
            0 `(alpha 50 YELLOW) ) )
      (rect
         (+ (: x) (: mx))
         (+ (: y) (: my))
         (- (: dx) (* 2 (: mx)))
         (- (: dy) (* 2 (: my)))
         0 (if F WHITE DKGREY) )
      (rect
         (+ (: x) (: mx) 3)
         (+ (: y) (: my) 3)
         (- (: dx) (* 2 (: mx)) 6)
         (- (: dy) (* 2 (: my)) 6)
         0 (if (and F (: flg)) BLUE BLACK) )
      (when (: flg)
         (pico~font (*/ *StdSize 6 10) "FreeSerif")  # Only Serif has "✓" (?)
         (unless F
            (pico~color DKGREY *Background) )
         (render
            (+ (: x) (: mx) `(std 25))
            (+ (: y) (: my) (: h) `(std -25))
            `(char 10003) #{ ✓ }# )
         (unless F
            (pico~color *StdColor *Background) )
         (with *Font
            (pico~font (: size) (: font)) ) ) ) )

(dm beg> (X1 X2)
   (=: home focus This) )

(dm click> (X Y)
   (super X Y)
   (when (able)
      (beg> This X X)
      (set> This (not (val> This))) ) )

(dm key> (K)
   (and
      (= " " K)
      (able)
      (set> This (not (val> This))) ) )


### Field prefixes
(class +Align)

(dm T @
   (=: align T)
   (pass extra) )


(class +Able)

(dm T (Exe . @)
   (pass extra)
   (when (: able)
      (=: able
         (cond
            ((=T (: able)) Exe)
            ((and (pair (: able)) (== 'and (car @)))
               (cons 'and Exe (cdr (: able))) )
            (T (list 'and Exe (: able))) ) ) ) )

(de able ()
   (when (or (: rid) (: home able))
      (eval (: able)) ) )


(class +Init)
# init

(dm T (Exe . @)
   (pass extra)
   (=: init Exe) )

(dm init> ()
   (set> This (eval (: init))) )


(class +Chg)
# chg

(dm T (Fun . @)
   (=: chg Fun)
   (pass extra) )

(dm chg> ()
   ((: chg) (val> This)) )


(class +Rid)
# rid

(dm T @
   (=: rid T)
   (pass extra) )


### Form
(private) (Prg Exe)

(class +Form)
# x y dx dy top able gui first last focus

(dm T (X Y DX DY)
   (=: x (* X *StdSize))
   (=: y (* Y *StdSize))
   (=: dx (* DX *StdSize))
   (=: dy (* DY *StdSize))
   (when (=: top *Top)
      (inc (:: x) (; *Top x))
      (inc (:: y) (; *Top x)) )
   (=: able T)
   (setq *Top This) )

(dm draw> ()
   (clear (: x) (: y) (: dx) (: dy))
   (rect (: x) (: y) (: dx) 3 0 *StdColor)
   (rect (+ (: x) (: dx) -3) (: y) 3 (: dy) 0 *StdColor)
   (rect (: x) (+ (: y) (: dy) -3) (: dx) 3 0 *StdColor)
   (rect (: x) (: y) 3 (: dy) 0 *StdColor)
   (for G (: gui)
      (if (atom G)
         (draw> G)
         (mapc 'draw> G) ) ) )

(dm key> (K)
   (cond
      ((= "\e" K) (done))
      ((= "\e[2~" K) (and *Dbg (load)))
      ((= "\t" K)
         (if (: focus)
            (let G @
               (end> G)
               (with G
                  (loop
                     (NIL
                        (if (: nxt)
                           (this @)
                           (while (: prv)
                              (this @) ) ) )
                     (T (== G This))
                     (T (able) (beg> This 0 9999)) ) ) )
            (with (: first)
               (loop
                  (T (able) (beg> This 0 9999))
                  (NIL (this (: nxt))) ) ) ) )
      ((: focus) (key> @ K)) ) )


(de form (X Y DX DY Prg)
   (when (; *Top focus)
      (end> @)
      (put *Top 'focus NIL) )
   (with (new '(+Form) X Y DX DY)
      (setq *PosX (: x)  *PosY (: y))
      (=: gui
         (make
            (font *StdSize *StdFont)
            (color *StdColor)
            (while Prg
               (let Exe (++ Prg)
                  (cond
                     ((num? Exe)
                        (if (num? (car Prg))
                           (setq
                              *PosX (+ (: x) (* Exe *StdSize))
                              *PosY (+ (: y) (* (++ Prg) *StdSize)) )
                           (setq *Vert Exe) ) )
                     ((sym? Exe)
                        (new '(+Text) (val Exe)) )
                     ((and (pair (car Exe)) (num? (car @)))
                        (let
                           (*Table (++ Exe)
                              *TabP *Table
                              *Pos1 *PosX
                              Len (length *Table)
                              *Col (need Len 0)
                              *CP *Col
                              Row (need (/ (+ (dec Len) (length Exe)) Len) 0)
                              *RP Row )
                           (let Lst
                              (link
                                 (make
                                    (while Exe
                                       (let Ex (++ Exe)
                                          (cond
                                             ((num? Ex)
                                                (setq *Vert Ex) )
                                             ((sym? Ex)
                                                (new '(+Text) (val Ex)) )
                                             (T (eval Ex)) ) ) ) ) )
                              (let DY 0
                                 (for R Row
                                    (let DX 0
                                       (for C *Col
                                          (with
                                             (loop
                                                (NIL Lst)
                                                (T (isa '+pos (++ Lst)) @) )
                                             (inc (:: x) DX)
                                             (inc 'DX (- C (: sx)))
                                             (inc (:: y) DY)
                                             (=: sx (max (: sx) C))
                                             (=: sy (max (: sy) R))
                                             (when (gt0 (: tab))
                                                (inc (:: x) (- (: sx) (: dx))) )
                                             (when (gt0 (: vert))
                                                (inc (:: y) (- (: sy) (: dy))) ) ) ) )
                                    (inc 'DY R) )
                                 (inc '*PosY DY) ) ) ) )
                     (T (eval Exe)) ) ) ) ) )
      (for G (: gui)
         (if (atom G)
            (init> G)
            (mapc 'init> G) ) )
      (prog1
         (catch 'done
            (loop  # Events
               (eval (yield)) ) )
         (setq *Top (: top)) ) ) )

(de done (Arg)
   (throw 'done Arg) )


### Componets
(local) (okButton cancelButton)

(de okButton (Exe)
   (new '(+Button) "OK" (list 'done Exe)) )

(de cancelButton ()
   (new '(+Button) ,"Cancel" '(done)) )


### Events
(local) (*Down *X1 *Y1 fbDraw fbKey fbDn fbClick fbMove fbUp)

(de fbDraw ()
   (with *Top
      (recur (This)
         (and (: top) (recurse @))
         (draw> This) ) ) )

(de fbKey (K)
   (when *Top
      (yield (list 'key> '*Top K) 'gui) ) )

(de fbDn (X Y)
   (let G
      (pick
         '((G)
            (if (atom G)
               (hit> G X Y)
               (pick '((H) (hit> H X Y)) G) ) )
         (; *Top gui) )
      (let? F (; *Top focus)
         (unless (== F G)
            (end> F)
            (put *Top 'focus NIL) ) )
      (when G
         (dn> (setq *Down G)
            (setq *X1 X)
            (setq *Y1 Y) ) ) ) )

(de fbClick (X Y)
   (with *Down
      (off *Down *X1 *Y1)
      (yield (list 'click> (lit This) X Y) 'gui) ) )

(de fbMove (X Y)
   (with *Down
      (yield
         (list 'move> (lit This) *X1 *Y1 X Y)
         'gui ) ) )

(de fbUp (X Y)
   (with *Down
      (off *Down *X1 *Y1)
      (yield (list 'up> (lit This) X Y) 'gui) ) )
