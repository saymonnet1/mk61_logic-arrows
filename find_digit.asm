.bank 56
find_last_x:
  ldi b, numX+5
  ldi c, 7
  ldi d, 4
fl_loop:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
  test a
  jnz fl_found
  dec c
  ld a, b
  shr a
  shr a
  shr a
  shr a
  test a
  jnz fl_found
  dec c
  dec b
  dec d
  mov a, d
  test a
  jnz fl_loop
  clr a
  st a, data_addr
  jmp do_return
fl_found:
  mov a, c
  st a, data_addr
  jmp do_return
print_x_digit:
  ld a, data_value
  shr a
  ldi b, numX+2
  add b, a
  ld a, data_value
  ldi c, 1
  and a, c
  jnz pxd_odd
  ld a, b
  shr a
  shr a
  shr a
  shr a
  jmp pxd_ready
pxd_odd:
  ld a, b
  shl a
  shl a
  shl a
  shl a
  shr a
  shr a
  shr a
  shr a
pxd_ready:
  ldi b, 48
  add a, b
  st a, 0x3C
  jmp do_return
