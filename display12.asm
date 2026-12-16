.bank 34
display:
  ldi a, 194
  ldi b, display4
  ldi c, disp12_ret
  jmp do_call
disp12_ret:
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
