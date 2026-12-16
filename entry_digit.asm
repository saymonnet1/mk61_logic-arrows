.bank 17
entry_digit:
  ldi a, 16
  ldi b, entry_begin
  ldi c, ed_ret_begin
  jmp do_call
ed_ret_begin:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz ed_exp
  ; mantissa digit
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  ldi b, 8
  cmp a, b
  jnc ed_done
  ldi c, prod
  add c, a
  ld a, data_value
  st a, c
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  inc a
  ld c, entry_count_point
  ldi d, ENTRY_POINT_MASK
  and c, d
  or a, c
  st a, entry_count_point
  jmp ed_done
ed_exp:
  ld a, status2
  ldi b, ENTRY_EXP_MASK
  and a, b
  ldi b, 0x80
  cmp a, b
  jz ed_done
  ld a, entry_exp
  mov c, a
  shl a
  shl a
  shl a
  add a, c
  add a, c
  ld b, data_value
  add a, b
  st a, entry_exp
  ld a, status2
  ldi b, ENTRY_EXP_INC
  add a, b
  st a, status2
ed_done:
  ldi a, 97
  ldi b, entry_update_x
  ldi c, ed_ret_update
  jmp do_call
ed_ret_update:
  jmp do_return

