.bank 53
print_number:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jz pn_no_error
  ldi a, 0xC5
  st a, 0x3C
  ldi a, 0xC3
  st a, 0x3C
  st a, 0x3C
  ldi a, 0xCE
  st a, 0x3C
  ldi a, 0xC3
  st a, 0x3C
  jmp do_return
pn_no_error:
  ld a, numX
  test a
  jz pn_sign_pos
  ldi a, "-"
  st a, 0x3C
  jmp pn_sign_done
pn_sign_pos:
  ldi a, " "
  st a, 0x3C
pn_sign_done:
  ld a, numX+2
  ld b, numX+3
  or a, b
  ld b, numX+4
  or a, b
  ld b, numX+5
  or a, b
  jz pn_zero
  ldi a, 56
  ldi b, find_last_x
  ldi c, pn_ret_find
  jmp do_call
pn_ret_find:
  ld a, numX+1
  test a
  js pn_scientific
  ldi b, 8
  cmp a, b
  jc pn_natural
pn_scientific:
  ldi a, 196
  ldi b, print_scientific12
  ldi c, pn_ret_sci
  jmp do_call
pn_ret_sci:
  jmp do_return
pn_natural:
  ldi a, 54
  ldi b, print_natural
  ldi c, pn_ret_nat
  jmp do_call
pn_ret_nat:
  jmp do_return
pn_zero:
  ldi a, "0"
  st a, 0x3C
  ldi a, "."
  st a, 0x3C
  jmp do_return
