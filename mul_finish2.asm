.bank 83
mul_finish:
  ld a, entry
  ld b, temp
  xor a, b
  st a, mul_carry
  ld a, entry+1
  ld b, temp+1
  add a, b
  inc a
  ld b, prod
  ldi c, 0xF0
  and b, c
  jnz mf2_exp_ok
  dec a
mf2_exp_ok:
  st a, mul_rep
  ldi a, 84
  ldi b, mul_build_mant
  ldi c, mf2_ret_mant
  jmp do_call
mf2_ret_mant:
  ld a, mul_carry
  st a, temp
  ld a, mul_rep
  st a, temp+1
  ldi a, 10
  ldi b, normalize_temp
  ldi c, mf2_ret_norm
  jmp do_call
mf2_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, mf2_ret_copy
  jmp do_call
mf2_ret_copy:
  jmp do_return
