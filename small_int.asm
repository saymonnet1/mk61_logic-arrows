.bank 86
small_int_to_temp:
  ; input data_value = value 0..14; writes 6-byte number to temp
  clr a
  st a, temp
  st a, temp+1
  st a, temp+2
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ld a, data_value
  test a
  jz sit_done
  ldi b, 10
  cmp a, b
  jc sit_one_digit
  ldi a, 1
  st a, temp+1
  ld a, data_value
  ldi b, 10
  sub a, b
  ldi b, 0x10
  add a, b
  st a, temp+2
  jmp sit_done
sit_one_digit:
  ld a, data_value
  shl a
  shl a
  shl a
  shl a
  st a, temp+2
sit_done:
  jmp do_return

write_reg_small:
  ; input pending_base = n, data_value = value
  ldi a, 86
  ldi b, small_int_to_temp
  ldi c, wrs_ret1
  jmp do_call
wrs_ret1:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, wrs_ret2
  jmp do_call
wrs_ret2:
  ldi a, temp
  st a, ptr1
  ldi a, 65
  ldi b, reg_write6
  ldi c, wrs_ret3
  jmp do_call
wrs_ret3:
  jmp do_return
