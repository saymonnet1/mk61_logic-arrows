.bank 193
cos_post2:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, cpost2_ret1
  jmp do_call
cpost2_ret1:
  clr a
  st a, entry
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, cpost2_ret2
  jmp do_call
cpost2_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, cpost2_ret3
  jmp do_call
cpost2_ret3:
  ld a, const_ptr
  ldi b, 1
  and a, b
  test a
  jz cpost2_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
cpost2_done:
  jmp do_return
