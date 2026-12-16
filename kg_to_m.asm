.bank 152
; H -> H.M (0x33): result = X - 0.4*frac(X)
kg_to_m:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kgh_ret1
  jmp do_call
kgh_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kgh_ret2
  jmp do_call
kgh_ret2:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, kgh_ret3
  jmp do_call
kgh_ret3:
  ldi a, 150
  ldi b, ks_frac_to_temp
  ldi c, kgh_ret4
  jmp do_call
kgh_ret4:
  ldi a, cn_forty
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, kgh_ret5
  jmp do_call
kgh_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, kgh_ret6
  jmp do_call
kgh_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, kgh_ret7
  jmp do_call
kgh_ret7:
  ldi a, cn_hundred
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kgh_ret8
  jmp do_call
kgh_ret8:
  ldi a, 45
  ldi b, div_main
  ldi c, kgh_ret9
  jmp do_call
kgh_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kgh_ret10
  jmp do_call
kgh_ret10:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, kgh_ret11
  jmp do_call
kgh_ret11:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, kgh_ret12
  jmp do_call
kgh_ret12:
  ldi a, 130
  ldi b, sci_end
  ldi c, kgh_ret13
  jmp do_call
kgh_ret13:
  jmp do_return
