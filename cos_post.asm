.bank 191
cos_post:
  ldi a, 0x20
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, cpost_ret1
  jmp do_call
cpost_ret1:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, cpost_ret2
  jmp do_call
cpost_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, cpost_ret3
  jmp do_call
cpost_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, cpost_ret4
  jmp do_call
cpost_ret4:
  ldi a, 37
  ldi b, mul_main
  ldi c, cpost_ret5
  jmp do_call
cpost_ret5:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, cpost_ret6
  jmp do_call
cpost_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, cpost_ret7
  jmp do_call
cpost_ret7:
  ldi a, 13
  ldi b, align
  ldi c, cpost_ret8
  jmp do_call
cpost_ret8:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, cpost_ret9
  jmp do_call
cpost_ret9:
  ldi a, 181
  ldi b, sqrt_raw
  ldi c, cpost_ret10
  jmp do_call
cpost_ret10:
  ldi a, 193
  ldi b, cos_post2
  ldi c, cpost_ret11
  jmp do_call
cpost_ret11:
  jmp do_return
