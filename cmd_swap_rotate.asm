.bank 57
cmd_swap:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cs_ret1
  jmp do_call
cs_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cs_ret2
  jmp do_call
cs_ret2:
  ldi a, 6
  ldi b, swap_stack
  ldi c, cs_ret3
  jmp do_call
cs_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

cmd_rotate:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cr_ret1
  jmp do_call
cr_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cr_ret2
  jmp do_call
cr_ret2:
  ldi a, 6
  ldi b, swap_stack
  ldi c, cr_ret3
  jmp do_call
cr_ret3:
  ldi a, numY
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, cr_ret4
  jmp do_call
cr_ret4:
  ldi a, numZ
  st a, ptr1
  ldi a, numT
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, cr_ret5
  jmp do_call
cr_ret5:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
