.bank 125
gl_make_dy:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, gdv_ret1
  jmp do_call
gdv_ret1:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, gdv_ret2
  jmp do_call
gdv_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, gdv_ret3
  jmp do_call
gdv_ret3:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, gdv_ret4
  jmp do_call
gdv_ret4:
  jmp do_return
gl_make_y0:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, gdv_ret5
  jmp do_call
gdv_ret5:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, gdv_ret6
  jmp do_call
gdv_ret6:
  ldi a, 45
  ldi b, div_main
  ldi c, gdv_ret7
  jmp do_call
gdv_ret7:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, gdv_ret8
  jmp do_call
gdv_ret8:
  jmp do_return
