.bank 54
print_natural:
  ld a, data_addr
  ld b, numX+1
  cmp a, b
  jnc pnat_ok
  mov a, b
  st a, data_addr
pnat_ok:
  ld a, data_addr
  inc a
  st a, tmp
  clr a
  st a, data_value
pnat_loop:
  ldi a, 56
  ldi b, print_x_digit
  ldi c, pnat_ret_digit
  jmp do_call
pnat_ret_digit:
  ld a, data_value
  ld b, numX+1
  cmp a, b
  jnz pnat_no_point
  ldi a, "."
  st a, 0x3C
pnat_no_point:
  ld a, data_value
  inc a
  st a, data_value
  ld a, tmp
  dec a
  st a, tmp
  test a
  jnz pnat_loop
  jmp do_return
