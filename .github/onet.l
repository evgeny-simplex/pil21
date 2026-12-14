(setq
   *CMD (cmd)
   *PWD (in '(pwd) (line T)) )
(call "sh" "-c" (pack "echo " (tmp "trace") " > /tmp/tracepath"))
(load "@.github/trace.l")
(load (pack "@test/" (opt) ".l"))
(out (pack "+" (tmp "trace")) (prinl "DONE"))
