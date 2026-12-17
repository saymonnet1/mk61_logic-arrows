.bank 141
sci_exp_post:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, exp_ret1
  jmp do_call
exp_ret1:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, exp_ret2
  jmp do_call
exp_ret2:
  ldi a, 13
  ldi b, align
  ldi c, exp_ret3
  jmp do_call
exp_ret3:
  ldi a, 123
  ldi b, load_two_entry
  ldi c, exp_ret4
  jmp do_call
exp_ret4:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, exp_ret5
  jmp do_call
exp_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, exp_ret6
  jmp do_call
exp_ret6:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, exp_ret7
  jmp do_call
exp_ret7:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, exp_ret8
  jmp do_call
exp_ret8:
  ldi a, 13
  ldi b, align
  ldi c, exp_ret9
  jmp do_call
exp_ret9:
  jmp do_return
