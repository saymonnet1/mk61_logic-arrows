.bank 30
dispatch_code:
  ldi a, 32
  ldi b, classify_command
  ldi c, dc_ret_cl
  jmp do_call
dc_ret_cl:
  ld a, data_addr
  test a
  jz dc_execute
  ldi b, 2
  cmp a, b
  jz dc_pending_addr
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  ldi b, PENDING_REG
  or a, b
  st a, status2
  ld a, data_value
  st a, pending_base
  jmp do_return
dc_pending_addr:
  ld a, status
  ldi b, ST_ADDR100
  not b
  and a, b
  st a, status
  ld a, status2
  ldi b, ST2_PENDING_CLEAR
  and a, b
  ldi b, PENDING_ADDR
  or a, b
  st a, status2
  ld a, data_value
  st a, pending_base
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz dc_pending_no_store
  ldi a, 69
  ldi b, program_store_command
  ldi c, dc_pending_store_ret
  jmp do_call
dc_pending_store_ret:
dc_pending_no_store:
  ldi a, 0xFF
  st a, addr_first
  jmp do_return
dc_execute:
  ld a, status
  ldi b, ST_MODE
  and a, b
  jz dc_exec_run
  ldi a, 69
  ldi b, program_store_command
  ldi c, dc_ret_store
  jmp do_call
dc_ret_store:
  jmp do_return
dc_exec_run:
  ldi a, 43
  ldi b, execute_command
  ldi c, dc_ret_ex
  jmp do_call
dc_ret_ex:
  jmp do_return
