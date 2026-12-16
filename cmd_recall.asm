.bank 67
cmd_recall:
  ld a, data_value
  ldi b, 0x0F
  and a, b
  st a, pending_base
  ldi a, 19
  ldi b, entry_finalize
  ldi c, regr_ret1
  jmp do_call
regr_ret1:
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz cr_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, regr_ret2
  jmp do_call
regr_ret2:
cr_no_lift:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, regr_ret3
  jmp do_call
regr_ret3:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, regr_ret4
  jmp do_call
regr_ret4:
  ldi a, numX
  st a, ptr1
  ldi a, 65
  ldi b, reg_read6
  ldi c, regr_ret5
  jmp do_call
regr_ret5:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
