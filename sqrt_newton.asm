.bank 109
sqrt_newton:
  ldi a, numX
  st a, ptr1
  ldi a, sqn_ny
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, sqn_ret1
  jmp do_call
sqn_ret1:
  ldi a, 117
  ldi b, copy_x1_entry
  ldi c, sqn_ret2
  jmp do_call
sqn_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sqn_ret3
  jmp do_call
sqn_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, sqn_ret4
  jmp do_call
sqn_ret4:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sqn_ret5
  jmp do_call
sqn_ret5:
  ldi a, sqn_ny
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, sqn_ret6
  jmp do_call
sqn_ret6:
  ldi a, 13
  ldi b, align
  ldi c, sqn_ret7
  jmp do_call
sqn_ret7:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, sqn_ret8
  jmp do_call
sqn_ret8:
  clr a
  st a, temp
  st a, temp+1
  ldi a, 0x20
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 45
  ldi b, div_main
  ldi c, sqn_ret9
  jmp do_call
sqn_ret9:
  jmp do_return
sqn_ny db 0,0,0,0,0,0
