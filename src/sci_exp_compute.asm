.bank 143
sci_exp_compute:
  ldi a, 140
  ldi b, sci_exp_reduce
  ldi c, ecm_ret1
  jmp do_call
ecm_ret1:
  ld a, data_value
  st a, ecm_n
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz ecm_zero
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, ecm_ret2
  jmp do_call
ecm_ret2:
  ldi a, 123
  ldi b, load_two_temp
  ldi c, ecm_ret3
  jmp do_call
ecm_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, ecm_ret4
  jmp do_call
ecm_ret4:
  clr a
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, ecm_ret5
  jmp do_call
ecm_ret5:
  ldi a, 141
  ldi b, sci_exp_post
  ldi c, ecm_ret6
  jmp do_call
ecm_ret6:
  jmp ecm_scale
ecm_zero:
  clr a
  st a, numX
  st a, numX+1
  ldi a, 0x10
  st a, numX+2
  clr a
  st a, numX+3
  st a, numX+4
  st a, numX+5
ecm_scale:
  ld a, ecm_n
  st a, data_value
  ldi a, 133
  ldi b, sci_scale_check
  ldi c, ecm_ret7
  jmp do_call
ecm_ret7:
  jmp do_return
ecm_n db 0
