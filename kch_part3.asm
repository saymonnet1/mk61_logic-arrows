.bank 155
kch_part3:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, kcm3_ret1
  jmp do_call
kcm3_ret1:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kcm3_ret2
  jmp do_call
kcm3_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, kcm3_ret3
  jmp do_call
kcm3_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kcm3_ret4
  jmp do_call
kcm3_ret4:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kcm3_ret5
  jmp do_call
kcm3_ret5:
  ldi a, 13
  ldi b, align
  ldi c, kcm3_ret6
  jmp do_call
kcm3_ret6:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, kcm3_ret7
  jmp do_call
kcm3_ret7:
  ldi a, 156
  ldi b, kch_part4
  ldi c, kcm3_ret8
  jmp do_call
kcm3_ret8:
  jmp do_return
