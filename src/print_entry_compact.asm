.bank 197
print_entry_compact:
  ld a, status
  ldi b, ST_ENTRY_NEG
  and a, b
  jz pec_pos
  ldi a, "-"
  st a, 0x3C
  jmp pec_sign_done
pec_pos:
  ldi a, " "
  st a, 0x3C
pec_sign_done:
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  ; Показываем не более 7 цифр мантиссы и в компактном вводе с порядком.
  ldi b, 7
  cmp a, b
  jc pec_count_ok
  ldi a, 7
pec_count_ok:
  mov c, a
  ldi b, prod
  test c
  jz pec_exp
pec_loop:
  ld a, b
  ldi d, 48
  add a, d
  st a, 0x3C
  inc b
  dec c
  test c
  jnz pec_loop
pec_exp:
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  and a, b
  jz pec_exp_pos
  ldi a, "-"
  st a, 0x3C
  jmp pec_exp_sign_done
pec_exp_pos:
  ldi a, "+"
  st a, 0x3C
pec_exp_sign_done:
  ld a, entry_exp
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, pec_ret
  jmp do_call
pec_ret:
  jmp do_return
