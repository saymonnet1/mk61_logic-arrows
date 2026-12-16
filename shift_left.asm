.bank 106
shift_left_nibble:
  ld a, ptr1
  ldi b, 3
  add a, b
  mov b, a
  clr d
  ldi c, 4
sln_loop:
  ld a, b
  st a, tmp
  shl a
  shl a
  shl a
  shl a
  or a, d
  st a, b
  ld a, tmp
  shr a
  shr a
  shr a
  shr a
  mov d, a
  dec b
  dec c
  jnz sln_loop
  jmp do_return
