.bank 36
print_entry_exp:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz pe_exp
  ld a, status2
  ldi b, ENTRY_EXP_MASK
  and a, b
  jz pe_done
pe_exp:
  ldi a, "^"
  st a, 0x3C
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  and a, b
  jz pe_exp_pos
  ldi a, "-"
  st a, 0x3C
  jmp pe_exp_sign_done
pe_exp_pos:
  ldi a, " "
  st a, 0x3C
pe_exp_sign_done:
  ld a, entry_exp
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, pe_ret_2d
  jmp do_call
pe_ret_2d:
pe_done:
  jmp do_return
