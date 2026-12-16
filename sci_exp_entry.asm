.bank 144
exp_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, exe_ret1
  jmp do_call
exe_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, exe_ret2
  jmp do_call
exe_ret2:
  ldi a, 143
  ldi b, sci_exp_compute
  ldi c, exe_ret3
  jmp do_call
exe_ret3:
  ldi a, 130
  ldi b, sci_end
  ldi c, exe_ret4
  jmp do_call
exe_ret4:
  jmp do_return
tenpow_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, tpe_ret1
  jmp do_call
tpe_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, tpe_ret2
  jmp do_call
tpe_ret2:
  ldi a, 123
  ldi b, load_ln10_temp
  ldi c, tpe_ret3
  jmp do_call
tpe_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tpe_ret4
  jmp do_call
tpe_ret4:
  ldi a, 37
  ldi b, mul_main
  ldi c, tpe_ret5
  jmp do_call
tpe_ret5:
  ldi a, 143
  ldi b, sci_exp_compute
  ldi c, tpe_ret6
  jmp do_call
tpe_ret6:
  ldi a, 130
  ldi b, sci_end
  ldi c, tpe_ret7
  jmp do_call
tpe_ret7:
  jmp do_return
