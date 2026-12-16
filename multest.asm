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
  ldi a, 0x12
  st a, numX+2
  clr a
  st a, numX+3
  st a, numX+4
  st a, numX+5
  ldi a, 0
  st a, numY
  ldi a, 1
  st a, numY+1
  ldi a, 0x34
  st a, numY+2
  clr a
  st a, numY+3
  st a, numY+4
  st a, numY+5
  ldi a, 42
  ldi b, cmd_mul
  ldi c, ret1
  jmp do_call
ret1:
  ldi a, 3
  ldi b, print_result
  ldi c, ret2
  jmp do_call
ret2:
  hlt
