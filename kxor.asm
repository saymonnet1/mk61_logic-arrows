.bank 163
kxor:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kxor_ret1
  jmp do_call
kxor_ret1:
  clr a
  st a, temp
  st a, temp+1
  ld a, numY+2
  ld b, numX+2
  xor a, b
  ldi b, 0x0F
  and a, b
  ldi b, 0x80
  or a, b
  st a, temp+2
  ld a, numY+3
  ld b, numX+3
  xor a, b
  st a, temp+3
  ld a, numY+4
  ld b, numX+4
  xor a, b
  st a, temp+4
  ld a, numY+5
  ld b, numX+5
  xor a, b
  st a, temp+5
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kxor_ret2
  jmp do_call
kxor_ret2:
  ldi a, 6
  ldi b, drop_stack
  ldi c, kxor_ret3
  jmp do_call
kxor_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
