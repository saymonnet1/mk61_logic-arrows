.bank 165
rnd_state db 0,0,0,0,0,0
rnd_load_entry:
  ldi b, rnd_state
  ldi c, entry
  ldi d, 6
rnd_le_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz rnd_le_loop
  jmp do_return
rnd_save_x:
  ldi b, numX
  ldi c, rnd_state
  ldi d, 6
rnd_sx_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz rnd_sx_loop
  jmp do_return
rnd_copy_y_temp:
  ldi b, numY
  ldi c, temp
  ldi d, 6
rnd_cy_loop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz rnd_cy_loop
  jmp do_return
