.bank 114
sqrt_build_n:
  ld a, numX1+1
  ldi b, 1
  and a, b
  jnz sbn_odd
  ld a, numX1+2
  shr a
  shr a
  shr a
  shr a
  st a, sqrt_n
  ld a, numX1+2
  shl a
  shl a
  shl a
  shl a
  ld b, numX1+3
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, sqrt_n+1
  ld a, numX1+3
  shl a
  shl a
  shl a
  shl a
  ld b, numX1+4
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, sqrt_n+2
  ld a, numX1+4
  shl a
  shl a
  shl a
  shl a
  ld b, numX1+5
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, sqrt_n+3
  ld a, numX1+5
  shl a
  shl a
  shl a
  shl a
  st a, sqrt_n+4
  clr a
  st a, sqrt_n+5
  st a, sqrt_n+6
  st a, sqrt_n+7
  jmp do_return
sbn_odd:
  ld a, numX1+2
  st a, sqrt_n
  ld a, numX1+3
  st a, sqrt_n+1
  ld a, numX1+4
  st a, sqrt_n+2
  ld a, numX1+5
  st a, sqrt_n+3
  clr a
  st a, sqrt_n+4
  st a, sqrt_n+5
  st a, sqrt_n+6
  st a, sqrt_n+7
  jmp do_return
