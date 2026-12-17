.bank 167
rnd_part2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, rnd2_ret1
  jmp do_call
rnd2_ret1:
  ldi a, cn_ten
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_entry
  ldi c, rnd2_ret2
  jmp do_call
rnd2_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, rnd2_ret3
  jmp do_call
rnd2_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, rnd2_ret4
  jmp do_call
rnd2_ret4:
  ldi a, cn_three
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, rnd2_ret5
  jmp do_call
rnd2_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, rnd2_ret6
  jmp do_call
rnd2_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, rnd2_ret7
  jmp do_call
rnd2_ret7:
  ldi a, cn_rnd
  st a, const_ptr
  ldi a, 123
  ldi b, load_const_temp
  ldi c, rnd2_ret8
  jmp do_call
rnd2_ret8:
  ldi a, 13
  ldi b, align
  ldi c, rnd2_ret9
  jmp do_call
rnd2_ret9:
  ldi a, 103
  ldi b, k_frac
  ldi c, rnd2_ret10
  jmp do_call
rnd2_ret10:
  clr a
  st a, numX
  ldi a, 165
  ldi b, rnd_save_x
  ldi c, rnd2_ret11
  jmp do_call
rnd2_ret11:
  ldi a, 130
  ldi b, sci_end
  ldi c, rnd2_ret12
  jmp do_call
rnd2_ret12:
  jmp do_return
