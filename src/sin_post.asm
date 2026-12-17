.bank 190
sin_post:
  ldi a, 0x20
  st a, spare
  ldi a, 124
  ldi b, gl_eval
  ldi c, sp_ret1
  jmp do_call
sp_ret1:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sp_ret2
  jmp do_call
sp_ret2:
  ldi a, 117
  ldi b, copy_numx_entry
  ldi c, sp_ret3
  jmp do_call
sp_ret3:
  ldi a, 37
  ldi b, mul_main
  ldi c, sp_ret4
  jmp do_call
sp_ret4:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, sp_ret5
  jmp do_call
sp_ret5:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sp_ret6
  jmp do_call
sp_ret6:
  ldi a, 13
  ldi b, align
  ldi c, sp_ret7
  jmp do_call
sp_ret7:
  ldi a, 117
  ldi b, copy_numx_x1
  ldi c, sp_ret8
  jmp do_call
sp_ret8:
  ldi a, 181
  ldi b, sqrt_raw
  ldi c, sp_ret9
  jmp do_call
sp_ret9:
  ldi a, 123
  ldi b, load_one_entry
  ldi c, sp_ret10
  jmp do_call
sp_ret10:
  ldi a, 117
  ldi b, copy_numx_temp
  ldi c, sp_ret11
  jmp do_call
sp_ret11:
  ldi a, 45
  ldi b, div_main
  ldi c, sp_ret12
  jmp do_call
sp_ret12:
  ld a, const_ptr
  ldi b, 1
  and a, b
  mov c, a
  ld a, const_ptr
  ldi b, 2
  and a, b
  shr a
  xor a, c
  test a
  jz sp_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
sp_done:
  jmp do_return
