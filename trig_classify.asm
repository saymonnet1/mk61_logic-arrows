.bank 178
classify_unit:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz cu_nonzero
  ldi a, 0
  st a, const_ptr
  jmp do_return
cu_nonzero:
  ld a, numX+1
  test a
  js cu_interior
  jz cu_e0
  ldi a, 1
  st a, const_ptr
  jmp do_return
cu_e0:
  ld a, numX+2
  ldi b, 0x10
  cmp a, b
  jnz cu_error
  ld a, numX+3
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz cu_error
  ld a, numX
  test a
  jnz cu_neg1
  ldi a, 2
  st a, const_ptr
  jmp do_return
cu_neg1:
  ldi a, 3
  st a, const_ptr
  jmp do_return
cu_interior:
  ldi a, 4
  st a, const_ptr
  jmp do_return
cu_error:
  ldi a, 1
  st a, const_ptr
  jmp do_return
zero_numx:
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
  jmp do_return
