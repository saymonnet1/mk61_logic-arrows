.bank 169
from_rad:
  ld a, status2
  ldi b, 3
  and a, b
  jz fr_done
  ldi b, 1
  cmp a, b
  jz fr_grad
  ldi a, t_180
  jmp fr_set
fr_grad:
  ldi a, t_200
fr_set:
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_entry
  ldi c, fr_ret1
  jmp do_call
fr_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, fr_ret2
  jmp do_call
fr_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, fr_ret3
  jmp do_call
fr_ret3:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, fr_ret4
  jmp do_call
fr_ret4:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_temp
  ldi c, fr_ret5
  jmp do_call
fr_ret5:
  ldi a, 45
  ldi b, div_main
  ldi c, fr_ret6
  jmp do_call
fr_ret6:
fr_done:
  jmp do_return
