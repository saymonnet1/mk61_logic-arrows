.bank 134
sci_m_minus_one:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, so1_ret1
  jmp do_call
so1_ret1:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, so1_ret2
  jmp do_call
so1_ret2:
  ldi a, 13
  ldi b, align
  ldi c, so1_ret3
  jmp do_call
so1_ret3:
  jmp do_return
sci_m_plus_one:
  ldi a, 123
  ldi b, load_one_temp
  ldi c, so1_ret4
  jmp do_call
so1_ret4:
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, so1_ret5
  jmp do_call
so1_ret5:
  ldi a, 13
  ldi b, align
  ldi c, so1_ret6
  jmp do_call
so1_ret6:
  jmp do_return
