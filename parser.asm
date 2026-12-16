.bank 27
process_key:
  ld a, status2
  ldi b, ST2_PENDING_MASK
  and a, b
  jz pk_no_pending
  ldi b, PENDING_ADDR
  and a, b
  jnz pk_pending_addr
  ldi a, 25
  ldi b, pending_reg
  ldi c, pk_ret_pr
  jmp do_call
pk_ret_pr:
  jmp do_return
pk_pending_addr:
  ldi a, 24
  ldi b, pending_addr
  ldi c, pk_ret_pa
  jmp do_call
pk_ret_pa:
  jmp do_return
pk_no_pending:
  ld a, data_value
  ldi b, 19
  cmp a, b
  jz pk_setF
  ldi b, 20
  cmp a, b
  jz pk_setK
  ldi b, 30
  cmp a, b
  jz pk_angle
  ld a, status2
  ldi b, ST2_PREFIX_MASK
  and a, b
  jnz pk_prefix
  ld a, data_value
  ldi b, 28
  cmp a, b
  jz pk_done
  ldi b, 29
  cmp a, b
  jz pk_done
  ldi b, 22
  cmp a, b
  jz pk_done
  ldi b, 21
  cmp a, b
  jz pk_done
  jmp pk_normal
pk_normal:
  ldi a, 31
  ldi b, get_command
  ldi c, pk_ret_gc
  jmp do_call
pk_ret_gc:
  ldi a, 32
  ldi b, classify_command
  ldi c, pk_ret_cl
  jmp do_call
pk_ret_cl:
  jmp pk_dispatch
pk_prefix:
  ldi a, 31
  ldi b, get_command
  ldi c, pk_ret_gc2
  jmp do_call
pk_ret_gc2:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  st a, status2
  ld a, data_value
  ldi b, CMD_CANCEL
  cmp a, b
  jz pk_done
  ldi b, CMD_MODE_RUN
  cmp a, b
  jz pk_mode_run
  ldi b, CMD_MODE_PRG
  cmp a, b
  jz pk_mode_prg
  ldi b, CMD_INVALID
  cmp a, b
  jz pk_done
  ldi a, 32
  ldi b, classify_command
  ldi c, pk_ret_cl2
  jmp do_call
pk_ret_cl2:
pk_dispatch:
  ld a, data_addr
  test a
  jz pk_execute
  ldi b, 2
  cmp a, b
  jz pk_set_pending_addr
  jmp pk_set_pending_reg
pk_execute:
  ldi a, 29
  ldi b, execute_command
  ldi c, pk_ret_ex
  jmp do_call
pk_ret_ex:
  jmp do_return
pk_set_pending_addr:
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  ldi b, PENDING_ADDR
  or a, b
  st a, status2
  ld a, data_value
  st a, pending_base
  ldi a, 0xFF
  st a, tmp
  jmp do_return
pk_set_pending_reg:
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  ldi b, PENDING_REG
  or a, b
  st a, status2
  ld a, data_value
  st a, pending_base
  jmp do_return
pk_setF:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  ldi b, PREFIX_F
  or a, b
  st a, status2
  jmp do_return
pk_setK:
  ld a, status2
  ldi b, ST2_PREFIX_CLEAR
  and a, b
  ldi b, PREFIX_K
  or a, b
  st a, status2
  jmp do_return
pk_angle:
  ld a, status2
  ldi b, ST2_ANGLE_MASK
  and a, b
  inc a
  ldi b, 3
  cmp a, b
  jc pk_angle_ok
  clr a
pk_angle_ok:
  ld b, status2
  ldi c, ST2_ANGLE_MASK
  not c
  and b, c
  or a, b
  st a, status2
  jmp do_return
pk_mode_run:
  ld a, status
  ldi b, ST_MODE
  not b
  and a, b
  st a, status
  jmp do_return
pk_mode_prg:
  ld a, status
  ldi b, ST_MODE
  or a, b
  st a, status
pk_done:
  jmp do_return
