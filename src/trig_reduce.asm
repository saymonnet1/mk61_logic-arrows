.bank 182
trig_reduce:
  ldi a, 150
  ldi b, ks_save_x
  ldi c, tr1_ret1
  jmp do_call
tr1_ret1:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tr1_ret2
  jmp do_call
tr1_ret2:
  ldi a, t_pi
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_temp
  ldi c, tr1_ret3
  jmp do_call
tr1_ret3:
  ldi a, 45
  ldi b, div_main
  ldi c, tr1_ret4
  jmp do_call
tr1_ret4:
  ld a, numX
  st a, red_qneg
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, tr1_ret5
  jmp do_call
tr1_ret5:
  ldi a, t_half
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_temp
  ldi c, tr1_ret6
  jmp do_call
tr1_ret6:
  ld a, red_qneg
  test a
  jz tr1_ret7
  ld a, temp
  ldi b, 1
  xor a, b
  st a, temp
tr1_ret7:
  ldi a, 13
  ldi b, align
  ldi c, tr1_ret8
  jmp do_call
tr1_ret8:
  ldi a, 102
  ldi b, k_int
  ldi c, tr1_ret9
  jmp do_call
tr1_ret9:
  ldi a, 121
  ldi b, copy_numx_numz
  ldi c, tr1_ret10
  jmp do_call
tr1_ret10:
  ldi a, 183
  ldi b, trig_reduce2
  ldi c, tr1_ret11
  jmp do_call
tr1_ret11:
  jmp do_return
red_qneg db 0
