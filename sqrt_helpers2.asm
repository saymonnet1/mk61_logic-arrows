.bank 118
sqrt_check:
  ldi a, 115
  ldi b, sqrt_square
  ldi c, sh2_ret1
  jmp do_call
sh2_ret1:
  ldi a, 116
  ldi b, sqrt_compare
  ldi c, sh2_ret2
  jmp do_call
sh2_ret2:
  jmp do_return
sqrt_finish:
  ldi a, 117
  ldi b, copy_s_numx
  ldi c, sh2_ret3
  jmp do_call
sh2_ret3:
  clr a
  st a, numX
  ld a, numX1+1
  ldi b, 1
  and a, b
  jnz sh2_odd
  ld a, numX1+1
  sar a
  st a, numX+1
  jmp do_return
sh2_odd:
  ld a, numX1+1
  dec a
  sar a
  st a, numX+1
  jmp do_return
