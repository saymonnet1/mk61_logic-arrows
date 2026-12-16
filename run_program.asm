.bank 74
run_program:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jz rp_start
  ld a, status
  ldi b, ST_ERROR
  not b
  and a, b
  st a, status
  jmp do_return
rp_start:
  ldi a, 75
  ldi b, init_steps
  ldi c, rp_ret_init
  jmp do_call
rp_ret_init:
rp_loop:
  ldi a, 75
  ldi b, run_next
  ldi c, rp_ret_next
  jmp do_call
rp_ret_next:
  ld a, data_addr
  test a
  jnz rp_done
  ldi a, 93
  ldi b, dispatch_command
  ldi c, rp_ret_dispatch
  jmp do_call
rp_ret_dispatch:
  ld a, data_value
  test a
  jnz rp_done
  jmp rp_loop
rp_done:
  jmp do_return

single_step:
  ldi a, 75
  ldi b, init_steps
  ldi c, ss_ret_init
  jmp do_call
ss_ret_init:
  ldi a, 75
  ldi b, run_next
  ldi c, ss_ret_next
  jmp do_call
ss_ret_next:
  ld a, data_addr
  test a
  jnz ss_done
  ldi a, 93
  ldi b, dispatch_command
  ldi c, ss_ret_dispatch
  jmp do_call
ss_ret_dispatch:
ss_done:
  jmp do_return
