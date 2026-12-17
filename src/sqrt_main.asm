.bank 101
sqrt_main:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, sqm_ret1
  jmp do_call
sqm_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz sqm_nonzero
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, sqm_ret_zero
  jmp do_call
sqm_ret_zero:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sqm_nonzero:
  ld a, numX
  test a
  jnz sqm_negative
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, sqm_ret_copy
  jmp do_call
sqm_ret_copy:
  ldi a, 107
  ldi b, sqrt_compute
  ldi c, sqm_ret_comp
  jmp do_call
sqm_ret_comp:
  jmp do_return
sqm_negative:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
