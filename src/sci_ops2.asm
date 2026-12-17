.bank 135
sci_div_x1_by_numx:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, so2_ret1
  jmp do_call
so2_ret1:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, so2_ret2
  jmp do_call
so2_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, so2_ret3
  jmp do_call
so2_ret3:
  jmp do_return
sci_div_two_by_numx:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, so2_ret4
  jmp do_call
so2_ret4:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, so2_ret5
  jmp do_call
so2_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, so2_ret6
  jmp do_call
so2_ret6:
  jmp do_return
sci_add_x1_to_numx:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, so2_ret7
  jmp do_call
so2_ret7:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, so2_ret8
  jmp do_call
so2_ret8:
  ldi a, 13
  ldi b, align
  ldi c, so2_ret9
  jmp do_call
so2_ret9:
  jmp do_return
