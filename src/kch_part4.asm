.bank 156
kch_part4:
  ldi a, 122
  ldi b, copy_numt_entry
  ldi c, kcm4_ret1
  jmp do_call
kcm4_ret1:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kcm4_ret2
  jmp do_call
kcm4_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, kcm4_ret3
  jmp do_call
kcm4_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, kcm4_ret4
  jmp do_call
kcm4_ret4:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kcm4_ret5
  jmp do_call
kcm4_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, kcm4_ret6
  jmp do_call
kcm4_ret6:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kcm4_ret7
  jmp do_call
kcm4_ret7:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, kcm4_ret8
  jmp do_call
kcm4_ret8:
  ldi a, 13
  ldi b, align
  ldi c, kcm4_ret9
  jmp do_call
kcm4_ret9:
  ldi a, 130
  ldi b, sci_end
  ldi c, kcm4_ret10
  jmp do_call
kcm4_ret10:
  jmp do_return
