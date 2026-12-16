.bank 174
atan_big:
  ldi a, 0x10
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, ab_ret1
  jmp do_call
ab_ret1:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, ab_ret2
  jmp do_call
ab_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ab_ret3
  jmp do_call
ab_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, ab_ret4
  jmp do_call
ab_ret4:
  ld a, numX
  st a, ab_sign
  ldi a, t_halfpi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, ab_ret5
  jmp do_call
ab_ret5:
  ld a, ab_sign
  test a
  jz ab_ret6
  ld a, entry
  ldi b, 1
  xor a, b
  st a, entry
ab_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ab_ret7
  jmp do_call
ab_ret7:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, ab_ret8
  jmp do_call
ab_ret8:
  jmp do_return
ab_sign db 0
