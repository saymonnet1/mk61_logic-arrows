.bank 84
mul_build_mant:
  ld a, prod
  ldi b, 0xF0
  and a, b
  jz mbm_shift
  ld a, prod
  st a, temp+2
  ld a, prod+1
  st a, temp+3
  ld a, prod+2
  st a, temp+4
  ld a, prod+3
  st a, temp+5
  jmp do_return
mbm_shift:
  ld a, prod
  shl a
  shl a
  shl a
  shl a
  ld b, prod+1
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+2
  ld a, prod+1
  shl a
  shl a
  shl a
  shl a
  ld b, prod+2
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+3
  ld a, prod+2
  shl a
  shl a
  shl a
  shl a
  ld b, prod+3
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+4
  ld a, prod+3
  shl a
  shl a
  shl a
  shl a
  ld b, prod+4
  shr b
  shr b
  shr b
  shr b
  or a, b
  st a, temp+5
  jmp do_return
