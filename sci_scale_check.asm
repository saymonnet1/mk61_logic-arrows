.bank 133
sci_scale_check:
  ld a, numX+1
  ld b, data_value
  add a, b
  st a, numX+1
  test a
  js ssc_neg
  ldi b, 100
  cmp a, b
  jc ssc_ok
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
ssc_neg:
  ldi b, 0x9D
  cmp a, b
  jc ssc_zero
  jmp do_return
ssc_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
ssc_ok:
  jmp do_return
