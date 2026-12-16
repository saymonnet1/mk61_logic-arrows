.bank 42
cmd_mul:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cm_ret1
  jmp do_call
cm_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cm_ret2
  jmp do_call
cm_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cm_ret3
  jmp do_call
cm_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cm_ret4
  jmp do_call
cm_ret4:
  ld a, entry+2
  ld b, entry+3
  or a, b
  ld b, entry+4
  or a, b
  ld b, entry+5
  or a, b
  jz cm_zero
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jz cm_zero
  ldi a, 37
  ldi b, mul_main
  ldi c, cm_ret_mul
  jmp do_call
cm_ret_mul:
  jmp cm_drop
cm_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
cm_drop:
  ldi a, 6
  ldi b, drop_stack
  ldi c, cm_ret_drop
  jmp do_call
cm_ret_drop:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
