.bank 34
display:
  ldi a, 0x0C
  st a, 0x3C
  ldi a, 0x0D
  st a, 0x3C
  ld a, status
  ldi b, ST_MODE
  and a, b
  jnz disp_prg
  ldi a, "X"
  st a, 0x3C
  ldi a, "="
  st a, 0x3C
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz disp_value
  ldi a, 35
  ldi b, print_entry
  ldi c, disp_ret1
  jmp do_call
disp_ret1:
  jmp do_return
disp_value:
  ldi a, 53
  ldi b, print_number
  ldi c, disp_ret2
  jmp do_call
disp_ret2:
  jmp do_return
disp_prg:
  ldi a, 73
  ldi b, display_prg
  ldi c, disp_ret_prg
  jmp do_call
disp_ret_prg:
  jmp do_return
print_2digit:
  ld a, data_value
  mov d, a
  ldi b, 0
  ldi c, 10
p2_loop:
  cmp d, c
  jc p2_done
  sub d, c
  inc b
  jmp p2_loop
p2_done:
  mov a, b
  ldi b, 48
  add a, b
  st a, 0x3C
  mov a, d
  ldi b, 48
  add a, b
  st a, 0x3C
  jmp do_return
