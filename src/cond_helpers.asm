.bank 79
cond_dispatch:
  ld a, pending_base
  ldi b, 0x57
  cmp a, b
  jz cond_xneq0
  ldi b, 0x59
  cmp a, b
  jz cond_xge0
  ldi b, 0x5C
  cmp a, b
  jz cond_xlt0
  ldi b, 0x5E
  cmp a, b
  jz cond_xeq0
  jmp do_return
cond_xneq0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx1_ret
  jmp do_call
cx1_ret:
  ld a, data_value
  test a
  jnz cx_done
  jmp cx_take
cond_xeq0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx2_ret
  jmp do_call
cx2_ret:
  ld a, data_value
  test a
  jz cx_done
  jmp cx_take
cond_xge0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx3_ret
  jmp do_call
cx3_ret:
  ld a, data_value
  test a
  jnz cx_take
  ld a, numX
  test a
  jz cx_take
  jmp cx_done
cond_xlt0:
  ldi a, 79
  ldi b, x_zero
  ldi c, cx4_ret
  jmp do_call
cx4_ret:
  ld a, data_value
  test a
  jnz cx_done
  ld a, numX
  test a
  jnz cx_take
  jmp cx_done
x_zero:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz xz_zero
  clr a
  st a, data_value
  jmp do_return
xz_zero:
  ldi a, 1
  st a, data_value
  jmp do_return
cx_take:
  ld a, addr_first
  st a, pc
cx_done:
  jmp do_return
