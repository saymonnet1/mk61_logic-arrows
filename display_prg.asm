.bank 73
display_prg:
  ldi a, "P"
  st a, 0x3C
  ldi a, "R"
  st a, 0x3C
  ldi a, "G"
  st a, 0x3C
  ldi a, " "
  st a, 0x3C
  ld a, pc
  ldi b, 100
  cmp a, b
  jc dp_pc_small
  ldi a, "1"
  st a, 0x3C
  ld a, pc
  ldi b, 100
  sub a, b
  st a, data_value
  jmp dp_pc_print
dp_pc_small:
  ld a, pc
  st a, data_value
dp_pc_print:
  ldi a, 34
  ldi b, print_2digit
  ldi c, dp_ret1
  jmp do_call
dp_ret1:
  ldi a, " "
  st a, 0x3C
  ld a, pc
  ldi b, 105
  cmp a, b
  jc dp_read_code
  clr a
  st a, data_value
  jmp dp_code_ready
dp_read_code:
  ldi a, 69
  ldi b, prog_read_pc
  ldi c, dp_ret2
  jmp do_call
dp_ret2:
dp_code_ready:
  ld a, data_value
  st a, tmp
  ldi a, 2
  ldi b, print_hex
  ldi c, dp_ret3
  jmp do_call
dp_ret3:
  jmp do_return
