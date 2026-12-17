.bank 51
div_finish:
  ld a, entry
  ld b, temp
  xor a, b
  st a, data_addr
  ld a, entry+1
  ld b, temp+1
  sub a, b
  ld b, div_q0
  test b
  jnz df_exp_ok
  dec a
df_exp_ok:
  st a, data_value
  ld a, data_addr
  st a, temp
  ld a, data_value
  st a, temp+1
  ldi a, 10
  ldi b, normalize_temp
  ldi c, df_ret_norm
  jmp do_call
df_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, df_ret_copy
  jmp do_call
df_ret_copy:
  jmp do_return
