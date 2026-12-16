.bank 12
cmd_add:
  clr a
  st a, pending_base
  jmp cmd_common
cmd_sub:
  ldi a, 1
  st a, pending_base
  jmp cmd_common
cmd_common:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cc_ret1
  jmp do_call
cc_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cc_ret2
  jmp do_call
cc_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cc_ret3
  jmp do_call
cc_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cc_ret4
  jmp do_call
cc_ret4:
  ld a, pending_base
  test a
  jz cc_no_flip
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
cc_no_flip:
  ldi a, 13
  ldi b, align
  ldi c, cc_ret5
  jmp do_call
cc_ret5:
  ldi a, 6
  ldi b, drop_stack
  ldi c, cc_ret6
  jmp do_call
cc_ret6:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
