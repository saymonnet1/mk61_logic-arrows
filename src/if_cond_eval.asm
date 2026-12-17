.bank 92
if_cond_eval:
  ; input pending_base = base; output data_value = 0/1
  ldi a, 79
  ldi b, x_zero
  ldi c, ice_ret1
  jmp do_call
ice_ret1:
  ld a, data_value
  st a, ice_zero
  ld a, pending_base
  ldi b, 0x70
  cmp a, b
  jz ice_neq0
  ldi b, 0x90
  cmp a, b
  jz ice_ge0
  ldi b, 0xC0
  cmp a, b
  jz ice_lt0
  ldi b, 0xE0
  cmp a, b
  jz ice_eq0
  clr a
  st a, data_value
  jmp do_return
ice_neq0:
  ld a, ice_zero
  test a
  jnz ice_false
  jmp ice_true
ice_eq0:
  ld a, ice_zero
  test a
  jz ice_false
  jmp ice_true
ice_ge0:
  ld a, ice_zero
  test a
  jnz ice_true
  ld a, numX
  test a
  jz ice_true
  jmp ice_false
ice_lt0:
  ld a, ice_zero
  test a
  jnz ice_false
  ld a, numX
  test a
  jnz ice_true
  jmp ice_false
ice_true:
  ldi a, 1
  st a, data_value
  jmp do_return
ice_false:
  clr a
  st a, data_value
  jmp do_return
ice_zero db 0
