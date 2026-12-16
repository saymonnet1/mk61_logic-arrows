.bank 173
atan_eval:
  ; nonzero input; |X| > 1?
  ld a, numX+1
  test a
  js ae_notbig
  jz ae_e0
  jmp ae_big
ae_e0:
  ld a, numX+2
  ldi b, 0x10
  cmp a, b
  jnz ae_big
  ld a, numX+3
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz ae_big
  jmp ae_notbig
ae_notbig:
  ldi a, 0x10
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, ae_ret1
  jmp do_call
ae_ret1:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, ae_ret2
  jmp do_call
ae_ret2:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ae_ret3
  jmp do_call
ae_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, ae_ret4
  jmp do_call
ae_ret4:
  jmp do_return
ae_big:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, ae_ret5
  jmp do_call
ae_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, ae_ret6
  jmp do_call
ae_ret6:
  ldi a, 45
  ldi b, div_main
  ldi c, ae_ret7
  jmp do_call
ae_ret7:
  ldi a, 174
  ldi b, atan_big
  ldi c, ae_ret8
  jmp do_call
ae_ret8:
  jmp do_return
