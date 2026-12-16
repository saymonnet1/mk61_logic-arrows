.bank 136
ln_flow:
  ld a, numX+1
  st a, lnf_e
  ldi a, 142
  ldi b, sci_ln_compute
  ldi c, lnf_ret1
  jmp do_call
lnf_ret1:
  ld a, lnf_e
  st a, data_value
  ldi a, 137
  ldi b, ln_final
  ldi c, lnf_ret2
  jmp do_call
lnf_ret2:
  jmp do_return
lnf_e db 0
