.bank 15
finish_result:
  ld a, entry
  st a, temp
  ld a, numY+1
  st a, temp+1
  ld a, prod
  st a, temp+2
  ld a, prod+1
  st a, temp+3
  ld a, prod+2
  st a, temp+4
  ld a, prod+3
  st a, temp+5
  ld a, numY+5
  test a
  jz fr_no_carry
  ldi a, temp+2
  st a, ptr1
  ldi a, 9
  ldi b, shift_right
  ldi c, fr_ret_shift
  jmp do_call
fr_ret_shift:
  ld a, temp+1
  inc a
  st a, temp+1
  ld a, temp+2
  ldi b, 0x0F
  and a, b
  ldi b, 0x10
  or a, b
  st a, temp+2
fr_no_carry:
  ldi a, 10
  ldi b, normalize_temp
  ldi c, fr_ret_norm
  jmp do_call
fr_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, fr_ret_copy
  jmp do_call
fr_ret_copy:
  jmp do_return
