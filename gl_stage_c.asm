.bank 129
gl_stage_c:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, gsc_ret1
  jmp do_call
gsc_ret1:
  ldi a, 121
  ldi b, copy_x1_temp
  ldi c, gsc_ret2
  jmp do_call
gsc_ret2:
  ld a, gl_param
  ldi b, 0x20
  and a, b
  jz gsc_noflip
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
gsc_noflip:
  ldi a, 13
  ldi b, align
  ldi c, gsc_ret3
  jmp do_call
gsc_ret3:
  jmp do_return
