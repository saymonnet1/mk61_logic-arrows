.bank 81
decrement_reg_second:
  ld a, pending_base
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, drs_ret1
  jmp do_call
drs_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, 65
  ldi b, reg_write6
  ldi c, drs_ret2
  jmp do_call
drs_ret2:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz drs_zero
  ldi a, 1
  st a, drs_nz
  jmp drs_restore
drs_zero:
  clr a
  st a, drs_nz
drs_restore:
  ldi a, 60
  ldi b, restore_y
  ldi c, drs_ret3
  jmp do_call
drs_ret3:
  ldi a, 60
  ldi b, restore_x
  ldi c, drs_ret4
  jmp do_call
drs_ret4:
  ld a, drs_nz
  st a, data_value
  jmp do_return
drs_nz db 0
