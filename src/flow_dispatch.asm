.bank 78
flow_dispatch:
  ld a, pending_base
  ldi b, 0x51
  sub a, b
  ldi b, 14
  cmp a, b
  jnc fd_done
  ldi b, flow_table
  add a, b
  ld b, a
  jmp b
fd_done:
  jmp do_return
fd_goto:
  ld a, addr_first
  st a, pc
  jmp do_return
fd_pp:
  ld a, pc
  st a, data_value
  ldi a, 82
  ldi b, push_return
  ldi c, fd_ret_push
  jmp do_call
fd_ret_push:
  ld a, addr_first
  st a, pc
  jmp do_return
fd_cond:
  ldi a, 79
  ldi b, cond_dispatch
  ldi c, fd_ret_cond
  jmp do_call
fd_ret_cond:
  jmp do_return
fd_loop:
  ld a, pending_base
  ldi b, 0x58
  sub a, b
  ldi b, 6
  cmp a, b
  jnc fd_done
  ldi b, loop_map
  add b, a
  ld a, b
  st a, data_value
  ldi a, 80
  ldi b, decrement_reg_first
  ldi c, fd_ret_loop
  jmp do_call
fd_ret_loop:
  ld a, data_value
  test a
  jz fd_done
  ld a, addr_first
  st a, pc
  jmp do_return
flow_table db fd_goto, fd_done, fd_pp, fd_done, fd_done, fd_done, fd_cond, fd_loop, fd_cond, fd_loop, fd_loop, fd_cond, fd_loop, fd_cond
loop_map db 2,0,3,1,0,0
