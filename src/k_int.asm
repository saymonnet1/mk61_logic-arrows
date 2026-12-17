.bank 102
k_int:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, ki_ret1
  jmp do_call
ki_ret1:
  ld a, numX+1
  test a
  js ki_zero
  ldi b, 7
  cmp a, b
  jnc ki_keep
  ldi a, 7
  ld b, numX+1
  sub a, b
  st a, ki_f
  ldi a, numX+5
  st a, ki_ptr
ki_mask_loop:
  ld a, ki_f
  test a
  jz ki_keep
  ldi b, 2
  cmp a, b
  jc ki_mask_one
  ld a, ki_ptr
  mov b, a
  clr a
  st a, b
  ld a, ki_ptr
  dec a
  st a, ki_ptr
  ld a, ki_f
  dec a
  dec a
  st a, ki_f
  jmp ki_mask_loop
ki_mask_one:
  ld a, ki_ptr
  mov b, a
  ld a, b
  ldi c, 0xF0
  and a, c
  st a, b
  clr a
  st a, ki_f
  jmp ki_mask_loop
ki_zero:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
ki_keep:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
ki_f db 0
ki_ptr db 0
