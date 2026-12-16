.bank 172
trig_dispatch:
  ld a, data_value
  ldi b, 0x19
  cmp a, b
  jc td_done
  ldi b, 0x1F
  cmp a, b
  jnc td_done
  ldi b, 0x19
  sub a, b
  st a, td_idx
  ldi b, td_banks
  add b, a
  ld a, b
  test a
  jz td_done
  st a, td_bank
  ld a, td_idx
  ldi b, td_addrs
  add b, a
  ld a, b
  st a, td_addr
  ld a, td_bank
  ld b, td_addr
  ldi c, td_ret
  jmp do_call
td_ret:
  jmp do_return
td_done:
  jmp do_return
td_idx db 0
td_bank db 0
td_addr db 0
; index = code - 0x19: asin, acos, atan, sin, cos, tan
td_banks db 176,177,171,188,189,185
td_addrs db asin_entry,acos_entry,atan_entry,sin_entry,cos_entry,tan_entry
