.bank 24
pending_addr:
  ld a, data_value
  ldi b, 10
  cmp a, b
  jc pa_digit
  ldi b, 17
  cmp a, b
  jnz pa_done
  ld a, status
  ldi b, ST_ADDR100
  or a, b
  st a, status
  jmp do_return
pa_digit:
  ld a, status
  ldi b, ST_ADDR100
  and a, b
  jnz pa_100
  ld a, addr_first
  ldi b, 0xFF
  cmp a, b
  jz pa_first
  ld a, addr_first
  shl a
  shl a
  shl a
  shl a
  ld b, data_value
  or a, b
  st a, data_addr
  jmp pa_complete
pa_100:
  ld a, data_value
  ldi b, 0xF0
  or a, b
  st a, data_addr
pa_complete:
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  st a, status2
  ld a, status
  ldi b, ST_ADDR100
  not b
  and a, b
  st a, status
  ldi a, 72
  ldi b, complete_addr
  ldi c, pa_ret_complete
  jmp do_call
pa_ret_complete:
pa_done:
  jmp do_return
pa_first:
  ld a, data_value
  st a, addr_first
  jmp do_return
