.bank 76
flow_handler:
  ld a, data_value
  st a, pending_base
  ldi b, 0x50
  cmp a, b
  jz fh_rs
  ldi b, 0x52
  cmp a, b
  jz fh_ret
  ldi b, 0x54
  cmp a, b
  jz fh_nop
  ldi b, 0x55
  cmp a, b
  jz fh_nop
  ldi b, 0x56
  cmp a, b
  jz fh_nop
  ldi b, 0x5F
  cmp a, b
  jz fh_nop
  ldi a, 77
  ldi b, flow_two_byte
  ldi c, fh_ret_two
  jmp do_call
fh_ret_two:
  clr a
  st a, data_value
  jmp do_return
fh_rs:
  ld a, pc
  inc a
  st a, pc
  ldi a, 1
  st a, data_value
  jmp do_return
fh_ret:
  ldi a, 82
  ldi b, pop_return
  ldi c, fh_ret_pop
  jmp do_call
fh_ret_pop:
  ld a, data_value
  st a, pc
  clr a
  st a, data_value
  jmp do_return
fh_nop:
  ld a, pc
  inc a
  st a, pc
  clr a
  st a, data_value
  jmp do_return
