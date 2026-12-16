.bank 13
addsub_math:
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
  ld a, entry
  ld b, temp
  cmp a, b
  jnz as_diff_sign
  ldi a, 8
  ldi b, add_mant
  ldi c, as_ret_add
  jmp do_call
as_ret_add:
  ld a, numY+5
  st a, numY+3
  jmp as_finish
as_diff_sign:
  ldi a, entry+2
  st a, ptr1
  ldi a, temp+2
  st a, ptr2
  ldi a, 7
  ldi b, compare_mant
  ldi c, as_ret_cmp
  jmp do_call
as_ret_cmp:
  ld a, numY+5
  test a
  jz as_call_sub
  ldi b, 1
  cmp a, b
  jz as_call_sub
  ldi a, entry
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, as_ret_swap
  jmp do_call
as_ret_swap:
as_call_sub:
  ldi a, 11
  ldi b, sub_mant
  ldi c, as_ret_sub
  jmp do_call
as_ret_sub:
  clr a
  st a, numY+5
as_finish:
  ldi a, 14
  ldi b, finish_result
  ldi c, as_ret_finish
  jmp do_call
as_ret_finish:
  jmp do_return
