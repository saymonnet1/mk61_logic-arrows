.bank 128
gl_stage_b:
  ld a, data_value
  shl a
  shl a
  shl a
  shl a
  st a, temp+2
  clr a
  st a, temp
  st a, temp+1
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 121
  ldi b, copy_numz_entry
  ldi c, gsb_ret1
  jmp do_call
gsb_ret1:
  ldi a, 37
  ldi b, mul_main
  ldi c, gsb_ret2
  jmp do_call
gsb_ret2:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, gsb_ret3
  jmp do_call
gsb_ret3:
  ldi a, 121
  ldi b, copy_numt_temp
  ldi c, gsb_ret4
  jmp do_call
gsb_ret4:
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
  ldi a, 13
  ldi b, align
  ldi c, gsb_ret5
  jmp do_call
gsb_ret5:
  jmp do_return
