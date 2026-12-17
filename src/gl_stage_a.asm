.bank 127
gl_stage_a:
  ld a, gl_param
  ldi b, 0x10
  and a, b
  jnz gsa_p1
  clr a
  st a, entry
  st a, entry+1
  ldi a, 0x10
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  jmp gsa_div
gsa_p1:
  ldi b, 9
  ld a, data_value
  sub b, a
  shl b
  ldi a, gsa_sq_tab
  add b, a
  ld a, b
  st a, entry+2
  inc b
  ld a, b
  st a, entry+1
  clr a
  st a, entry
  st a, entry+3
  st a, entry+4
  st a, entry+5
gsa_div:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, gsa_ret1
  jmp do_call
gsa_ret1:
  ldi a, 45
  ldi b, div_main
  ldi c, gsa_ret2
  jmp do_call
gsa_ret2:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, gsa_ret3
  jmp do_call
gsa_ret3:
  jmp do_return
gsa_sq_tab db 0x81,1, 0x64,1, 0x49,1, 0x36,1, 0x25,1, 0x16,1, 0x90,0, 0x40,0, 0x10,0
