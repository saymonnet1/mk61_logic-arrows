.bank 35
print_entry:
  ld a, status
  ldi b, ST_ENTRY_NEG
  and a, b
  jz pe_sign_pos
  ldi a, "-"
  st a, 0x3C
  jmp pe_sign_done
pe_sign_pos:
  ldi a, " "
  st a, 0x3C
pe_sign_done:
  ld a, entry_count_point
  ldi b, ENTRY_COUNT_MASK
  and a, b
  mov c, a
  ld d, entry_count_point
  ldi b, ENTRY_POINT_MASK
  and d, b
  mov a, d
  ldi b, ENTRY_POINT_NONE
  cmp a, b
  jz pe_no_point
  shr d
  shr d
  shr d
  shr d
  jmp pe_point_ready
pe_no_point:
  ldi d, 0xFF
pe_point_ready:
  st d, tmp
  mov a, d
  test a
  jnz pe_no_lead_point
  ldi a, "."
  st a, 0x3C
  ldi d, 0xFF
  st d, tmp
pe_no_lead_point:
  ldi b, prod
  test c
  jz pe_digits_done
pe_loop:
  ld a, b
  ldi d, 48
  add a, d
  st a, 0x3C
  inc b
  dec c
  ld d, tmp
  ldi a, 0xFF
  cmp d, a
  jz pe_no_point_update
  dec d
  mov a, d
  test a
  jnz pe_store_point
  ldi a, "."
  st a, 0x3C
  ldi d, 0xFF
pe_store_point:
  st d, tmp
pe_no_point_update:
  test c
  jnz pe_loop
pe_digits_done:
  ld a, status
  ldi b, ST_ENTRY_PHASE
  and a, b
  jnz pe_exp
  ld a, status2
  ldi b, ENTRY_EXP_MASK
  and a, b
  jz pe_done
pe_exp:
  ldi a, "^"
  st a, 0x3C
  ld a, status
  ldi b, ST_ENTRY_EXPNEG
  and a, b
  jz pe_exp_pos
  ldi a, "-"
  st a, 0x3C
  jmp pe_exp_sign_done
pe_exp_pos:
  ldi a, " "
  st a, 0x3C
pe_exp_sign_done:
  ld a, entry_exp
  st a, data_value
  ldi a, 34
  ldi b, print_2digit
  ldi c, pe_ret_2d
  jmp do_call
pe_ret_2d:
pe_done:
  jmp do_return
