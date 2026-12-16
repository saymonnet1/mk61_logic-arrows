.bank 58
cmd_lstx:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cl_ret1
  jmp do_call
cl_ret1:
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz cl_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, cl_ret2
  jmp do_call
cl_ret2:
cl_no_lift:
  ldi a, numX1
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cl_ret3
  jmp do_call
cl_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

cmd_pi:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cp_ret1
  jmp do_call
cp_ret1:
  ld a, status
  ldi b, ST_LIFT
  and a, b
  jz cp_no_lift
  ldi a, 6
  ldi b, lift_stack
  ldi c, cp_ret2
  jmp do_call
cp_ret2:
cp_no_lift:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, cp_ret3
  jmp do_call
cp_ret3:
  clr a
  st a, numX
  st a, numX+1
  ldi a, 0x31
  st a, numX+2
  ldi a, 0x41
  st a, numX+3
  ldi a, 0x59
  st a, numX+4
  ldi a, 0x26
  st a, numX+5
  ld a, status
  ldi b, ST_LIFT
  not b
  and a, b
  st a, status
  jmp do_return
