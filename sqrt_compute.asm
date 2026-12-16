.bank 107
sqrt_compute:
  ldi a, 60
  ldi b, save_y
  ldi c, sqc_ret1
  jmp do_call
sqc_ret1:
  ldi a, 113
  ldi b, save_z
  ldi c, sqc_ret2
  jmp do_call
sqc_ret2:
  ldi a, 113
  ldi b, save_t
  ldi c, sqc_ret3
  jmp do_call
sqc_ret3:
  ldi a, 108
  ldi b, sqrt_init
  ldi c, sqc_ret4
  jmp do_call
sqc_ret4:
  ldi a, 3
  st a, sqc_count
sqc_loop:
  ldi a, 109
  ldi b, sqrt_newton
  ldi c, sqc_ret5
  jmp do_call
sqc_ret5:
  ld a, sqc_count
  dec a
  st a, sqc_count
  jnz sqc_loop
  ldi a, 112
  ldi b, sqrt_correct
  ldi c, sqc_ret6
  jmp do_call
sqc_ret6:
  ldi a, 113
  ldi b, restore_t
  ldi c, sqc_ret7
  jmp do_call
sqc_ret7:
  ldi a, 113
  ldi b, restore_z
  ldi c, sqc_ret8
  jmp do_call
sqc_ret8:
  ldi a, 60
  ldi b, restore_y
  ldi c, sqc_ret9
  jmp do_call
sqc_ret9:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sqc_count db 0
