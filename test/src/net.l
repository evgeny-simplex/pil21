# 06oct20 Software Lab. Alexander Burger

### port listen connect ###
(test '(a b c)
   (let P (port 0 "ListenPort")
      (unless (fork)
         (close P)
         (until (connect "localhost" "ListenPort")
            (wait 80) )
         (out @ (pr '(a b c)))
         (bye) )
      (prog1
         (in (listen P) (rd))
         (close P) ) ) )


### udp ###
(test '(a b c)
   (let P (port T 0 "UdpPort")
      (if (fork)
         (udp P)
         (close P)
         (wait 400)
         (udp "localhost" "UdpPort" '(a b c))
         (bye) ) ) )
(test -1 (%@ "recv" (if (= 8 long) 'N 'I) -1 1 1 0))
(test NIL
   (use L
      (%@ "socketpair" 'I 1 2 0 '(L (8 I . 2)))
      (prog1
         (buf B 1
            (byte B 1)
            (%@ "write" 'I (cadr L) B 1)
            (udp (car L)) )
         (close (car L))
         (close (cadr L)) ) ) )
