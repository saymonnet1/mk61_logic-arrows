.bank 40
mul_propagate:
  ld a, mul_p
  ldi b, 0xFF
  cmp a, b
  jz mp_done
  ldi a, 39
  ldi b, get_prod_digit
  ldi c, mp_ret_get
  jmp do_call
mp_ret_get:
  ld a, mul_digit
  inc a
  ldi b, 10
  cmp a, b
  jc mp_store
  sub a, b
  st a, mul_digit
  ldi a, 39
  ldi b, set_prod_digit
  ldi c, mp_ret_set
  jmp do_call
mp_ret_set:
  ld a, mul_p
  dec a
  st a, mul_p
  jmp mul_propagate
mp_store:
  st a, mul_digit
  ldi a, 39
  ldi b, set_prod_digit
  ldi c, mp_ret_set2
  jmp do_call
mp_ret_set2:
  clr a
  st a, mul_carry
  jmp do_return
mp_done:
  jmp do_return
mul_unpack:
  ld b, ptr1
  ld c, ptr2
  ldi d, 4
mu_loop:
  ld a, b
  shr a
  shr a
  shr a
  shr a
  st a, c
  inc c
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  st a, c
  inc c
  inc b
  dec d
  mov a, d
  test a
  jnz mu_loop
  jmp do_return
