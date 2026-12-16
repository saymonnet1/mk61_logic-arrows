.bank 126
gl_driver:
  ldi a, 9
  st a, gdr_k
gdr_loop:
  ld a, gdr_k
  st a, data_value
  ldi a, 127
  ldi b, gl_stage_a
  ldi c, gdr_ret1
  jmp do_call
gdr_ret1:
  ld a, gdr_k
  st a, data_value
  ldi a, 128
  ldi b, gl_stage_b
  ldi c, gdr_ret2
  jmp do_call
gdr_ret2:
  ldi a, 129
  ldi b, gl_stage_c
  ldi c, gdr_ret3
  jmp do_call
gdr_ret3:
  ld a, gdr_k
  dec a
  st a, gdr_k
  jnz gdr_loop
  jmp do_return
gdr_k db 0
