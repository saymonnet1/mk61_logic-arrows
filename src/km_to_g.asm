.bank 151
; H.M -> H (0x26): result = X + 2*frac(X)/3
km_to_g:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kmg_ret1
  jmp do_call
kmg_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, kmg_ret2
  jmp do_call
kmg_ret2:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, kmg_ret3
  jmp do_call
kmg_ret3:
  ldi a, 150
  ldi b, ks_frac_to_temp
  ldi c, kmg_ret4
  jmp do_call
kmg_ret4:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, kmg_ret5
  jmp do_call
kmg_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, kmg_ret6
  jmp do_call
kmg_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, kmg_ret7
  jmp do_call
kmg_ret7:
  ldi a, cn_three
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, kmg_ret8
  jmp do_call
kmg_ret8:
  ldi a, 45
  ldi b, div_main
  ldi c, kmg_ret9
  jmp do_call
kmg_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, kmg_ret10
  jmp do_call
kmg_ret10:
  ldi a, 150
  ldi b, ks_load_x_entry
  ldi c, kmg_ret11
  jmp do_call
kmg_ret11:
  ldi a, 13
  ldi b, align
  ldi c, kmg_ret12
  jmp do_call
kmg_ret12:
  ldi a, 130
  ldi b, sci_end
  ldi c, kmg_ret13
  jmp do_call
kmg_ret13:
  jmp do_return
