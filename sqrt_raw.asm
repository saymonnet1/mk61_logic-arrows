.bank 181
sqrt_raw:
  ldi a, 108
  ldi b, sqrt_init
  ldi c, sraw_ret1
  jmp do_call
sraw_ret1:
  ldi a, 3
  st a, sraw_count
sraw_loop:
  ldi a, 109
  ldi b, sqrt_newton
  ldi c, sraw_ret2
  jmp do_call
sraw_ret2:
  ld a, sraw_count
  dec a
  st a, sraw_count
  jnz sraw_loop
  ldi a, 112
  ldi b, sqrt_correct
  ldi c, sraw_ret3
  jmp do_call
sraw_ret3:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sraw_count db 0
