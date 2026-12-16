.bank 196
print_scientific12:
  clr a
  st a, data_value
  ld a, data_addr
  inc a
  ; Не более 7 цифр мантиссы: строка должна помещаться в 11 столбцов,
  ; чтобы на терминале 12×4 не срабатывал перенос на 12-м символе.
  ldi b, 7
  cmp a, b
  jc ps12_count_ok
  ldi a, 7
ps12_count_ok:
  st a, ps12_count
ps12_mant:
  ldi a, 56
  ldi b, print_x_digit
  ldi c, ps12_ret1
  jmp do_call
ps12_ret1:
  ld a, data_value
  inc a
  st a, data_value
  ld a, ps12_count
  dec a
  st a, ps12_count
  jnz ps12_mant
  ld a, numX+1
  test a
  js ps12_neg
  ldi a, "+"
  st a, 0x3C
  ld a, numX+1
  jmp ps12_exp
ps12_neg:
  ldi a, "-"
  st a, 0x3C
  ld a, numX+1
  not a
  inc a
ps12_exp:
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, ps12_ret2
  jmp do_call
ps12_ret2:
  jmp do_return
ps12_count db 0
