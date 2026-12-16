.bank 166
rnd_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, rnd_ret1
  jmp do_call
rnd_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, rnd_ret2
  jmp do_call
rnd_ret2:
  ld a, numX+5
  shr a
  shr a
  shr a
  shr a
  st a, rnd_x7
  ldi a, 165
  ldi b, rnd_load_entry
  ldi c, rnd_ret3
  jmp do_call
rnd_ret3:
  ldi a, 165
  ldi b, rnd_copy_y_temp
  ldi c, rnd_ret4
  jmp do_call
rnd_ret4:
  ldi a, 13
  ldi b, align
  ldi c, rnd_ret5
  jmp do_call
rnd_ret5:
  ld a, rnd_x7
  st a, data_value
  ldi a, 131
  ldi b, sci_make_int_temp
  ldi c, rnd_ret6
  jmp do_call
rnd_ret6:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, rnd_ret7
  jmp do_call
rnd_ret7:
  ldi a, 13
  ldi b, align
  ldi c, rnd_ret8
  jmp do_call
rnd_ret8:
  ldi a, 167
  ldi b, rnd_part2
  ldi c, rnd_ret9
  jmp do_call
rnd_ret9:
  jmp do_return
rnd_x7 db 0
