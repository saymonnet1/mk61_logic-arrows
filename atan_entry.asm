.bank 171
atan_entry:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, atn_ret1
  jmp do_call
atn_ret1:
  ldi a, 130
  ldi b, sci_begin
  ldi c, atn_ret2
  jmp do_call
atn_ret2:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz atn_zero
  ldi a, 173
  ldi b, atan_eval
  ldi c, atn_ret3
  jmp do_call
atn_ret3:
  ldi a, 169
  ldi b, from_rad
  ldi c, atn_ret4
  jmp do_call
atn_ret4:
  jmp atn_end
atn_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
atn_end:
  ldi a, 130
  ldi b, sci_end
  ldi c, atn_ret5
  jmp do_call
atn_ret5:
  jmp do_return
