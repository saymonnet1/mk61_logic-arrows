.bank 77
flow_two_byte:
  ld a, pc
  ldi b, 104
  cmp a, b
  jc ftb_read
  clr a
  st a, data_value
  jmp ftb_decode
ftb_read:
  ldi a, 69
  ldi b, prog_read_next
  ldi c, ftb_ret_read
  jmp do_call
ftb_ret_read:
ftb_decode:
  ldi a, 70
  ldi b, decode_addr
  ldi c, ftb_ret_decode
  jmp do_call
ftb_ret_decode:
  ld a, data_value
  st a, addr_first
  ld a, pc
  inc a
  inc a
  st a, pc
  ldi a, 78
  ldi b, flow_dispatch
  ldi c, ftb_ret_dispatch
  jmp do_call
ftb_ret_dispatch:
  jmp do_return
