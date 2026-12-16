.bank 61
cmd_inv:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, ci_ret1
  jmp do_call
ci_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ci_ret2
  jmp do_call
ci_ret2:
  ldi a, 60
  ldi b, save_y
  ldi c, ci_ret3
  jmp do_call
ci_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ci_ret4
  jmp do_call
ci_ret4:
  clr a
  st a, entry
  st a, entry+1
  ldi a, 0x10
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  ldi a, 45
  ldi b, div_main
  ldi c, ci_ret5
  jmp do_call
ci_ret5:
  ldi a, 60
  ldi b, restore_y
  ldi c, ci_ret6
  jmp do_call
ci_ret6:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
