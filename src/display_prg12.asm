.bank 198
display_prg12:
  ld a, pc
  st a, dp_addr
  ldi a, 3
  st a, dp_count
dpp_loop:
  ldi a, 198
  ldi b, dp_print_field
  ldi c, dpp_ret
  jmp do_call
dpp_ret:
  ldi a, " "
  st a, 0x3C
  ld a, dp_addr
  dec a
  st a, dp_addr
  ld a, dp_count
  dec a
  st a, dp_count
  jnz dpp_loop
  ld a, pc
  ldi b, 100
  cmp a, b
  jc dpp_addr_small
  ldi a, "L"
  st a, 0x3C
  ld a, pc
  ldi b, 100
  sub a, b
  ldi b, 48
  add a, b
  st a, 0x3C
  jmp do_return
dpp_addr_small:
  ld a, pc
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, dpp_ret_addr
  jmp do_call
dpp_ret_addr:
  jmp do_return

dp_print_field:
  ld a, dp_addr
  test a
  jz dpf_blank
  ldi b, 105
  cmp a, b
  jnc dpf_blank
  ld a, dp_addr
  ldi b, progmem
  add a, b
  st a, data_addr
  ldi a, 111
  ldi b, prog_read_stub
  ldi c, dpf_ret_read
  jmp do_call
dpf_ret_read:
  ldi a, 199
  ldi b, dp_print_byte
  ldi c, dpf_ret_byte
  jmp do_call
dpf_ret_byte:
  jmp do_return
dpf_blank:
  ldi a, " "
  st a, 0x3C
  st a, 0x3C
  jmp do_return
dp_addr db 0
dp_count db 0
