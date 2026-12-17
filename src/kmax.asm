.bank 105
kmax:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kmx_ret1
  jmp do_call
kmx_ret1:
  ldi a, 104
  ldi b, compare_xy
  ldi c, kmx_ret2
  jmp do_call
kmx_ret2:
  ld a, data_value
  ldi b, 0xFF
  cmp a, b
  jnz kmx_keep
  ldi a, numY
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kmx_ret3
  jmp do_call
kmx_ret3:
kmx_keep:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
