.bank 130
sci_begin:
  ld a, spare
  st a, sb_spare
  ldi a, 60
  ldi b, save_y
  ldi c, sb_ret1
  jmp do_call
sb_ret1:
  ldi a, 113
  ldi b, save_z
  ldi c, sb_ret2
  jmp do_call
sb_ret2:
  ldi a, 113
  ldi b, save_t
  ldi c, sb_ret3
  jmp do_call
sb_ret3:
  ldi b, numX
  ldi c, sb_xsave
  ldi d, 6
sb_xloop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz sb_xloop
  jmp do_return
sci_end:
  ldi b, sb_xsave
  ldi c, numX1
  ldi d, 6
sb_eloop:
  ld a, b
  st a, c
  inc b
  inc c
  dec d
  jnz sb_eloop
  ldi a, 113
  ldi b, restore_t
  ldi c, sb_ret4
  jmp do_call
sb_ret4:
  ldi a, 113
  ldi b, restore_z
  ldi c, sb_ret5
  jmp do_call
sb_ret5:
  ldi a, 60
  ldi b, restore_y
  ldi c, sb_ret6
  jmp do_call
sb_ret6:
  ld a, sb_spare
  st a, spare
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
sb_xsave db 0,0,0,0,0,0
sb_spare db 0
