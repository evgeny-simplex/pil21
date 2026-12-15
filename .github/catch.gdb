set pagination off
printf "SymTab %lx\n", (long)&SymTab
set $c = ((long*)&env)[4]
set $i = 0
while ($c != 0 && $i < 10)
  set $t = *(long*)($c+8)
  printf "frame %d at %lx link %lx tag %lx", $i, $c, *(long*)$c, $t
  if (($t & 15) == 0 && $t != 0)
    set $a = *(long*)$t
    printf " car %lx cdr %lx", $a, *(long*)($t+8)
    if (($a & 15) == 8)
      printf " car-tail %lx", *(long*)($a-8)
    end
  end
  printf "\n"
  set $c = *(long*)$c
  set $i = $i + 1
end
bt 12
