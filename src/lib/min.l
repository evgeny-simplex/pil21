(symbols '(llvm))

(exclude
   $Signal iSignal sigChk sig sigTerm sighandler signals
   initReadline rlHide rlShow _History tabComplete
   fetchChar natBuf natErr natRetFloat natRetDouble natRetBuf ffi _Nat _Native _Struct
   _Byte
   main
   brkLoad _Break _BreakIf _E )

(patch
   (_getStdin (T . @X) (T -1)) )

(include "fb.l" "lib/fonts.l"
   (NIL "org" _Org)
   (NIL "fonts" _Fonts)
   (NIL "font" _Font)
   (NIL "color" _Color)
   (NIL "render" _Render)
   (NIL "measure" _Measure)
   (NIL "dot" _Dot)
   (NIL "rect" _Rect)
   (NIL "clear" _Clear) )
