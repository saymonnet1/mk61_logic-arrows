.bank 48
div_cmp:
  ld a, div_rem
  test a
  jnz dc_yes
  ldi b, div_rem+1
  ldi c, div_dvs
  ldi a, 8
  st a, div_count
dc_loop:
  ld a, b
  ld d, c
  cmp a, d
  jz dc_equal
  cmp a, d
  jc dc_less
  jmp dc_greater
dc_equal:
  inc b
  inc c
  ld a, div_count
  dec a
  st a, div_count
  test a
  jnz dc_loop
  jmp dc_yes
dc_less:
  clr a
  st a, data_value
  jmp do_return
dc_greater:
  ldi a, 1
  st a, data_value
  jmp do_return
dc_yes:
  ldi a, 1
  st a, data_value
  jmp do_return
