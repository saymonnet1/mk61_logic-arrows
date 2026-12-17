.bank 2
print_hex:
  ld a, tmp
  mov c, a
  shr a
  shr a
  shr a
  shr a
  ldi b, 10
  cmp a, b
  jc ph_digit
  ldi b, 55
  add a, b
  jmp ph_out
ph_digit:
  ldi b, 48
  add a, b
ph_out:
  st a, 0x3C
  mov a, c
  ldi b, 0x0F
  and a, b
  ldi b, 10
  cmp a, b
  jc ph_digit2
  ldi b, 55
  add a, b
  jmp ph_out2
ph_digit2:
  ldi b, 48
  add a, b
ph_out2:
  st a, 0x3C
  jmp do_return
print_digits:
  ldi d, numX+2
  ldi b, 4
pd_loop:
  ld c, d
  mov a, c
  shr a
  shr a
  shr a
  shr a
  ldi c, 48
  add a, c
  st a, 0x3C
  ld a, d
  ldi c, 0x0F
  and a, c
  ldi c, 48
  add a, c
  st a, 0x3C
  inc d
  dec b
  jnz pd_loop
  ldi a, 10
  st a, 0x3C
  jmp do_return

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
