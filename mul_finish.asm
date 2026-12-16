.bank 41
mul_finish:
  ld a, entry
  ld b, temp
  xor a, b
  st a, mul_carry
  ld a, entry+1
  ld b, temp+1
  add a, b
  inc a
  st a, mul_rep
  ld a, prod
  st a, temp+2
  ld a, prod+1
  st a, temp+3
  ld a, prod+2
  st a, temp+4
  ld a, prod+3
  st a, temp+5
  ld a, mul_carry
  st a, temp
  ld a, mul_rep
  st a, temp+1
  ldi a, 10
  ldi b, normalize_temp
  ldi c, mf_ret_norm
  jmp do_call
mf_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, mf_ret_copy
  jmp do_call
mf_ret_copy:
  jmp do_return
