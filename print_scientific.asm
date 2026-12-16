.bank 55
print_scientific:
  clr a
  st a, data_value
  ldi a, 56
  ldi b, print_x_digit
  ldi c, psci_ret_lead
  jmp do_call
psci_ret_lead:
  ld a, data_addr
  test a
  jz psci_no_frac
  ldi a, "."
  st a, 0x3C
  ld a, data_addr
  st a, tmp
  ldi a, 1
  st a, data_value
psci_frac_loop:
  ldi a, 56
  ldi b, print_x_digit
  ldi c, psci_ret_digit
  jmp do_call
psci_ret_digit:
  ld a, data_value
  inc a
  st a, data_value
  ld a, tmp
  dec a
  st a, tmp
  test a
  jnz psci_frac_loop
psci_no_frac:
  ldi a, "e"
  st a, 0x3C
  ld a, numX+1
  test a
  js psci_neg_exp
  ldi a, "+"
  st a, 0x3C
  ld a, numX+1
  jmp psci_exp_value
psci_neg_exp:
  ldi a, "-"
  st a, 0x3C
  ld a, numX+1
  not a
  inc a
psci_exp_value:
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, psci_ret_exp
  jmp do_call
psci_ret_exp:
  jmp do_return
