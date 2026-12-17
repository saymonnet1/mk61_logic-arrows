.bank 140
sci_exp_reduce:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, etf_ret1
  jmp do_call
etf_ret1:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, etf_ret2
  jmp do_call
etf_ret2:
  ldi a, 123
  ldi b, load_ln10_temp
  ldi c, etf_ret3
  jmp do_call
etf_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, etf_ret4
  jmp do_call
etf_ret4:
  ldi a, 132
  ldi b, sci_floor
  ldi c, etf_ret5
  jmp do_call
etf_ret5:
  ld a, data_value
  st a, etf_n
  ldi a, 131
  ldi b, sci_make_int_temp
  ldi c, etf_ret6
  jmp do_call
etf_ret6:
  ldi a, 123
  ldi b, load_ln10_entry
  ldi c, etf_ret7
  jmp do_call
etf_ret7:
  ldi a, 37
  ldi b, mul_main
  ldi c, etf_ret8
  jmp do_call
etf_ret8:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, etf_ret9
  jmp do_call
etf_ret9:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, etf_ret10
  jmp do_call
etf_ret10:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, etf_ret11
  jmp do_call
etf_ret11:
  ld a, etf_n
  st a, data_value
  jmp do_return
etf_n db 0
