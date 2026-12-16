.bank 116
sqrt_compare:
  ldi b, prod
  ldi c, sqrt_n
  ldi a, 8
  st a, scm_count
scm_loop:
  ld a, b
  mov d, a
  ld a, c
  cmp d, a
  jz scm_equal
  jc scm_less
  ldi a, 1
  st a, data_value
  jmp do_return
scm_less:
  clr a
  st a, data_value
  jmp do_return
scm_equal:
  inc b
  inc c
  ld a, scm_count
  dec a
  st a, scm_count
  test a
  jnz scm_loop
  ldi a, 2
  st a, data_value
  jmp do_return
scm_count db 0
