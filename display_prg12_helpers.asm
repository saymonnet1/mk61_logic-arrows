.bank 199
dp_print_byte:
  ld a, data_value
  st a, dp_byte
  shr a
  shr a
  shr a
  shr a
  ldi b, 0x0F
  cmp a, b
  jz dpb_highF
  ldi b, dp_symbols
  add b, a
  ld a, b
  st a, 0x3C
  jmp dpb_low
dpb_highF:
  ldi a, "L"
  st a, 0x3C
dpb_low:
  ld a, dp_byte
  ldi b, 0x0F
  and a, b
  ldi b, dp_symbols
  add b, a
  ld a, b
  st a, 0x3C
  jmp do_return
dp_byte db 0
dp_symbols db 48,49,50,51,52,53,54,55,56,57,45,76,67,68,69,32
