.bank 52
cmd_div:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cd_ret1
  jmp do_call
cd_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cd_ret2
  jmp do_call
cd_ret2:
  ldi a, numY
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cd_ret3
  jmp do_call
cd_ret3:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cd_ret4
  jmp do_call
cd_ret4:
  ldi a, 45
  ldi b, div_main
  ldi c, cd_ret5
  jmp do_call
cd_ret5:
  ldi a, 6
  ldi b, drop_stack
  ldi c, cd_ret6
  jmp do_call
cd_ret6:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
