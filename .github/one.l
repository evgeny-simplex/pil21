(setq
   *CMD (cmd)
   *PWD (in '(pwd) (line T)) )
(load "@.github/keepgoing.l")
(load (pack "@test/" (opt) ".l"))
(msg 'DONE)
