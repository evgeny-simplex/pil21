(symbols '(llvm))

(exclude
   $Signal iSignal sigChk sig sigTerm sighandler signals
   initReadline rlHide rlShow _History tabComplete
   fetchChar natBuf natErr natRetFloat natRetDouble natRetBuf ffi _Nat _Native _Struct
   _Byte
   main
   dbFetch dbTouch dbZap forkErr execErr )

(patch
   (_getStdin (T . @X) (T -1)) )
