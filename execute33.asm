.bank 33
execute_command:
  ld a, data_value
  ldi b, 10
  cmp a, b
  jc ex_digit
  ldi b, 0x0A
  cmp a, b
  jz ex_point
  ldi b, 0x0B
  cmp a, b
  jz ex_chs
  ldi b, 0x0C
  cmp a, b
  jz ex_eex
  ldi b, 0x0D
  cmp a, b
  jz ex_cx
  ldi b, 0x0E
  cmp a, b
  jz ex_enter
  ldi b, 0x10
  cmp a, b
  jz ex_plus
  ldi b, 0x11
  cmp a, b
  jz ex_minus
  jmp do_return
ex_digit:
  ldi a, 17
  ldi b, entry_digit
  ldi c, ex_ret_digit
  jmp do_call
ex_ret_digit:
  jmp do_return
ex_point:
  ldi a, 18
  ldi b, entry_point
  ldi c, ex_ret_point
  jmp do_call
ex_ret_point:
  jmp do_return
ex_chs:
  ldi a, 21
  ldi b, entry_chs
  ldi c, ex_ret_chs
  jmp do_call
ex_ret_chs:
  jmp do_return
ex_eex:
  ldi a, 21
  ldi b, entry_eex
  ldi c, ex_ret_eex
  jmp do_call
ex_ret_eex:
  jmp do_return
ex_cx:
  ldi a, 22
  ldi b, entry_cx
  ldi c, ex_ret_cx
  jmp do_call
ex_ret_cx:
  jmp do_return
ex_enter:
  ldi a, 23
  ldi b, entry_enter
  ldi c, ex_ret_enter
  jmp do_call
ex_ret_enter:
  jmp do_return
ex_plus:
  ldi a, 12
  ldi b, cmd_add
  ldi c, ex_ret_plus
  jmp do_call
ex_ret_plus:
  jmp do_return
ex_minus:
  ldi a, 12
  ldi b, cmd_sub
  ldi c, ex_ret_minus
  jmp do_call
ex_ret_minus:
  jmp do_return
