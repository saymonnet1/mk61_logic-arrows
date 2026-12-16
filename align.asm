.bank 13
align:
  ld a, entry+2
  test a
  jnz as_entry_nz
  ld a, temp+1
  st a, entry+1
as_entry_nz:
  ld a, temp+2
  test a
  jnz as_both_nz
  ld a, entry+1
  st a, temp+1
as_both_nz:
  ld a, entry+1
  ld b, temp+1
  cmp a, b
  jz as_exps_eq
  js as_temp_bigger
  ; entry exponent bigger
  ld a, entry+1
  st a, numY+1
  ld a, entry+1
  ld b, temp+1
  sub a, b
  st a, numY
  ldi a, temp+2
  st a, numY+2
  jmp as_clamp
as_temp_bigger:
  ld a, temp+1
  st a, numY+1
  ld a, temp+1
  ld b, entry+1
  sub a, b
  st a, numY
  ldi a, entry+2
  st a, numY+2
  jmp as_clamp
as_exps_eq:
  ld a, entry+1
  st a, numY+1
  clr a
  st a, numY
  jmp as_signs
as_clamp:
  ld a, numY
  ldi b, 8
  cmp a, b
  jc as_shift_loop
  ldi a, 8
  st a, numY
as_shift_loop:
  ld a, numY
  test a
  jz as_signs
  ld a, numY+2
  st a, ptr1
  ldi a, 9
  ldi b, shift_right
  ldi c, as_ret_shift
  jmp do_call
as_ret_shift:
  ld a, numY
  dec a
  st a, numY
  jmp as_shift_loop
as_signs:
  ldi a, 14
  ldi b, signop
  ldi c, as_ret_signop
  jmp do_call
as_ret_signop:
  jmp do_return
