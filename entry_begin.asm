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
  ldi a, numX
  st a, ptr1
  ldi a, 7
  ldi b, clear6
  ldi c, eb_ret_clear
  jmp do_call
eb_ret_clear:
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

