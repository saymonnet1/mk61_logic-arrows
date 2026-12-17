.bank 18
entry_point:
  ldi a, 16
  ldi b, entry_begin
  ldi c, ep_ret_begin
  jmp do_call
ep_ret_begin:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz ep_done
  ld a, entry_count_point
  ldi b, ENTRY_POINT_MASK
  and a, b
  ldi b, ENTRY_POINT_NONE
  cmp a, b
  jnz ep_done
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  mov c, a
  shl c
  shl c
  shl c
  shl c
  or a, c
  st a, entry_count_point
ep_done:
  ldi a, 97
  ldi b, entry_update_x
  ldi c, ep_ret_update
  jmp do_call
ep_ret_update:
  jmp do_return
