.bank 82
push_return:
  ld a, ret_sp
  ldi b, 5
  cmp a, b
  jc pr_push_append
  ld a, ret_stack+1
  st a, ret_stack
  ld a, ret_stack+2
  st a, ret_stack+1
  ld a, ret_stack+3
  st a, ret_stack+2
  ld a, ret_stack+4
  st a, ret_stack+3
  ld a, data_value
  st a, ret_stack+4
  jmp do_return
pr_push_append:
  ldi b, ret_stack
  ld a, ret_sp
  add b, a
  ld a, data_value
  st a, b
  ld a, ret_sp
  inc a
  st a, ret_sp
  jmp do_return
pop_return:
  ld a, ret_sp
  test a
  jz pop_empty
  dec a
  st a, ret_sp
  ldi b, ret_stack
  add b, a
  ld a, b
  st a, data_value
  jmp do_return
pop_empty:
  clr a
  st a, data_value
  jmp do_return
ret_sp db 0
ret_stack db 0,0,0,0,0
