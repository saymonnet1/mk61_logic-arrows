.bank 121
copy_numz_entry:
  ldi a, numZ
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret1
  jmp do_call
c2_ret1:
  jmp do_return
copy_numt_temp:
  ldi a, numT
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret2
  jmp do_call
c2_ret2:
  jmp do_return
copy_x1_temp:
  ldi a, numX1
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret3
  jmp do_call
c2_ret3:
  jmp do_return
copy_numx_numz:
  ldi a, numX
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, c2_ret4
  jmp do_call
c2_ret4:
  jmp do_return
