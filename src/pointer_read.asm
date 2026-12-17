.bank 87
pointer_read:
  ; input data_value = n; output data_value = index or ST_ERROR
  ld a, data_value
  st a, reg_idx
  ldi a, 65
  ldi b, reg_set_addr
  ldi c, prd_ret1
  jmp do_call
prd_ret1:
  ldi a, temp
  st a, ptr1
  ldi a, 65
  ldi b, reg_read6
  ldi c, prd_ret2
  jmp do_call
prd_ret2:
  ldi a, 85
  ldi b, number_to_index
  ldi c, prd_ret3
  jmp do_call
prd_ret3:
  jmp do_return
