.bank 183
trig_reduce2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tr2_ret1
  jmp do_call
tr2_ret1:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, tr2_ret2
  jmp do_call
tr2_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, tr2_ret3
  jmp do_call
tr2_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tr2_ret4
  jmp do_call
tr2_ret4:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, tr2_ret5
  jmp do_call
tr2_ret5:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, tr2_ret6
  jmp do_call
tr2_ret6:
  ld a, numX
  st a, const_ptr
  ldi a, 184
  ldi b, trig_reduce3
  ldi c, tr2_ret7
  jmp do_call
tr2_ret7:
  jmp do_return
