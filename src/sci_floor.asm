.bank 132
sci_floor:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz sfl_nonzero
  clr a
  st a, data_value
  jmp do_return
sfl_nonzero:
  ld a, numX+1
  test a
  js sfl_neg_exp
  test a
  jz sfl_e0
  ldi b, 1
  cmp a, b
  jz sfl_e1
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  clr a
  st a, data_value
  jmp do_return
sfl_neg_exp:
  ldi b, 0
  ldi a, 1
  jmp sfl_apply
sfl_e0:
  ld a, numX+2
  mov b, a
  shr b
  shr b
  shr b
  shr b
  ld a, numX+2
  ldi c, 0x0F
  and a, c
  ld c, numX+3
  or a, c
  ld c, numX+4
  or a, c
  ld c, numX+5
  or a, c
  jmp sfl_apply
sfl_e1:
  ld a, numX+2
  mov b, a
  shr b
  shr b
  shr b
  shr b
  ldi c, 0x0F
  and a, c
  mov c, b
  shl c
  shl c
  shl c
  shl b
  add b, c
  add b, a
  ld a, numX+3
  ld c, numX+4
  or a, c
  ld c, numX+5
  or a, c
sfl_apply:
  ld c, numX
  test c
  jz sfl_positive
  test a
  jz sfl_neg_noinc
  inc b
sfl_neg_noinc:
  mov a, b
  neg a
  st a, data_value
  jmp do_return
sfl_positive:
  mov a, b
  st a, data_value
  jmp do_return
