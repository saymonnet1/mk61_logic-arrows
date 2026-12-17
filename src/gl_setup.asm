.bank 124
gl_eval:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, gse_ret1
  jmp do_call
gse_ret1:
  ldi a, 125
  ldi b, gl_make_dy
  ldi c, gse_ret2
  jmp do_call
gse_ret2:
  ldi a, 125
  ldi b, gl_make_y0
  ldi c, gse_ret3
  jmp do_call
gse_ret3:
  ldi a, 124
  ldi b, gl_init_y
  ldi c, gse_ret4
  jmp do_call
gse_ret4:
  ldi a, 126
  ldi b, gl_driver
  ldi c, gse_ret5
  jmp do_call
gse_ret5:
  jmp do_return
gl_init_y:
  ldi a, 122
  ldi b, copy_numz_numx
  ldi c, gse_ret6
  jmp do_call
gse_ret6:
  ld a, numX+1
  inc a
  st a, numX+1
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, gse_ret7
  jmp do_call
gse_ret7:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, gse_ret8
  jmp do_call
gse_ret8:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, gse_ret9
  jmp do_call
gse_ret9:
  jmp do_return
