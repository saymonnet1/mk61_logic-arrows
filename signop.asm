.bank 14
signop:
  ld a, entry
  ld b, temp
  cmp a, b
  jnz sop_diff_sign
  ldi a, 8
  ldi b, add_mant
  ldi c, sop_ret_add
  jmp do_call
sop_ret_add:
  jmp sop_finish
sop_diff_sign:
  ldi a, entry+2
  st a, ptr1
  ldi a, temp+2
  st a, ptr2
  ldi a, 7
  ldi b, compare_mant
  ldi c, sop_ret_cmp
  jmp do_call
sop_ret_cmp:
  ld a, numY+5
  test a
  jz sop_call_sub
  ldi b, 1
  cmp a, b
  jz sop_call_sub
  ldi a, entry
  st a, ptr1
  ldi a, temp
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, sop_ret_swap
  jmp do_call
sop_ret_swap:
sop_call_sub:
  ldi a, 11
  ldi b, sub_mant
  ldi c, sop_ret_sub
  jmp do_call
sop_ret_sub:
  clr a
  st a, numY+5
sop_finish:
  ldi a, 15
  ldi b, finish_result
  ldi c, sop_ret_finish
  jmp do_call
sop_ret_finish:
  jmp do_return
