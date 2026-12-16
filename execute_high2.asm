.bank 62
execute_high2:
  ld a, data_value
  ldi b, 0x0F
  cmp a, b
  jz eh2_lstx
  ldi b, 0x14
  cmp a, b
  jz eh2_swap
  ldi b, 0x20
  cmp a, b
  jz eh2_pi
  ldi b, 0x22
  cmp a, b
  jz eh2_square
  ldi b, 0x23
  cmp a, b
  jz eh2_inv
  ldi b, 0x25
  cmp a, b
  jz eh2_rotate
  ldi a, 68
  ldi b, execute_high3
  ldi c, eh2_ret_high3
  jmp do_call
eh2_ret_high3:
  jmp do_return
eh2_lstx:
  ldi a, 58
  ldi b, cmd_lstx
  ldi c, eh2_ret1
  jmp do_call
eh2_ret1:
  jmp do_return
eh2_swap:
  ldi a, 57
  ldi b, cmd_swap
  ldi c, eh2_ret2
  jmp do_call
eh2_ret2:
  jmp do_return
eh2_pi:
  ldi a, 58
  ldi b, cmd_pi
  ldi c, eh2_ret3
  jmp do_call
eh2_ret3:
  jmp do_return
eh2_square:
  ldi a, 59
  ldi b, cmd_square
  ldi c, eh2_ret4
  jmp do_call
eh2_ret4:
  jmp do_return
eh2_inv:
  ldi a, 61
  ldi b, cmd_inv
  ldi c, eh2_ret5
  jmp do_call
eh2_ret5:
  jmp do_return
eh2_rotate:
  ldi a, 57
  ldi b, cmd_rotate
  ldi c, eh2_ret6
  jmp do_call
eh2_ret6:
  jmp do_return
