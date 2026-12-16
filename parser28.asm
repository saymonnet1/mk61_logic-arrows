.bank 28
handle_normal:
  ld a, data_value
  ldi b, 28
  cmp a, b
  jz hn_special
  ldi b, 29
  cmp a, b
  jz hn_special
  ldi b, 22
  cmp a, b
  jz hn_special
  ldi b, 21
  cmp a, b
  jz hn_special
  ldi a, 31
  ldi b, get_command
  ldi c, hn_ret_gc
  jmp do_call
hn_ret_gc:
  ldi a, 30
  ldi b, dispatch_code
  ldi c, hn_ret_dc
  jmp do_call
hn_ret_dc:
  jmp do_return
hn_special:
  ldi a, 71
  ldi b, handle_special_key
  ldi c, hn_ret_special
  jmp do_call
hn_ret_special:
hn_done:
  jmp do_return
cycle_angle:
  ld a, status2
  ldi b, ST2_ANGLE_MASK
  and a, b
  inc a
  ldi b, 3
  cmp a, b
  jc ca_ok
  clr a
ca_ok:
  ld b, status2
  ldi c, ST2_ANGLE_MASK
  not c
  and b, c
  or a, b
  st a, status2
  jmp do_return
