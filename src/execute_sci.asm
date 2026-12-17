.bank 145
execute_sci:
  ld a, data_value
  ldi b, 0x15
  cmp a, b
  jc exs_noop
  ldi b, 0x1F
  cmp a, b
  jc exs_in_range
  ldi b, 0x24
  cmp a, b
  jnz exs_noop
  ldi a, 10
  jmp exs_lookup
exs_in_range:
  ld a, data_value
  ldi b, 0x15
  sub a, b
exs_lookup:
  ldi b, exs_table
  add b, a
  ld a, b
  jmp a
exs_noop:
  jmp do_return
exs_tenpow:
  ldi a, 144
  ldi b, tenpow_entry
  ldi c, exs_ret1
  jmp do_call
exs_ret1:
  jmp do_return
exs_exp:
  ldi a, 144
  ldi b, exp_entry
  ldi c, exs_ret2
  jmp do_call
exs_ret2:
  jmp do_return
exs_lg:
  ldi a, 139
  ldi b, lg_entry
  ldi c, exs_ret3
  jmp do_call
exs_ret3:
  jmp do_return
exs_ln:
  ldi a, 138
  ldi b, ln_entry
  ldi c, exs_ret4
  jmp do_call
exs_ret4:
  jmp do_return
exs_pow:
  ldi a, 147
  ldi b, pow_entry
  ldi c, exs_ret5
  jmp do_call
exs_ret5:
  jmp do_return
exs_trig:
  ldi a, 172
  ldi b, trig_dispatch
  ldi c, exs_ret6
  jmp do_call
exs_ret6:
  jmp do_return
exs_table db exs_tenpow, exs_exp, exs_lg, exs_ln, exs_trig, exs_trig, exs_trig, exs_trig, exs_trig, exs_trig, exs_pow
