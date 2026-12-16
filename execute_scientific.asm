.bank 98
execute_scientific:
  ld a, data_value
  ldi b, 0x31
  cmp a, b
  jz es_abs
  ldi b, 0x32
  cmp a, b
  jz es_sign
  ldi b, 0x34
  cmp a, b
  jz es_int
  ldi b, 0x35
  cmp a, b
  jz es_frac
  ldi b, 0x36
  cmp a, b
  jz es_max
  ldi b, 0x27
  cmp a, b
  jz es_error
  ldi b, 0x28
  cmp a, b
  jz es_error
  ldi b, 0x29
  cmp a, b
  jz es_error
  ldi a, 149
  ldi b, execute_k_extra
  ldi c, es_ret6
  jmp do_call
es_ret6:
  jmp do_return
es_abs:
  ldi a, 99
  ldi b, k_abs
  ldi c, es_ret1
  jmp do_call
es_ret1:
  jmp do_return
es_sign:
  ldi a, 99
  ldi b, k_sign
  ldi c, es_ret2
  jmp do_call
es_ret2:
  jmp do_return
es_int:
  ldi a, 102
  ldi b, k_int
  ldi c, es_ret3
  jmp do_call
es_ret3:
  jmp do_return
es_frac:
  ldi a, 103
  ldi b, k_frac
  ldi c, es_ret4
  jmp do_call
es_ret4:
  jmp do_return
es_max:
  ldi a, 105
  ldi b, kmax
  ldi c, es_ret5
  jmp do_call
es_ret5:
  jmp do_return
es_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
