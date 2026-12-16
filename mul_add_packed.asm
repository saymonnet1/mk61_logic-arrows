.bank 38
mul_add_packed:
  clr a
  st a, mul_carry
  ldi a, 7
  st a, mul_i
  ldi a, 8
  st a, mul_count
  ld a, mul_shift
  ldi b, 7
  add a, b
  st a, mul_p
map_loop:
  ldi a, 39
  ldi b, get_prod_digit
  ldi c, map_ret_get
  jmp do_call
map_ret_get:
  ld a, mul_i
  ldi b, mul_ma
  add b, a
  ld a, b
  ld b, mul_digit
  add a, b
  ld b, mul_carry
  add a, b
  ldi b, 10
  cmp a, b
  jc map_no_carry
  sub a, b
  ldi b, 1
  st b, mul_carry
  jmp map_store
map_no_carry:
  ldi b, 0
  st b, mul_carry
map_store:
  st a, mul_digit
  ldi a, 39
  ldi b, set_prod_digit
  ldi c, map_ret_set
  jmp do_call
map_ret_set:
  ld a, mul_p
  dec a
  st a, mul_p
  ld a, mul_i
  dec a
  st a, mul_i
  ld a, mul_count
  dec a
  st a, mul_count
  test a
  jnz map_loop
  ld a, mul_carry
  test a
  jz map_done
  ldi a, 40
  ldi b, mul_propagate
  ldi c, map_ret_prop
  jmp do_call
map_ret_prop:
map_done:
  jmp do_return
