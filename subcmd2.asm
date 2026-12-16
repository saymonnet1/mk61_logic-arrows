.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 0
  st a, numX
  ldi a, 1
  st a, numX+1
  ldi a, 80
  st a, numX+2
  ldi a, 0
  st a, numX+3
  ldi a, 0
  st a, numX+4
  ldi a, 0
  st a, numX+5
  ldi a, 0
  st a, numY
  ldi a, 1
  st a, numY+1
  ldi a, 37
  st a, numY+2
  ldi a, 0
  st a, numY+3
  ldi a, 0
  st a, numY+4
  ldi a, 0
  st a, numY+5
  ldi a, 0
  st a, numZ
  ldi a, 1
  st a, numZ+1
  ldi a, 119
  st a, numZ+2
  ldi a, 0
  st a, numZ+3
  ldi a, 0
  st a, numZ+4
  ldi a, 0
  st a, numZ+5
  ldi a, 0
  st a, numT
  ldi a, 1
  st a, numT+1
  ldi a, 136
  st a, numT+2
  ldi a, 0
  st a, numT+3
  ldi a, 0
  st a, numT+4
  ldi a, 0
  st a, numT+5
  ldi a, 12
  ldi b, cmd_sub
  ldi c, ret1
  jmp do_call
ret1:
  ldi a, 3
  ldi b, print_result
  ldi c, ret2
  jmp do_call
ret2:
  hlt
