.bank 122
copy_numx_numt:
  ldi a, numX
  st a, ptr1
  ldi a, numT
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret1
  jmp do_call
c3_ret1:
  jmp do_return
copy_numt_entry:
  ldi a, numT
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret2
  jmp do_call
c3_ret2:
  jmp do_return
copy_numz_numx:
  ldi a, numZ
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret3
  jmp do_call
c3_ret3:
  jmp do_return
copy_x1_numx:
  ldi a, numX1
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c3_ret4
  jmp do_call
c3_ret4:
  jmp do_return
