.bank 3
print_result:
  ld a, numX
  test a
  jz pr_positive
  ldi a, "-"
  st a, 0x3C
  jmp pr_sign_done
pr_positive:
  ldi a, " "
  st a, 0x3C
pr_sign_done:
  ld a, numX+1
  st a, tmp
  ldi a, 2
  ldi b, print_hex
  ldi c, pr_ret1
  jmp do_call
pr_ret1:
  ldi a, " "
  st a, 0x3C
  ldi a, 2
  ldi b, print_digits
  ldi c, pr_ret2
  jmp do_call
pr_ret2:
  jmp do_return
