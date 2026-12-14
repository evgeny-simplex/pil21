(setq
   *CMD (cmd)
   *PWD (in '(pwd) (line T)) )
(load "@.github/trace.l")
(load (pack "@test/" (opt) ".l"))
(out "+/tmp/trace.txt" (prinl "DONE"))
