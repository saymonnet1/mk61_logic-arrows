.bank 22
entry_cx:
  ld a, status
  ldi b, 0x81
  and a, b
  st a, status
  ld a, status2
  ldi b, 0x3F
  and a, b
  st a, status2
  ldi a, 0xF0
  st a, entry_count_point
  clr a
  st a, entry_exp
  ldi a, numX
  st a, ptr1
  ldi a, 7
  ldi b, clear6
  ldi c, cx_ret1
  jmp do_call
cx_ret1:
  ldi a, numX1
  st a, ptr1
  ldi a, 7
  ldi b, clear6
  ldi c, cx_ret2
  jmp do_call
cx_ret2:
  jmp do_return
