.bank 189
cos_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, cos_ret1
  jmp do_call
cos_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, cos_ret2
  jmp do_call
cos_ret2:
  ldi a, 170
  ldi b, to_rad
  ldi c, cos_ret3
  jmp do_call
cos_ret3:
  ldi a, 182
  ldi b, trig_reduce
  ldi c, cos_ret4
  jmp do_call
cos_ret4:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz cos_zero_call
  ld a, const_ptr
  ldi b, 4
  and a, b
  jnz cos_half_call
  ldi a, 191
  ldi b, cos_post
  ldi c, cos_end
  jmp do_call
cos_zero_call:
  ldi a, 192
  ldi b, cos_zero
  ldi c, cos_end
  jmp do_call
cos_half_call:
  ldi a, 178
  ldi b, zero_numx
  ldi c, cos_end
  jmp do_call
cos_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, cos_ret5
  jmp do_call
cos_ret5:
  jmp do_return
