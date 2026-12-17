.bank 117
copy_x1_entry:
  ldi a, numX1
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret1
  jmp do_call
ch_ret1:
  jmp do_return
copy_numx_temp:
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret2
  jmp do_call
ch_ret2:
  jmp do_return
copy_numx_entry:
  ldi a, numX
  st a, ptr1
  ldi a, entry
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret3
  jmp do_call
ch_ret3:
  jmp do_return
copy_numx_x1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ch_ret4
  jmp do_call
ch_ret4:
  jmp do_return
copy4:
  ld a, ptr1
  ld b, ptr2
  ldi c, 4
ch_c4_loop:
  ld d, a
  st d, b
  inc a
  inc b
  dec c
  jnz ch_c4_loop
  jmp do_return
copy_numx_s:
  ldi a, numX+2
  st a, ptr1
  ldi a, sqrt_s
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, ch_ret5
  jmp do_call
ch_ret5:
  jmp do_return
copy_s_numx:
  ldi a, sqrt_s
  st a, ptr1
  ldi a, numX+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, ch_ret6
  jmp do_call
ch_ret6:
  jmp do_return
