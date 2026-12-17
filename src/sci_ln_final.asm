.bank 137
ln_final:
  ld a, data_value
  test a
  jnz lnf_e_nonzero
  ld a, spare
  ldi b, 0x40
  and a, b
  jnz lnf_done
  ldi a, 122
  ldi b, copy_x1_numx
  ldi c, lnf_done
  jmp do_call
lnf_e_nonzero:
  ldi a, 131
  ldi b, sci_make_int_temp
  ldi c, lnf_ret3
  jmp do_call
lnf_ret3:
  ldi a, 123
  ldi b, load_ln10_entry
  ldi c, lnf_ret4
  jmp do_call
lnf_ret4:
  ldi a, 37
  ldi b, mul_main
  ldi c, lnf_ret5
  jmp do_call
lnf_ret5:
  ld a, spare
  ldi b, 0x40
  and a, b
  jnz lnf_done
  ldi a, 135
  ldi b, sci_add_x1_to_numx
  ldi c, lnf_ret6
  jmp do_call
lnf_ret6:
lnf_done:
  jmp do_return
