.bank 37
mul_main:
  ldi a, entry+2
  st a, ptr1
  ldi a, mul_ma
  st a, ptr2
  ldi a, 40
  ldi b, mul_unpack
  ldi c, mm_ret_unpack
  jmp do_call
mm_ret_unpack:
  clr a
  st a, prod
  st a, prod+1
  st a, prod+2
  st a, prod+3
  st a, prod+4
  st a, prod+5
  st a, prod+6
  st a, prod+7
  ldi a, 8
  st a, mul_shift
mm_loop:
  ld a, mul_shift
  dec a
  st a, mul_k
  ld a, mul_k
  shr a
  ldi b, temp+2
  add b, a
  ld a, mul_k
  ldi c, 1
  and a, c
  jnz mm_odd
  ld a, b
  shr a
  shr a
  shr a
  shr a
  jmp mm_digit_ready
mm_odd:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
mm_digit_ready:
  st a, mul_rep
  test a
  jz mm_skip_add
mm_add_loop:
  ldi a, 38
  ldi b, mul_add_packed
  ldi c, mm_ret_add
  jmp do_call
mm_ret_add:
  ld a, mul_rep
  dec a
  st a, mul_rep
  test a
  jnz mm_add_loop
mm_skip_add:
  ld a, mul_shift
  dec a
  st a, mul_shift
  test a
  jnz mm_loop
  ldi a, 83
  ldi b, mul_finish
  ldi c, mm_ret_finish
  jmp do_call
mm_ret_finish:
  jmp do_return
