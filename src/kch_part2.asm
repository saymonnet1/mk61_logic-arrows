.bank 154
kch_part2:
  ldi a, 102
  ldi b, k_int
  ldi c, kcm2_ret1
  jmp do_call
kcm2_ret1:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, kcm2_ret2
  jmp do_call
kcm2_ret2:
  ldi a, 122
  ldi b, copy_numt_entry
  ldi c, kcm2_ret3
  jmp do_call
kcm2_ret3:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, kcm2_ret4
  jmp do_call
kcm2_ret4:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kcm2_ret5
  jmp do_call
kcm2_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kcm2_ret6
  jmp do_call
kcm2_ret6:
  ldi a, cn_sixty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kcm2_ret7
  jmp do_call
kcm2_ret7:
  ldi a, 37
  ldi b, mul_main
  ldi c, kcm2_ret8
  jmp do_call
kcm2_ret8:
  ldi a, 122
  ldi b, copy_numx_numt
  ldi c, kcm2_ret9
  jmp do_call
kcm2_ret9:
  ldi a, 155
  ldi b, kch_part3
  ldi c, kcm2_ret10
  jmp do_call
kcm2_ret10:
  jmp do_return
