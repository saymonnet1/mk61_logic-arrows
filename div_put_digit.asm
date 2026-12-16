.bank 50
div_put_digit:
  ld a, div_ridx
  shr a
  ldi b, temp+2
  add b, a
  ld a, div_ridx
  ldi c, 1
  and a, c
  jnz dpd_odd
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  ld c, div_tmp
  shl c
  shl c
  shl c
  shl c
  or a, c
  st a, b
  jmp do_return
dpd_odd:
  ld a, b
  shr a
  shr a
  shr a
  shr a
  shl a
  shl a
  shl a
  shl a
  ld c, div_tmp
  or a, c
  st a, b
  jmp do_return
