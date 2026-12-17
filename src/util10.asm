.bank 10
normalize_temp:
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jnz nz
  jmp n_zero
nz:
  ld a, temp+2
  ldi b, 0xF0
  and a, b
  jnz n_done
  ; inline shift-left of temp mantissa by one digit
  ldi b, temp+5
  ldi c, 4
  clr d
n_shift:
  ld a, b
  st a, tmp
  shl a
  shl a
  shl a
  shl a
  st a, b
  ld a, tmp
  shr a
  shr a
  shr a
  shr a
  st a, ptr2
  ld a, b
  or a, d
  st a, b
  ld d, ptr2
  dec b
  dec c
  jnz n_shift
  ld a, temp+1
  dec a
  st a, temp+1
  jmp nz
n_done:
  ld a, temp+1
  test a
  js n_neg
  ldi b, 100
  cmp a, b
  jc n_ok
  jmp n_over
n_neg:
  ldi b, 0x9D
  cmp a, b
  jc n_zero
n_ok:
  jmp do_return
n_over:
  ld a, status
  ldi b, 4
  or a, b
  st a, status
  jmp do_return
n_zero:
  clr a
  st a, temp
  st a, temp+1
  st a, temp+2
  st a, temp+3
  st a, temp+4
  st a, temp+5
  jmp do_return
