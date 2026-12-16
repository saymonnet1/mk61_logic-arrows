.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 5
  st a, data_value
  ldi a, 17
  ldi b, entry_digit
  ldi c, ret1
  jmp do_call
ret1:
  clr a
  st a, data_value
  ldi a, 17
  ldi b, entry_digit
  ldi c, ret2
  jmp do_call
ret2:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, ret3
  jmp do_call
ret3:
  ldi a, 3
  ldi b, print_result
  ldi c, ret4
  jmp do_call
ret4:
  hlt
