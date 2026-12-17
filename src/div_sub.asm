.bank 49
div_sub:
  clr a
  st a, div_borrow
  ldi b, div_rem+8
  ldi c, div_dvs+7
  ldi a, 8
  st a, div_count
ds_loop:
  ld a, b
  st a, div_tmp
  ld d, c
  ld a, div_borrow
  add a, d
  mov d, a
  ld a, div_tmp
  cmp a, d
  jc ds_underflow
  sub a, d
  st a, b
  clr a
  st a, div_borrow
  jmp ds_next
ds_underflow:
  st d, div_tmp2
  ld a, div_tmp
  ldi d, 10
  add a, d
  ld d, div_tmp2
  sub a, d
  st a, b
  ldi a, 1
  st a, div_borrow
ds_next:
  dec b
  dec c
  ld a, div_count
  dec a
  st a, div_count
  test a
  jnz ds_loop
  ld a, div_borrow
  test a
  jz ds_done
  ld a, div_rem
  dec a
  st a, div_rem
ds_done:
  jmp do_return
