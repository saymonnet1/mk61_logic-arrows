.bank 85
number_to_index:
  ; input: 6-byte number in temp
  ; output: data_value = index 0..14, or ST_ERROR
  ld a, temp+2
  ld b, temp+3
  or a, b
  ld b, temp+4
  or a, b
  ld b, temp+5
  or a, b
  jnz nti_nonzero
  clr a
  st a, data_value
  jmp do_return
nti_nonzero:
  ld a, temp+1
  ldi b, 0x80
  and a, b
  jnz nti_small
  ld a, temp+1
  test a
  jz nti_e0
  ldi b, 1
  cmp a, b
  jz nti_e1
  jmp nti_error
nti_small:
  clr a
  st a, data_value
  jmp do_return
nti_e0:
  ld a, temp+2
  shr a
  shr a
  shr a
  shr a
  ld b, temp
  test b
  jz nti_store
  test a
  jz nti_store
  jmp nti_error
nti_store:
  st a, data_value
  jmp do_return
nti_e1:
  ld a, temp
  test a
  jnz nti_error
  ld a, temp+2
  shr a
  shr a
  shr a
  shr a
  mov b, a
  shl a
  shl a
  shl a
  add a, b
  add a, b
  ld b, temp+2
  ldi c, 0x0F
  and b, c
  add a, b
  ldi b, 14
  cmp a, b
  jc nti_store
  jz nti_store
  jmp nti_error
nti_error:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
  jmp do_return
