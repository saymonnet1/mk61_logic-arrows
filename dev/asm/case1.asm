.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 0
  st a, entry
  ldi a, 1
  st a, entry+1
  ldi a, 80
  st a, entry+2
  ldi a, 0
  st a, entry+3
  ldi a, 0
  st a, entry+4
  ldi a, 0
  st a, entry+5
  ldi a, 0
  st a, temp
  ldi a, 1
  st a, temp+1
  ldi a, 37
  st a, temp+2
  ldi a, 0
  st a, temp+3
  ldi a, 0
  st a, temp+4
  ldi a, 0
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, ret1
  jmp do_call
ret1:
  ldi a, 3
  ldi b, print_result
  ldi c, ret2
  jmp do_call
ret2:
  hlt
