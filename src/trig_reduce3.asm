.bank 184
trig_reduce3:
  ldi a, 0
  st a, red_par
  ld a, numZ+1
  test a
  js tr3_done
  ldi b, 8
  cmp a, b
  jnc tr3_done
  mov c, a
  shr a
  ldi b, numZ+2
  add b, a
  ld a, b
  ldi b, 1
  and c, b
  test c
  jz tr3_high
  ldi b, 0x0F
  and a, b
  jmp tr3_par
tr3_high:
  shr a
  shr a
  shr a
  shr a
tr3_par:
  ldi b, 1
  and a, b
  st a, red_par
tr3_done:
  ld b, const_ptr
  ld a, red_par
  st a, const_ptr
  test b
  jz tr3_ret
  ld a, const_ptr
  ldi b, 2
  or a, b
  st a, const_ptr
  ; check |r| == 1.5707963
  ld a, numX+1
  test a
  jnz tr3_ret
  ld a, numX+2
  ldi b, 0x15
  cmp a, b
  jnz tr3_ret
  ld a, numX+3
  ldi b, 0x70
  cmp a, b
  jnz tr3_ret
  ld a, numX+4
  ldi b, 0x79
  cmp a, b
  jnz tr3_ret
  ld a, numX+5
  ldi b, 0x63
  cmp a, b
  jnz tr3_ret
  ld a, const_ptr
  ldi b, 4
  or a, b
  st a, const_ptr
tr3_ret:
  jmp do_return
red_par db 0
