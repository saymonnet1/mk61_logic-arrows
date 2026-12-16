.bank 80
decrement_reg_first:
  ld a, data_value
  st a, dec_reg
  ldi a, 60
  ldi b, save_x
  ldi c, drf_ret1
  jmp do_call
drf_ret1:
  ldi a, 60
  ldi b, save_y
  ldi c, drf_ret2
  jmp do_call
drf_ret2:
  ld a, dec_reg
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, drf_ret3
  jmp do_call
drf_ret3:
  ldi a, entry
  st a, ptr1
  ldi a, 65
  ldi b, reg_read6
  ldi c, drf_ret4
  jmp do_call
drf_ret4:
  ldi a, 1
  st a, temp
  clr a
  st a, temp+1
  ldi a, 0x10
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, align
  ldi c, drf_ret5
  jmp do_call
drf_ret5:
  ld a, dec_reg
  st a, pending_base
  ldi a, 81
  ldi b, decrement_reg_second
  ldi c, drf_ret6
  jmp do_call
drf_ret6:
  jmp do_return
dec_reg db 0
