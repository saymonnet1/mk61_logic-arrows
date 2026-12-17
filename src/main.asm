.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ldi a, 34
  ldi b, display
  ldi c, main_ret_disp0
  jmp do_call
main_ret_disp0:
main_loop:
  ld a, 0x3E
  test a
  jz main_loop
  st a, data_addr
  ldi a, 63
  ldi b, map_key
  ldi c, main_ret_map
  jmp do_call
main_ret_map:
  ld a, data_value
  ldi b, 0xFF
  cmp a, b
  jz main_loop
  ldi a, 27
  ldi b, process_key
  ldi c, main_ret_proc
  jmp do_call
main_ret_proc:
  ldi a, 34
  ldi b, display
  ldi c, main_ret_disp
  jmp do_call
main_ret_disp:
  jmp main_loop
