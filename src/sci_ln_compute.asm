.bank 142
sci_ln_compute:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, slc_ret1
  jmp do_call
slc_ret1:
  clr a
  st a, numZ
  st a, numZ+1
  ldi a, 134
  ldi b, sci_m_minus_one
  ldi c, slc_ret2
  jmp do_call
slc_ret2:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, slc_ret3
  jmp do_call
slc_ret3:
  ldi a, 134
  ldi b, sci_m_plus_one
  ldi c, slc_ret4
  jmp do_call
slc_ret4:
  ldi a, 135
  ldi b, sci_div_x1_by_numx
  ldi c, slc_ret5
  jmp do_call
slc_ret5:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz slc_nonzero
  ldi a, 0x40
  st a, spare
  jmp do_return
slc_nonzero:
  ldi a, 0x30
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, slc_ret6
  jmp do_call
slc_ret6:
  ldi a, 135
  ldi b, sci_div_two_by_numx
  ldi c, slc_ret7
  jmp do_call
slc_ret7:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, slc_ret8
  jmp do_call
slc_ret8:
  clr a
  st a, spare
  jmp do_return
