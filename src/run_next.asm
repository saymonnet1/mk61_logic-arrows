.bank 75
init_steps:
  ldi a, 0xFF
  st a, steps_lo
  st a, steps_hi
  jmp do_return
run_next:
  ld a, pc
  test a
  jnz rn_pc_nonzero
  ldi a, 1
  st a, pc
rn_pc_nonzero:
  ld a, pc
  ldi b, 105
  cmp a, b
  jc rn_pc_ok
  jmp rn_stop
rn_pc_ok:
  ld a, status
  ldi b, ST_ERROR
  and a, b
  jnz rn_stop
  ld a, steps_lo
  dec a
  st a, steps_lo
  test a
  jnz rn_step_ok
  ld a, steps_hi
  dec a
  st a, steps_hi
  test a
  jz rn_limit
rn_step_ok:
  ldi a, 69
  ldi b, prog_read_pc
  ldi c, rn_ret_fetch
  jmp do_call
rn_ret_fetch:
  ld a, data_value
  st a, pending_base
  ldi b, 0x0E
  cmp a, b
  jc rn_no_fin
  ld a, status
  ldi b, ST_ENTRY_ACTIVE
  and a, b
  jz rn_no_fin
  ldi a, 19
  ldi b, entry_finalize
  ldi c, rn_ret_fin
  jmp do_call
rn_ret_fin:
  ld a, pending_base
  st a, data_value
rn_no_fin:
  clr a
  st a, data_addr
  jmp do_return
rn_limit:
  ld a, status
  ldi b, ST_ERROR
  or a, b
  st a, status
rn_stop:
  ldi a, 1
  st a, data_addr
  jmp do_return
steps_lo db 0xFF
steps_hi db 0xFF
