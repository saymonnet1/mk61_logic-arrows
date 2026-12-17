.bank 20
entry_finish:
  ; normalize via temp
  ldi a, entry
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ef_ret_copy1
  jmp do_call
ef_ret_copy1:
  ldi a, 10
  ldi b, normalize_temp
  ldi c, ef_ret_norm
  jmp do_call
ef_ret_norm:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, ef_ret_copy2
  jmp do_call
ef_ret_copy2:
  ld a, status
  ldi b, ST_FIN_CLEAR
  and a, b
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
