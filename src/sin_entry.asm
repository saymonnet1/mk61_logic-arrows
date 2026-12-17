.bank 188
sin_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, sin_ret1
  jmp do_call
sin_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, sin_ret2
  jmp do_call
sin_ret2:
  ldi a, 170
  ldi b, to_rad
  ldi c, sin_ret3
  jmp do_call
sin_ret3:
  ldi a, 182
  ldi b, trig_reduce
  ldi c, sin_ret4
  jmp do_call
sin_ret4:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz sin_zero_call
  ld a, const_ptr
  ldi b, 4
  and a, b
  jnz sin_half_call
  ldi a, 190
  ldi b, sin_post
  ldi c, sin_end
  jmp do_call
sin_half_call:
  ldi a, 192
  ldi b, sin_halfpi
  ldi c, sin_end
  jmp do_call
sin_zero_call:
  ldi a, 178
  ldi b, zero_numx
  ldi c, sin_end
  jmp do_call
sin_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, sin_ret5
  jmp do_call
sin_ret5:
  jmp do_return
