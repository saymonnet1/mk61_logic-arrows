.bank 148
pow_cont:
  ; exponent -> temp
  ldi a, pow_xsave
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, pc_ret1
  jmp do_call
pc_ret1:
  ; ln(Y) -> entry
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, pc_ret2
  jmp do_call
pc_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, pc_ret3
  jmp do_call
pc_ret3:
  ldi a, 143
  ldi b, sci_exp_compute
  ldi c, pc_ret4
  jmp do_call
pc_ret4:
  ldi a, 130
  ldi b, sci_end
  ldi c, pc_ret5
  jmp do_call
pc_ret5:
  ldi a, 6
  ldi b, drop_stack
  ldi c, pc_ret6
  jmp do_call
pc_ret6:
  jmp do_return
