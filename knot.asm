.bank 164
knot:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, knot_ret1
  jmp do_call
knot_ret1:
  clr a
  st a, temp
  st a, temp+1
  ld a, numX+2
  not a
  ldi b, 0x0F
  and a, b
  ldi b, 0x80
  or a, b
  st a, temp+2
  ld a, numX+3
  not a
  st a, temp+3
  ld a, numX+4
  not a
  st a, temp+4
  ld a, numX+5
  not a
  st a, temp+5
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, knot_ret2
  jmp do_call
knot_ret2:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
