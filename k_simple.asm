.bank 99
unary_prologue:
  ldi a, 19
  ldi b, entry_finalize
  ldi c, up_ret1
  jmp do_call
up_ret1:
  ldi a, numX
  st a, ptr1
  ldi a, numX1
  st a, ptr2
  ldi a, 7
  ldi b, copy6
  ldi c, up_ret2
  jmp do_call
up_ret2:
  jmp do_return

k_abs:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, ka_ret1
  jmp do_call
ka_ret1:
  clr a
  st a, numX
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return

k_sign:
  ldi a, 99
  ldi b, unary_prologue
  ldi c, ks_ret1
  jmp do_call
ks_ret1:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jnz ks_nonzero
  clr a
  st a, numX
  st a, numX+1
  st a, numX+2
  st a, numX+3
  st a, numX+4
  st a, numX+5
  jmp ks_finish
ks_nonzero:
  ld b, numX
  clr a
  st a, numX
  st a, numX+1
  ldi a, 0x10
  st a, numX+2
  clr a
  st a, numX+3
  st a, numX+4
  st a, numX+5
  test b
  jz ks_finish
  ldi a, 1
  st a, numX
ks_finish:
  ld a, status
  ldi b, ST_LIFT
  or a, b
  st a, status
  jmp do_return
