# 06aug26 Software Lab. Alexander Burger

(symbols '(llvm))

(local) (openErr eofErr badInput badFd)

(de NIL openErr (Exe X)
   (err Exe X ($ "Open error") null) )

(local) (initInFile initOutFile closeInFile closeOutFile)

(de i8* initInFile ((i32 . Fd) (i8* . Nm) (i8* . Ptr))
   (let I (val $InFDs)
      (when (>= Fd I)
         (let P
            (set $InFiles
               (i8**
                  (alloc
                     (i8* (val $InFiles))
                     (* 8 (i64 (set $InFDs (+ Fd 1)))) ) ) )
            (loop
               (set (ofs P I) null)
               (? (== I Fd))
               (inc 'I) ) ) ) )
   (let In:
      (inFile
         (let P (ofs (val $InFiles) Fd)
            (if (val P)
               @
               (set P (alloc null (inFile T))) ) ) )
      (In: name Nm)
      (In: ptr Ptr)
      (In: fd Fd)
      (In: chr 0)
      (In: line (In: src 1))
      (In:) ) )

(de i8* initOutFile ((i32 . Fd))
   (let I (val $OutFDs)
      (when (>= Fd I)
         (let P
            (set $OutFiles
               (i8**
                  (alloc
                     (i8* (val $OutFiles))
                     (* 8 (i64 (set $OutFDs (+ Fd 1)))) ) ) )
            (loop
               (set (ofs P I) null)
               (? (== I Fd))
               (inc 'I) ) ) ) )
   (let Out:
      (outFile
         (let P (ofs (val $OutFiles) Fd)
            (if (val P)
               @
               (set P (alloc null (outFile T))) ) ) )
      (Out:) ) )

(local) currFd

(local) (getIn put1 putOut)

(local) (pushInFile pushOutFile pushErrFile pushCtlFile)

(de void pushInFile ((i8* . Io) (i8* . In))
   (let Io: (ioFrame Io)
      (Io: link (val $InFrames))
      (when (val $InFile)
         ((inFile @) chr (val $Chr)) )
      (set $Chr
         ((inFile (Io: file (set $InFile In))) chr) )
      (Io: fun (val (i8** $Get)))
      (set $InFrames (Io:)  $Get (fun (i32) _getStdin)) ) )

(de void pushOutFile ((i8* . Io) (i8* . Out))
   (let Io: (ioFrame Io)
      (Io: link (val $OutFrames))
      (Io: file (set $OutFile Out))
      (Io: fun (val (i8** $Put)))
      (set $OutFrames (Io:)  $Put (fun (void i8) _putStdout)) ) )

(local) (popInFiles popOutFiles)

(de void popInFiles ()
   (let Io: (ioFrame (val $InFrames))
      (when (Io: file)
         (let In: (inFile @)
            (when (ge0 (In: fd))
               (In: chr (val $Chr)) ) ) )
      (set (i8** $Get) (Io: fun))
      (setq Io: (ioFrame (set $InFrames (Io: link))))
      (set $Chr
         (if (Io: file)
            ((inFile (set $InFile @)) chr)
            ((ioxFrame (Io:)) chr) ) ) ) )

(de void popOutFiles ()
   (let Io: (ioFrame (val $OutFrames))
      (cond
         ((Io: file))
         (((ioxFrame (Io:)) chr)
            (put1 (Io:) @ 0) ) )
      (set (i8** $Put) (Io: fun))
      (setq Io: (ioFrame (set $OutFrames (Io: link))))
      (when (Io: file)
         (set $OutFile @) ) ) )

(local) (rdOpen wrOpen)

(de void rdOpen (Exe X (i8* . Io))
   (cond
      ((nil? X)
         (pushInFile Io (val (val $InFiles))) )  # Stdin
      ((num? X)
         (let N (i32 (int X))
            (pushInFile Io
               (cond
                  ((sign? X)
                     (let In (val $InFrames)
                        (loop
                           (unless (setq In ((ioFrame In) link))
                              (badFd Exe X) )
                           (? (=0 (dec 'N))) )
                        ((ioFrame In) file) ) )
                  ((>= N (val $InFDs))
                     (badFd Exe X) )
                  ((=0 (val (ofs (val $InFiles) N)))
                     (badFd Exe X) )
                  (T @) ) ) ) )
      ((sym? X)
         (let
            (Nm (xName X)
               S (pathString Nm (b8 (pathSize Nm)))
               P (pico~def "bitcast ([2 x i8*]* @$Files to i8**)" 'i8**) )
            (while (strcmp (val P) S)
               (unless (val (setq P (ofs P 2)))
                  (openErr Exe X) ) )
            (pushInFile Io (initInFile 3 (strdup S) (val 2 P))) ) ) ) )

(de void wrOpen (Exe X (i8* . Io))
   (cond
      ((nil? X)
         (pushOutFile Io (val 2 (val $OutFiles))) )  # Stdout
      ((num? X)
         (let N (i32 (int X))
            (pushOutFile Io
               (cond
                  ((sign? X)
                     (let Out (val $OutFrames)
                        (loop
                           (unless (setq Out ((ioFrame Out) link))
                              (badFd Exe X) )
                           (? (=0 (dec 'N))) )
                        ((ioFrame Out) file) ) )
                  ((>= N (val $OutFDs))
                     (badFd Exe X) )
                  ((=0 (val (ofs (val $OutFiles) N)))
                     (badFd Exe X) )
                  (T @) ) ) ) ) ) )

(local) (read0 getChar skipc comment skip)

(de i32 _getStdin ()
   (let In: (inFile (val $InFile))
      (set $Chr
         (cond
            ((lt0 (In: fd)) -1)  # EOF
            ((In: fd)  # Not stdin
               (let P (In: ptr)
                  (ifn (val P)
                     -1
                     (prog1
                        (i32 @)
                        (when (== @ (char "\n"))
                           (In: line (+ (In: line) 1)) )
                        (In: ptr (inc P)) ) ) ) )
            (T (getStdin)) ) ) ) )

(local) (uniChr testEsc anonymous rdAtom rdl rdList)

(local) (read1 noToken token)

(local) eol

(local) (pushInput pushOutput)

(de void _putStdout ((i8 . B))
   (let Out: (outFile (val $OutFile))
      (when (Out:)
         (if (== 1 (Out: fd))
            (putStdout (i32 B))
            (putStderr (i32 B)) ) ) ) )

(local) (newline space)

(local) (outWord outNum outOct outAo bufAo prExt)

(local) (outString prName prSym printName printSym)

(local) (print prin)

(local) (getParse parse)

(local) (putString begString tglString endString)

(local) (stdRead stdEval repl loadAll)

(de stdRead ((i8* . Prmt))
   (prog2
      (outString Prmt)
      (read1 (i32 0))
      (while (gt0 (val $Chr))
         (? (== (val $Chr) (char "\n"))
            (set $Chr 0) )
         (if (== (val $Chr) (char "#"))
            (comment)
            (? (> (val $Chr) (char " ")))
            (call $Get) ) ) ) )

(de stdEval (Exe)
   (let
      (At (save (val $At))
         At2 (save (val $At2))
         X (save (eval Exe)) )
      (outString ($ "-> "))
      (print X)
      (newline)
      (set $At3 At2  $At2 At  $At X) ) )

(de repl (Exe (i8* . Prmt) X)
   (if
      (and
         (symb? (save X))
         (== (firstByte X) (char "-")) )
      (evList (safe (parse (xName X) YES (hex "5D0A") 0)))  # '\n', ']', EOF
      (let
         (Lnk (val $NsLink)
            Tr1 (save (val $Transient))
            Tr2 (save (val 2 $Transient))
            Pr1 (save (val $PrivT))
            Pr2 (save (val 2 $PrivT))
            V (link (push -ZERO NIL)) )
         (save (val $Intern))
         (set $NsLink (val $Link))
         (when (nil? X)
            (set $Repl YES) )
         (rdOpen Exe X (b8+ (ioFrame T)))
         (set $PrivT (set 2 $PrivT $Nil))
         (set $Rule (set $Transient (set 2 $Transient $Nil)))
         (setq X $Nil)
         (ifn (== (val $InFile) (val (val $InFiles)))  # Stdin
            (until (nil? (read1 0))
               (setq X (eval (set V @))) )
            (outString ($ "REPL\n"))
            (until (nil? (stdRead Prmt))
               (let Y (set V @)
                  (setq X
                     (if (and Prmt (=0 (val $Chr)))
                        (stdEval Y)
                        (eval Y) ) ) ) )
            (outString ($ "CONT\n")) )
         (popInFiles)
         (set $Intern (val (val $NsLink)))
         (set 2 $PrivT Pr2)
         (set $PrivT Pr1)
         (set 2 $Transient Tr2)
         (set $Transient Tr1)
         (set $NsLink Lnk)
         X ) ) )

