.bank 103
k_frac:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, kf_ret1
  jmp do_call
kf_ret1:
  ld a, numX+1
  test a
  js kf_keep
  ldi b, 7
  cmp a, b
  jnc kf_zero
  inc a
  st a, kf_count
  ldi a, numX+2
  st a, ptr1
kf_shift_loop:
  ld a, kf_count
  test a
  jz kf_after_shift
  ldi a, 106
  ldi b, shift_left_nibble
  ldi c, kf_ret2
  jmp do_call
kf_ret2:
  ld a, kf_count
  dec a
  st a, kf_count
  jmp kf_shift_loop
kf_after_shift:
  ldi a, 0xFF
  st a, numX+1
  ldi a, numX
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kf_ret3
  jmp do_call
kf_ret3:
  ldi a, 10
  ldi b, normalize_temp
  ldi c, kf_ret4
  jmp do_call
kf_ret4:
  ldi a, temp
  st a, ptr1
  ldi a, numX
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, kf_ret5
  jmp do_call
kf_ret5:
  jmp kf_keep
kf_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
kf_keep:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
kf_count db 0
