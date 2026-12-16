.bank 39
get_prod_digit:
  ld a, mul_p
  shr a
  ldi b, prod
  add b, a
  ld a, mul_p
  ldi c, 1
  and a, c
  jnz gpd_odd
  ld a, b
  shr a
  shr a
  shr a
  shr a
  jmp gpd_store
gpd_odd:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
gpd_store:
  st a, mul_digit
  jmp do_return
set_prod_digit:
  ld a, mul_p
  shr a
  ldi b, prod
  add b, a
  ld a, mul_p
  ldi c, 1
  and a, c
  jnz spd_odd
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  ld c, mul_digit
  shl c
  shl c
  shl c
  shl c
  or a, c
  st a, b
  jmp do_return
spd_odd:
  ld a, b
  shr a
  shr a
  shr a
  shr a
  shl a
  shl a
  shl a
  shl a
  ld c, mul_digit
  or a, c
  st a, b
  jmp do_return
