.bank 170
to_rad:
  ld a, status2
  ldi b, 3
  and a, b
  jz tr_done
  ldi b, 1
  cmp a, b
  jz tr_grad
  ldi a, t_180
  jmp tr_set
tr_grad:
  ldi a, t_200
tr_set:
  st a, const_ptr
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tr_ret1
  jmp do_call
tr_ret1:
  ldi a, 168
  ldi b, t_load_temp
  ldi c, tr_ret2
  jmp do_call
tr_ret2:
  ldi a, 45
  ldi b, div_main
  ldi c, tr_ret3
  jmp do_call
tr_ret3:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, tr_ret4
  jmp do_call
tr_ret4:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, tr_ret5
  jmp do_call
tr_ret5:
  ldi a, 37
  ldi b, mul_main
  ldi c, tr_ret6
  jmp do_call
tr_ret6:
tr_done:
  jmp do_return
