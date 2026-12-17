.bank 115
sqrt_square:
  clr a
  st a, entry
  st a, entry+1
  ldi a, sqrt_s
  st a, ptr1
  ldi a, entry+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, sqs_ret1
  jmp do_call
sqs_ret1:
  clr a
  st a, temp
  st a, temp+1
  ldi a, sqrt_s
  st a, ptr1
  ldi a, temp+2
  st a, ptr2
  ldi a, 117
  ldi b, copy4
  ldi c, sqs_ret2
  jmp do_call
sqs_ret2:
  ldi a, 37
  ldi b, mul_main
  ldi c, sqs_ret3
  jmp do_call
sqs_ret3:
  jmp do_return
