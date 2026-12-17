.bank 112
sqrt_correct:
  ldi a, 117
  ldi b, copy_numx_s
  ldi c, sqr_ret1
  jmp do_call
sqr_ret1:
  ldi a, 120
  ldi b, sqrt_adjust_s
  ldi c, sqr_ret1b
  jmp do_call
sqr_ret1b:
  ldi a, 114
  ldi b, sqrt_build_n
  ldi c, sqr_ret2
  jmp do_call
sqr_ret2:
sqr_down:
  ldi a, 118
  ldi b, sqrt_check
  ldi c, sqr_ret3
  jmp do_call
sqr_ret3:
  ld a, data_value
  ldi b, 1
  cmp a, b
  jnz sqr_up
  ldi a, 119
  ldi b, sqrt_dec_s
  ldi c, sqr_ret4
  jmp do_call
sqr_ret4:
  jmp sqr_down
sqr_up:
  ld a, sqrt_s
  ldi b, 0x99
  cmp a, b
  jnz sqr_do_inc
  ld a, sqrt_s+1
  cmp a, b
  jnz sqr_do_inc
  ld a, sqrt_s+2
  cmp a, b
  jnz sqr_do_inc
  ld a, sqrt_s+3
  cmp a, b
  jnz sqr_do_inc
  jmp sqr_finish
sqr_do_inc:
  ldi a, 119
  ldi b, sqrt_inc_s
  ldi c, sqr_ret5
  jmp do_call
sqr_ret5:
  ldi a, 118
  ldi b, sqrt_check
  ldi c, sqr_ret6
  jmp do_call
sqr_ret6:
  ld a, data_value
  ldi b, 1
  cmp a, b
  jnz sqr_up
  ldi a, 119
  ldi b, sqrt_dec_s
  ldi c, sqr_ret7
  jmp do_call
sqr_ret7:
sqr_finish:
  ldi a, 118
  ldi b, sqrt_finish
  ldi c, sqr_ret8
  jmp do_call
sqr_ret8:
  jmp do_return
