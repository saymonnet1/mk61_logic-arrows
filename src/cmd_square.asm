.bank 59
cmd_square:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cq_ret1
  jmp do_call
cq_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cq_ret2
  jmp do_call
cq_ret2:
  ldi a, 60
  ldi b, save_y
  ldi c, cq_ret3
  jmp do_call
cq_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cq_ret4
  jmp do_call
cq_ret4:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cq_ret5
  jmp do_call
cq_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, cq_ret6
  jmp do_call
cq_ret6:
  ldi a, 60
  ldi b, restore_y
  ldi c, cq_ret7
  jmp do_call
cq_ret7:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
