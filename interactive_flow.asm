.bank 94
interactive_flow:
  ld a, pending_base
  ldi b, 0x51
  sub a, b
  ldi b, 14
  cmp a, b
  jnc ifl_done
  ldi b, ifl_table
  add a, b
  ld b, a
  jmp b
ifl_done:
  jmp do_return
ifl_goto:
  ld a, addr_first
  st a, pc
  jmp do_return
ifl_pp:
  ld a, pc
  inc a
  st a, data_value
  ldi a, 82
  ldi b, push_return
  ldi c, ifl_ret_push
  jmp do_call
ifl_ret_push:
  ld a, addr_first
  st a, pc
  jmp do_return
ifl_cond:
  ldi a, 79
  ldi b, cond_dispatch
  ldi c, ifl_ret_cond
  jmp do_call
ifl_ret_cond:
  jmp do_return
ifl_loop:
  ldi a, 95
  ldi b, interactive_loop
  ldi c, ifl_ret_loop
  jmp do_call
ifl_ret_loop:
  jmp do_return
ifl_table db ifl_goto, ifl_done, ifl_pp, ifl_done, ifl_done, ifl_done, ifl_cond, ifl_loop, ifl_cond, ifl_loop, ifl_loop, ifl_cond, ifl_loop, ifl_cond
