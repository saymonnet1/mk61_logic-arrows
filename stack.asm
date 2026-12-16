.bank 6
lift_stack:
  ldi a, numZ
  st a, ptr1
  ldi a, numT
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_lift1
  jmp do_call
st_lift1:
  ldi a, numY
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_lift2
  jmp do_call
st_lift2:
  ldi a, numX
  st a, ptr1
  ldi a, numY
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_lift3
  jmp do_call
st_lift3:
  jmp do_return
drop_stack:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz st_drop_abort
  ldi a, numZ
  st a, ptr1
  ldi a, numY
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_drop1
  jmp do_call
st_drop1:
  ldi a, numT
  st a, ptr1
  ldi a, numZ
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, st_drop2
  jmp do_call
st_drop2:
  jmp do_return
st_drop_abort:
  jmp do_return
swap_stack:
  ldi a, numX
  st a, ptr1
  ldi a, numY
  st a, ptr2
  ldi a, 7
  ldi b, swap6
  ldi c, st_swap1
  jmp do_call
st_swap1:
  jmp do_return
