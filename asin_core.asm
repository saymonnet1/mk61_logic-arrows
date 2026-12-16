.bank 175
asin_core:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, asc_ret1
  jmp do_call
asc_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, asc_ret2
  jmp do_call
asc_ret2:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, asc_ret3
  jmp do_call
asc_ret3:
  ldi a, 37
  ldi b, mul_main
  ldi c, asc_ret4
  jmp do_call
asc_ret4:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, asc_ret5
  jmp do_call
asc_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, asc_ret6
  jmp do_call
asc_ret6:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, asc_ret7
  jmp do_call
asc_ret7:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, asc_ret8
  jmp do_call
asc_ret8:
  ldi a, 181
  ldi b, sqrt_raw
  ldi c, asc_ret9
  jmp do_call
asc_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, asc_ret10
  jmp do_call
asc_ret10:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, asc_ret11
  jmp do_call
asc_ret11:
  ldi a, 45
  ldi b, div_main
  ldi c, asc_ret12
  jmp do_call
asc_ret12:
  ldi a, 173
  ldi b, atan_eval
  ldi c, asc_ret13
  jmp do_call
asc_ret13:
  jmp do_return
