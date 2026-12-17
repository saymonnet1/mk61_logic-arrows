.bank 44
execute_high:
  ld a, data_value
  ldi b, 0x10
  cmp a, b
  jz eh_plus
  ldi b, 0x11
  cmp a, b
  jz eh_minus
  ldi b, 0x12
  cmp a, b
  jz eh_mul
  ldi b, 0x13
  cmp a, b
  jz eh_div
  ldi a, 62
  ldi b, execute_high2
  ldi c, eh_ret_high2
  jmp do_call
eh_ret_high2:
  jmp do_return
eh_plus:
  ldi a, 12
  ldi b, cmd_add
  ldi c, eh_ret1
  jmp do_call
eh_ret1:
  jmp do_return
eh_minus:
  ldi a, 12
  ldi b, cmd_sub
  ldi c, eh_ret2
  jmp do_call
eh_ret2:
  jmp do_return
eh_mul:
  ldi a, 42
  ldi b, cmd_mul
  ldi c, eh_ret3
  jmp do_call
eh_ret3:
  jmp do_return
eh_div:
  ldi a, 52
  ldi b, cmd_div
  ldi c, eh_ret4
  jmp do_call
eh_ret4:
  jmp do_return
