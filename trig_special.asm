.bank 192
sin_halfpi:
  ld a, const_ptr
  st a, sh_flags
  ldi a, t_one
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, sh_ret1
  jmp do_call
sh_ret1:
  ld a, sh_flags
  ldi b, 1
  and a, b
  mov c, a
  ld a, sh_flags
  ldi b, 2
  and a, b
  shr a
  xor a, c
  test a
  jz sh_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
sh_done:
  jmp do_return
cos_zero:
  ld a, const_ptr
  st a, cz_flags
  ldi a, t_one
  st a, const_ptr
  ldi a, 168
  ldi b, t_load_numx
  ldi c, cz_ret1
  jmp do_call
cz_ret1:
  ld a, cz_flags
  ldi b, 1
  and a, b
  test a
  jz cz_done
  ld a, numX
  ldi b, 1
  xor a, b
  st a, numX
cz_done:
  jmp do_return
sh_flags db 0
cz_flags db 0
