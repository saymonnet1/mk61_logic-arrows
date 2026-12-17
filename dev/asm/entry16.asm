.bank 16
entry_begin:
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jnz eb_done
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz eb_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, eb_ret_lift
  jmp do_call
eb_ret_lift:
eb_no_lift:
  ld a, status
  ldi b, ST_ENTRY_RESET_MASK
  and a, b
  ldi b, ST_ENTRY_ACTIVE
  or a, b
  st a, status
  ldi a, 0xF0
  st a, entry_count_point
  clr a
  st a, entry_exp
  ld a, status2
  ldi b, 0x3F
  and a, b
  st a, status2
  clr a
  st a, prod
  st a, prod+1
  st a, prod+2
  st a, prod+3
  st a, prod+4
  st a, prod+5
  st a, prod+6
  st a, prod+7
eb_done:
  jmp do_return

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
  jmp do_return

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
  jmp do_return
