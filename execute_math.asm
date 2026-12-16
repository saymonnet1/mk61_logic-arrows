.bank 100
execute_math:
  ld a, data_value
  ldi b, 0x20
  cmp a, b
  jz em_pi
  ldi b, 0x22
  cmp a, b
  jz em_square
  ldi b, 0x23
  cmp a, b
  jz em_inv
  ldi b, 0x25
  cmp a, b
  jz em_rotate
  ldi b, 0x21
  cmp a, b
  jz em_sqrt
  ld a, data_value
  ldi b, 0x15
  cmp a, b
  jc em_default_sci
  ldi b, 0x1F
  cmp a, b
  jc em_go_sci
  ldi b, 0x24
  cmp a, b
  jz em_go_sci
em_default_sci:
  ldi a, 98
  ldi b, execute_scientific
  ldi c, em_ret_sci
  jmp do_call
em_ret_sci:
  jmp do_return
em_go_sci:
  ldi a, 145
  ldi b, execute_sci
  ldi c, em_ret_sci2
  jmp do_call
em_ret_sci2:
  jmp do_return
em_pi:
  ldi a, 58
  ldi b, cmd_pi
  ldi c, em_ret1
  jmp do_call
em_ret1:
  jmp do_return
em_square:
  ldi a, 59
  ldi b, cmd_square
  ldi c, em_ret2
  jmp do_call
em_ret2:
  jmp do_return
em_inv:
  ldi a, 61
  ldi b, cmd_inv
  ldi c, em_ret3
  jmp do_call
em_ret3:
  jmp do_return
em_rotate:
  ldi a, 57
  ldi b, cmd_rotate
  ldi c, em_ret4
  jmp do_call
em_ret4:
  jmp do_return
em_sqrt:
  ldi a, 101
  ldi b, sqrt_main
  ldi c, em_ret5
  jmp do_call
em_ret5:
  jmp do_return
